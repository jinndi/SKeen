# FAQ

<details>
  <summary>1. Why sing-box?</summary>
<br>

**sing-box** is an open-source universal proxy engine written in Go. It is focused on maximum performance, low resource consumption, and support for the most modern protocols

**Comparison: Proxy Engines for Routers & Embedded**

|Feature                 |sing-box         |Xray              |mihomo          |
|------------------------|-----------------|------------------|----------------|
|Resource Usage (RAM/CPU)|✅ Minimal        |⚠️ Moderate       |❌ High          |
|Protocol Support        |✅ Advanced       |⚠️ Limited        |✅ Extensive     |
|Multiplexing            |✅ Superior       |⚠️ Legacy         |✅ Good          |
|DNS Logic               |🥇 Native (+Fake-IP)|🥉 Sniffing (+FakeDNS)|🥈 Fake-IP (+Real)|
|TUN efficiency          |✅ High           |⚠️ Basic          |⚠️ Basic         |
|L7 Sniffing (Protocols) |✅ Leader         |⚠️ Mid-tier       |❌ Domain-only   |
|Routing                 |✅ Flexible       |⚠️ Basic          |✅ (but heavier) |
|Rule Management         |✅ Rule-sets (bin)|⚠️ Geo-files (dat)|✅ Rule-providers|
|Independent Project     |✅ Yes            |❌ (V2Ray fork)    |❌ (Clash fork)  |
|Learning Curve          |🔴 High          |🟡 Moderate       |🟢 Low          |

Notes:

> sing-box excels due to its modularity and clean-slate architecture: its DNS stack enables complex configurations with minimal RAM overhead. In contrast, mihomo (Clash) prioritizes automation at the cost of high resource usage, while Xray is hindered by legacy networking code and heavy .dat geo-files.

> Sniffing Differences: sing-box and Xray utilize full DPI (Deep Packet Inspection), which allows them to identify the protocol type (e.g., BitTorrent) based on packet content. In contrast, mihomo is limited to metadata extraction (domains) from TLS/HTTP headers, making protocol-based routing impossible.

> The high learning curve of sing-box stems from its strict JSON schema and lack of "magic" defaults. This is a trade-off for granular control and peak performance on low-end hardware.
</details>

<details>
  <summary>2. Web UI?</summary>
<br>

Unlike bloated control panels built with Python, Go, or even Rust (which consume anywhere from 6 to 45+ MB of RAM), our solution is written in pure Lua and uses just **~2 MB of RAM**. The entire backend with the frontend is delivered as a single compact file under **160 KB**, alongside the essential Lua (~20 KB) and LuaSocket (~250 KB) packages.

For flexible automation and sing-box configuration synchronization, you can—and should—continue using external tools: [Sub-Store-Docker](https://github.com/jinndi/Sub-Store-Docker) in a Docker container on a VPS or local host, [Sub-Store-GUI](https://github.com/jinndi/sub-store-gui) on Desktop, or the [sync plugin](https://github.com/jinndi/sync-profile-to-skeen) via [GUI.for.SingBox](https://github.com/GUI-for-Cores/GUI.for.SingBox).

**Why this is the optimal router solution:**

- **Ultra Resource Efficiency (2–3 MB RAM)**: Powered by Lua with zero heavy frameworks, leaving RAM and CPU entirely free for their primary job—routing traffic.
- **Zero External Dependencies**: A single [vanilla HTML interface](../dashboard/) with no third-party JS/CSS libraries guarantees instant load times and complete self-reliance.
- **Seamless Management & [REST API](./SKEEN-API-EN.md)**: Quickly edit configurations, monitor service status, and execute CLI commands directly from your browser or via external scripts.
- **Security & Stability**: Stripped of software bloat, there are no extra failure points or conflicts with KeeneticOS / Entware components.
- **Balance of Simplicity and Control**: The built-in web dashboard handles everyday router management tasks without turning a lightweight networking tool into an over-engineered utility.
</details>

<details>
  <summary>3. Architecture?</summary>
<br>

The description is provided in the [Architecture](docs/ARCHITECTURE.md) document.
</details>

<details>
<summary>4. ADGuard Home & DNS?</summary>
<br>

The DNS module in Sing-box is a core part of how it operates. It is used for:

- preventing DNS leaks;
- hiding DNS queries from your ISP;
- bypassing DNS-level blocking;
- flexible routing by rules.

Does ADGuard Home solve these problems?
Short answer - no.

ADGuard Home is primarily designed for filtering (ads, trackers).

Does Sing-box cover the functionality of ADGuard Home?
Yes - Sing-box also supports DNS filtering and can fully replace ADGuard Home.

What about deploying your own AdGuard Home on a VPS?

Domain blocking and resolution inside Sing-box are objectively better: requests are intercepted right on the router, never leaving for the external network or wasting time on it. Take Fake-IP alone-with it, everything works even faster: Sing-box processes such requests locally, bypassing external DNS resolution entirely.

The Sing-box + web interface stack fully covers all needs for speed, analytics, and routing-level blocking. Adding AdGuard Home on a VPS to this chain is an unnecessary complication of the infrastructure and a potential single point of failure.

**Why Encrypted DNS (DoH/DoT) Inside a Proxy Tunnel is Essential**

Even if the proxy server sees the destination IP address when establishing a connection, routing encrypted DNS (DoH/DoT) inside an encrypted proxy tunnel remains a fundamental security requirement. It ensures strict separation of duties, data integrity, and protection against traffic analysis—regardless of the underlying proxy protocol.

1. Protection Against Tampering (Data Integrity)

When using plain, unencrypted DNS (Plain UDP/53), the hosting provider or any transit node between the proxy server and the DNS resolver can intercept and forge DNS responses (**DNS Spoofing / MITM**).
* **Risk:** You request a banking website IP, and an intermediary node spoofs the response, directing your traffic to a phishing server.
* **DoH/DoT Solution:** Encryption is established directly from the local client to the public resolver (Cloudflare, Google, AdGuard) with TLS certificate verification. The proxy server and intermediate networks are physically unable to modify the returned IP address.

2. Concealment Behind Shared IPs & CDNs (Privacy)

Modern web infrastructure relies heavily on CDN networks (Cloudflare, Fastly, Akamai). A single IP address often serves tens of thousands of independent websites simultaneously.
* **Without DoH:** The proxy server sees the destination IP and the plain-text DNS query (`target-site.com`). The server knows precisely which domain you are visiting.
* **With DoH:** The DNS query is fully encrypted. The proxy server only observes a connection attempt to an anonymized IP address (e.g., `104.21.32.1`). It cannot determine which specific site behind that IP is being accessed.

3. Zero-Trust Architecture

Remote server infrastructure should not be trusted with the ability to inspect, log, or filter your DNS activity.
* **Outcome:** Wrapping DoH/DoT inside the tunnel reduces the proxy server to a **"dumb L4 pipe."** The server merely relays encrypted packets, leaving it with zero technical capability to log visited domain names or manipulate the resolution process.

So, we've established that configuring DNS inside Sing-box is essential for safe and stable operation (provided it is set up correctly). But what about the DNS settings on the router itself?

My recommendations are as follows: the main rule is to use 100% working servers in your country (for example, Yandex DNS for Russia) and specify no more than two addresses. Beyond that, it doesn't matter whether it's DoH or DoT-this task should be handled by Sing-box itself, so even a standard DNS from your ISP will do fine. It also doesn't matter if "DNS Transit" is enabled-it literally changes nothing at all.
</details>

<details>
  <summary>5. FakeIP?</summary>
<br>

Subnets defined in the `sing-box` configuration via `dns.servers[type="fakeip"].inet4_range` and `dns.servers[type="fakeip"].inet6_range` are not added to the exclusion list (local network bypass). This means traffic to `sing-box` FakeIP addresses will be intercepted and handled by the kernel as usual.

If the parameters are unset or invalid, the following default values are used:

1. **IPv4 subnet:** `198.18.0.0/18`
2. **IPv6 subnet:** `2001:2::/64`

> **Note:** In modern `sing-box` configurations, FakeIP ranges are set inside the `dns.servers` array on an object with `"type": "fakeip"` using the `inet4_range` and `inet6_range` fields (the legacy `dns.fakeip` format was removed in later versions).

</details>

<details>
  <summary>6. Installation to internal memory?</summary>
<br>

This is highly discouraged. From a manufacturer's perspective, this is a sure way to wear out your device's memory faster, forcing an early replacement. This option will never be added to SKeen; however, nothing stops you from skipping the **sing-box** installation and using your own binary.

</details>

<details>
  <summary>7. Multi-WAN Mode?</summary>
<br>

When Multi-WAN is enabled, sing-box's own outbound traffic may "hop" between different providers. Since most proxy protocols (VLESS, VMess, Shadowsocks) are highly sensitive to client IP changes within a single session, the connection becomes extremely unstable. For proper operation, you must strictly bind sing-box to a single internet channel.

An example of how to bind a connection to a specific interface can be found in the `examples/basic/` folder, in the `multi-interface-routing.json` file.

> **Note:** Selecting a provider in the SKeen policy has no effect by default without setting a policy mark in the routing or within the **outbounds** of the **sing-box** configuration. You can select any connection, but be aware: by default, the internet gateway specified in the default policy will be used, unless you have bound all or selected connections (**outbound**) to a specific interface.

**Question:** Why is the option to choose a provider missing from the router policies?

**Answer:** Routing is managed solely within the sing-box configuration. In the event that the primary provider fails, failover to the backup channel is disabled. This is intentional for your security to guarantee entirely predictable behavior.
</details>

<details>
  <summary>8. KeenDNS in TProxy mode?</summary>
<br>

If you have disabled internet access to your subdomain in the "Domain Name" section of the control panel, then to access **KeenDNS** from the local network in **TProxy** mode, you need to configure a `hosts` or `local` type DNS server in the sing-box configuration (see configuration examples in the `examples/basic/keendns-tproxy-local-access.json file`). If internet access is allowed, no additional.

**Note:** Freeing up port 443 is absolutely not required for TProxy to work.

> **Note:** Changing the HTTPS port in the web interface takes effect only after a subsequent router reboot. This is unrelated to SKeen and is a known bug in the firmware itself.

</details>

<details>
  <summary>9. Routing by DSCP?</summary>
<br>

**This feature is not and will not be available in SKeen.**

Reasons why:

* **Breaks HW NAT:** Checking DSCP tags in iptables forces the router to inspect every single packet on the CPU. This completely disables hardware acceleration (PPE/HNAT) for all of the client's connections, tanking your overall internet speed.
* **Windows Quirks:** The Windows network stack regularly resets DSCP tags after OS updates or network profile changes (via NLA).
* **Incompatibility:** It is technically impossible to configure application-level DSCP tagging on mobile devices (iOS/Android) or Smart TVs.
* **ISPs Strip Tags:** Attempting to send packets with DSCP tags to your ISP can lead to unpredictable latency, packet loss, and traffic deprioritization on their end.

**Q:** What should I do instead?

**A:**

1. Learn how to build routing using Sing-box rules, and use FakeIP to filter traffic.
2. Install a graphical sing-box client for Windows (SFW) or Linux (SFL) and configure full routing with process-based rules using the [base template for Sub-Store](../examples/sub-store/templates/desktop.json).
</details>

<details>
  <summary>10. Memory Usage?</summary>
<br>

If using protocols like VLESS or Trojan in TPROXY mode with 60 active connections and standard routing templates (over 200,000 domains for DNS and routing), Zashboard shows the following metrics:

<img width="541" height="196" alt="5656" src="https://github.com/user-attachments/assets/74d196db-baf7-4f13-b104-ba47d308a56f" />

Meaning around 30–40 MB.

P.S. sing-box 1.15.0-alpha.6

**SKeen API?**

Thanks to its lightweight Lua backend, SKeen API delivers minimal system resource consumption on router hardware (under MIPS/ARM embedded environments):

- **Lua (SKeen API)**: **2–3 MB RAM** — peak efficiency with a minimal script footprint and zero bloat.
- **Rust** *(framework-dependent)*: **3–15 MB RAM** — performance close to Lua when using low-level synchronous libraries (`tiny_http`), but comes with complex cross-compilation and a bloated binary size.
- **Go** *(net/http)*: **12–25 MB RAM** — persistent memory overhead caused by the embedded runtime, garbage collector, and goroutine scheduler.
- **Python** *(FastAPI / Flask)*: **25–45+ MB RAM** — excessively heavy for a router environment due to the CPython interpreter and external dependencies.
</details>

<details>
  <summary>11. I see ads - what should I do?</summary>
<br>

There's no escaping ads entirely. DNS filtering alone won't get rid of them because it only blocks domain requests, leaving direct IP requests and embedded JS scripts in HTML pages untouched.

The best approach to eliminate ads (use these together):

1. Use specialized software or extensions for client devices, such as [uBlock Origin](https://github.com/gorhill/uBlock#ublock-origin) for your browser.
2. Configure domain-based blocklists in sing-box DNS routing. This is mainly needed for applications and devices where extensions or modifications aren't available. While it doesn't guarantee a 100% success rate, it will filter out thousands of unnecessary requests at the routing stage (doing this on the server is highly inefficient).

This allows you to use global DNS providers like Google DNS and Cloudflare, which is the proper approach (and proxying them through a tunnel is best left unmentioned).
</details>

<details>
  <summary>12. Compatibility with other “tools”?</summary>
<br>

If you've decided to install SKeen, then there's no point in using other similar solutions.

Compatibility with other so-called “tools” has not been tested and will not be tested. If you need to, test them yourself, but don't ask SKeen to accommodate anything else.
</details>

<details>
  <summary>13. Why can't I get my full internet connection speed?</summary>
<br>

If your speed exceeds 20 Mbps, you've already crossed the threshold and are free. But the price of this freedom and security is a loss of megabits. Appreciate it.
</details>

<details>
  <summary>14. Which self-hosted panel should I use?</summary>
  <br>

For personal use, if you don't need traffic usage monitoring, it's better to skip the panel and deploy the required protocols using Docker - [examples](../examples/server-client/1_Server-sing-box.md).

If you need a web interface, consider [S-UI](https://github.com/alireza0/s-ui).

For commercial use, consider [NX](https://docs.nx-panel.org/start/).

Xray-based panels are not the best choice, especially if you need a modern, flexible stack with broad client compatibility. Mihomo-based panels are even less suitable for server-side use: Mihomo is primarily designed for proxy clients, not for managing server infrastructure.
</details>

<details>
  <summary>15. Why doesn't the "🧲 Torrent" selector work?</summary>
<br>

Refer to the [sing-box configuration documentation](../examples/configs/stable/config-commented.jsonc).
</details>

<details>
  <summary>16. Which storage device is best for Entware?</summary>
<br>

For this purpose, a good old HDD is the best choice over a USB flash drive, SSD, or NVMe drive. With proper use, it can easily last more than 15 years.
</details>

<details>
  <summary>17. Is Gemini not working?</summary>
<br>

Change your IP address or proxy provider, or use [edgetunnel](../examples/server-client/Example-5.md).
</details>

<details>
  <summary>18. kill switch?</summary>
<br>

Starting with version `5.11.0`, the autostart delay `auto_start.delay` can no longer be configured, and the network availability check via ping (`network.check`) is no longer performed. Upon startup, SKeen first waits for the Keenetic system chain `_NDM_HOTSPOT_PREROUTING_MANGL` to appear (up to 30 checks at roughly one-second intervals, though in 99% of cases this is not required and is skipped). Next, a netfilter hook is prepared, which is used by `NDM` whenever needed. Once the system chain is ready, SKeen rules are created or restored by the hook within milliseconds.

If `sing-box` crashes, the redirection rules remain active and continue sending traffic to its port. However, if the process is not running, the connection cannot be processed and fails with an error; automatic fallback to direct internet access does not occur. If Keenetic (`NDM`) recreates its system chains, it triggers the SKeen firewall hook, which reapplies the redirection rules.

An additional kill switch does not solve the NDM chain-recreation issue: its rules would also need to be reinstalled through a hook, or NDM could flush them. The SKeen hook already restores redirection as soon as the system chain is ready. A separate blocking rule would complicate the code without removing the NDM wait. Avoiding unnecessary logic helps keep SKeen lightweight and stable.
</details>

<details>
  <summary>19. Keenetic wireless network access control?</summary>
<br>

SKeen is not intended to impose access restrictions; its purpose is not to limit users or devices. In addition, Keenetic's access control relies on MAC addresses, which can be spoofed, for example by using the address of a device on the allowlist. Integrating this feature would therefore make the project more complex without providing reliable protection.
</details>

<details>
  <summary>20. Why can't I choose a specific sing-box version to install or update to?</summary>
<br>

When installing or updating the bundled sing-box, SKeen lets you choose a release source (channel) and release type—stable or pre-release. It installs the latest available version in the selected channel, not an arbitrary release number. See the [sing-box installation options table](./SING-BOX-CHANNELS.md) for details about channels.

Selecting a specific version number for installation or automatic updates is intentionally not supported:

- **Security.** New releases may include vulnerability fixes, including CVEs. A pinned older version does not receive those fixes automatically and may become vulnerable over time. Installing the latest version is not, by itself, a security guarantee: follow sing-box releases and the project's security advisories.
- **Compatibility.** sing-box evolves quickly: configuration formats, options, and behavior can change between versions. A configuration prepared for one version may fail validation or behave differently on another. SKeen does not test or support every combination of arbitrary core versions and configurations.
- **Installation and update maintenance.** Using one rule—install the current release in the selected channel—keeps installer and automatic-update behavior predictable. Pinning an older version could leave a device without current fixes.

If you need to pin or test a specific build, you can skip installing the bundled core and configure your own binary through `singbox.external` in [`skeen.json`](CONFIGURATION.md). In that case, you are responsible for installation, compatibility checks, and updates—including applying security fixes. Do not use this approach without understanding the implications, and check sing-box security guidance regularly.
</details>

<details>
  <summary>21. AI Slop?</summary>
<br>

No. The main `skeen.sh` script was written entirely by me, with the exception of a couple of functions for handling backups and updates via the API. This is far from my first shell script. I've been interested in shell scripting for a long time and have been writing scripts for years. Linux is my primary and only operating system.

The **SKeen API** (Lua script) was developed primarily with the help of GPT-6.2 Sol. Functions were implemented incrementally, one at a time, and tested along the way. I'm quite meticulous about this: if I don't understand how a piece of suggested code works or can't verify its correctness, I simply don't accept it. In other words, this isn't vibe coding.

The frontend (Dashboard) was developed using a combination of manual work and AI assistance. I chose not to write it entirely by hand, even though I have sufficient experience with various technologies and tools, including Vue, Vite, TypeScript, Node.js, MongoDB (Mongoose), Nginx, and others. For my particular goal — building a small application embedded in Lua — a full-fledged frontend stack would have been overkill. Besides, the end result is still plain HTML, CSS, and JavaScript.

On top of that, I continuously improve and optimize the code, conduct audits using various AI models, and handle numerous smaller technical tasks.

**In short: no, this isn't AI slop.** Using AI doesn't automatically make code AI slop. The problem starts when someone vibe-codes thousands of lines of generated code and pushes them without understanding what's actually written or how it works. To me, that's an immediate red flag for a project. What's worse, the authors of such projects often don't even bother to disclose that a significant portion of their code was AI-generated, preferring to pass the AI's work off as their own. Unfortunately, there are far too many projects like this nowadays, and in my opinion, they don't deserve the amount of attention they receive.

For me, AI is a development tool, not a substitute for understanding what's going on under the hood.
</details>

<details>
  <summary>22. A Copy of XKeen?</summary>
<br>

No. While I initially borrowed a few Keenetic-specific quirks when starting out, I later rewrote everything with a cleaner and more proper architecture.

Yes, it gave me an initial understanding of how netfilter works on Keenetic routers—and for that, I say thank you here (just as I did on the forum back when my thread was still up)!

But honestly, that's about it. If there's anywhere worth looking for inspiration, it's the Chinese community—specifically projects like `ShellCrash` and `AndroidTProxyShell`.

Moreover, many of my best solutions were actually adopted into XKeen after I introduced them first. For example, here are a few of them:

1. Using `ipset`.
2. Properly using the `socket` rule via a chain for `tcp`.
3. Using the `ctdir REPLY` rule.
4. Proxy mode name from `Mixed` to `Hybrid`.
5. Operation in `Hybrid` mode without moving port `443` (no `TProxy` (yet)).
6. Code style, using `printf` instead of `echo`...

So, who's copying whom? Right — ~~everyone copies from each other~~!

Not that I mind—I'm glad to contribute to the community. Just not so much to someone who rejects sing-box and even bans mentioning it.

That's essentially why I wrote SKeen as a counterpoint to XKeen.

All in all, the whole point of open source is to be copied, learned from, and used. So everyone—myself included—has every right to do just that.
</details>
