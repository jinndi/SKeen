const { execFileSync } = require('node:child_process');
const { writeFileSync } = require('node:fs');
const path = require('node:path');

const root = path.resolve(__dirname, '..');
const repository = 'https://github.com/jinndi/SKeen';
const apiFile = 'skeen-api.lua';
const dashboardFile = 'dashboard/index.html';
const legacyDashboardFile = 'index.html';
const packageFile = 'dashboard/package.json';
const files = [apiFile, dashboardFile, legacyDashboardFile, packageFile];
const versionPattern = /^\d+\.\d+\.\d+(?:[-+][\w.+-]+)?$/;

function git(...args) {
  return execFileSync('git', args, { cwd: root, encoding: 'utf8' });
}

function readHistory() {
  const log = git('log', '--first-parent', '--diff-merges=first-parent', '--reverse',
    '--no-renames', '--name-status', '--format=%x00%H%x00%cs%x00%s%x00', 'HEAD', '--', ...files);
  const fields = log.split('\0').slice(1);
  const commits = [];
  let luaVersion;
  let packageVersion;
  let previousVersion;

  for (let i = 0; i < fields.length; i += 4) {
    const [hash, date, subject, names] = fields.slice(i, i + 4);
    const changed = new Map(names.trim().split('\n').filter(Boolean).map(line => {
      const [status, file] = line.split('\t');
      return [file, status];
    }));
    if (changed.has(apiFile)) {
      const lua = changed.get(apiFile) === 'D' ? '' : git('show', `${hash}:${apiFile}`);
      luaVersion = lua.match(/^local VERSION\s*=\s*"([^"]+)"/m)?.[1];
    }
    if (changed.has(packageFile)) {
      packageVersion = changed.get(packageFile) === 'D'
        ? undefined : JSON.parse(git('show', `${hash}:${packageFile}`)).version;
    }
    // Older releases still have a literal version in Lua, including during the build migration.
    const version = versionPattern.test(luaVersion) ? luaVersion : packageVersion;
    const release = versionPattern.test(version) && version !== previousVersion ? version : null;
    if (release) previousVersion = release;

    const scopes = [];
    if (changed.has(apiFile) || (release && changed.has(packageFile))) scopes.push('api');
    if (changed.has(dashboardFile) || changed.has(legacyDashboardFile)) scopes.push('dashboard');
    if (scopes.length) commits.push({ hash, date, subject, scopes, release });
  }
  return commits;
}

function formatChangelog(commits) {
  const lines = [
    '# SKeen API Changelog', '',
    '<!-- Generated from Git history. Update with: node tools/api-changelog.js -->', '',
  ];
  let release;
  let entries = [];

  function flushSection(previousRelease) {
    if (release) {
      const link = previousRelease
        ? `${repository}/compare/${previousRelease.hash}...${release.hash}`
        : `${repository}/commit/${release.hash}`;
      lines.push(`## [${release.release}](${link}) (${release.date})`, '');
    } else {
      lines.push('## Unreleased', '');
    }
    lines.push(...entries, '');
    entries = [];
  }

  for (const commit of commits.reverse()) {
    if (commit.release) {
      flushSection(commit);
      release = commit;
    }
    // Remove an existing component prefix and keep the scopes derived from the changed files.
    const subject = commit.subject.replace(/^(?:\w+\((?:api|dash(?:board)?)\)|api|dash(?:board)?):\s*/i, '');
    const link = `[${commit.hash.slice(0, 7)}](${repository}/commit/${commit.hash})`;
    entries.push(`* **${commit.scopes.join(', ')}:** ${subject} (${link})`);
  }
  flushSection();
  return lines.join('\n');
}

if (git('rev-parse', '--is-shallow-repository').trim() === 'true') {
  throw new Error('Full Git history is required. Fetch it with git fetch --unshallow.');
}

writeFileSync(path.join(root, 'CHANGELOG-API.md'), formatChangelog(readHistory()));
