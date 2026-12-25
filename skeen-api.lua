#!/opt/bin/lua

local socket = require("socket")
local ltn12 = require("ltn12")

-------------------------------------------------------------------------------
-- 0. VERSION AND COMMAND LINE ARGUMENT (CLI) HANDLING
-------------------------------------------------------------------------------
local VERSION = "__API_VERSION_PLACEHOLDER__"
local SCRIPT = "/opt/bin/skeen-api"
local LUA_BIN = "/opt/bin/lua"
local PID_FILE = "/tmp/run/skeen-api.pid"
local SKEEN_PID_FILE = "/tmp/run/skeen.pid"
local SKEEN_RAM_SCRIPT = "/tmp/.skeen/skeen.sh"
local SKEEN_OPT_SCRIPT = "/opt/bin/skeen"
local SKEEN_VERSION_FILE = "/tmp/.skeen/version"
local SKEEN_RUNTIME_CONFIG = "/tmp/.skeen/runtime.conf"
local REPO_BASE_URL = "https://raw.githubusercontent.com/jinndi/SKeen/refs/heads/static/"
local VERSION_URL = REPO_BASE_URL .. "api-version"
local SCRIPT_URL = REPO_BASE_URL .. "skeen-api"
local DEVELOPMENT = false

-- Function for safely escaping arguments to pass them into the command line
local function shell_quote(value)
  return "'" .. tostring(value):gsub("'", "'\\''") .. "'"
end

-- Helper function to resolve the target skeen executable (prefers memory-cached tmpfs script)
local function get_skeen_cmd(args)
  local script_path = SKEEN_OPT_SCRIPT
  local f = io.open(SKEEN_RAM_SCRIPT, "r")
  if f then
    f:close()
    script_path = SKEEN_RAM_SCRIPT
  end
  return shell_quote(script_path) .. (args and (" " .. args) or "")
end

-- Function to read a text file from a given path
local function read_file(path)
  local file = io.open(path, "r")
  if not file then
    return nil
  end

  local content = file:read("*a")
  file:close()
  return content
end

-- Function to execute a system command with completion status checking
local function run_command(command)
  local ok, _, code = os.execute(command)

  if ok == true or ok == 0 then
    return true
  end

  return false, code or ok
end

local function log_api(priority, message)
  run_command("logger -p " .. priority .. " -t SKeen-API " .. shell_quote(message))
end

local function daemon_error(message)
  log_api("daemon.err", message)
  io.stderr:write("[ERROR] " .. message .. "\n")
  os.exit(1)
end

-- Start the daemon (background process of the API server)
local function daemon_start()
  local pid = tonumber((read_file(PID_FILE) or ""):match("^%s*(%d+)"))
  if pid and read_file("/proc/" .. pid .. "/stat") then
    print("[OK] Already running")
    return
  end

  os.remove(PID_FILE)

  local command = table.concat({
    "start-stop-daemon -S -b -m",
    "-p", shell_quote(PID_FILE),
    "-x", shell_quote(LUA_BIN),
    "--", shell_quote(SCRIPT), "run --daemon",
    ">/dev/null 2>&1"
  }, " ")

  if not run_command(command) then
    daemon_error("Failed to start the service")
  end

  print("[OK] Started")
end

-- Stop the daemon
local function daemon_stop()
  local pid = tonumber((read_file(PID_FILE) or ""):match("^%s*(%d+)"))
  if not pid or not read_file("/proc/" .. pid .. "/stat") then
    os.remove(PID_FILE)
    print("[OK] Already stopped")
    return
  end

  local command = "start-stop-daemon -K -p " ..
      shell_quote(PID_FILE) .. " >/dev/null 2>&1"

  if not run_command(command) then
    daemon_error("Failed to stop the service")
  end

  os.remove(PID_FILE)
  log_api("daemon.notice", "API daemon stop signal sent")
  print("[OK] Stopped")
end

-- Restart the daemon (stop + start)
local function daemon_restart()
  local pid = tonumber((read_file(PID_FILE) or ""):match("^%s*(%d+)"))
  if pid and read_file("/proc/" .. pid .. "/stat") then
    local command = "start-stop-daemon -K -p " ..
        shell_quote(PID_FILE) .. " >/dev/null 2>&1"

    if not run_command(command) then
      daemon_error("Failed to stop the service; restart aborted")
    end
    log_api("daemon.notice", "API daemon stop signal sent for restart")
  end

  os.remove(PID_FILE)

  local start_command = table.concat({
    "start-stop-daemon -S -b -m",
    "-p", shell_quote(PID_FILE),
    "-x", shell_quote(LUA_BIN),
    "--", shell_quote(SCRIPT), "run --daemon",
    ">/dev/null 2>&1"
  }, " ")

  if not run_command(start_command) then
    daemon_error("Failed to start the service")
  end

  print("[OK] Restarted")
end

-- Get process memory usage information by its PID
local function get_memory(pid)
  local content = read_file("/proc/" .. pid .. "/status")
  if not content then
    return nil, nil
  end

  local rss = tonumber(content:match("\nVmRSS:%s+(%d+)"))
  local peak = tonumber(content:match("\nVmHWM:%s+(%d+)"))

  return rss, peak
end

-- Calculate process uptime in seconds
local function get_uptime(pid)
  local stat = read_file("/proc/" .. pid .. "/stat")
  local system_uptime = read_file("/proc/uptime")

  if not stat or not system_uptime then
    return nil
  end

  -- Fields after the process name start from the 3rd field (state).
  local fields = stat:match("^%d+ %b() (.*)$")
  if not fields then
    return nil
  end

  local start_ticks
  local index = 0

  for value in fields:gmatch("%S+") do
    index = index + 1

    -- starttime (process start time) is located at the 20th position (22nd field in /proc/[pid]/stat).
    if index == 20 then
      start_ticks = tonumber(value)
      break
    end
  end

  local uptime = tonumber(system_uptime:match("^(%d+%.?%d*)"))
  if not start_ticks or not uptime then
    return nil
  end

  -- Standard CLK_TCK value for Linux 100 (getconf CLK_TCK)
  return math.max(0, math.floor(uptime - start_ticks / 100))
end

-- Pretty format seconds into days, hours, and minutes
local function format_uptime(seconds)
  local days = math.floor(seconds / 86400)
  local hours = math.floor(seconds % 86400 / 3600)
  local minutes = math.floor(seconds % 3600 / 60)

  return string.format("%dd %dh %dm", days, hours, minutes)
end

-- Format memory size from kilobytes to megabytes
local function format_memory(kb)
  if not kb then
    return "N/A"
  end

  return math.floor(kb / 1024 + 0.5) .. " MB"
end

-- Print current service status to the console
local function daemon_status()
  local pid = tonumber(
    (read_file(PID_FILE) or ""):match("^%s*(%d+)")
  )

  if not pid or not read_file("/proc/" .. pid .. "/stat") then
    print("Status: stopped")
    os.exit(1)
  end

  local uptime = get_uptime(pid)
  local rss, peak = get_memory(pid)

  print("Status: running")
  print("PID: " .. pid)
  print("Uptime: " .. (uptime and format_uptime(uptime) or "N/A"))
  print("Memory: " .. format_memory(rss) ..
    " (peak: " .. format_memory(peak) .. ")")
end

-------------------------------------------------------------------------------
-- 1. CONSTANTS AND DEFAULT SETTINGS
-------------------------------------------------------------------------------

-- Base path for the SKeen configuration directory
local SKEEN_DIR = "/opt/etc/skeen/"

-- Default configuration file names
local DEFAULT_FILES = {
  skeen     = "skeen.json",
  singbox   = "config.json",
  pure_cidr = "pure_cidr.list"
}

-- Determine the source of the panel HTML (in development mode, read from disk).
local SCRIPT_PATH = arg[0]
local SCRIPT_DIR = SCRIPT_PATH:match("^(.*)/[^/]+$") or "."

-- Return the dashboard HTML from disk when running in development mode.
-- In production, the pre-compressed HTML is served directly from EMBEDDED_HTML_GZIP.
local function get_dashboard_html()
  local f = io.open(SCRIPT_DIR .. "/index.html", "rb")
  if not f then return nil end

  local content = f:read("*a")
  f:close()
  return content
end

-- Check whether the client explicitly accepts gzip content encoding.
local function accepts_gzip(accept_encoding)
  if type(accept_encoding) ~= "string" then return false end

  local gzip_quality, wildcard_quality

  for item in accept_encoding:gmatch("[^,]+") do
    local coding, params = item:match("^%s*([^;%s]+)%s*(.-)%s*$")
    if coding then
      local quality_text = params:match(";%s*q%s*=%s*([^;%s]+)")
      local quality = 1

      if quality_text then
        local parsed = tonumber(quality_text)
        if parsed and parsed >= 0 and parsed <= 1 then
          quality = parsed
        else
          quality = 0
        end
      end

      coding = coding:lower()
      if coding == "gzip" then
        gzip_quality = quality
      elseif coding == "*" then
        wildcard_quality = quality
      end
    end
  end

  if gzip_quality ~= nil then return gzip_quality > 0 end
  return wildcard_quality ~= nil and wildcard_quality > 0 or false
end

-- Strict security check: validation of allowed SKeen CLI command line parameters.
-- Keep the allowlist intentionally narrow while still accepting common, non-shell-safe URL
-- formats used for config sync tasks. The shell command is always built via shell_quote(),
-- so we reject metacharacters that could escape the single-quoted argument boundary.
local function is_valid_sync_url(value)
  if type(value) ~= "string" then return false end
  if not value:match("^https?://") then return false end
  if value == "" or value:find("%s") then return false end

  for i = 1, #value do
    local c = value:sub(i, i)

    if c:match("%c") then
      return false
    end

    if c == '"' or c == "'" or c == '`' or c == '$' or c == '\\' or
        c == ';' or c == '|' or c == '<' or c == '>' or c == '(' or c == ')' or
        c == '{' or c == '}' or c == '[' or c == ']' then
      return false
    end

    if not c:match("[%w%-%._~:/?%#%@!%*+,=%&%[%]]") then
      return false
    end
  end

  return true
end

-- Validate that a CLI parameter is on the allowlist and contains no shell metacharacters
local function is_allowed_param(param)
  if not param or type(param) ~= "string" then return false end
  local exact_allowed = {
    ["start"]    = true,
    ["stop"]     = true,
    ["restart"]  = true,
    ["reload"]   = true,
    ["kill"]     = true,
    ["status"]   = true,
    ["version"]  = true,
    ["help"]     = false,
    ["iface"]    = true,
    ["connstat"] = true,
    ["update"]   = false,
    ["test"]     = true,
    ["deps"]     = true,
    ["check"]    = true,
    ["format"]   = true,
    ["api"]      = false,
    ["dash"]     = true,
    ["backup"]   = false,
    ["reset"]    = false,
    ["clean"]    = true,
    ["sync"]     = true,
    ["headers"]  = true,
    ["areload"]  = true,
    ["aupdate"]  = true
  }
  if exact_allowed[param] then return true end

  if param:match("^sync%s+") and is_valid_sync_url(param:match("^sync%s+(.-)$")) then return true end
  if param:match("^tun%s+list$") then return true end
  if param:match("^tun%s+create%s+[%d%.]+%s+[%w%-_]+$") then return true end
  if param:match("^tun%s+delete%s+[%w%-_]+$") then return true end

  return false
end

-------------------------------------------------------------------------------
-- 2. JSON MODULE (KEY ORDERING AND FORMATTING)
-------------------------------------------------------------------------------

-- Self-contained JSON parser and encoder with support for preserving key order
local json = (function()
  local json = { _version = "0.1.3" }
  local encode

  local escape_char_map = {
    ["\\"] = "\\",
    ["\""] = "\"",
    ["\b"] = "b",
    ["\f"] = "f",
    ["\n"] = "n",
    ["\r"] = "r",
    ["\t"] = "t",
  }
  local escape_char_map_inv = { ["/"] = "/" }
  for k, v in pairs(escape_char_map) do escape_char_map_inv[v] = k end

  local function escape_char(c)
    return "\\" .. (escape_char_map[c] or string.format("u%04x", c:byte()))
  end

  local function encode_nil(val) return "null" end

  local function encode_table(val, stack, indent, pretty)
    local res = {}
    stack = stack or {}
    if stack[val] then error("circular reference") end
    stack[val] = true

    local next_indent = pretty and (indent .. "  ") or nil
    local newline = pretty and "\n" or ""
    local space = pretty and " " or ""
    local comma_sep = pretty and ",\n" or ","

    if rawget(val, 1) ~= nil or next(val) == nil then
      local n = 0
      for k in pairs(val) do
        if k ~= "__order" then
          if type(k) ~= "number" then error("invalid table: mixed or invalid key types") end
          n = n + 1
        end
      end
      if n ~= #val then error("invalid table: sparse array") end
      for i, v in ipairs(val) do
        table.insert(res, (pretty and next_indent or "") .. encode(v, stack, next_indent, pretty))
      end
      stack[val] = nil
      if #res == 0 then return "[]" end
      return "[" ..
          newline .. table.concat(res, comma_sep) .. newline .. (pretty and indent or "") .. "]"
    else
      local keys = rawget(val, "__order")
      if not keys then
        keys = {}
        for k in pairs(val) do
          if k ~= "__order" then
            if type(k) ~= "string" then error("invalid table: mixed or invalid key types") end
            table.insert(keys, k)
          end
        end
        table.sort(keys)
      end

      for _, k in ipairs(keys) do
        local v = val[k]
        if v ~= nil then
          local encoded_key = encode(k, stack, next_indent, pretty)
          local encoded_val = encode(v, stack, next_indent, pretty)
          table.insert(res,
            (pretty and next_indent or "") .. encoded_key .. ":" .. space .. encoded_val)
        end
      end
      stack[val] = nil
      if #res == 0 then return "{}" end
      return "{" ..
          newline .. table.concat(res, comma_sep) .. newline .. (pretty and indent or "") .. "}"
    end
  end

  local function encode_string(val)
    return '"' .. val:gsub('[%z\1-\31\\"]', escape_char) .. '"'
  end

  local function encode_number(val)
    if val ~= val or val <= -math.huge or val >= math.huge then
      error("unexpected number value '" .. tostring(val) .. "'")
    end
    return string.format("%.14g", val)
  end

  local type_func_map = {
    ["nil"] = encode_nil,
    ["string"] = encode_string,
    ["number"] = encode_number,
    ["boolean"] = tostring,
  }

  encode = function(val, stack, indent, pretty)
    local t = type(val)
    if t == "table" then return encode_table(val, stack, indent, pretty) end
    local f = type_func_map[t]
    if f then return f(val) end
    error("unexpected type '" .. t .. "'")
  end

  function json.encode(val, pretty) return (encode(val, nil, "", pretty)) end

  local parse
  local function create_set(...)
    local res = {}
    for i = 1, select("#", ...) do res[select(i, ...)] = true end
    return res
  end

  local space_chars  = create_set(" ", "\t", "\r", "\n")
  local delim_chars  = create_set(" ", "\t", "\r", "\n", "]", "}", ",")
  local escape_chars = create_set("\\", "/", '"', "b", "f", "n", "r", "t", "u")
  local literals     = create_set("true", "false", "null")
  local literal_map  = { ["true"] = true, ["false"] = false, ["null"] = nil }

  local function next_char(str, idx, set, negate)
    for i = idx, #str do
      if set[str:sub(i, i)] ~= negate then return i end
    end
    return #str + 1
  end

  local function decode_error(str, idx, msg)
    local line_count, col_count = 1, 1
    for i = 1, idx - 1 do
      col_count = col_count + 1
      if str:sub(i, i) == "\n" then line_count, col_count = line_count + 1, 1 end
    end
    error(string.format("%s at line %d col %d", msg, line_count, col_count))
  end

  local function codepoint_to_utf8(n)
    local f = math.floor
    if n <= 0x7f then
      return string.char(n)
    elseif n <= 0x7ff then
      return string.char(f(n / 64) + 192, n % 64 + 128)
    elseif n <= 0xffff then
      return string.char(f(n / 4096) + 224, f(n % 4096 / 64) + 128, n % 64 + 128)
    elseif n <= 0x10ffff then
      return string.char(f(n / 262144) + 240, f(n % 262144 / 4096) + 128, f(n % 4096 / 64) + 128,
        n % 64 + 128)
    end
    error(string.format("invalid unicode codepoint '%x'", n))
  end

  local function parse_unicode_escape(s)
    local n1 = tonumber(s:sub(1, 4), 16)
    local n2 = tonumber(s:sub(7, 10), 16)
    if n2 then
      return codepoint_to_utf8((n1 - 0xd800) * 0x400 + (n2 - 0xdc00) + 0x10000)
    else
      return codepoint_to_utf8(n1)
    end
  end

  local function parse_string(str, i)
    local res, j, k = {}, i + 1, i + 1
    while j <= #str do
      local x = str:byte(j)
      if x < 32 then
        decode_error(str, j, "control character in string")
      elseif x == 92 then
        if k < j then
          res[#res + 1] = str:sub(k, j - 1)
        end
        j = j + 1
        local c = str:sub(j, j)
        if c == "u" then
          local hex = str:match("^[dD][89aAbB]%x%x\\u%x%x%x%x", j + 1) or
              str:match("^%x%x%x%x", j + 1) or
              decode_error(str, j - 1, "invalid unicode escape in string")
          res[#res + 1] = parse_unicode_escape(hex)
          j = j + #hex
        else
          if not escape_chars[c] then
            decode_error(str, j - 1, "invalid escape char '" .. c .. "' in string")
          end
          res[#res + 1] = escape_char_map_inv[c]
        end
        k = j + 1
      elseif x == 34 then
        if k < j then
          res[#res + 1] = str:sub(k, j - 1)
        end
        return table.concat(res), j + 1
      end
      j = j + 1
    end
    decode_error(str, i, "expected closing quote for string")
  end

  local function parse_number(str, i)
    local x = next_char(str, i, delim_chars)
    local s = str:sub(i, x - 1)
    local n = tonumber(s)
    if not n then decode_error(str, i, "invalid number '" .. s .. "'") end
    return n, x
  end

  local function parse_literal(str, i)
    local x = next_char(str, i, delim_chars)
    local word = str:sub(i, x - 1)
    if not literals[word] then decode_error(str, i, "invalid literal '" .. word .. "'") end
    return literal_map[word], x
  end

  local function parse_array(str, i)
    local res, n = {}, 1
    i = i + 1
    while true do
      local x
      i = next_char(str, i, space_chars, true)
      if str:sub(i, i) == "]" then
        i = i + 1; break
      end
      x, i = parse(str, i)
      res[n] = x
      n = n + 1
      i = next_char(str, i, space_chars, true)
      local chr = str:sub(i, i)
      i = i + 1
      if chr == "]" then break end
      if chr ~= "," then decode_error(str, i, "expected ']' or ','") end
    end
    return res, i
  end

  local function parse_object(str, i)
    local res = {}
    local keys = {}
    i = i + 1
    while true do
      local key, val
      i = next_char(str, i, space_chars, true)
      if str:sub(i, i) == "}" then
        i = i + 1; break
      end
      if str:sub(i, i) ~= '"' then decode_error(str, i, "expected string for key") end
      key, i = parse(str, i)
      i = next_char(str, i, space_chars, true)
      if str:sub(i, i) ~= ":" then decode_error(str, i, "expected ':' after key") end
      i = next_char(str, i + 1, space_chars, true)
      val, i = parse(str, i)
      res[key] = val
      table.insert(keys, key)
      i = next_char(str, i, space_chars, true)
      local chr = str:sub(i, i)
      i = i + 1
      if chr == "}" then break end
      if chr ~= "," then decode_error(str, i, "expected '}' or ','") end
    end
    res.__order = keys
    return res, i
  end

  local char_func_map = {
    ['"'] = parse_string,
    ["0"] = parse_number,
    ["1"] = parse_number,
    ["2"] = parse_number,
    ["3"] = parse_number,
    ["4"] = parse_number,
    ["5"] = parse_number,
    ["6"] = parse_number,
    ["7"] = parse_number,
    ["8"] = parse_number,
    ["9"] = parse_number,
    ["-"] = parse_number,
    ["t"] = parse_literal,
    ["f"] = parse_literal,
    ["n"] = parse_literal,
    ["["] = parse_array,
    ["{"] = parse_object,
  }

  parse = function(str, idx)
    local chr = str:sub(idx, idx)
    local f = char_func_map[chr]
    if f then return f(str, idx) end
    decode_error(str, idx, "unexpected character '" .. chr .. "'")
  end

  function json.decode(str)
    if type(str) ~= "string" then error("expected string, got " .. type(str)) end
    local res, idx = parse(str, next_char(str, 1, space_chars, true))
    idx = next_char(str, idx, space_chars, true)
    if idx <= #str then decode_error(str, idx, "trailing garbage") end
    return res
  end

  return json
end)()


local function decode_json_table(raw)
  if type(raw) ~= "string" or raw == "" then
    return nil
  end
  local ok, decoded = pcall(json.decode, raw)
  if ok and type(decoded) == "table" then
    return decoded
  end
  return nil
end

-------------------------------------------------------------------------------
-- 3. HELPER FUNCTIONS (FILES, STATUS, AND API CONFIGURATION)
-------------------------------------------------------------------------------

-- Function for safe atomic file writing (via a temporary file with subsequent replacement)
local function write_raw_file(filepath, content)
  local tmp_path = filepath .. ".tmp"
  local f = io.open(tmp_path, "w")
  if not f then return false end

  local ok = f:write(content)
  if ok then ok = f:flush() end
  local close_ok = f:close()
  if not ok or not close_ok then
    os.remove(tmp_path)
    return false
  end

  -- POSIX rename replaces the destination atomically; removing it first can
  -- leave a missing or truncated configuration if the rename then fails.
  local renamed = os.rename(tmp_path, filepath)
  if not renamed then os.remove(tmp_path) end
  return renamed ~= nil
end

-- Match STATE_DIR in skeen.sh so updates and backups share a lock.
local STATE_DIR = "/opt/var/lib/skeen"
local UPDATE_DIR = STATE_DIR .. "/updates"
local UPDATE_PATH = "PATH=/opt/bin:/usr/bin:/bin "

local function update_status_path(component)
  return UPDATE_DIR .. "/" .. component .. ".json"
end

local function read_update_status(component)
  local status = decode_json_table(read_file(update_status_path(component)))
  if not status then return { phase = "idle" } end
  status.__order = nil
  return status
end

local function capture_line(command)
  local handle = io.popen(command)
  if not handle then return nil end
  local line = handle:read("*l")
  handle:close()
  return line
end

local function api_version(value)
  local version = (value or ""):match("^%s*v?(%d+%.%d+%.%d+[%w.%-]*)%s*$")
  return version and #version <= 80 and version or nil
end

local function read_api_version(path)
  return api_version(capture_line(shell_quote(LUA_BIN) .. " " .. shell_quote(path) ..
      " version 2>/dev/null"))
end

-- Use a separate process for dashboard jobs. The launcher acquires descriptor 9,
-- and the worker inherits it until the last status write and cleanup.
local function api_update_command(action, tag)
  local lock = shell_quote(UPDATE_DIR .. "/lock")
  return UPDATE_PATH .. "sh -c " .. shell_quote(table.concat({
    "umask 077",
    "command -v flock >/dev/null || { echo missing_flock; exit 1; }",
    "mkdir -p " .. shell_quote(UPDATE_DIR) .. " || { echo update_dir_failed; exit 1; }",
    "command exec 9>>" .. lock .. " || { echo update_lock_failed; exit 1; }",
    "flock -n -E 75 9",
    "case $? in 0) ;; 75) echo busy; exit 1;; *) echo update_lock_failed; exit 1;; esac",
    "trap '' HUP",
    "exec " .. shell_quote(LUA_BIN) .. " " .. shell_quote(SCRIPT) ..
        " update-launch " .. shell_quote(action) .. " " .. shell_quote(tag or "")
  }, "\n")) .. " 2>/dev/null"
end

local function write_api_update_status(status, phase, result)
  status.phase, status.result = phase, result
  return write_raw_file(update_status_path("api"), json.encode(status))
end

local function run_api_update(operation, expected, status)
  local function finish(result)
    if not write_api_update_status(status, "done", result) then return "update_state_failed" end
    return result
  end
  status.current = read_api_version(SCRIPT)
  if not status.current then return finish("check_failed") end

  local stage = capture_line("umask 077; mktemp -d " .. shell_quote(SCRIPT .. ".update.XXXXXX"))
  if not stage then return finish(operation == "check" and "check_failed" or "install_failed") end
  local manifest, candidate = stage .. "/api-version", stage .. "/skeen-api"
  local function download(url, path, limit)
    return run_command("curl -q -fsSL --proto '=https' --proto-redir '=https'" ..
        " --connect-timeout 5 --max-time 30 --max-filesize " .. limit .. " -o " ..
        shell_quote(path) .. " " .. shell_quote(url))
  end

  local function update()
    if not download(VERSION_URL, manifest, 1024) then return "check_failed" end
    status.latest = api_version(read_file(manifest))
    if not status.latest then return "check_failed" end
    status.tag = "v" .. status.latest
    if operation == "apply" and
        (expected.tag ~= status.tag or expected.current ~= status.current) then
      return "release_changed"
    end
    if status.current == status.latest then return "current" end
    if operation == "check" then return "available" end

    if not write_api_update_status(status, "download") then return "update_state_failed" end
    if not download(SCRIPT_URL, candidate, 8388608) then return "install_failed" end
    if not write_api_update_status(status, "prepare") then return "update_state_failed" end
    if not loadfile(candidate) then return "install_failed" end
    -- The static branch can change between fetching the version and the script.
    local actual = read_api_version(candidate)
    if not actual then return "install_failed" end
    if actual ~= status.latest then return "release_changed" end
    if not run_command("chmod 755 " .. shell_quote(candidate)) then return "install_failed" end
    if not write_api_update_status(status, "install") then return "update_state_failed" end
    if not os.rename(candidate, SCRIPT) then return "install_failed" end
    status.current = actual
    return "installed"
  end

  local result = update()
  os.remove(manifest)
  os.remove(candidate)
  os.remove(stage)
  return finish(result)
end

local function launch_api_update(operation, tag)
  local previous = read_update_status("api")
  if operation == "apply" and (previous.result ~= "available" or previous.tag ~= tag or
      not api_version(previous.current)) then
    print("check_required")
    return false
  end
  local status = { current = previous.current }
  if not write_api_update_status(status, operation == "auto" and "check" or operation) then
    print("update_state_failed")
    return false
  end
  if operation == "auto" then
    local result = run_api_update(operation, nil, status)
    if result == "installed" then
      print("[OK] API script updated to v" .. status.current)
      return true
    elseif result == "current" then
      print("[OK] API script is already up to date (v" .. status.current .. ")")
    else
      print("[ERROR] API update failed: " .. result)
    end
    return false
  end

  local args = shell_quote(operation) .. " " .. shell_quote(tag) .. " " ..
      shell_quote(previous.current or "")
  local launched = run_command("(" .. shell_quote(LUA_BIN) .. " " .. shell_quote(SCRIPT) ..
      " update-worker " .. args .. ") </dev/null >/dev/null 2>&1 &")
  print(launched and "started" or "update_state_failed")
  return launched
end

local function update_script()
  local output = capture_line(api_update_command("auto")) or "worker_unavailable"
  local updated = output:match("^%[OK%] API script updated to v") ~= nil
  return updated, output
end

local command = arg and arg[1]
if command == "version" or command == "-v" then
  print("v" .. VERSION)
  os.exit(0)
elseif command == "start" then
  daemon_start()
  os.exit(0)
elseif command == "stop" then
  daemon_stop()
  os.exit(0)
elseif command == "restart" then
  daemon_restart()
  os.exit(0)
elseif command == "status" then
  daemon_status()
  os.exit(0)
elseif command == "update" then
  local updated, output = update_script()
  print(output)
  os.exit(updated and 0 or 1)
elseif command == "update-launch" or command == "update-worker" then
  local operation, tag = arg[2], arg[3]
  if operation ~= "check" and operation ~= "apply" and
      not (command == "update-launch" and operation == "auto") then os.exit(1) end
  if command == "update-launch" then
    os.exit(launch_api_update(operation, tag or "") and 0 or 1)
  end
  run_api_update(operation, { tag = tag, current = arg[4] }, { current = arg[4] })
  os.exit(0)
elseif command ~= "run" then
  io.stderr:write("Usage: skeen-api {start|stop|restart|run|status|update|version}\n")
  os.exit(1)
end

-- Build a map of configuration files available for reading/editing via the API
local allowed_files_map_cache
local allowed_files_list_json_cache
local backup_generation

local function check_backup_generation()
  local generation = read_file(STATE_DIR .. "/backups/.generation")
  if generation ~= backup_generation then
    backup_generation = generation
    allowed_files_map_cache, allowed_files_list_json_cache = nil, nil
  end
end

local function get_allowed_files_map(refresh)
  check_backup_generation()
  if allowed_files_map_cache and not refresh then
    return allowed_files_map_cache
  end

  allowed_files_list_json_cache = nil

  local default_path = SKEEN_DIR .. DEFAULT_FILES.singbox
  local map = {
    ["skeen"]     = { path = SKEEN_DIR .. DEFAULT_FILES.skeen, type = "json", name = DEFAULT_FILES.skeen },
    ["pure_cidr"] = { path = SKEEN_DIR .. DEFAULT_FILES.pure_cidr, type = "text", name = DEFAULT_FILES.pure_cidr }
  }

  local cmd = get_skeen_cmd("get_singbox_config --json 2>/dev/null")
  local handle = io.popen(cmd)
  local result_str = handle and handle:read("*a") or ""
  if handle then handle:close() end

  local cfg_info = decode_json_table(result_str)
  local path = cfg_info and cfg_info.path or default_path
  if type(path) ~= "string" or path:find("[%c]") then path = default_path end
  local is_dir = cfg_info and cfg_info.is_dir == true

  if is_dir then
    local files = {}
    local parent_dir = path:match("([^/]+)$") or "config"

    local handle_ls = io.popen("ls -1 " .. shell_quote(path) .. " 2>/dev/null")
    if handle_ls then
      for file in handle_ls:lines() do
        if file and file ~= "" and file:match("%.json$") then
          local full_path = path .. "/" .. file
          local f_check = io.open(full_path, "r")
          if f_check then
            f_check:close()
            table.insert(files, { path = full_path, name = parent_dir .. "/" .. file })
          end
        end
      end
      handle_ls:close()
    end

    table.sort(files, function(a, b) return a.name < b.name end)

    for idx, item in ipairs(files) do
      map["sb_file_" .. (idx - 1)] = { path = item.path, type = "json", name = item.name }
    end
  else
    local filename = path:match("([^/]+)$") or "config.json"
    map["singbox"] = { path = path, type = "json", name = filename }
  end

  allowed_files_map_cache = map
  return allowed_files_map_cache
end

-- Serialize the cached file map once; refresh requests invalidate this body.
local function get_allowed_files_list_json(refresh)
  check_backup_generation()
  if not refresh and allowed_files_list_json_cache then
    return allowed_files_list_json_cache
  end

  local files_list = {}
  for id, target in pairs(get_allowed_files_map(refresh)) do
    table.insert(files_list, { id = id, name = target.name })
  end
  table.sort(files_list, function(a, b) return a.id < b.id end)

  allowed_files_list_json_cache = json.encode(files_list)
  return allowed_files_list_json_cache
end

-- Get the device model from /proc/device-tree/model, or return "Unknown" if unavailable
local function get_device_model()
  local f = io.open("/proc/device-tree/model", "r")
  if not f then return "Unknown" end
  local model = f:read("*all")
  f:close()

  if model then
    -- Remove null bytes and trim whitespace from the model strings
    model = model:gsub("%z", ""):match("^%s*(.-)%s*$")
  end

  return (model and model ~= "") and model or "Unknown"
end

-- Cache for CPU delta calculation
local cpu_cache = { total = 0, idle = 0 }

-- Read and calculate CPU load percentage from /proc/stat
local function get_cpuload()
  local f = io.open("/proc/stat", "r")
  if not f then return 0 end
  local line = f:read("*line")
  f:close()

  if not line or not line:match("^cpu%s") then return 0 end

  local fields = {}
  for val in line:gmatch("%d+") do
    table.insert(fields, tonumber(val))
  end

  if #fields < 4 then return 0 end

  local total = 0
  for i = 1, #fields do
    total = total + fields[i]
  end
  local current_idle = fields[4] + fields[5]

  local cpuload = 0
  if cpu_cache.total > 0 then
    local dt = total - cpu_cache.total
    local di = current_idle - cpu_cache.idle
    if dt > 0 then
      cpuload = math.floor(100 * (dt - di) / dt + 0.5)
    end
  end

  cpu_cache.total = total
  cpu_cache.idle = current_idle

  return math.max(0, math.min(100, cpuload))
end

-- Get CPU temperature in Celsius (if available)
local function get_cpu_temp()
  local f = io.open("/sys/class/thermal/thermal_zone0/temp", "r")
  if not f then return nil end

  local temp_str = f:read("*all")
  f:close()

  local temp_c = tonumber(temp_str) or nil
  if temp_c then
    temp_c = math.floor(temp_c / 1000 + 0.5)
  end

  return temp_c
end

-- Resolve default IPv4 network interface directly from /proc/net/route
local default_interface_cache = { value = nil, expire = 0 }

local function get_default_interface(now)
  if now and default_interface_cache.value and now < default_interface_cache.expire then
    return default_interface_cache.value
  end

  local best_iface
  local best_metric

  local f = io.open("/proc/net/route", "r")
  if f then
    local is_header = true
    for line in f:lines() do
      if is_header then
        is_header = false
      else
        local cols = {}
        for tok in line:gmatch("%S+") do
          cols[#cols + 1] = tok
        end

        local dev = cols[1]
        local dest = cols[2]
        local flags_hex = cols[4]
        local metric_dec = cols[7]
        local mask = cols[8]

        if dev and dest == "00000000" and mask == "00000000" then
          local flags = tonumber(flags_hex or "", 16) or 0
          local metric = tonumber(metric_dec or "", 10) or 999999

          -- RTF_UP (0x0001): accepts active routes such as lte_br0 (0001) and gateways (0003).
          if flags == 0 or (flags % 2) == 1 then
            if not best_iface or metric < best_metric then
              best_iface = dev
              best_metric = metric
            end
          end
        end
      end
    end
    f:close()
  end

  if best_iface and best_iface ~= "" then
    default_interface_cache.value = best_iface
    default_interface_cache.expire = now and (now + 5) or 0
    return best_iface
  end

  -- Do not cache fallback for 5s so LTE reconnects take effect immediately.
  default_interface_cache.value = nil
  default_interface_cache.expire = 0
  return "br0"
end

-- Cache for network RX/TX speed calculation
local net_cache = { rx = 0, tx = 0 }

-- Read RX/TX byte counters for a network interface
local function get_rtx_speed(iface, now)
  iface = iface or "br0"

  local function read_num(path)
    local f = io.open(path, "r")
    if not f then return 0 end
    local val = tonumber(f:read("*all"))
    f:close()
    return val or 0
  end

  local rx = read_num("/sys/class/net/" .. iface .. "/statistics/rx_bytes")
  local tx = read_num("/sys/class/net/" .. iface .. "/statistics/tx_bytes")
  local rx_speed, tx_speed = 0, 0

  if now and net_cache.time and now > net_cache.time then
    local dt = now - net_cache.time
    if rx >= net_cache.rx and tx >= net_cache.tx then
      rx_speed = math.floor((rx - net_cache.rx) / dt)
      tx_speed = math.floor((tx - net_cache.tx) / dt)
    end
  end

  net_cache.time = now
  net_cache.rx = rx
  net_cache.tx = tx

  return rx_speed, tx_speed
end

-- Get active netfilter connection tracking count
local function get_connections_count()
  local count = tonumber(
    (read_file("/proc/sys/net/netfilter/nf_conntrack_count") or ""):match("^%s*(%d+)")
  )
  if count then return count end

  -- Fall back to counting entries on kernels without the sysctl counter.
  local f = io.open("/proc/net/nf_conntrack", "r")
  if not f then return 0 end

  local total = 0
  for _ in f:lines() do
    total = total + 1
  end
  f:close()
  return total
end

-- Get monotonic time in seconds since boot, independent of wall-clock changes.
local function get_sys_uptime()
  local f = io.open("/proc/uptime", "r")
  if not f then return nil end
  local line = f:read("*line")
  f:close()

  return line and tonumber(line:match("^(%S+)")) or nil
end

-- Get the number of CPU cores from /proc/cpuinfo
local function get_cpu_cores()
  local count = 0
  local f = io.open("/proc/cpuinfo", "r")
  if f then
    for line in f:lines() do
      if line:match("^processor") then
        count = count + 1
      end
    end
    f:close()
  end
  return count > 0 and count or 1
end

local cpu_cores = get_cpu_cores()

-- Get system load averages (1, 5, 15 minutes in percentage of CPU cores)
local function get_loadavg_pct()
  local f = io.open("/proc/loadavg", "r")
  if not f then return 0, 0, 0 end
  local line = f:read("*line")
  f:close()

  if not line then return 0, 0, 0 end

  local l1, l2, l3 = line:match("^(%S+)%s+(%S+)%s+(%S+)")
  if not l1 then return 0, 0, 0 end

  local pct1 = math.floor(((tonumber(l1) or 0) / cpu_cores) * 100 + 0.5)
  local pct2 = math.floor(((tonumber(l2) or 0) / cpu_cores) * 100 + 0.5)
  local pct3 = math.floor(((tonumber(l3) or 0) / cpu_cores) * 100 + 0.5)

  return pct1, pct2, pct3
end

-- Get system RAM usage (in kB)
local function get_memory_info()
  local f = io.open("/proc/meminfo", "r")
  if not f then return 0, 0 end
  local content = f:read("*all")
  f:close()

  local total = tonumber(content:match("MemTotal:%s+(%d+)")) or 0
  local available = tonumber(content:match("MemAvailable:%s+(%d+)")) or 0
  local used = total - available
  if used < 0 then used = 0 end

  return used, total
end

-- Get SWAP memory usage (in kB)
local function get_swap_info()
  local f = io.open("/proc/swaps", "r")
  if not f then return 0, 0 end

  local used_total, size_total = 0, 0
  local header = true
  for line in f:lines() do
    if header then
      header = false
    else
      local _, _, size, used = line:match("(%S+)%s+(%S+)%s+(%d+)%s+(%d+)")
      if size and used then
        size_total = size_total + tonumber(size)
        used_total = used_total + tonumber(used)
      end
    end
  end
  f:close()
  return used_total, size_total
end

-- Retrieve /opt disk usage information in kilobytes (KB)
local opt_disk_cache = { used = 0, total = 0, expire = 0 }

local function get_opt_disk_info(now)
  if now and now < opt_disk_cache.expire then
    return opt_disk_cache.used, opt_disk_cache.total
  end

  local used_kb, total_kb = 0, 0
  -- Refresh disk usage at a lower frequency; it changes much more slowly than
  -- the other system metrics and requires starting an external command.
  local handle = io.popen("df -k /opt 2>/dev/null")
  if handle then
    local output = handle:read("*all") or ""
    handle:close()

    -- Parse the data line (skipping the header).
    local line_count = 0
    for line in output:gmatch("[^\r\n]+") do
      line_count = line_count + 1
      if line_count == 2 then
        local parsed_total, parsed_used = line:match("^%S+%s+(%d+)%s+(%d+)")
        if parsed_total and parsed_used then
          used_kb = tonumber(parsed_used) or 0
          total_kb = tonumber(parsed_total) or 0
        end
        break
      end
    end
  end

  opt_disk_cache.used = used_kb
  opt_disk_cache.total = total_kb
  opt_disk_cache.expire = now and now + 30 or 0
  return used_kb, total_kb
end

-- Get the real working status of SKeen
local function get_skeen_status()
  local function is_skeen_running()
    local pid = tonumber((read_file(SKEEN_PID_FILE) or ""):match("^%s*(%d+)"))
    return pid ~= nil and pid > 0 and pid % 1 == 0 and
      read_file(string.format("/proc/%d/stat", pid)) ~= nil
  end

  local function parse_strict_env(content, allowed_keys)
    local out = {}
    if not content then return out end

    for line in content:gmatch("[^\r\n]+") do
      local trimmed = line:match("^%s*(.-)%s*$")
      if trimmed ~= "" and trimmed:sub(1, 1) ~= "#" then
        local key, value = trimmed:match('^([A-Z0-9_]+)="([^"]*)"$')
        if key and value and (not allowed_keys or allowed_keys[key]) then
          if value:match("^[%w_.%-]+$") then
            out[key] = value
          end
        end
      end
    end

    return out
  end

  local function get_skeen_hook_info()
    local mode = "unknown"
    local version = "unknown"

    local runtime_cfg = SKEEN_RUNTIME_CONFIG and read_file(SKEEN_RUNTIME_CONFIG) or nil

    if runtime_cfg then
      local parsed = parse_strict_env(runtime_cfg, {
        SKEEN_FIREWALL_MODE = true,
        SKEEN_SCRIPT_VERSION = true,
      })
      if parsed.SKEEN_FIREWALL_MODE then
        mode = parsed.SKEEN_FIREWALL_MODE
      end
      if parsed.SKEEN_SCRIPT_VERSION then
        version = parsed.SKEEN_SCRIPT_VERSION:gsub("^v", "")
      end
    end

    return mode, version
  end

  local function read_cached_sb_version()
    local cached_status = (read_file(SKEEN_VERSION_FILE) or ""):match("^%s*(.-)%s*$")
    if not cached_status then return nil end

    local _, _, _, _, _, sb_version =
      cached_status:match("^([^|]*)|([^|]*)|([^|]*)|([^|]*)|([^|]*)|([^|]*)")
    if not sb_version or sb_version == "" or not sb_version:match("^[%w_.%-]+$") then
      return nil
    end

    return sb_version
  end

  -- Check Sing-box first. When it is stopped, do not read the cache, query
  -- the shell status command, or inspect the firewall hook.
  local running = is_skeen_running()
  if not running then
    return {
      running = false,
      version = "unknown",
      mode = "unknown",
      sb_version = "unknown"
    }
  end

  local sb_version = read_cached_sb_version()

  -- status --json initializes the version cache when it is missing. The
  -- get_singbox_config --json command only returns the config path; it does
  -- not create the version record.
  if not sb_version then
    local cmd = get_skeen_cmd("status --json 2>/dev/null")
    local handle = io.popen(cmd)
    local out = ""
    if handle then
      out = handle:read("*a") or ""
      handle:close()
    end

    local data = decode_json_table(out)
    if data then
      data.__order = nil
      return data
    end
    sb_version = read_cached_sb_version()
  end

  local mode, skeen_version = get_skeen_hook_info()
  return {
    running = true,
    version = skeen_version,
    mode = mode,
    sb_version = sb_version or "unknown"
  }
end

-- Cache for SKeen status to reduce router CPU load during frequent requests
local skeen_status_cache = { body = nil, expire = 0 }

-- Return the cached, serialized SKeen service status, refreshing when stale
local function get_cached_skeen_status()
  local now = get_sys_uptime()
  if now and skeen_status_cache.body and now < skeen_status_cache.expire then
    return skeen_status_cache.body
  end

  -- Retrieve base status from SKeen CLI / memory script
  local st = get_skeen_status()
  st.api_version = VERSION
  st.success = true

  skeen_status_cache.body = json.encode(st)
  skeen_status_cache.expire = now and now + 3 or 0
  return skeen_status_cache.body
end

-- Cache for System status to reduce router CPU load during frequent requests
local system_status_cache = { body = nil, expire = 0 }

-- Return the cached, serialized system status, refreshing when stale
local function get_cached_system_status()
  local now = get_sys_uptime()
  if now and system_status_cache.body and now < system_status_cache.expire then
    return system_status_cache.body
  end

  -- Collect system metrics with safety fallbacks
  local def_iface = get_default_interface(now) or "br0"
  local rx_sp, tx_sp = get_rtx_speed(def_iface, now)
  local mem_used, mem_total = get_memory_info()
  local swap_used, swap_total = get_swap_info()
  local opt_used, opt_total = get_opt_disk_info(now)

  local sys_st = {
    device     = get_device_model() or "Unknown",
    cpu_load   = get_cpuload() or 0,
    cpu_temp   = get_cpu_temp() or 0,
    mem_used   = mem_used or 0,
    mem_total  = mem_total or 0,
    swap_used  = swap_used or 0,
    swap_total = swap_total or 0,
    opt_used   = opt_used or 0,
    opt_total  = opt_total or 0,
    uptime     = math.floor(now or 0),
    loadavg    = { get_loadavg_pct() },
    def_iface  = def_iface,
    rx_speed   = rx_sp or 0,
    tx_speed   = tx_sp or 0,
    conn_cnt   = get_connections_count() or 0
  }

  sys_st.success = true
  -- Cache the enriched result for 1 second to reduce CPU overhead
  system_status_cache.body = json.encode(sys_st)
  system_status_cache.expire = now and now + 1 or 0
  return system_status_cache.body
end

-- Load the configuration of the API server itself (port, secret key, CORS, and rate limit)
local function load_api_config()
  local cmd = get_skeen_cmd("get_api_config 2>&1")
  local handle = io.popen(cmd)
  local out = ""
  if handle then
    out = handle:read("*a") or ""
    handle:close()
  end

  local data = decode_json_table(out)
  -- Do not start without authentication if the configured key could not be read.
  if not data then daemon_error("Failed to load API configuration") end
  ---@cast data -nil
  return data
end

local function api_secret_error(secret)
  if secret == "" then return end
  if type(secret) ~= "string" or #secret:gsub("[\128-\191]", "") < 8 or
      not secret:find("[A-Za-z]") or not secret:find("[0-9]") then
    return "API secret must have at least 8 characters, including an ASCII letter and a digit"
  end

  -- Ignore cosmetic punctuation around a word and its numeric prefix or suffix.
  local core = secret:lower():gsub("^[%p%s]+", ""):gsub("[%p%s]+$", "")
  if core:match("^[a-z]+[%p%s]*[0-9]+$") or core:match("^[0-9]+[%p%s]*[a-z]+$") then
    return "API secret is too predictable; avoid a word with only a numeric prefix or suffix"
  end

  -- Ignore separators: a repeated block is unchanged by a non-trivial rotation.
  local sequence = core:gsub("[%p%s]", "")
  local repeat_at = (sequence .. sequence):find(sequence, 2, true)
  if repeat_at and repeat_at <= #sequence then
    return "API secret is too predictable; avoid repeating the same block"
  end
end

-- Match incoming Origin header against allowed CORS policies
local function get_matched_cors(request_origin, allowed_config)
  if not allowed_config then return "" end

  if type(allowed_config) == "string" then
    return not allowed_config:find("[%c]") and allowed_config or ""
  end

  if type(allowed_config) == "table" then
    for _, allowed in ipairs(allowed_config) do
      if allowed == "*" then
        return "*"
      end
      if request_origin and allowed == request_origin and
          not request_origin:find("[%c]") then
        return request_origin
      end
    end
    return ""
  end

  return ""
end

-------------------------------------------------------------------------------
-- 4. MAIN SERVER LOOP
-------------------------------------------------------------------------------

local api_config = load_api_config()

local PORT = tonumber(api_config.port)
if not PORT or PORT % 1 ~= 0 or PORT < 1 or PORT > 65535 then
  PORT = 3000
end
local SECRET = api_config.secret
if SECRET == nil then SECRET = "" end
do
  local err = api_secret_error(SECRET)
  if err then daemon_error(err) end
end
local DASHBOARD = (api_config.dashboard == 1)

local MAX_BODY_SIZE = 1024 * 1024 -- Hard limit for incoming HTTP request body size: 1 MB
local BACKUP_UPLOAD_LIMIT = 64 * 1024 * 1024
local BACKUP_TRANSFER_TIMEOUT = 120
local BACKUP_IDLE_TIMEOUT = 10
local MAX_HEADERS_COUNT = 50      -- Maximum allowed number of header lines
-- Independent rolling budgets for authorized commands, authorized polls and failed auth.
local RATE_LIMIT_AUTH = 100
local RATE_LIMIT_POLL = 100
local RATE_LIMIT_UNAUTH = 3
local RATE_LIMIT_WINDOW = 60
local POLL_PATHS = {
  ["/api/ping"] = true,
  ["/api/status"] = true,
  ["/api/system/status"] = true,
  ["/api/updates"] = true,
  ["/api/backups"] = true,
}

-- The build script replaces the placeholder with the gzip bytes during packaging.
-- Decimal escapes keep arbitrary binary bytes valid in this Lua string literal.
local EMBEDDED_HTML_GZIP, PWA_ASSETS, decode_base64
if DASHBOARD then
  EMBEDDED_HTML_GZIP = "__HTML_GZIP_PLACEHOLDER__"
  PWA_ASSETS = "__PWA_ASSETS_PLACEHOLDER__"
  decode_base64 = require("mime").unb64 -- part of LuaSocket
end

local PWA_CONTENT_TYPES = {
  ["/manifest.webmanifest"] = "application/manifest+json; charset=utf-8",
  ["/sw.js"] = "application/javascript; charset=utf-8",
  ["/icons/icon-192.png"] = "image/png",
  ["/icons/icon-512.png"] = "image/png",
  ["/icons/icon-maskable-512.png"] = "image/png"
}

-- Create a new rate limiter bucket with the given per-minute limit
local function new_limiter(limit)
  return { limit = limit, window = RATE_LIMIT_WINDOW, reqs = {}, head = 1, tail = 0 }
end

local rate_limit_auth = new_limiter(RATE_LIMIT_AUTH)
local rate_limit_poll = new_limiter(RATE_LIMIT_POLL)
local rate_limit_unauth = new_limiter(RATE_LIMIT_UNAUTH)

-- Let the socket report whether the address and port can be bound.
local server, bind_error = socket.bind("0.0.0.0", PORT)
if not server then
  daemon_error(string.format("Cannot listen on port %d: %s", PORT, bind_error or "unknown error"))
end
local startup_message = "API server started on port " .. PORT
if arg[2] == "--daemon" then log_api("daemon.notice", startup_message) end
print(startup_message)

-- Encode data as JSON and return body, status and content type
local function json_response(data, status)
  return json.encode(data), status or "200 OK", "application/json"
end

-- Send a fully formed HTTP response, optionally including Retry-After header
local function send_http_response(client, response_body, status, content_type, current_cors,
                                  retry_after,
                                  extra_headers, stream_length)
  local headers = { "HTTP/1.1 " .. status .. "\r\n" }
  if current_cors ~= "" then
    headers[#headers + 1] = "Access-Control-Allow-Origin: " .. current_cors .. "\r\n"
    headers[#headers + 1] = "Vary: Origin\r\n"
  end
  headers[#headers + 1] = "Access-Control-Allow-Methods: GET, POST, OPTIONS\r\n"
  headers[#headers + 1] = "Access-Control-Allow-Headers: X-API-Key, Content-Type\r\n"
  headers[#headers + 1] = "X-Content-Type-Options: nosniff\r\n"
  headers[#headers + 1] = "X-Frame-Options: SAMEORIGIN\r\n"
  headers[#headers + 1] = "Content-Type: " .. content_type .. "\r\n"
  if extra_headers then
    for name, value in pairs(extra_headers) do
      headers[#headers + 1] = name .. ": " .. value .. "\r\n"
    end
  end
  headers[#headers + 1] = "Cache-Control: no-store, no-cache, must-revalidate\r\n"
  headers[#headers + 1] = "Content-Length: " .. (stream_length or #response_body) .. "\r\n"
  if retry_after then
    headers[#headers + 1] = "Retry-After: " .. retry_after .. "\r\n"
    headers[#headers + 1] = "Access-Control-Expose-Headers: Retry-After\r\n"
  end
  headers[#headers + 1] = "Connection: close\r\n\r\n"
  if not client:send(table.concat(headers)) then return nil end
  if stream_length then return true end
  return client:send(response_body)
end

-- Consume one request from the given limiter bucket; returns false and retry-after when exceeded
local function consume_rate_limit(limiter, now)
  local reqs = limiter.reqs
  while limiter.head <= limiter.tail and
    reqs[limiter.head] <= now - limiter.window do
    reqs[limiter.head] = nil
    limiter.head = limiter.head + 1
  end

  local request_count = limiter.tail - limiter.head + 1
  if request_count >= limiter.limit then
    return false, math.max(1, math.ceil(reqs[limiter.head] + limiter.window - now))
  end

  limiter.tail = limiter.tail + 1
  reqs[limiter.tail] = now

  if limiter.head > limiter.limit then
    local active_requests = {}
    for index = limiter.head, limiter.tail do
      active_requests[#active_requests + 1] = reqs[index]
    end
    limiter.reqs = active_requests
    limiter.head = 1
    limiter.tail = #active_requests
  end

  return true
end

-- Update workers survive a restart of the API server.
local UPDATE_COMPONENTS = { "skeen", "singbox", "api" }

local function update_in_progress()
  local path = shell_quote(UPDATE_DIR .. "/lock")
  local _, code = run_command("[ -f " .. path .. " ] && " ..
      UPDATE_PATH .. "flock -n -E 75 " .. path .. " true >/dev/null 2>&1")
  return code == 75 or code == 75 * 256
end

local function read_update_statuses(worker_stopped)
  local result = {}
  for _, component in ipairs(UPDATE_COMPONENTS) do
    local status = read_update_status(component)
    if worker_stopped and status.phase ~= "idle" and status.phase ~= "done" then
      status.phase, status.result = "done", "interrupted"
    end
    result[component] = status
  end
  return result
end

local function handle_update_request(method, body, headers)
  if SECRET == "" then
    return json_response({ error = "key_required" }, "403 Forbidden")
  end

  if method == "GET" then
    -- Read phases before probing the lock. If the worker just exited, read its final state.
    local result = read_update_statuses()
    local busy = update_in_progress()
    if not busy then result = read_update_statuses(true) end
    result.busy = busy
    local api = result.api
    api.current = api_version(api.current) or VERSION
    api.restart_required = api.current ~= VERSION
    return json_response(result)
  end

  local content_type = (headers["content-type"] or ""):match("^([^;]+)")
  if content_type ~= "application/json" or #body > 512 then
    return json_response({ error = "invalid_request" }, "400 Bad Request")
  end
  local request = decode_json_table(body)
  if not request or
      (request.component ~= "skeen" and request.component ~= "singbox" and request.component ~= "api") or
      (request.operation ~= "check" and request.operation ~= "apply") then
    return json_response({ error = "invalid_request" }, "400 Bad Request")
  end
  local tag = ""
  if request.operation == "apply" then
    tag = request.tag
    if type(tag) ~= "string" or #tag > 88 or not tag:match("^[A-Za-z0-9.%-]+$") then
      return json_response({ error = "invalid_request" }, "400 Bad Request")
    end
  end

  local result
  if request.component == "api" then
    result = capture_line(api_update_command(request.operation, tag))
  else
    local args = table.concat({ request.operation, request.component, shell_quote(tag) }, " ")
    local script = shell_quote(SKEEN_OPT_SCRIPT)
    result = capture_line(script .. " dashboard_update " .. args .. " 2>/dev/null")
  end
  if result == "started" then
    return json_response({ accepted = true }, "202 Accepted")
  elseif result == "busy" or result == "check_required" then
    return json_response({ error = result }, "409 Conflict")
  elseif result == "missing_flock" or
      result == "update_dir_failed" or result == "update_lock_failed" or
      result == "update_state_failed" then
    return json_response({ error = result }, "503 Service Unavailable")
  end
  return json_response({ error = "worker_unavailable" }, "503 Service Unavailable")
end

local function backup_id_valid(id)
  return type(id) == "string" and #id <= 255 and id:match("^skeen%-[A-Za-z0-9._%-]+%.tar$")
end

local function backup_command(operation, argument)
  return capture_line(shell_quote(SKEEN_OPT_SCRIPT) .. " dashboard_backup " .. operation .. " " ..
      shell_quote(argument) .. " 2>/dev/null")
end

local function backup_launch_response(result)
  local job = result and result:match("^started ([A-Za-z0-9]+)$")
  if job then return json_response({ job = job }, "202 Accepted") end
  if result == "busy" then return json_response({ error = result }, "409 Conflict") end
  if result == "no_space" then return json_response({ error = result }, "507 Insufficient Storage") end
  if result == "missing_flock" or result == "storage_failed" or
      result == "update_dir_failed" or result == "update_lock_failed" then
    return json_response({ error = result }, "503 Service Unavailable")
  end
  return json_response({ error = "skeen_unsupported" }, "503 Service Unavailable")
end

local function handle_backup_request(method, body, headers)
  if SECRET == "" then return json_response({ error = "key_required" }, "403 Forbidden") end

  local script = shell_quote(SKEEN_OPT_SCRIPT)
  if method == "GET" then
    local function read_backups()
      local raw = capture_line(script .. " backup list --json 2>/dev/null")
      local data = decode_json_table(raw)
      if data and type(data.items) == "table" then
        data.__order = nil
        return data
      end
    end

    local busy = update_in_progress()
    local data = read_backups()
    if not data then return json_response({ error = "skeen_unsupported" }, "503 Service Unavailable") end
    if not busy and data.job and data.job.phase ~= "done" then
      busy = update_in_progress()
      if not busy then
        data = read_backups() or data
        if data.job and data.job.phase ~= "done" then
          data.job.phase, data.job.result = "done", "interrupted"
        end
      end
    end
    data.busy = busy
    return json_response(data)
  end

  local content_type = (headers["content-type"] or ""):match("^([^;]+)")
  if content_type ~= "application/json" or #body > 1024 then
    return json_response({ error = "invalid_request" }, "400 Bad Request")
  end
  local request = decode_json_table(body)
  local operation = request and request.operation or nil
  local id = (operation and request) and tostring(request.id or "") or nil
  if (operation ~= "create" and operation ~= "restore" and operation ~= "delete") or
      (operation ~= "create" and not backup_id_valid(id)) then
    return json_response({ error = "invalid_request" }, "400 Bad Request")
  end

  return backup_launch_response(backup_command(operation, operation == "create" and "" or id))
end

-- Handle file read/write API requests
local function handle_file_request(method, path, body)
  if method == "GET" then
    local file_key = path:match("[?&]name=([^&]+)") or "skeen"
    local target = get_allowed_files_map()[file_key]
    if not target then
      return json_response({ error = "Invalid file target" }, "400 Bad Request")
    end

    if target.type == "json" then
      local jsonfilter_command = "jsonfilter -i " .. shell_quote(target.path) ..
          " -e '@' 2>/dev/null"
      local handle = io.popen(jsonfilter_command, "r")
      if not handle then
        return json_response({ error = "Failed to open JSON parser" },
          "500 Internal Server Error")
      end

      local normalized_json = handle:read("*a") or ""
      handle:close()

      -- jsonfilter emits a root JSON object or array only after successful parsing.
      local first_char = normalized_json:match("^%s*(.)")
      if first_char ~= "{" and first_char ~= "[" then
        return json_response({ error = "Failed to parse JSON file" },
          "500 Internal Server Error")
      end

      return '{"success":true,"content":' .. normalized_json .. '}',
          "200 OK", "application/json"
    end

    local content = read_file(target.path) or ""
    local escaped_content = content:gsub('\\', '\\\\'):gsub('"', '\\"'):gsub('\n', '\\n'):gsub(
      '\r', '\\r')
    return '{"success":true,"content":"' .. escaped_content .. '"}', "200 OK", "text/plain"
  end

  if update_in_progress() then
    return json_response({ error = "An update is in progress" }, "409 Conflict")
  end
  local success, req_json = pcall(json.decode, body)
  local file_key = success and type(req_json) == "table" and req_json.name or nil
  local target = get_allowed_files_map()[file_key]
  if not success or not target then
    return json_response({ error = "Invalid request or file target" }, "400 Bad Request")
  end
  if req_json.content == nil then
    return json_response({ error = "Missing file content" }, "400 Bad Request")
  end

  local write_success = false
  if type(req_json.content) == "string" then
    write_success = write_raw_file(target.path, req_json.content)
  elseif target.type == "json" then
    local ok_enc, encoded_json = pcall(json.encode, req_json.content, true)
    if ok_enc then
      write_success = write_raw_file(target.path, encoded_json)
    end
  end

  if write_success then
    req_json = nil
    return json_response({ success = true, message = "File updated" })
  end
  return json_response({ error = "Failed to write file" }, "500 Internal Server Error")
end

-- Handle command execution API requests
local function handle_exec_request(body)
  local req_json = decode_json_table(body)
  local param = ""
  if req_json and req_json.param ~= nil then
    param = tostring(req_json.param)
  end

  if not req_json or not is_allowed_param(param) then
    return json_response({ error = "Invalid or unauthorized parameter" }, "400 Bad Request")
  end

  if update_in_progress() then
    return json_response({ error = "An update is in progress" }, "409 Conflict")
  end
  local response_data
  if param == "areload" then
    -- Restart in the background so the current request can return first.
    os.execute('(sleep 2 && "' .. SCRIPT .. '" restart) >/dev/null 2>&1 &')
    response_data = {
      success = true,
      stdout = "API reload initiated, restarting in 2 seconds..."
    }
  elseif param == "aupdate" then
    local updated, output = update_script()
    if updated then
      os.execute('(sleep 2 && "' .. SCRIPT .. '" restart) >/dev/null 2>&1 &')
    end
    response_data = { success = true, updated = updated, stdout = output }
  else
    local command_args = param
    local sync_url = param:match("^sync%s+(https?://.+)$")
    if sync_url then
      command_args = "sync " .. shell_quote(sync_url)
    end
    local cmd = "FORCE_COLOR=1 " .. get_skeen_cmd(command_args)

    local actions = { start = true, stop = true, restart = true, reload = true, kill = true }
    if actions[param] then
      skeen_status_cache.expire = 0
    end

    local handle = io.popen(cmd .. " 2>&1")
    local stdout = ""
    if handle then
      stdout = handle:read("*a")
      handle:close()
    else
      stdout = "Error: failed to open process"
    end
    response_data = { success = true, stdout = stdout }
  end

  return json_response(response_data)
end

-- Route an incoming HTTP request to the appropriate handler
local function route_request(method, path, body, request_headers)
  -- DEBUG: Print incoming HTTP request headers.
  -- for name, value in pairs(request_headers or {}) do
  --   print("HTTP Header: " .. name .. " = " .. tostring(value))
  -- end

  if method == "GET" and (path == "/" or path == "/index.html") then
    if DASHBOARD then
      -- Development mode: prefer the local dashboard file.
      if DEVELOPMENT then
        local dashboard_html = get_dashboard_html()
        if dashboard_html then
          return dashboard_html, "200 OK", "text/html; charset=utf-8"
        end
      end

      -- Production mode: serve the embedded gzip dashboard.
      if accepts_gzip(request_headers and request_headers["accept-encoding"]) then
        return EMBEDDED_HTML_GZIP, "200 OK", "text/html; charset=utf-8", {
          ["Content-Encoding"] = "gzip",
          ["Vary"] = "Accept-Encoding"
        }
      end

      return "This dashboard requires a client that supports gzip content encoding.",
          "406 Not Acceptable", "text/plain; charset=utf-8", {
            ["Vary"] = "Accept-Encoding"
          }
    end

    return json_response({ error = "Not found" }, "404 Not Found")
  elseif method == "GET" and DASHBOARD and PWA_CONTENT_TYPES[path] and type(PWA_ASSETS) == "table" then
    local asset = PWA_ASSETS[path]
    if asset then
      return decode_base64(asset), "200 OK", PWA_CONTENT_TYPES[path]
    end
  elseif path == "/api/ping" and method == "GET" then
    return json_response({ status = "ok", message = "pong" })
  elseif path == "/api/dash" and method == "GET" then
    local cmd = get_skeen_cmd("dash --json 2>/dev/null")
    local handle = io.popen(cmd)
    local out = handle and handle:read("*a") or "[]"
    if handle then handle:close() end
    local data = decode_json_table(out)
    if data then
      return json_response({ success = true, data = data })
    end
    return json_response({ success = false, data = {} })
  elseif path == "/api/status" and method == "GET" then
    return get_cached_skeen_status(), "200 OK", "application/json"
  elseif path == "/api/system/status" and method == "GET" then
    return get_cached_system_status(), "200 OK", "application/json"
  elseif (path == "/api/files-list" or path:match("^/api/files%-list%?")) and
      method == "GET" then
    local refresh_files = path:match("[?&]refresh=([^&]+)") == "true"
    return get_allowed_files_list_json(refresh_files), "200 OK", "application/json"
  elseif (path == "/api/file" or path:match("^/api/file%?")) and method == "GET" or
      (path == "/api/file" and method == "POST") then
    return handle_file_request(method, path, body)
  elseif path == "/api/updates" and (method == "GET" or method == "POST") then
    return handle_update_request(method, body, request_headers)
  elseif path == "/api/backups" and (method == "GET" or method == "POST") then
    return handle_backup_request(method, body, request_headers)
  elseif path == "/api/exec" and method == "POST" then
    return handle_exec_request(body)
  end

  return json_response({ error = "Not found" }, "404 Not Found")
end

-- Wait for readable data with a deadline, then make a non-blocking chunk read.
---@return string? chunk, string? error
local function receive_chunk(request, deadline)
  local client = request.client

  while true do
    local now = get_sys_uptime()
    if not now or now >= deadline then return nil, "timeout" end
    local remaining = deadline - now

    local readable, _, select_error = socket.select({ client }, nil, remaining)
    if not readable or #readable == 0 then
      return nil, select_error == "timeout" and "timeout" or "incomplete"
    end

    client:settimeout(0)
    local chunk, receive_error, partial = client:receive(4096)
    client:settimeout(10)
    chunk = chunk or partial
    if chunk and #chunk > 0 then return chunk end
    if receive_error ~= "timeout" then
      return nil, "incomplete"
    end
  end
end

-- Read one bounded request line, preserving bytes already read past its newline.
local function receive_line(request, limit)
  while true do
    local receive_buffer = request.receive_buffer
    local newline = receive_buffer:find("\n", 1, true)
    if newline then
      if newline - 1 >= limit then return nil, "too_long" end
      local line = receive_buffer:sub(1, newline - 1)
      request.receive_buffer = receive_buffer:sub(newline + 1)
      if line:sub(-1) == "\r" then line = line:sub(1, -2) end
      return line
    end
    if #receive_buffer >= limit then return nil, "too_long" end

    local chunk, err = receive_chunk(request, request.header_deadline)
    if not chunk then return nil, err end
    request.receive_buffer = receive_buffer .. chunk
  end
end

-- Read the declared request body, preserving any bytes beyond it for consistency.
-- When streaming to a file, an empty string signals success without buffering the body.
---@return string? body, string? error
local function receive_body(request, length, file)
  local now = get_sys_uptime()
  if not now then return nil, "timeout" end
  local deadline = now + (file and BACKUP_TRANSFER_TIMEOUT or 10)
  local remaining = length
  local buffered = request.receive_buffer
  request.receive_buffer = ""
  local function source()
    if remaining == 0 then
      request.receive_buffer = buffered
      return nil
    end
    local chunk = buffered
    buffered = ""
    if #chunk == 0 then
      local read_deadline = deadline
      if file then
        now = get_sys_uptime()
        if not now then return nil, "timeout" end
        read_deadline = math.min(deadline, now + BACKUP_IDLE_TIMEOUT)
      end
      local err
      chunk, err = receive_chunk(request, read_deadline)
      if not chunk then return nil, err end
    end
    if #chunk > remaining then
      buffered = chunk:sub(remaining + 1)
      chunk = chunk:sub(1, remaining)
    end
    remaining = remaining - #chunk
    return chunk
  end

  if file then
    -- The caller checks close errors before importing the archive.
    local ok, err = ltn12.pump.all(source, function(chunk)
      if not chunk or file:write(chunk) then return 1 end
      return nil, "storage_failed"
    end)
    return ok and "" or nil, err
  end

  local sink, chunks = ltn12.sink.table()
  local ok, err = ltn12.pump.all(source, sink)
  if not ok then return nil, err end
  return table.concat(chunks)
end

local function receive_backup_archive(request, length)
  local result = backup_command("stage", tostring(length))
  local token = result and result:match("^ready ([A-Za-z0-9]+)$")
  if not token then return backup_launch_response(result) end

  local dir = STATE_DIR .. "/backups/.upload." .. token
  local path = dir .. "/archive"
  local file = io.open(path, "wb")
  local ok, err
  if file then
    ok, err = receive_body(request, length, file)
    if not file:close() then ok, err = nil, "storage_failed" end
  else
    err = "storage_failed"
  end
  if ok then
    result = backup_command("import", token)
    if result and result:match("^started [A-Za-z0-9]+$") then return backup_launch_response(result) end
  end
  os.remove(path)
  os.remove(dir)
  if ok then return backup_launch_response(result) end
  if err == "timeout" then return json_response({ error = "upload_timeout" }, "408 Request Timeout") end
  if err == "storage_failed" then return backup_launch_response(err) end
  return json_response({ error = "invalid_request" }, "400 Bad Request")
end

local function send_backup_archive(client, id, cors)
  local path = STATE_DIR .. "/backups/" .. id
  local quoted = shell_quote(path)
  local file
  if run_command("[ -f " .. quoted .. " ] && [ ! -L " .. quoted .. " ]") then
    file = io.open(path, "rb")
  end
  local length = file and file:seek("end")
  if not file or not length or not file:seek("set") then
    if file then file:close() end
    local body, status, content_type = json_response({ error = "not_found" }, "404 Not Found")
    return send_http_response(client, body, status, content_type, cors)
  end
  local now = get_sys_uptime()
  if not now then
    file:close()
    local body, status, content_type = json_response({ error = "System uptime unavailable" }, "503 Service Unavailable")
    return send_http_response(client, body, status, content_type, cors)
  end
  local deadline = now + BACKUP_TRANSFER_TIMEOUT
  client:settimeout(BACKUP_IDLE_TIMEOUT, "b")
  client:settimeout(BACKUP_TRANSFER_TIMEOUT, "t")
  if send_http_response(client, "", "200 OK", "application/x-tar", cors, nil, {
    ["Content-Disposition"] = 'attachment; filename="' .. id .. '"'
  }, length) then
    local remaining = length
    ltn12.pump.all(function()
      if remaining == 0 then return nil end
      now = get_sys_uptime()
      if not now or now >= deadline then return nil, "timeout" end
      client:settimeout(deadline - now, "t")
      local chunk, err = file:read(math.min(65536, remaining))
      if not chunk or #chunk == 0 then return nil, err or "incomplete" end
      remaining = remaining - #chunk
      return chunk
    end, socket.sink("keep-open", client))
  end
  file:close()
end

-- Function for safely processing an individual client connection
local function handle_client(client)
  -- Keep a slow client from blocking the single-threaded server indefinitely.
  local now = get_sys_uptime()
  if not now then
    local body, status, content_type = json_response({ error = "System uptime unavailable" }, "503 Service Unavailable")
    return send_http_response(client, body, status, content_type, "")
  end
  local request = {
    client = client,
    header_deadline = now + 10,
    receive_buffer = ""
  }
  client:settimeout(10)

  -- Read the first line of the HTTP request (request line: method and path)
  local request_line = receive_line(request, 4096)
  if not request_line then return end

  local method, path = request_line:match("^(%a+)%s+(%S+)%s+HTTP/1%.[01]$")
  if not method or not path then
    client:send("HTTP/1.1 400 Bad Request\r\nConnection: close\r\n\r\n")
    return
  end

  local headers = {}
  local headers_count = 0
  local headers_bytes = 0

  -- Bound both header size and total read time, not just the number of lines.
  while true do
    local line, line_error = receive_line(request, 8192)
    if not line then
      local status = line_error == "too_long" and
          "431 Request Header Fields Too Large" or "400 Bad Request"
      client:send("HTTP/1.1 " .. status .. "\r\nConnection: close\r\n\r\n")
      return
    end
    headers_bytes = headers_bytes + #line
    if headers_bytes > 16384 then
      client:send("HTTP/1.1 431 Request Header Fields Too Large\r\nConnection: close\r\n\r\n")
      return
    end
    if line == "" then break end

    headers_count = headers_count + 1
    if headers_count > MAX_HEADERS_COUNT then
      client:send("HTTP/1.1 431 Request Header Fields Too Large\r\nConnection: close\r\n\r\n")
      return
    end

    local key, value = line:match("^([^:]+):%s*(.*)$")
    if not key or not value or key:find("[%c]") or value:find("[%c]") then
      client:send("HTTP/1.1 400 Bad Request\r\nConnection: close\r\n\r\n")
      return
    end
    key = key:lower()
    if headers[key] ~= nil then
      -- Reject duplicate framing headers instead of accepting ambiguous values.
      if key == "content-length" or key == "transfer-encoding" then
        client:send("HTTP/1.1 400 Bad Request\r\nConnection: close\r\n\r\n")
        return
      end
    else
      headers[key] = value
    end
  end

  if headers["transfer-encoding"] then
    client:send("HTTP/1.1 400 Bad Request\r\nConnection: close\r\n\r\n")
    return
  end

  -- Handle CORS policies based on the Origin header
  local req_origin = headers["origin"]
  local current_cors = get_matched_cors(req_origin, api_config.cors_origin)

  -- Preflight OPTIONS request
  if method == "OPTIONS" then
    local response_headers = { "HTTP/1.1 204 No Content\r\n" }
    if current_cors ~= "" then
      response_headers[#response_headers + 1] =
          "Access-Control-Allow-Origin: " .. current_cors .. "\r\n"
      response_headers[#response_headers + 1] = "Vary: Origin\r\n"
    end
    response_headers[#response_headers + 1] = "Access-Control-Allow-Methods: GET, POST, OPTIONS\r\n"
    response_headers[#response_headers + 1] = "Access-Control-Allow-Headers: X-API-Key, Content-Type\r\n"
    response_headers[#response_headers + 1] = "X-Content-Type-Options: nosniff\r\n"
    response_headers[#response_headers + 1] = "X-Frame-Options: SAMEORIGIN\r\n"
    response_headers[#response_headers + 1] = "Connection: close\r\n\r\n"
    client:send(table.concat(response_headers))
    return
  end

  local content_length_text = headers["content-length"] or "0"
  if not content_length_text:match("^%d+$") then
    client:send("HTTP/1.1 400 Bad Request\r\nConnection: close\r\n\r\n")
    return
  end
  local content_length = tonumber(content_length_text)
  local upload = method == "POST" and path == "/api/backups/archive"
  local download_id = method == "GET" and path:match("^/api/backups/archive%?id=(.*)$")
  if not content_length or content_length > (upload and BACKUP_UPLOAD_LIMIT or MAX_BODY_SIZE) then
    if upload then
      local body, status, content_type = json_response({ error = "archive_too_large" }, "413 Payload Too Large")
      return send_http_response(client, body, status, content_type, current_cors)
    end
    client:send("HTTP/1.1 413 Payload Too Large\r\nConnection: close\r\n\r\n")
    return
  end

  -- Polls must not consume the command budget. Use uptime so clock changes
  -- cannot keep old requests in the window.
  if path:find("^/api/") then
    local is_authorized = true
    if SECRET ~= "" then
      is_authorized = headers["x-api-key"] == SECRET
    end
    local limiter = rate_limit_unauth
    if is_authorized then
      limiter = method == "GET" and POLL_PATHS[path] and rate_limit_poll or rate_limit_auth
    end
    local tick = get_sys_uptime()
    if not tick then
      local body, status, content_type = json_response({ error = "Rate limiter unavailable" }, "503 Service Unavailable")
      return send_http_response(client, body, status, content_type, current_cors)
    end
    local allowed, retry_after = consume_rate_limit(limiter, tick)
    if not allowed then
      local response_body, status, content_type =
          json_response({ error = "Too many requests" }, "429 Too Many Requests")
      send_http_response(client, response_body, status, content_type, current_cors, retry_after)
      return
    end
  end

  if upload or download_id then
    local body, status, content_type
    if SECRET == "" then
      body, status, content_type = json_response({ error = "key_required" }, "403 Forbidden")
    elseif headers["x-api-key"] ~= SECRET then
      body, status, content_type = json_response({ error = "unauthorized" }, "401 Unauthorized")
    elseif (upload and (headers["content-type"] ~= "application/x-tar" or content_length <= 0)) or
        (download_id and (content_length ~= 0 or not backup_id_valid(download_id))) then
      body, status, content_type = json_response({ error = "invalid_request" }, "400 Bad Request")
    elseif upload then
      body, status, content_type = receive_backup_archive(request, content_length)
    else
      return send_backup_archive(client, download_id, current_cors)
    end
    return send_http_response(client, body, status, content_type, current_cors)
  end

  -- Read the request body (if present) with a preliminary hard size limit check
  local body = ""
  if content_length > 0 then
    body = receive_body(request, content_length) or ""
    if #body < content_length then
      client:send("HTTP/1.1 400 Bad Request\r\nConnection: close\r\n\r\n")
      return
    end
  end

  local response_body, status, content_type, extra_headers
  local authorized = true

  -- Keep the configured optional-auth behavior for API routes.
  if SECRET ~= "" and path:find("^/api/") then
    authorized = headers["x-api-key"] == SECRET
  end

  if authorized then
    response_body, status, content_type, extra_headers = route_request(method, path, body, headers)
  else
    response_body, status, content_type =
        json_response({ error = "Unauthorized: Invalid or missing API key" }, "401 Unauthorized")
  end

  send_http_response(client, response_body, status, content_type, current_cors, nil, extra_headers)
end

local GC_SOFT_LIMIT = 1536 -- KB: soft threshold (subject to cooldown and growth)
local GC_HARD_LIMIT = 4096 -- KB: emergency threshold (bypasses cooldown)
local GC_MIN_DELTA  = 512  -- KB: minimum heap growth since the last full collection
local GC_COOLDOWN   = 30   -- sec: minimum interval between full collections

local gc_state = {
  last_time  = 0,
  last_after = 0,
}

-- Log a fixed error description without exposing raw exception text or request data.
local function log_client_error()
  local message = "Unexpected error in handle_client"
  if arg[2] == "--daemon" then
    log_api("daemon.err", message)
  else
    io.stderr:write("[ERROR] " .. message .. "\n")
  end
end

-- Run a full GC cycle only on spikes, sustained growth, or cooldown expiry;
-- otherwise advance the incremental collector.
local function manage_gc()
  local before = collectgarbage("count")
  local now = get_sys_uptime()
  if not now then
    if before >= GC_HARD_LIMIT then
      collectgarbage("collect")
      gc_state.last_after = collectgarbage("count")
    else
      collectgarbage("step", 100)
    end
    return
  end

  local grown_enough = gc_state.last_after == 0 or before >= gc_state.last_after + GC_MIN_DELTA
  local cooldown_ok = (now - gc_state.last_time) >= GC_COOLDOWN

  if before >= GC_HARD_LIMIT or (before > GC_SOFT_LIMIT and grown_enough and cooldown_ok) then
    collectgarbage("collect")
    gc_state.last_time = now
    gc_state.last_after = collectgarbage("count")

    local msg = string.format("GC full: %.1f KB -> %.1f KB", before, gc_state.last_after)
    if arg[2] == "--daemon" then
      log_api("daemon.debug", msg)
    else
      io.stderr:write("[DEBUG] " .. msg .. "\n")
    end
  else
    collectgarbage("step", 100)
  end
end

-- Infinite main server loop to accept incoming connections
while true do
  local client = server:accept()
  if client then
    -- Protected client processing execution via pcall with guaranteed socket closure
    local ok = pcall(handle_client, client)
    client:close()
    if not ok then
      log_client_error()
    end
    manage_gc()
  end
end
