# Changelog

## [7.0.0](https://github.com/jinndi/SKeen/compare/SKeen-v6.1.2...SKeen-v7.0.0) (2027-01-02)


### ⚠ BREAKING CHANGES

* **firewall:** rename firewall.intercept configuration to hijack and move policy.segment to firewall.proxy.bridge.

### 🛠 Refactor

* **cli:** condense awk routines ([5517753](https://github.com/jinndi/SKeen/commit/55177531f4e1b0cf57f5332c8bc3929347bc77e0))
* **firewall:** rename intercept to hijack and move bridge config ([b669781](https://github.com/jinndi/SKeen/commit/b669781b1ad946241c4e21e0acf7751e628bc1fd))
* **killswitch:** update default settings and cleanup handling ([ae1f36f](https://github.com/jinndi/SKeen/commit/ae1f36f66dbec3ce93f24dcca3dca3982f9764df))
* **scripts:** clean up file generation and normalize permissions ([bd65298](https://github.com/jinndi/SKeen/commit/bd65298116fee39f5d5429470637928586f47fb1))


### 🧰 Chore

* **config:** remove documentation url header from template ([49aec53](https://github.com/jinndi/SKeen/commit/49aec53ed2d106366e735403b662dc05d3bcfcf7))

## [6.1.2](https://github.com/jinndi/SKeen/compare/SKeen-v6.1.1...SKeen-v6.1.2) (2027-01-01)


### 🐛 Fix

* **dns-redirect:** mask direct bit in policy check when kill switch is enabled ([eb24489](https://github.com/jinndi/SKeen/commit/eb244892d63b3a545439ef334821eebf95b377a4))


### 🧰 Chore

* **architecture:** describe kill switch mask and fakeip rules in dns redirect ([60e9a62](https://github.com/jinndi/SKeen/commit/60e9a6238860f1c7b58eb4192754a5d145914514))

## [6.1.1](https://github.com/jinndi/SKeen/compare/SKeen-v6.1.0...SKeen-v6.1.1) (2027-01-01)


### 🐛 Fix

* **installer:** restore tachyon-core channel selection ([b550bd2](https://github.com/jinndi/SKeen/commit/b550bd2232c496e2f4d6c39db91098ba88be006f))


### 🧰 Chore

* **docs:** add a bilingual documentation site for GitHub Pages ([9464b53](https://github.com/jinndi/SKeen/commit/9464b53a6156c369846c85aab61120129895ac80))

## [6.1.0](https://github.com/jinndi/SKeen/compare/SKeen-v6.0.0...SKeen-v6.1.0) (2027-01-01)


### 🚀 Feat

* **cli:** add firewall and routing diagnostics with skeen rules ([0230a94](https://github.com/jinndi/SKeen/commit/0230a9444a7944f56e5d4058bd978022c08d5413))


### 🐛 Fix

* **firewall:** avoid duplicate rules in skeen_divert ([a6cb897](https://github.com/jinndi/SKeen/commit/a6cb8970868e8517155b11150875c452225a0adf))
* **firewall:** verify rules from a single table snapshot ([bc61f0c](https://github.com/jinndi/SKeen/commit/bc61f0cf87d78ade8e5d9ea8751e1fc25df0d331))


### 🧰 Chore

* **commands:** document read-only use of skeen rules over SSH ([e99c579](https://github.com/jinndi/SKeen/commit/e99c5798d167d35d68fe6d78a89b375c2074cd6b))
* **docs:** explain rule verification, retries, and trace timings ([a51c2b9](https://github.com/jinndi/SKeen/commit/a51c2b9aad24af0f37486a009a2c6b1b5b07ee69))

## [6.0.0](https://github.com/jinndi/SKeen/compare/SKeen-v5.28.1...SKeen-v6.0.0) (2026-12-31)


### ⚠ BREAKING CHANGES

* **config:** firewall.proxy_router and firewall.proxy_ipv6 are no longer read. Move their values to firewall.proxy.router and firewall.proxy.ipv6 in existing skeen.json files. If the new keys are absent, SKeen uses the defaults.
* **firewall:** Redirect and Hybrid firewall modes are no longer supported. Stop SKeen with the previous version before upgrading from either mode, because the new version does not remove their old NAT chains.

### 🚀 Feat

* **firewall:** add a persistent proxy kill switch ([95fb30b](https://github.com/jinndi/SKeen/commit/95fb30b72eee65d7d6d6be9937704aa531a2d380))


### 🐛 Fix

* **firewall:** drop connection marks from proxy matching ([73e29a1](https://github.com/jinndi/SKeen/commit/73e29a1bd36704598b412dacf4820e002e4c5468))
* **routing:** raise TPROXY policy rule priority ([3a55302](https://github.com/jinndi/SKeen/commit/3a55302f342192e3ce939308b11dc2ab9264f254))


### 🛠 Refactor

* **config:** group firewall proxy settings under firewall.proxy ([73ef1d8](https://github.com/jinndi/SKeen/commit/73ef1d8583f35489bfe86fb95e2eb394ec057b15))
* **firewall:** remove obsolete Redirect and Hybrid modes ([1aa340f](https://github.com/jinndi/SKeen/commit/1aa340f399a89c9222f7408d45a50f17fb8f0109))


### 🧰 Chore

* **docs:** explain how the TProxy kill switch blocks WAN fallback ([a92b3ba](https://github.com/jinndi/SKeen/commit/a92b3ba65a67e3f319a937494f1c401642001342))
* **docs:** update references to nested firewall proxy settings ([c8e4788](https://github.com/jinndi/SKeen/commit/c8e47881cefffa67dafedbf42bc7b7c9d66e5fab))
* **examples:** drop obsolete Redirect and Hybrid inbound configs ([33758f2](https://github.com/jinndi/SKeen/commit/33758f2d43e7de9a9b9cf719249a252af649aada))

## [5.28.1](https://github.com/jinndi/SKeen/compare/SKeen-v5.28.0...SKeen-v5.28.1) (2026-12-29)


### 🐛 Fix

* **fakeip:** use default ranges without warning when unset ([c931d1e](https://github.com/jinndi/SKeen/commit/c931d1e048d28ebf663d552344f399cfa9321720))
* **ipv6:** skip IPv6 restoration during restart ([7b50d20](https://github.com/jinndi/SKeen/commit/7b50d2029bb6648570a23a0af133e5e70d15d238))


### 🛠 Refactor

* **netfilter:** group chain preparation and readiness checks ([8c43c4a](https://github.com/jinndi/SKeen/commit/8c43c4a5feb250a35f39105c216c82585b4958b1))


### ⚡ Perf

* **firewall:** drain filter events before mangle and NAT ([c8a4b2b](https://github.com/jinndi/SKeen/commit/c8a4b2bb080fc92bda1adca4c639b9ff4524c4dc))
* **netfilter:** unify chain setup through restore batches ([9b0dc3e](https://github.com/jinndi/SKeen/commit/9b0dc3ec14e11440e34e9b377d15076718a9d155))
* **singbox:** detect startup and shutdown sooner ([942de2b](https://github.com/jinndi/SKeen/commit/942de2be8b4e4c34b50d9aa7de0e20f8861ed9f3))


### 🧰 Chore

* **docs:** add firewall performance benchmarks ([d2accb2](https://github.com/jinndi/SKeen/commit/d2accb214d5a9584c1a4adc0ca039f73e73f6141))

## [5.28.0](https://github.com/jinndi/SKeen/compare/SKeen-v5.27.3...SKeen-v5.28.0) (2026-12-28)


### 🚀 Feat

* **fakeip:** allow bypassing client MAC filtering ([b540890](https://github.com/jinndi/SKeen/commit/b5408903557f1d39ed2dc887b581a4c2d78ab21d))


### 🐛 Fix

* **cache:** clear FakeIP connections when removing the  cache (skeen clean) ([0fc4c93](https://github.com/jinndi/SKeen/commit/0fc4c93fee2440ced591600b879c0b8ff687decd))


### 🛠 Refactor

* rename the SKeen settings loader ([548b030](https://github.com/jinndi/SKeen/commit/548b0303f289dbf40f435fc25b9ba438cf6890fd))


### 🧰 Chore

* **config:** exclude DNS servers from proxying ([7e2cf59](https://github.com/jinndi/SKeen/commit/7e2cf59eb5aa8fc64c4cce541d34beb77fb5fb8a))
* **firewall:** remove KeenDNS from the reserved IPv4 list ([1c2eeb7](https://github.com/jinndi/SKeen/commit/1c2eeb7e3cd81a316b45f1d019be444589c9588d))
* place firewall defaults before service defaults ([d7f622d](https://github.com/jinndi/SKeen/commit/d7f622db0c508edff6d40d9c83566706aeb55218))

## [5.27.3](https://github.com/jinndi/SKeen/compare/SKeen-v5.27.2...SKeen-v5.27.3) (2026-12-27)


### 🐛 Fix

* **firewall:** preserve router proxying with FakeIP and no MAC list ([aa4460d](https://github.com/jinndi/SKeen/commit/aa4460d528e24755560759b5d84133b8549a7d47))


### 🛠 Refactor

* centralize shell settings lookup ([6cf2ed6](https://github.com/jinndi/SKeen/commit/6cf2ed6577aa6419f42f3431b44fbb85c70236b3))

## [5.27.2](https://github.com/jinndi/SKeen/compare/SKeen-v5.27.1...SKeen-v5.27.2) (2026-12-27)


### 🐛 Fix

* **firewall:** remove redundant table-level retries ([7a8eca4](https://github.com/jinndi/SKeen/commit/7a8eca4e8fea89add331eea6b143bba7c84226c5))
* **firewall:** retry failed netfilter events once ([2a126a5](https://github.com/jinndi/SKeen/commit/2a126a5226f6e1f0c5cc2dc317dde9d32da8639d))
* **firewall:** validate chain readiness markers exactly ([82a01f3](https://github.com/jinndi/SKeen/commit/82a01f33fee76a702ad591fd6eb5f0426bd5dd63))
* **firewall:** verify chain readiness only after rule changes ([1e34e3b](https://github.com/jinndi/SKeen/commit/1e34e3b1e70597d191caa5ed038a20b7b129d23d))


### 🧰 Chore

* **docs:** clarify when netfilter retries rule application ([fd4bbf4](https://github.com/jinndi/SKeen/commit/fd4bbf4b778e4a1e784b68b70be66fe931ec0235))
* **firewall:** drop legacy skeen_dns_out cleanup ([58ed9fd](https://github.com/jinndi/SKeen/commit/58ed9fde105547ee85a293ded5d98ba9e315ed14))
* **shell:** group local variable declarations in skeen.sh ([2142973](https://github.com/jinndi/SKeen/commit/2142973d70468bb8151e2a49b769703d0d2379aa))

## [5.27.1](https://github.com/jinndi/SKeen/compare/SKeen-v5.27.0...SKeen-v5.27.1) (2026-12-26)


### 🐛 Fix

* **firewall:** always bypass proxying for router DNS on port 53 to prevent loops ([47e1102](https://github.com/jinndi/SKeen/commit/47e11029f290f70ce0fb19306e88a01f7a27f463))


### 🧰 Chore

* **docs:** explain why router DNS bypasses the proxy ([cf0ead9](https://github.com/jinndi/SKeen/commit/cf0ead9002ea7b53f3ff90bfecddcc36c6ebf16d))

## [5.27.0](https://github.com/jinndi/SKeen/compare/SKeen-v5.26.0...SKeen-v5.27.0) (2026-12-26)


### 🚀 Feat

* **perf:** add batched cleanup for rules and ipsets ([a56ad94](https://github.com/jinndi/SKeen/commit/a56ad942da3f04201f990c4bcafe63fcbdb66558))


### 🐛 Fix

* **firewall:** repair TUN rules and improve apply diagnostics ([6e4635e](https://github.com/jinndi/SKeen/commit/6e4635e92f97b39fe014c0f93053737f1779c1db))
* **firewall:** restore DNS redirect bypass in TPROXY and Hybrid modes ([71e0032](https://github.com/jinndi/SKeen/commit/71e003279aefe73fe9e3c17baaa5b67dc8bd2341))


### ⚡ Perf

* **tun:** read interface queue length without spawning cat ([03ebe4e](https://github.com/jinndi/SKeen/commit/03ebe4e3343a40ee4af6faffa8b4bbaa068973cb))

## [5.26.0](https://github.com/jinndi/SKeen/compare/SKeen-v5.25.1...SKeen-v5.26.0) (2026-12-24)


### 🚀 Feat

* **netfilter:** implement event-driven rule processing loop ([fa1fcfa](https://github.com/jinndi/SKeen/commit/fa1fcfa71f8487bb2c09cd7db5c0cd5a12616e84))
* **perf:** switch to iptables-restore for rule application ([4a8b0f4](https://github.com/jinndi/SKeen/commit/4a8b0f4e6d829dad63dd3d855976a46d25eb4ab3))


### ⚡ Perf

* **ipset:** optimize ipset operations ([bf33797](https://github.com/jinndi/SKeen/commit/bf3379758e544a2710168fd0680f340fd293d459))


### 🧰 Chore

* improve variable declaration and comments in backup_cli_locked function ([fb0ccdb](https://github.com/jinndi/SKeen/commit/fb0ccdbcfa74351b04945e5e1c11bcd93044dd4b))

## [5.25.1](https://github.com/jinndi/SKeen/compare/SKeen-v5.25.0...SKeen-v5.25.1) (2026-12-22)


### 🐛 Fix

* **firewall:** use the selected iptables command for DNS redirect ([705b38d](https://github.com/jinndi/SKeen/commit/705b38d6a981d18f213ff4bfae626816b4f4812d))
* **firewall:** use the selected iptables command for DNS redirect ([30a2120](https://github.com/jinndi/SKeen/commit/30a21201a7730f6b20f0bbb64c80ab71334c10f6))

## [5.25.0](https://github.com/jinndi/SKeen/compare/SKeen-v5.24.1...SKeen-v5.25.0) (2026-12-21)


### 🚀 Feat

* **firewall:** gate IPv6 proxying behind firewall.proxy_ipv6 ([4b91335](https://github.com/jinndi/SKeen/commit/4b91335879d5e8e91015c97f0ad760fde2d2023f))


### 🐛 Fix

* **cleanup:** reset forwarding sysctls during firewall teardown ([1ec122f](https://github.com/jinndi/SKeen/commit/1ec122f4f966a279ca3aa76cb24d91b3bce84362))


### 🛠 Refactor

* **firewall:** persist runtime config to separate atomic file ([e2838c1](https://github.com/jinndi/SKeen/commit/e2838c13cb562e68d9c66fa4ec13653a1112e9d6))


### 🧰 Chore

* **docs:** document ipv6 stack disabling and proxy_ipv6 option ([6f0a716](https://github.com/jinndi/SKeen/commit/6f0a71669934846f1d9ae6e7d9e561aa14938408))

## [5.24.1](https://github.com/jinndi/SKeen/compare/SKeen-v5.24.0...SKeen-v5.24.1) (2026-12-18)


### 🧰 Chore

* consolidate sing-box profiles into a single build ([499ab5d](https://github.com/jinndi/SKeen/commit/499ab5d92bb47c34276284f317a9436923009b47))

## [5.24.0](https://github.com/jinndi/SKeen/compare/SKeen-v5.23.1...SKeen-v5.24.0) (2026-12-17)


### 🚀 Feat

* **singbox:** add tachyon-core fork channel and reorder options ([ebb5146](https://github.com/jinndi/SKeen/commit/ebb5146f68e7981378fbb4b34d5fda6510813325))


### 🐛 Fix

* **singbox:** fall back to second field when version is missing ([08bbcf7](https://github.com/jinndi/SKeen/commit/08bbcf785dddaa4331d0a9f0f8c0847661a372c7))


### ⚡ Perf

* **apply_firewall:** cut extra pipeline in route probe and inline mark helper ([e1d3bec](https://github.com/jinndi/SKeen/commit/e1d3beca050e516757d3b48e34ea5a8e7a3807bc))


### 🧰 Chore

* **i18n:** drop stale "stable" wording from fork description ([802c213](https://github.com/jinndi/SKeen/commit/802c213c829066a0e63a0844efba1abd6db5b1c5))

## [5.23.1](https://github.com/jinndi/SKeen/compare/SKeen-v5.23.0...SKeen-v5.23.1) (2026-12-16)


### 🐛 Fix

* **check:** fail when sing-box or its configuration is missing ([f8375f0](https://github.com/jinndi/SKeen/commit/f8375f0e726ff8579746a362fa0ba6afb3f62385))
* **config:** improve error handling and validation for Skeen configuration ([297dcec](https://github.com/jinndi/SKeen/commit/297dceceb896f8d3afa1712724a9da68e8760476))


### ⚡ Perf

* **iptables:** check chain readiness with a single awk pass ([e360174](https://github.com/jinndi/SKeen/commit/e360174be7e35018e22b1cbbe56c7fa205ac8584))
* **prepare_firewall:** tighten IP/port validation with fewer subshells ([2587956](https://github.com/jinndi/SKeen/commit/2587956cb2da8536b875ea7ac95771bc69c28c5e))

## [5.23.0](https://github.com/jinndi/SKeen/compare/SKeen-v5.22.1...SKeen-v5.23.0) (2026-12-15)


### 🚀 Feat

* **firewall:** add opt-in tracing for firewall bootstrap steps ([c09e07b](https://github.com/jinndi/SKeen/commit/c09e07b5c1dbf3ae6ed75e085fb0ee181ff806fc))


### 🐛 Fix

* **firewall:** recover from concurrent NDM rule resets ([e4a0dee](https://github.com/jinndi/SKeen/commit/e4a0dee3c5b00003c204165ffe89e93a75968c4d))
* **trace:** label command timings with a [TRACE] prefix ([2faecdf](https://github.com/jinndi/SKeen/commit/2faecdf03549b49c2a9fb9221370820367bce7e0))


### 🛠 Refactor

* reformat server_name awk and drop error stream ([f59259f](https://github.com/jinndi/SKeen/commit/f59259f0370d2ce3dd0a037a9f0608124589738f))


### ⚡ Perf

* **config:** cache singbox config validation by sha256 fingerprint ([4de22fc](https://github.com/jinndi/SKeen/commit/4de22fc01d8d82b61c7914601d031e73702329e5))
* **firewall:** batch chain teardown through one awk pass ([49a17a4](https://github.com/jinndi/SKeen/commit/49a17a4a44b8537794f4b0a13cfae6387aa71ab8))
* **groups:** resolve the free GID in a single awk pass ([d99aef4](https://github.com/jinndi/SKeen/commit/d99aef4d9286dd6f3331a500e5bdbdfadee54e7f))
* **hook:** drop grep subprocesses from firewall hook preamble ([60f582c](https://github.com/jinndi/SKeen/commit/60f582c1824a496d5173438e77a8ef992c991710))
* **ports:** inspect listening sockets via /proc/net and stop pulling net-tools ([baeaeff](https://github.com/jinndi/SKeen/commit/baeaeff6af630aaa501d3527673e74c4d5aadf51))


### ⚙️ Config

* **skeen:** document the `trace` switch in the configuration reference ([46ed109](https://github.com/jinndi/SKeen/commit/46ed10914daf35ee41342e31e1b2e9e015f4ef12))


### 🧰 Chore

* **docs:** document chain recovery and failure reporting ([94b9649](https://github.com/jinndi/SKeen/commit/94b9649989728304a826c2d5c804b5cd01f6b607))

## [5.22.1](https://github.com/jinndi/SKeen/compare/SKeen-v5.22.0...SKeen-v5.22.1) (2026-12-14)


### 🐛 Fix

* skip fakeip exclusion when range is unset, closes [#269](https://github.com/jinndi/SKeen/issues/269), [#270](https://github.com/jinndi/SKeen/issues/270) ([3fe38f2](https://github.com/jinndi/SKeen/commit/3fe38f28128bf1e1f94396d177f914babde64289))

## [5.22.0](https://github.com/jinndi/SKeen/compare/SKeen-v5.21.1...SKeen-v5.22.0) (2026-12-12)

### 🚀 Feat

* **fakeip:** [#267](https://github.com/jinndi/SKeen/issues/267) validate configured ranges and fall back to defaults ([0d6cfcc](https://github.com/jinndi/SKeen/commit/0d6cfcc0fc9aae4849024d7c901c5b9deec22de8))
  * SKeen now validates the IPv4 and IPv6 FakeIP ranges configured in sing-box and keeps them out of the firewall bypass list so FakeIP traffic can be intercepted. If a range is missing or invalid, SKeen uses the default for that address family: 198.18.0.0/15 for IPv4 or 2001:2::/64 for IPv6.
* **fakeip:** select FakeIP clients by MAC address ([85eb1ca](https://github.com/jinndi/SKeen/commit/85eb1cafdfc02ddf56556057989cee385c1e943f))
  * `firewall.intercept.fakeip.clients` now accepts MAC addresses instead of IP addresses or CIDR ranges. This keeps the selection stable when a device’s IP address changes, provided its MAC address stays the same. Upgrade note: replace existing IP or CIDR entries with MAC addresses. If no valid MAC addresses remain, FakeIP interception applies to all clients when enabled.
* **ipv6:** warn only when no ISP route backs the enabled stack ([2d4ed13](https://github.com/jinndi/SKeen/commit/2d4ed130b7e3fd0aaeec6d23b3487d868596a9a2))
  *  When IPv6 is enabled, SKeen warns only if a route lookup to a public IPv6 destination fails to find a usable route with a global source address. The missing route no longer prevents IPv6 firewall rules from being applied, and the netfilter hook does not repeat the warning.


### 🐛 Fix

* **test:** probe mangle INPUT only on the IPv4 side ([0510188](https://github.com/jinndi/SKeen/commit/051018880fcba6d472dedbd69767044e4e562975))
* **validation:** accept IPv6 addresses beginning with :: ([80ae7bd](https://github.com/jinndi/SKeen/commit/80ae7bd98bee2efb907c77d5993e3237cdbe029a))


### 🛠 Refactor

* **cli:** fold maintenance dispatch into one caller-prefixed case ([95d67fd](https://github.com/jinndi/SKeen/commit/95d67fd5d2c44b25bf58701e3348c2e4ef92505c))
* hoist stack detection and warning out of table listing ([75efd2e](https://github.com/jinndi/SKeen/commit/75efd2e815daf37d0722b873c68ddb90e2c88b4c))
* **install:** read the MIPS ABI straight from opkg's arch list ([0f6becc](https://github.com/jinndi/SKeen/commit/0f6becc7fe1c0e8c5d08fd99abb88fea85b0282a))


### ⚡ Perf

* replace protocol and hook checks with case ([1754c67](https://github.com/jinndi/SKeen/commit/1754c675cc608405522a596976a10e95d74a4a98))
* validate the configured list without spawning sed ([3a76d3d](https://github.com/jinndi/SKeen/commit/3a76d3d3b6cbce31d702ead1009039aa4578b744))

## [5.21.1](https://github.com/jinndi/SKeen/compare/SKeen-v5.21.0...SKeen-v5.21.1) (2026-12-10)


### 🐛 Fix

* log each hook table update individually ([bde75ad](https://github.com/jinndi/SKeen/commit/bde75ad5f91216b832a860e1bc2740a6cb78ba53))


### 🛠 Refactor

* **sysctl:** reduce network tuning to a fixed baseline ([155e418](https://github.com/jinndi/SKeen/commit/155e418e341715935b2170429ba6b2172a6050ff))

## [5.21.0](https://github.com/jinndi/SKeen/compare/SKeen-v5.20.0...SKeen-v5.21.0) (2026-12-07)


### 🚀 Feat

* **api:** support streaming backup transfers ([81515ce](https://github.com/jinndi/SKeen/commit/81515cec3498c463957c86fe12d8a91153606e21))
* **backup:** add dashboard backup archive imports ([2df2a62](https://github.com/jinndi/SKeen/commit/2df2a6260be030ff9e4d05b5e3b5f9488e24cd3c))
* **dashboard:** add backup archive import and export controls ([f1ea6ba](https://github.com/jinndi/SKeen/commit/f1ea6ba3ce93c423f2efeb8a086cee0b56856050))


### 🐛 Fix

* **firewall:** continue applying rules if chain setup fails ([19dfa47](https://github.com/jinndi/SKeen/commit/19dfa47052c77f71f76f83ded2a37f73dc6ed758))
* **runtime:** keep the RAM script in sync after updates ([07176b5](https://github.com/jinndi/SKeen/commit/07176b5eb0be0ab4d62cb63dbe517416af09ae94))
* **tun:** include NAT hooks when DNS redirection is enabled ([dff2f18](https://github.com/jinndi/SKeen/commit/dff2f187b30f9112459408fe5b2cf7871e9aacdc))


### 🛠 Refactor

* **cli:** streamline status output and localized prompts ([ff97d39](https://github.com/jinndi/SKeen/commit/ff97d3990e73d28bd20ddc20b5bb8885f5058b19))
* **firewall:** drop redundant flush of the TUN filter chain ([356c0be](https://github.com/jinndi/SKeen/commit/356c0be6247076c55bd487e668f08d8f651bf847))


### 🧰 Chore

* **api:** document backup archive transfers ([9259de0](https://github.com/jinndi/SKeen/commit/9259de08225f356f1d110121af95a7757a9d62b2))

## [5.20.0](https://github.com/jinndi/SKeen/compare/SKeen-v5.19.0...SKeen-v5.20.0) (2026-12-06)


### 🚀 Feat

* **api:** expose backup management through a dedicated handler ([2111cf1](https://github.com/jinndi/SKeen/commit/2111cf1797f5738421654b28946f09e1f0c867ac))
* **backup:** add commands to manage configuration backups ([27e002d](https://github.com/jinndi/SKeen/commit/27e002d17697a55b83e4cef86f085d2ba94ea4c3))
* **dashboard:** add a backup management panel ([1e2bb0f](https://github.com/jinndi/SKeen/commit/1e2bb0f77a894ee3e6401ee90227ab8c5e9f5d8c))


### 🧰 Chore

* **api:** docs describe dedicated backup endpoints ([d848983](https://github.com/jinndi/SKeen/commit/d84898396de6cf1d648b7ae5520c983d611e91e4))
* **docs:** document the new CLI and persistent storage layout ([875a92b](https://github.com/jinndi/SKeen/commit/875a92baaa418e8c64ffd5e3402e470d56695651))

## [5.19.0](https://github.com/jinndi/SKeen/compare/SKeen-v5.18.0...SKeen-v5.19.0) (2026-12-05)


### 🚀 Feat

* implement domain resolution for API links ([d004207](https://github.com/jinndi/SKeen/commit/d004207f9ad79e94aababef1ae4a1bf34acc13a1))


### 🛠 Refactor

* **cli:** remove obsolete configuration instructions ([6dc9849](https://github.com/jinndi/SKeen/commit/6dc9849623226a919764a10eefce329e14668dd1))


### ⚙️ Config

* add sdash.u1.pw to allowed origins clash_api ([5c49d47](https://github.com/jinndi/SKeen/commit/5c49d472326994027c5949f5ff32326a1197d6c3))
* remove obsolete clash.razord.top origins ([d4d6025](https://github.com/jinndi/SKeen/commit/d4d60259685468b800e5dc16233bc34a9be39008))


### 🧰 Chore

* **docs:** add instructions for PWA installation ([e2e926e](https://github.com/jinndi/SKeen/commit/e2e926ee1d3b36f8158a623c41a90e958e8588b3))
* **uninstall:** clean up dashboard update directory during uninstall ([aca9f3e](https://github.com/jinndi/SKeen/commit/aca9f3ead2bd6021a44fa84505eaecfd51acf1fb))

## [5.18.0](https://github.com/jinndi/SKeen/compare/SKeen-v5.17.0...SKeen-v5.18.0) (2026-12-02)


### 🚀 Feat

* **install:** start service api and display links after installation ([537ab4d](https://github.com/jinndi/SKeen/commit/537ab4dbd17d2857a14c7b9c837dd6d7324a6b19))
* **update:** implement concurrency safety and modular sing-box updates ([1f2fd65](https://github.com/jinndi/SKeen/commit/1f2fd654d73f731c91dc20183b17918e6f82bb78))


### 📦 Build

* **api:** use package.json for API version management ([2832213](https://github.com/jinndi/SKeen/commit/2832213986e8e220f901f65d3307ad4615719497))
* **tools:** add automated API changelog generation ([29da7b5](https://github.com/jinndi/SKeen/commit/29da7b5a87cf6781da365b578f742b62147fe03b))


### 🧰 Chore

* **docs:** update documentation for update status and API endpoints ([d551485](https://github.com/jinndi/SKeen/commit/d551485dc4ee868e8a0285b097e0bdacc1be705e))
* **release:** remove api and dashboard sections from release-please config ([59e7c44](https://github.com/jinndi/SKeen/commit/59e7c44eb4544e688cf551dc69edd604d078a7db))

## [5.17.0](https://github.com/jinndi/SKeen/compare/SKeen-v5.16.0...SKeen-v5.17.0) (2026-11-28)


### 🚀 Feat

* **install:** introduce unified install.sh script with language selection ([60e9c7c](https://github.com/jinndi/SKeen/commit/60e9c7cb2c4dceaed37c6c89c1eec98f2d718911))

## [5.16.0](https://github.com/jinndi/SKeen/compare/SKeen-v5.15.0...SKeen-v5.16.0) (2026-11-28)


### 🚀 Feat

* **core:** configuration validation flow and error handling ([5bb1288](https://github.com/jinndi/SKeen/commit/5bb12880f8d041c2109064f37e83444bd1d1e05f))
* **firewall:** implement structured logging for firewall rule updates ([c4c7895](https://github.com/jinndi/SKeen/commit/c4c78954c4ce5faf03dadac4f28325fb9fb7ce07))


### 🐛 Fix

* **cli:** check tty logic ([9960936](https://github.com/jinndi/SKeen/commit/99609369e80eaf8d665566abdc347c6bf8473bc2))


### 🎨 Style

* **ui:** adjust interface table formatting and indentation ([6cf57f8](https://github.com/jinndi/SKeen/commit/6cf57f8f6c1b9b23908625fd6505cb9f138b733b))


### 🛠 Refactor

* remove connection statistics loss assessment logic ([05a5ec8](https://github.com/jinndi/SKeen/commit/05a5ec8bf2577edc22602abbbe66c45ecddf1952))
* reorder connection statistics columns and update labels ([1082e8e](https://github.com/jinndi/SKeen/commit/1082e8ed196982d664d35015b7c450436d12889c))
* shorten local variable names in version check ([6328820](https://github.com/jinndi/SKeen/commit/632882054f66d693bdf8874c5b1816ed39dcea0f))
* simplify internal helper functions and logging ([322d835](https://github.com/jinndi/SKeen/commit/322d835e5ffb905588bccd6067c32a84782b2e02))


### 🧰 Chore

* **config:** add additional ports to exclude list in skeen.sh ([0762c0a](https://github.com/jinndi/SKeen/commit/0762c0aa3b12625d6c6114379dd6adf9ffa0bd1e))

## [5.15.0](https://github.com/jinndi/SKeen/compare/SKeen-v5.14.0...SKeen-v5.15.0) (2026-11-27)


### 🚀 Feat

* **sing-box:** implement fork selection and optimize curl usage ([ca5b389](https://github.com/jinndi/SKeen/commit/ca5b3892d4174ce3a863090a263f2cf983706893))


### 🐛 Fix

* update regex to support hyphens in beta version tags ([b1d060d](https://github.com/jinndi/SKeen/commit/b1d060d3252ac5b742c6b0cbbbe43cbc9cee3019))


### 🎨 Style

* **ui:** adjust spacing and remove trailing newlines in fork selection ([660552d](https://github.com/jinndi/SKeen/commit/660552d653b953125bf2ece3d90001d032b91dbc))


### 🛠 Refactor

* **ci:** cleanup workflows and reorganize configuration files ([eb544ba](https://github.com/jinndi/SKeen/commit/eb544ba4ce8ec15f4dad5adb338c447b79f0fa20))
* **i18n:** simplify current version display strings ([ddcc2aa](https://github.com/jinndi/SKeen/commit/ddcc2aae7f0634e252c5aec177caaa3204e46d5a))


### 🤖 CI/CD

* **entware:** update SKeen installation source and configuration ([8d55a04](https://github.com/jinndi/SKeen/commit/8d55a047324883db37e3752fea46ac75f6de3357))
* **workflow:** update paths for shell-minifier and refine translations ([4e78d2c](https://github.com/jinndi/SKeen/commit/4e78d2c1f1a5177e793ca59b94994c62e86c2139))


### 📊 Dashboard

* add sing-box update channel selection ([dd14a8b](https://github.com/jinndi/SKeen/commit/dd14a8bbe1ca656a1816d6a0a6cc04c5e2df60dd))


### 🧰 Chore

* **docs:** add sing-box channel documentation and update configuration guides ([5832e35](https://github.com/jinndi/SKeen/commit/5832e35281972da677957b4143576ff4eac4a059))

## [5.14.0](https://github.com/jinndi/SKeen/compare/SKeen-v5.13.0...SKeen-v5.14.0) (2026-11-22)


### 🚀 Feat

* **i18n:** implement internationalization system for shell scripts ([1b11085](https://github.com/jinndi/SKeen/commit/1b11085e67fb3beb5ef32036308a6d71a5e264af))
* **shell-minifier:** enable comment stripping in reserved address constants ([e30489a](https://github.com/jinndi/SKeen/commit/e30489a4ed6ce4383a9c5ac396e447086ca16a98))


### 🐛 Fix

* **en:** improve sing-box service stability and error handling ([6099c01](https://github.com/jinndi/SKeen/commit/6099c011efce295516543a87dcb7abb690840660))


### 🛠 Refactor

* **core:** simplify firewall logic and menu state handling ([24319b8](https://github.com/jinndi/SKeen/commit/24319b81019b72d5891a1a58cca2e1fb3b51368d))
* **ui:** adjust protocol statistics table layout and translations ([b7b5951](https://github.com/jinndi/SKeen/commit/b7b5951a905926b93e4788a654a9928a7961a144))


### 📦 Build

* **ci:** implement go-based shell script minification pipeline ([d1b82d3](https://github.com/jinndi/SKeen/commit/d1b82d34748923bd12eef3f7511e975706867cbf))
* **ci:** relocate skeen-api build output to dist directory ([6c59b76](https://github.com/jinndi/SKeen/commit/6c59b7670b63dce1784c6cb65eb37ae6bdad7c24))

## [5.13.0](https://github.com/jinndi/SKeen/compare/SKeen-v5.12.0...SKeen-v5.13.0) (2026-11-12)


### 🚀 Feat

* **cli:** add dash command to retrieve API links ([3c6d4de](https://github.com/jinndi/SKeen/commit/3c6d4dec54a50c6035562f642c97307100491f08))


### 🤖 CI/CD

* **build:** remove redundant busybox and library symlink logic ([a175161](https://github.com/jinndi/SKeen/commit/a175161864f9b72b7016343373bea776e55eded6))


### ⚙️ Config

* update CORS allowed origins and format JSON files ([8a0009f](https://github.com/jinndi/SKeen/commit/8a0009f767000f58688911a3d02d25e5b93e3211))


### 🔌 API

* add dash endpoint to expose API links ([dd17365](https://github.com/jinndi/SKeen/commit/dd173655cbf8e5871e7537489af5426109737944))
* implement gzip compression for embedded dashboard ([3ed54ad](https://github.com/jinndi/SKeen/commit/3ed54ad5f0748846314342b09081186cedc83484))


### 📊 Dashboard

* implement design tokens and mobile viewport optimizations ([cbc18cc](https://github.com/jinndi/SKeen/commit/cbc18cc7a86dc7c9e7a994d9f653694e58317688))
* implement service drawer and responsive design and ([583b212](https://github.com/jinndi/SKeen/commit/583b212f1ab63f3f180bb67db5787952c0e30b65))
* optimize service polling and initialization logic ([7c93a44](https://github.com/jinndi/SKeen/commit/7c93a44a3726a7bcaad3fca924051ae40e0acee5))


### 🧰 Chore

* **config:** update lite configurations and cleanup backup files ([90d39d4](https://github.com/jinndi/SKeen/commit/90d39d454ea5a5868c71677d793a9967bf4c5fcd))
* **docs:** document gzip support and new dashboard endpoint ([ad0b7bc](https://github.com/jinndi/SKeen/commit/ad0b7bcd5f324c9b77dae448485e594c77aaecf3))
* **docs:** update SKeen API disk space requirements ([c22b7c1](https://github.com/jinndi/SKeen/commit/c22b7c1464c4c27dd904b5e15a8db2658a85c677))
* **release:** bump API version to v1.3.0 & SKeen to 5.13.0 ([7cc7315](https://github.com/jinndi/SKeen/commit/7cc731526df7723240b61b4fc80172557c6ce25e))
* set proxy_router to enabled by default ([4201d4d](https://github.com/jinndi/SKeen/commit/4201d4dd064eacd72c00f9c3e392768b0a1dab71))

## [5.12.0](https://github.com/jinndi/SKeen/compare/SKeen-v5.11.3...SKeen-v5.12.0) (2026-11-09)


### 🚀 Feat

* implement architecture-based lite configuration ([7dce3ab](https://github.com/jinndi/SKeen/commit/7dce3ab049d17c304ea5d88f0ed297a5c91ec3e0))


### 🐛 Fix

* **api:** prevent duplicate daemon processes ([5c0b62d](https://github.com/jinndi/SKeen/commit/5c0b62de01dd8102a97cce181ffc860d5aa427ff))
* fallback to external sing-box config if directory is empty ([6bff01f](https://github.com/jinndi/SKeen/commit/6bff01f742f252b447c873d6d9c57c96b952515e))
* reorder configuration creation in install sequence ([991535d](https://github.com/jinndi/SKeen/commit/991535d6987c7ef04f6d38e05db951f42ed2a378))


### 🤖 CI/CD

* **build:** update entware build workflow ([2c0034b](https://github.com/jinndi/SKeen/commit/2c0034bfab607ee94650e63ee1c3495157874040))


### 🔌 API

* add cpu temperature display to dashboard ([74da793](https://github.com/jinndi/SKeen/commit/74da79315afbec50549d01cb8726c58011831360))
* add device model, uptime, and load average to telemetry ([3537cf4](https://github.com/jinndi/SKeen/commit/3537cf4c81577976c68c374265d59f41cb337ff9))
* improve cpu load calculation logic ([e69fcc3](https://github.com/jinndi/SKeen/commit/e69fcc3124e806f5886e0c77f352f186fd02ba31))


### 🧰 Chore

* bump version to 1.2.4 and 5.12.0 ([555f72c](https://github.com/jinndi/SKeen/commit/555f72ccd1db2a68dbb5b176a45fb2fcdefb4116))
* **docs:** update telemetry field documentation ([2a5922e](https://github.com/jinndi/SKeen/commit/2a5922ec6918311bc3634e43015d787b6a42b7e7))

## [5.11.3](https://github.com/jinndi/SKeen/compare/SKeen-v5.11.2...SKeen-v5.11.3) (2026-11-07)


### 🛠 Refactor

* add memory requirement for ARM buffer tuning ([43cc370](https://github.com/jinndi/SKeen/commit/43cc3708f844edc87040126e035c9c519cc608d2))
* simplify apply_sysctl_network_tuning logic ([6906cf7](https://github.com/jinndi/SKeen/commit/6906cf704af4afa788509122c7957b96665e5e8d))

## [5.11.2](https://github.com/jinndi/SKeen/compare/SKeen-v5.11.1...SKeen-v5.11.2) (2026-11-06)


### 🐛 Fix

* **autostart:** skip firewall application during initialization ([87d396d](https://github.com/jinndi/SKeen/commit/87d396d78869ed717486cabc19c1ada5dc8475bb))

## [5.11.1](https://github.com/jinndi/SKeen/compare/SKeen-v5.11.0...SKeen-v5.11.1) (2026-11-05)


### 🐛 Fix

* standardize error handling and parameter order ([9203db0](https://github.com/jinndi/SKeen/commit/9203db0c71696efe4c336a08624f0b9b480baef0))


### 🛠 Refactor

* **shell:** reorder startup sequence and improve error cleanup ([ff3dffb](https://github.com/jinndi/SKeen/commit/ff3dffb8a3763840c0889fe9ed9d3adae6311c51))

## [5.11.0](https://github.com/jinndi/SKeen/compare/SKeen-v5.10.0...SKeen-v5.11.0) (2026-11-03)


### 🚀 Feat

* simplify startup sync with NDM firewall chains ([2966f3a](https://github.com/jinndi/SKeen/commit/2966f3aa6e0c3e43a6bd555ab5413c5d06bfe2e4))


### 🐛 Fix

* improve sing-box version detection in status_json (api) reporting ([030449e](https://github.com/jinndi/SKeen/commit/030449ec72f5a34dc87307bca886a46088df6ebf))


### 🛠 Refactor

* **shell:** optimize status_json parsing logic ([38f622b](https://github.com/jinndi/SKeen/commit/38f622b9124488705a9bf2a6e659b730e0845aa1))


### 📊 Dashboard

* remove obsolete startup settings ([f41d6c0](https://github.com/jinndi/SKeen/commit/f41d6c02fbb8165aa5a2010bd09d80b0f9e7c13f))

## [5.10.0](https://github.com/jinndi/SKeen/compare/SKeen-v5.9.2...SKeen-v5.10.0) (2026-11-01)


### 🚀 Feat

* **api:** add /api/system/status endpoint and implement memory-cached script execution for skeen commands ([5c7317f](https://github.com/jinndi/SKeen/commit/5c7317ff6ea7acbfd7e7a649232b1ceed3a4319b))


### 📊 Dashboard

* add system telemetry modal and metrics visualization ([c725f13](https://github.com/jinndi/SKeen/commit/c725f1383f044a43049055bb3fd7ed67bac768a8))


### 🧰 Chore

* bump version to v1.1.0  and 5.10.0 ([696a0cb](https://github.com/jinndi/SKeen/commit/696a0cbfdb4afee9da503099e467185f245fafb6))
* **docs:** update documentation for system telemetry and endpoint ordering ([7f6f4db](https://github.com/jinndi/SKeen/commit/7f6f4dbb43c4f520c0424d48108538d7a29f9849))

## [5.9.2](https://github.com/jinndi/SKeen/compare/SKeen-v5.9.1...SKeen-v5.9.2) (2026-10-31)


### 🛠 Refactor

* [#234](https://github.com/jinndi/SKeen/issues/234) improve firewall script handling ([e366a2b](https://github.com/jinndi/SKeen/commit/e366a2b2ccd8a5332eecc349a4537616ffdee66f))

## [5.9.1](https://github.com/jinndi/SKeen/compare/SKeen-v5.9.0...SKeen-v5.9.1) (2026-10-30)


### 🔌 API

* add aupdate command and improve reload logic ([e3c6fa1](https://github.com/jinndi/SKeen/commit/e3c6fa1b6f17b6894f8d832b93f3dc40a3100120))
* **dashboard:** improve layout and text selection styling in index.html ([1dce16c](https://github.com/jinndi/SKeen/commit/1dce16c42cf3383fe755af347d31687819a0e6be))


### 📊 Dashboard

* add mime type to favicon link ([ab984e9](https://github.com/jinndi/SKeen/commit/ab984e94296fd0873656eb228a30e44deebd8aba))
* cleanup localization and normalize input dimensions ([447c94c](https://github.com/jinndi/SKeen/commit/447c94c2831bc8670908bec5357f00410329c15a))
* encode favicon as base64 string ([cc0657e](https://github.com/jinndi/SKeen/commit/cc0657e0bc4dc9e6efb678f1584b10e1ddcc5cca))
* extract utility classes to CSS ([ea5df1f](https://github.com/jinndi/SKeen/commit/ea5df1f1e1baca8ee5ebfb06c732760c9e26213b))
* hide scrollbars for form editor container ([d27a0c6](https://github.com/jinndi/SKeen/commit/d27a0c62755cf5bf6c34f669c17bc294d413e0c3))
* implement unified page preloader ([d9e124c](https://github.com/jinndi/SKeen/commit/d9e124c0bc54c0f8ce5a0e73936e0145f9383578))
* implement unsaved changes guard for config file loading ([93ca8e8](https://github.com/jinndi/SKeen/commit/93ca8e8c2106875e374d253209b962a06d032736))
* improve layout spacing and add i18n attributes ([dd7eb89](https://github.com/jinndi/SKeen/commit/dd7eb89ca8bd9cae7fcee22e274ecdc86dc3e668))
* optimize service status polling logic ([2cad452](https://github.com/jinndi/SKeen/commit/2cad452fa3a0916bec9f1a3e20cc8f578efbd89f))
* reduce API execution timeout from 30s to 25s ([9c69e52](https://github.com/jinndi/SKeen/commit/9c69e52237a197e468a591f148aabbb01488cc26))
* refactor utility classes and update component styles ([9917b2a](https://github.com/jinndi/SKeen/commit/9917b2adfb69443bd64da0dff9b818dd9500aa31))
* refine connection item styles and layout ([ff6773a](https://github.com/jinndi/SKeen/commit/ff6773abcd2d5ea32dc556c41c8be3ac3fcef14c))
* refine ui styles ([d4d73cf](https://github.com/jinndi/SKeen/commit/d4d73cf776851af37efd7e98d039e97af98d8194))
* rename jsonTab to configTab for consistency ([e66cb14](https://github.com/jinndi/SKeen/commit/e66cb148b298c2c1b3ddcdc5900d640eecdfc9ac))
* rewrite indentation logic for better precision ([71cb770](https://github.com/jinndi/SKeen/commit/71cb770fdffab3409d0ee2ab2cd34558cbe41b67))


### 🧰 Chore

* **docs:** update API documentation for areload and aupdate commands ([7bc4cd1](https://github.com/jinndi/SKeen/commit/7bc4cd124875f87d8d05dc967ff17ff840c6f96d))

## [5.9.0](https://github.com/jinndi/SKeen/compare/SKeen-v5.8.2...SKeen-v5.9.0) (2026-10-29)


### 🚀 Feat

* add SKeen dashboard ([2adf1d5](https://github.com/jinndi/SKeen/commit/2adf1d5ce99f6ebd5f8afbaae3777172aecbd943))
* **api:** add service API configuration support ([714771f](https://github.com/jinndi/SKeen/commit/714771f2fe7094fc5c93ecdbc1f9b2d504a5f4be))
* **api:** add update mechanism and enhance daemon status reporting ([8e0bffb](https://github.com/jinndi/SKeen/commit/8e0bffbff8347bf1dd66996335e02faf31743744))
* **api:** implement core API module ([3122fab](https://github.com/jinndi/SKeen/commit/3122fab55f857028163ea1afce264ffee28e2abb))
* **api:** implement daemon management and CLI interface ([2802f54](https://github.com/jinndi/SKeen/commit/2802f546e7bc254489526ea82b76d99276548037))
* **cli:** add json output option for status command ([d13c5e5](https://github.com/jinndi/SKeen/commit/d13c5e53fbbeea38b9be8311c877e78ebba3d2df))
* **core:** integrate skeen-api as dependency and add API reload from dashboard ([7e231cd](https://github.com/jinndi/SKeen/commit/7e231cdc189a6dfe2d5bfa380045dba4cd8ee03d))


### 🐛 Fix

* treat empty "clients": [] as all clients in FakeIP intercept ([7a466a0](https://github.com/jinndi/SKeen/commit/7a466a098b47e9c0111b181fea77827e3006f6de))


### 🛠 Refactor

* allow forcing color output in is_tty check ([30c2dd6](https://github.com/jinndi/SKeen/commit/30c2dd6bc9cf28bbf72ead072d821e3b7eb73b6e))
* **config:** hardcode fakeip intercept path (include) ([983e4da](https://github.com/jinndi/SKeen/commit/983e4da55f625f4b46070fcd20566b4b48b8902e))
* **config:** migrate sing-box config to directory-based mode ([fe8f915](https://github.com/jinndi/SKeen/commit/fe8f9159fb02cf017a8d700d33f8d391ded22692))
* **config:** update sing-box configuration management ([58904ba](https://github.com/jinndi/SKeen/commit/58904ba4cc7f0d08016fd6c72e0af318c03ac243))


### 📦 Build

* **ci:** automate api generation and asset optimization ([3c30e5e](https://github.com/jinndi/SKeen/commit/3c30e5e1c524aae565ee88efece116b63ec272c5))


### 🧰 Chore

* **config:** update network check ([614f7c4](https://github.com/jinndi/SKeen/commit/614f7c41a09ac6b01c495791abb3f6bbb36bcef3))
* **docs:** update documentation for SKeen API and configuration ([5673cef](https://github.com/jinndi/SKeen/commit/5673cef68d0faddc1e4edf1e84ac90a37a002278))

## [5.8.2](https://github.com/jinndi/SKeen/compare/SKeen-v5.8.1...SKeen-v5.8.2) (2026-10-18)


### 🛠 Refactor

* **core:** change anti-loop mechanism ([4da8873](https://github.com/jinndi/SKeen/commit/4da8873c9942dcea8059c03b0c5619ab7e86b37c))

## [5.8.1](https://github.com/jinndi/SKeen/compare/SKeen-v5.8.0...SKeen-v5.8.1) (2026-10-16)


### 🐛 Fix

* ensure jsonfilter exists and improve proxy config check ([2d3db7d](https://github.com/jinndi/SKeen/commit/2d3db7d27c5b320ad231c056721a7b602c5b74c1))


### 🛠 Refactor

* **runtime:** reorganize temporary files into a dedicated .skeen directory ([d72525e](https://github.com/jinndi/SKeen/commit/d72525e9a59927c69d01bf83cbde65701fd9ffae))


### 🤖 CI/CD

* **entware:** use temporary staging for rootfs archive rotation ([1f4604b](https://github.com/jinndi/SKeen/commit/1f4604bbd269c52ed1c1419f5874588e542352fd))

## [5.8.0](https://github.com/jinndi/SKeen/compare/SKeen-v5.7.2...SKeen-v5.8.0) (2026-10-14)


### 🚀 Feat

* **install:** add non-interactive installation support via AUTO variable ([afeb5fc](https://github.com/jinndi/SKeen/commit/afeb5fc1403e95bfbe4f602425e2f9e0a0cfed8f))


### 🐛 Fix

* **config:** update "🌍 Auto" outbound to "🔒 TROYAN" ([7544253](https://github.com/jinndi/SKeen/commit/75442535a57c37cddaa0d2f0b35f46d7353ba514))
* **deps:** streamline dependency installation and error handling ([fec74ba](https://github.com/jinndi/SKeen/commit/fec74bad778c353ecd2c9da84710db3aced0f71c))


### 🛠 Refactor

* improve configuration syncing and process management ([9542f8b](https://github.com/jinndi/SKeen/commit/9542f8ba7850ca4f7431e05a18efeea80a8a4fac))


### 🤖 CI/CD

* **entware:** implement build pipeline Entware SKeen Offline ([b543789](https://github.com/jinndi/SKeen/commit/b54378972c7c356211f728ccc9cb247b3bc14dcb))
* **entware:** optimize rootfs archive synchronization ([34bccab](https://github.com/jinndi/SKeen/commit/34bccab44311d4af4de2ed103756e4a18d021691))


### 🧰 Chore

* improve warning message clarity and guidance ([ddee280](https://github.com/jinndi/SKeen/commit/ddee280ec9e613b10e6c5d8fecdce19c8c93f9c5))
* **readme:** add offline installation guidance ([0674f4a](https://github.com/jinndi/SKeen/commit/0674f4a476f12f04ac3246f51ea705bfb0f0e0e0))

## [5.7.2](https://github.com/jinndi/SKeen/compare/SKeen-v5.7.1...SKeen-v5.7.2) (2026-10-08)


### 🛠 Refactor

* modernize string output and logic flow ([49581ea](https://github.com/jinndi/SKeen/commit/49581ea1b15537255c74ed321a3f1fbf6092aa71))
* reorder ctdir_reply case in add_skeen_rules ([10e9b5d](https://github.com/jinndi/SKeen/commit/10e9b5d048ae4bda8f2fefeb5fe1c63a83404d8e))
* tproxy socket test into mangle case ([926c95e](https://github.com/jinndi/SKeen/commit/926c95e5c402aa6193e135048d7b38757d82ea9e))


### ⚡ Perf

* **iptables:** prioritize reply traffic bypass in skeen chain ([e1c89df](https://github.com/jinndi/SKeen/commit/e1c89df2c20c517f67fe74baf4f1352cc068d525))

## [5.7.1](https://github.com/jinndi/SKeen/compare/SKeen-v5.7.0...SKeen-v5.7.1) (2026-10-06)


### 🐛 Fix

* enhance conntrack statistics reporting and threshold alerts ([f65dfb2](https://github.com/jinndi/SKeen/commit/f65dfb2b3ff156822e54c7e549c608be191bf464))
* improve conntrack connection statistics reporting ([e887ccf](https://github.com/jinndi/SKeen/commit/e887ccf4555606b80ceb0568234587f1b598844a))


### 🛠 Refactor

* adjust update check exit logic ([2494c1f](https://github.com/jinndi/SKeen/commit/2494c1fb739d6eaf1b6070f3ff8d1f85222cdaf5))
* improve sing-box version caching mechanism ([cb1904e](https://github.com/jinndi/SKeen/commit/cb1904e9726dce670b4b49c453a7fd80c0b19999))

## [5.7.0](https://github.com/jinndi/SKeen/compare/SKeen-v5.6.0...SKeen-v5.7.0) (2026-10-05)


### 🚀 Feat

* **cli:** add connection diagnostics command ([4564634](https://github.com/jinndi/SKeen/commit/45646348551f1ced7c61acb9f6eed8bb42591288))


### 🐛 Fix

* correct curl argument injection in download function ([55b696d](https://github.com/jinndi/SKeen/commit/55b696d237474d752de12ff0050b72b1e2a76e02))

## [5.6.0](https://github.com/jinndi/SKeen/compare/SKeen-v5.5.3...SKeen-v5.6.0) (2026-10-02)


### 🚀 Feat

* add initial ruleset download functionality ([181d6f6](https://github.com/jinndi/SKeen/commit/181d6f6843185c793918c37ffbb99c5175fc1534))


### ⚙️ Config

* add initial_path to rule_set configuration ([9afa46d](https://github.com/jinndi/SKeen/commit/9afa46d4fccc192460eabe1b18a427b856adfe0d))


### 🧰 Chore

* localize error message in skeen.sh ([b970ceb](https://github.com/jinndi/SKeen/commit/b970cebc38dcae37638badfb31322bfceb1f359d))

## [5.5.3](https://github.com/jinndi/SKeen/compare/SKeen-v5.5.2...SKeen-v5.5.3) (2026-09-18)


### 🐛 Fix

* **cli:** update test chain reference for TUN mode ([0c1133a](https://github.com/jinndi/SKeen/commit/0c1133ad5fff16447629c5e757f2a44f37adbc2f))


### ⚙️ Config

* add clash_api configuration ([e0c5db8](https://github.com/jinndi/SKeen/commit/e0c5db8d1dcc53b670833005c366bfe3bee44edb))
* **clash_api:** add metacubex domains to allowed origins ([c259bc5](https://github.com/jinndi/SKeen/commit/c259bc5de0fc745b19aa14aa8f36fca63f8ce9de))
* **examples:** add tailcat+DERP configuration ([b697479](https://github.com/jinndi/SKeen/commit/b69747977920c81a42a9ed809b46e72818c0c825))
* support https origins for dashboard and clash_api ([1cd0d2c](https://github.com/jinndi/SKeen/commit/1cd0d2c473f4085daf20599f132cfa20030f0dd3))


### 🧰 Chore

* **docs:** document supported web panels in README ([f93c7c3](https://github.com/jinndi/SKeen/commit/f93c7c30698827b6d72455c94012008b0e83c093))

## [5.5.2](https://github.com/jinndi/SKeen/compare/SKeen-v5.5.1...SKeen-v5.5.2) (2026-09-16)


### 🐛 Fix

* **firewall:** optimize TUN mode rule application and cleanup ([238896e](https://github.com/jinndi/SKeen/commit/238896e7980dfe5f0a0dec33aa5fe87a311ab0c7))


### ⚙️ Config

* optimize ICMP routing for TUN mode ([cdaa168](https://github.com/jinndi/SKeen/commit/cdaa1683fcce5a23984d4da154ea14c97f44125f))


### 🧰 Chore

* **cli:** update test chain reference for TUN mode ([b2e50a8](https://github.com/jinndi/SKeen/commit/b2e50a89a82b732a6fea4d43c7fad0702acd9323))
* update  TUN configuration examples ([902f527](https://github.com/jinndi/SKeen/commit/902f5279b7da8b6f2d8b9079b9781c6d02c4d8ca))
* update documentation links in shell scripts ([e33d210](https://github.com/jinndi/SKeen/commit/e33d21033bb864691a8c7e7027072a727a6b6d5a))

## [5.5.1](https://github.com/jinndi/SKeen/compare/SKeen-v5.5.0...SKeen-v5.5.1) (2026-09-14)


### 🐛 Fix

* add trailing comma to api object in skeen_ru.sh ([86ed784](https://github.com/jinndi/SKeen/commit/86ed784d8332a84e0cc5d1fcfeab66b2d273ccc3))
* apply marks to specific protocols in proxy router mode ([c94d381](https://github.com/jinndi/SKeen/commit/c94d3814264698e02d0c818379943907de5a80fd))
* flush ip routes for both ipv4 and ipv6 during cleanup ([48642fe](https://github.com/jinndi/SKeen/commit/48642feca730c7601a92360f33a0e4eb01b5b0e2))


### 🧰 Chore

* add IPv6 disable instruction to warning message ([deea94d](https://github.com/jinndi/SKeen/commit/deea94d16e71d0a43b14e6f67b29dccaf36ed6b5))

## [5.5.0](https://github.com/jinndi/SKeen/compare/SKeen-v5.4.2...SKeen-v5.5.0) (2026-09-09)


### 🚀 Feat

* **cli:** implement `headers` command for subscription spoofing ([d1c1678](https://github.com/jinndi/SKeen/commit/d1c167899307a20df1a17dd8aad27cc7139e3bc9))

## [5.4.2](https://github.com/jinndi/SKeen/compare/SKeen-v5.4.1...SKeen-v5.4.2) (2026-09-08)


### 🐛 Fix

* improve sing-box version check for api command ([3b39d34](https://github.com/jinndi/SKeen/commit/3b39d34ba2ebb0622b5a0d2244d0f06b3c4fe715))
* **shell:** improve script robustness and shellcheck compliance ([17bac9a](https://github.com/jinndi/SKeen/commit/17bac9ad2bfea5572c8140f2af7fb0f8b245d95b))


### ⚙️ Config

* add telegramip rule set for proxy handling in configurations ([9e27b85](https://github.com/jinndi/SKeen/commit/9e27b857c7bf556f103eb9d4edd34fc29dca4a63))
* **beta:** update cache configuration with buffer size and increment cache ID ([4e85d37](https://github.com/jinndi/SKeen/commit/4e85d371ef5057b41dd45e7a772ea12824b0fcdd))

## [5.4.1](https://github.com/jinndi/SKeen/compare/SKeen-v5.4.0...SKeen-v5.4.1) (2026-09-03)


### 🐛 Fix

* **cli:** add tty check to sing-box api command ([4df028e](https://github.com/jinndi/SKeen/commit/4df028ed670df9ce44339790bca7a03252814166))

## [5.4.0](https://github.com/jinndi/SKeen/compare/SKeen-v5.3.2...SKeen-v5.4.0) (2026-09-02)


### 🚀 Feat

* **cli:** add sing-box API management command ([f0f916f](https://github.com/jinndi/SKeen/commit/f0f916f5a456d3ea08ee5a4cd1e93336156db5f1))

## [5.3.2](https://github.com/jinndi/SKeen/compare/SKeen-v5.3.1...SKeen-v5.3.2) (2026-09-01)


### 🐛 Fix

* correct cache file enabled check to compare against "1" ([b895958](https://github.com/jinndi/SKeen/commit/b895958bed76e76d76a8f868d1693a16519c9bb0))
* **deps:** simplify dependency installation and remove start-stop-daemon ([0ee94bf](https://github.com/jinndi/SKeen/commit/0ee94bf5c10dcca352889a5da074a2a7c03148e2))

## [5.3.1](https://github.com/jinndi/SKeen/compare/SKeen-v5.3.0...SKeen-v5.3.1) (2026-08-31)


### 🐛 Fix

* remove redundant chmod and clean up sing-box run version file ([b5aa7de](https://github.com/jinndi/SKeen/commit/b5aa7de1a091f9bdf20d9db7fe385a2388d8d3a1))


### 🧰 Chore

* **config:** update stable configuration templates following the release of sing-box v1.14 ([6a71dee](https://github.com/jinndi/SKeen/commit/6a71deea08fa3ea08733f687f10f86b797362645))

## [5.3.0](https://github.com/jinndi/SKeen/compare/SKeen-v5.2.2...SKeen-v5.3.0) (2026-08-30)


### 🚀 Feat

* add sing-box config directory merge support and split config option ([89b254f](https://github.com/jinndi/SKeen/commit/89b254f3b4479c441f352759e665aae7c5546f8e))


### ⚡ Perf

* slightly increase sing-box process priority to nice -3 ([d283f88](https://github.com/jinndi/SKeen/commit/d283f886f96dd2f9731f0796a3f0c7dc724e0bc9))

## [5.2.2](https://github.com/jinndi/SKeen/compare/SKeen-v5.2.1...SKeen-v5.2.2) (2026-08-29)


### 🐛 Fix

* correct cache removal message and bump version to 5.2.2 ([da9d668](https://github.com/jinndi/SKeen/commit/da9d66802d3011180aac2098e634809a558ea566))

## [5.2.1](https://github.com/jinndi/SKeen/compare/SKeen-v5.2.0...SKeen-v5.2.1) (2026-08-29)


### 🐛 Fix

* exclude non-OpkgTun interfaces from listing and simplify code ([2e83ccf](https://github.com/jinndi/SKeen/commit/2e83ccf16a623b8789345596427ef1b0c7a019f0))
* refactor firewall clean/apply logic and caller dispatch in skeen scripts ([1a0e29a](https://github.com/jinndi/SKeen/commit/1a0e29a3fbbb65e99b53cc921009689f4c0f4cda))
* use readonly constant for sing-box version cache path ([d1bf516](https://github.com/jinndi/SKeen/commit/d1bf516849a2379b77b37b60c04f7d27ab30f621))

## [5.2.0](https://github.com/jinndi/SKeen/compare/SKeen-v5.1.12...SKeen-v5.2.0) (2026-08-28)


### 🚀 Feat

* **config:** add beta install support and refactor config path resolution ([7d6a350](https://github.com/jinndi/SKeen/commit/7d6a3508452c7a298843e0233d3069a5280e0b53))


### 🛠 Refactor

* **config:** use get_skeen_config_path helper for config file resolution ([24bc3cb](https://github.com/jinndi/SKeen/commit/24bc3cb2d19ac42724ee790b66f73b5a96363487))

## [5.1.12](https://github.com/jinndi/SKeen/compare/SKeen-v5.1.11...SKeen-v5.1.12) (2026-08-27)


### 🛠 Refactor

* **update:** replace GitHub API release check with direct HTTP redirect ([af76d18](https://github.com/jinndi/SKeen/commit/af76d18c0451551b9e25316bf318c2eb67e0252b))

## [5.1.11](https://github.com/jinndi/SKeen/compare/SKeen-v5.1.10...SKeen-v5.1.11) (2026-08-27)


### 🛠 Refactor

* replace inline config creation with remote download from repository ([6a016c5](https://github.com/jinndi/SKeen/commit/6a016c52ec77e4f12183ca735590171dc5edb2c5))
* restructure sing-box config and variable naming ([7e79f0a](https://github.com/jinndi/SKeen/commit/7e79f0aba89218e5331b4d22dd08cd33e0c69e3a))


### 🧰 Chore

* **docs:** update READMEs to reflect single config.json path and restructure file layout ([b64a317](https://github.com/jinndi/SKeen/commit/b64a31796b28eaa905e53c8779ff9658831c269a))

## [5.1.10](https://github.com/jinndi/SKeen/compare/SKeen-v5.1.9...SKeen-v5.1.10) (2026-08-24)


### 🐛 Fix

* add resilient sing-box config formatting ([80dd014](https://github.com/jinndi/SKeen/commit/80dd014613c8c213779edb849ce6707e3f492eb5))

## [5.1.9](https://github.com/jinndi/SKeen/compare/SKeen-v5.1.8...SKeen-v5.1.9) (2026-08-24)


### 🐛 Fix

* bump skeen version and add config validation guard ([8a6bda0](https://github.com/jinndi/SKeen/commit/8a6bda093da3adace20f833327f50367769d0d29))

## [5.1.8](https://github.com/jinndi/SKeen/compare/SKeen-v5.1.7...SKeen-v5.1.8) (2026-08-17)


### 🐛 Fix

* **update:** correct process name validation and startup timing ([31dbb2a](https://github.com/jinndi/SKeen/commit/31dbb2a17453b7cf3f492a8b0fef1d9bc5b9204f))


### 🛠 Refactor

* **firewall:** [#201](https://github.com/jinndi/SKeen/issues/201) iptables rule logic for policy bypass ([1b36878](https://github.com/jinndi/SKeen/commit/1b368784ff6344e0663376a68dbd6ecc29e55aaa))

## [5.1.7](https://github.com/jinndi/SKeen/compare/SKeen-v5.1.6...SKeen-v5.1.7) (2026-08-16)


### 🐛 Fix

* improve version caching and correct Russian translations ([80f8bfb](https://github.com/jinndi/SKeen/commit/80f8bfbcc051e1e7d056fe4ddb5fda4ed0b9b709))

## [5.1.6](https://github.com/jinndi/SKeen/compare/SKeen-v5.1.5...SKeen-v5.1.6) (2026-08-16)


### 🐛 Fix

* [#198](https://github.com/jinndi/SKeen/issues/198) improve sing-box process management with PID file tracking ([7b11e0a](https://github.com/jinndi/SKeen/commit/7b11e0aad1d881c6a4b6399479cf7757167b4bcb))


### ⚡ Perf

* **ui:** optimize menu display and add version caching ([5d4b874](https://github.com/jinndi/SKeen/commit/5d4b874fb75a97e7c651ef1bb6cba6591b85faf4))

## [5.1.5](https://github.com/jinndi/SKeen/compare/SKeen-v5.1.4...SKeen-v5.1.5) (2026-08-14)


### ⚡ Perf

* **firewall:** remove use_conntrack option (always apply TCP connection) and simplify rules ([3676843](https://github.com/jinndi/SKeen/commit/36768434c6a4d87d10e4b88ea640244fb54930a9))

## [5.1.4](https://github.com/jinndi/SKeen/compare/SKeen-v5.1.3...SKeen-v5.1.4) (2026-08-13)


### 🐛 Fix

* **iptables:** correct mark matching and chain variable references ([1eccc15](https://github.com/jinndi/SKeen/commit/1eccc15ed38d8e160a60476e12c296ebc93608c2))


### 🛠 Refactor

* **script:** replace get_curl_proxy_options with run_curl wrapper ([d105729](https://github.com/jinndi/SKeen/commit/d105729a8bf8dcade670e7d5e9b0d8f98b88645c))

## [5.1.3](https://github.com/jinndi/SKeen/compare/SKeen-v5.1.2...SKeen-v5.1.3) (2026-08-13)


### 🎨 Style

* **cli:** update help text and command descriptions ([ac322ac](https://github.com/jinndi/SKeen/commit/ac322ac571bbffdef74f8db7787fcc2c3315bfbc))
* **menu:** extract add_line helper for menu display formatting ([7f6d439](https://github.com/jinndi/SKeen/commit/7f6d4391aaa7e55614bdd3a14105fbae5afa6db7))
* **scripts:** consolidate local variable declarations and add default parameter syntax ([cca36e9](https://github.com/jinndi/SKeen/commit/cca36e9006033f001d7854a79949beaae7b5526e))


### 🛠 Refactor

* extract service management into check_should_run function ([5a833e1](https://github.com/jinndi/SKeen/commit/5a833e1842e1fb626cbdbaca03d928143212d817))

## [5.1.2](https://github.com/jinndi/SKeen/compare/SKeen-v5.1.1...SKeen-v5.1.2) (2026-08-12)


### 🐛 Fix

* **routing:** correct routing table IDs and improve error handling ([322d347](https://github.com/jinndi/SKeen/commit/322d347ddcb26b8dc95d40f3f5706103c955b771))


### 🛠 Refactor

* **iptables:** simplify connection marking logic ([ca4dee6](https://github.com/jinndi/SKeen/commit/ca4dee659e0c074164a345b65536b428b6b7088b))

## [5.1.1](https://github.com/jinndi/SKeen/compare/SKeen-v5.1.0...SKeen-v5.1.1) (2026-08-11)


### 🛠 Refactor

* improve architecture detection logic ([cb83749](https://github.com/jinndi/SKeen/commit/cb83749f7160764ea180ef5873f897c2eb4677f6))

## [5.1.0](https://github.com/jinndi/SKeen/compare/SKeen-v5.0.4...SKeen-v5.1.0) (2026-08-11)


### 🚀 Feat

* **firewall:** remove intercept.port configuration option ([c473b67](https://github.com/jinndi/SKeen/commit/c473b67616bb24dc29d9645a81a17c96ba4e5f4e))

## [5.0.4](https://github.com/jinndi/SKeen/compare/SKeen-v5.0.3...SKeen-v5.0.4) (2026-08-05)


### 🧰 Chore

* **config:** Remove resolve timeout from DNS routing rule and add template-s-ui.json ([63e3559](https://github.com/jinndi/SKeen/commit/63e3559af9c521b87512d3991b1fb4e9a3fdd8dc))

## [5.0.3](https://github.com/jinndi/SKeen/compare/SKeen-v5.0.2...SKeen-v5.0.3) (2026-08-01)


### 🛠 Refactor

* **config:** simplify DNS rules v1.13 and configuration in example configs ([561bb30](https://github.com/jinndi/SKeen/commit/561bb30b89f407323ddac1c633e43a7c7a9713ec))


### 🧰 Chore

* **shell:** bump SKeen version to 5.0.3 and streamline config sync logic ([ec12e82](https://github.com/jinndi/SKeen/commit/ec12e82b8a19a62750d2beaca46cedab78e58ec6))

## [5.0.2](https://github.com/jinndi/SKeen/compare/SKeen-v5.0.1...SKeen-v5.0.2) (2026-07-24)


### 🐛 Fix

* unquote URL variables in curl download commands ([b77b75a](https://github.com/jinndi/SKeen/commit/b77b75adb9537f5d522b6d7b3d5edd3f9aa9bdc0))

## [5.0.1](https://github.com/jinndi/SKeen/compare/SKeen-v5.0.0...SKeen-v5.0.1) (2026-07-24)


### 🐛 Fix

* **install:** add curl resolve workaround for GitHub release assets ([d0ee10f](https://github.com/jinndi/SKeen/commit/d0ee10f8777e6809b6e8a76c1e50db88a4ef3c21))
* **install:** use GitHub releases Atom feed for beta version detection ([a1dc67c](https://github.com/jinndi/SKeen/commit/a1dc67cf31315b73c5a6052778f7b87c1b6809ce))
* **uninstall:** prompt before removing sing-box binary during uninstall ([b11dd6c](https://github.com/jinndi/SKeen/commit/b11dd6c429bc89820ac63ae1dd88acbef5d42003))


### 🛠 Refactor

* **cli:** consolidate update commands into configuration-based workflow ([99c058c](https://github.com/jinndi/SKeen/commit/99c058cba3fe5a31c463e1cb47b030d7b4d80ca2))


### 🧰 Chore

* **config:** change default log level from debug to trace ([15c9acb](https://github.com/jinndi/SKeen/commit/15c9acbee106bcac65959c6282d1756d57becfa3))
* **readme:** document update configuration options ([5e8d1e0](https://github.com/jinndi/SKeen/commit/5e8d1e0c3952938fd4af246743d13333329066d7))

## [5.0.0](https://github.com/jinndi/SKeen/compare/SKeen-v4.20.2...SKeen-v5.0.0) (2026-07-23)


### ⚠ BREAKING CHANGES

* **config:** Existing configuration files must be updated to use 'enabled' instead of 'enable' for all boolean flags.
* **firewall:** Existing configurations using policy.name are no longer supported. The policy.enable default changed from 1 to 0.

### 🚀 Feat

* **firewall:** replace policy-based routing with segment-based routing ([95ba0b7](https://github.com/jinndi/SKeen/commit/95ba0b7b5d6352fc56d0fcbef50086c262f7863b))


### 🛠 Refactor

* **config:** rename enable fields to enabled ([a6ce7ae](https://github.com/jinndi/SKeen/commit/a6ce7ae7794f119f8ed659fbf20df4527b09a399))
* **firewall:** replace rci ip/http call with iptables parsing for keendns port ([53287ea](https://github.com/jinndi/SKeen/commit/53287eae260eec9c2db6f5beb53f1afef77d5eb0))
* **firewall:** validate segment name format for policy routing ([46099be](https://github.com/jinndi/SKeen/commit/46099be7196e8010fa7d98e73d77715d5645ae76))
* **modules:** simplify xt_owner module loading logic ([ff8e407](https://github.com/jinndi/SKeen/commit/ff8e40777e865d444b6005e3b365e13f0caace61))
* **tun:** replace rci http calls with ndmc commands ([d952bc8](https://github.com/jinndi/SKeen/commit/d952bc87c6fb728caecd7fa0085a1bee667f1fb5))


### 🧰 Chore

* **docs:** update configuration examples and routing documentation ([cc37801](https://github.com/jinndi/SKeen/commit/cc378017c06d89943af3c43bad1a8baec64bfec8))

## [4.20.2](https://github.com/jinndi/SKeen/compare/SKeen-v4.20.1...SKeen-v4.20.2) (2026-07-12)


### 🐛 Fix

* check xt_owner module existence for firmware &lt; 5 ([46bd38d](https://github.com/jinndi/SKeen/commit/46bd38d2d9106fe6c89092686759dbbd603d1926))
* **tun:** fixed firmware version check for executing skeen tun &lt;cmd&gt; commands ([292a24b](https://github.com/jinndi/SKeen/commit/292a24bf3e896c450f76b4a01265d0a1f51f9cc0))

## [4.20.1](https://github.com/jinndi/SKeen/compare/SKeen-v4.20.0...SKeen-v4.20.1) (2026-07-10)


### ⚡ Perf

* refactor fakeip firewall list processing into a single awk pass ([f88efb2](https://github.com/jinndi/SKeen/commit/f88efb2ec628c41185189ffd9f69454f708e158e))


### 🧰 Chore

* **config:** update sing-box configuration template ([826c121](https://github.com/jinndi/SKeen/commit/826c1217047b424bb18e21cbc3754b032c0a12c9))

## [4.20.0](https://github.com/jinndi/SKeen/compare/SKeen-v4.19.0...SKeen-v4.20.0) (2026-07-08)


### 🚀 Feat

* add source client filtering for FakeIP interception ([02f0c17](https://github.com/jinndi/SKeen/commit/02f0c17f134ab2d32b9807b05d3ccf9db7cbc82b))


### ⚡ Perf

* optimize fakeip client list processing with awk ([be44269](https://github.com/jinndi/SKeen/commit/be44269a9c6d7755de6a8a2313d733d7118a7e00))

## [4.19.0](https://github.com/jinndi/SKeen/compare/SKeen-v4.18.0...SKeen-v4.19.0) (2026-07-07)


### 🚀 Feat

* **firewall:** add fakeip interception support ([cad2457](https://github.com/jinndi/SKeen/commit/cad245710d0022cb98ddd291d0d4dbeaac4bfb65))

## [4.18.0](https://github.com/jinndi/SKeen/compare/SKeen-v4.17.2...SKeen-v4.18.0) (2026-07-03)


### 🚀 Feat

* **config:** move script to RAM for firewall hooks ([76c77e3](https://github.com/jinndi/SKeen/commit/76c77e3be2026ee73c3cc455c84bb82729aa31cf))
* **config:** move SKeen config to RAM and sync on startup/change ([9f17984](https://github.com/jinndi/SKeen/commit/9f1798411de89c3f7fd59fbe6fcc79e0b4a3e35c))


### 🐛 Fix

* skeen check command termination logic ([7afccf0](https://github.com/jinndi/SKeen/commit/7afccf0c309f13f8b9c18832e9cfd39d9c8578ce))


### 🧰 Chore

* remove port 123 from default exclusion list ([178410e](https://github.com/jinndi/SKeen/commit/178410ee23510ba97ba23246bff450f3b86741ee))

## [4.17.2](https://github.com/jinndi/SKeen/compare/SKeen-v4.17.1...SKeen-v4.17.2) (2026-06-22)


### 🐛 Fix

* **en:** ensure port 443 is intercepted in firewall setup ([2a0e1bb](https://github.com/jinndi/SKeen/commit/2a0e1bb051dd4f5e51675314ac417bf5b45a4a3e))
* ensure port 443 is intercepted in firewall setup ([5ff0013](https://github.com/jinndi/SKeen/commit/5ff0013940f660d7de22e55d6cb7c0ff41c6251a))


### 🧰 Chore

* **config:** enable netfilter conntrack by default ([62505e8](https://github.com/jinndi/SKeen/commit/62505e8f897b275398ca29db0faf951ae89ee20b))

## [4.17.1](https://github.com/jinndi/SKeen/compare/SKeen-v4.17.0...SKeen-v4.17.1) (2026-06-11)


### 🧰 Chore

* **dns:** add local DNS server and rules for KeenDNS access ([c1a78d7](https://github.com/jinndi/SKeen/commit/c1a78d72ffce15dd3fe68576cfa0f778b06974b2))

## [4.17.0](https://github.com/jinndi/SKeen/compare/SKeen-v4.16.5...SKeen-v4.17.0) (2026-06-02)


### 🚀 Feat

* **core:** add beta command to install pre-release sing-box versions ([73d9975](https://github.com/jinndi/SKeen/commit/73d99752bc0a319af794ab6923a099a29eb35c49))

## [4.16.5](https://github.com/jinndi/SKeen/compare/SKeen-v4.16.4...SKeen-v4.16.5) (2026-05-24)


### 🐛 Fix

* **sync:** validate sync_url and address format in sync command ([4ae362e](https://github.com/jinndi/SKeen/commit/4ae362e5a9f940bea70872c6b1bf2db9c6fc3a82))

## [4.16.4](https://github.com/jinndi/SKeen/compare/SKeen-v4.16.3...SKeen-v4.16.4) (2026-05-18)


### 🐛 Fix

* **iptables:** Fix iptables sub-chains reset when `use_conntrack` is enabled + update iptables chain handling to use -w flag and new helper functions ([bcec90e](https://github.com/jinndi/SKeen/commit/bcec90ea6f530f6f9b7deb19afaeda3706f776d3))

## [4.16.3](https://github.com/jinndi/SKeen/compare/SKeen-v4.16.2...SKeen-v4.16.3) (2026-05-18)


### 🐛 Fix

* update iptables commands for chain existence checks ([ea0582d](https://github.com/jinndi/SKeen/commit/ea0582d84d5b8cb78255befbbcfd7b74eda67296))

## [4.16.2](https://github.com/jinndi/SKeen/compare/SKeen-v4.16.1...SKeen-v4.16.2) (2026-05-17)


### 🐛 Fix

* enhance DNS interception condition in add_skeen_rules ([0238ef3](https://github.com/jinndi/SKeen/commit/0238ef38a2ff7b37eaf01463a7beea9acf27003d))
* update SKeen version to 4.16.2 and adjust rule addition in add_skeen_rules ([8f998ba](https://github.com/jinndi/SKeen/commit/8f998bad5260ad6ac1cbfde9b207c65aacb6f7ac))

## [4.16.1](https://github.com/jinndi/SKeen/compare/SKeen-v4.16.0...SKeen-v4.16.1) (2026-05-17)


### 🐛 Fix

* always apply DNS_PRE chain in add_skeen_rules + reduce clean_chain duplication & tighten fw tests ([2e94edf](https://github.com/jinndi/SKeen/commit/2e94edf6a6ede404cecb038e869356afe10df7c6))

## [4.16.0](https://github.com/jinndi/SKeen/compare/SKeen-v4.15.0...SKeen-v4.16.0) (2026-05-17)


### 🚀 Feat

* **core:** refactor add_skeen_rules() to use sub-chains with connmark enable ([d67fc17](https://github.com/jinndi/SKeen/commit/d67fc1796aa4464434818aa77621e38729a92840))


### 🧰 Chore

* cleanup chains & fw test patterns ([c4cbe7c](https://github.com/jinndi/SKeen/commit/c4cbe7c07c89583e6edb37c968553cd116076825))

## [4.15.0](https://github.com/jinndi/SKeen/compare/SKeen-v4.14.0...SKeen-v4.15.0) (2026-05-15)


### 🚀 Feat

* **core:** add configurable sing-box binary and refactor config loading ([13ce21f](https://github.com/jinndi/SKeen/commit/13ce21f325885ed883bafb8b318b2ca8084eba02))


### 🧰 Chore

* **examples:** update sing-box configs and generated templates ([786b630](https://github.com/jinndi/SKeen/commit/786b630ad9d4e4a0a43139864be51aae0f09f643))

## [4.14.0](https://github.com/jinndi/SKeen/compare/SKeen-v4.13.0...SKeen-v4.14.0) (2026-05-13)


### 🚀 Feat

* **firewall:** add configurable conntrack marking feature ([61e078f](https://github.com/jinndi/SKeen/commit/61e078f580de3c2d9f3698a9036d517ca4a654f4))
* migrate from ndmc to full RCI API for router communication (refactor `tun` commans + Available via Web CLI) ([92b3c38](https://github.com/jinndi/SKeen/commit/92b3c38b868661a36218f652036f7fce8241f2eb))
* **tproxy:** add socket-based traffic diversion with dedicated chain ([e8aa094](https://github.com/jinndi/SKeen/commit/e8aa094611103692586882afca989acf81ce43d8))


### 🛠 Refactor

* **scripts:** make configuration variables readonly for immutability ([3455ff9](https://github.com/jinndi/SKeen/commit/3455ff9089e6b45331d0a6bcfe31cf96cc1a0705))


### ⚡ Perf

* **firewall:** optimize with directional filtering and connection marking ([8fefd39](https://github.com/jinndi/SKeen/commit/8fefd39a22d1da25e415dfd89e5853a1556769b2))


### 🧰 Chore

* **test:** remove CONNMARK validation from chain tests ([a7ec9ed](https://github.com/jinndi/SKeen/commit/a7ec9edceb9a8b63b5b073bb7c8887369b384029))

## [4.13.0](https://github.com/jinndi/SKeen/compare/SKeen-v4.12.4...SKeen-v4.13.0) (2026-05-12)


### 🚀 Feat

* add KeenDNS local access support for TProxy mode ([79ee414](https://github.com/jinndi/SKeen/commit/79ee4141417b947969bce7244eadadb9f04a7076))


### 🧰 Chore

* **test:** add KeenDNS accept rule verification in mangle INPUT chain ([8599100](https://github.com/jinndi/SKeen/commit/859910039c80d3890bef40d406cd3f9bce5c5d7a))

## [4.12.4](https://github.com/jinndi/SKeen/compare/SKeen-v4.12.3...SKeen-v4.12.4) (2026-05-11)


### 🐛 Fix

* **update:** correct typo in latest_version variable references ([41badf9](https://github.com/jinndi/SKeen/commit/41badf973ff8cf5eb87e1bac42a937de597a0ffb))
* **update:** streamline update logic for service proxy handling ([afec1e1](https://github.com/jinndi/SKeen/commit/afec1e161597ac4a8dc3068b059a7c7e4aa3d242))


### 🧰 Chore

* **test:** add DNS handling in mangle chain for OUTPUT chain ([d2a8066](https://github.com/jinndi/SKeen/commit/d2a8066d00b6927a7c5b1cb856881c83d53818bc))

## [4.12.3](https://github.com/jinndi/SKeen/compare/SKeen-v4.12.2...SKeen-v4.12.3) (2026-05-10)


### 🐛 Fix

* **config:** remove trailing comma from network check array [#163](https://github.com/jinndi/SKeen/issues/163) ([e8c1d33](https://github.com/jinndi/SKeen/commit/e8c1d33077ee89dba35e6bb3de4acba685eecd4a))
* **firewall:** handle multiple WAN IPs in exclusion sets ([97b5777](https://github.com/jinndi/SKeen/commit/97b577741917f94177f2ceaad28a443d3e6440b9))

## [4.12.2](https://github.com/jinndi/SKeen/compare/SKeen-v4.12.1...SKeen-v4.12.2) (2026-05-08)


### 🐛 Fix

* **firewall:** correct DNS TProxy marking logic (OUTPUT chain) and refactor iptables rules ([27de934](https://github.com/jinndi/SKeen/commit/27de934e417f9183f2a593a4d2d4694a1343c6a1))

## [4.12.1](https://github.com/jinndi/SKeen/compare/SKeen-v4.12.0...SKeen-v4.12.1) (2026-05-07)


### 🐛 Fix

* **en:** add ip_set_bitmap_port module to loading_modules function ([32ae011](https://github.com/jinndi/SKeen/commit/32ae011bdc7f3d3205b6002391aae5a858e31426))

## [4.12.0](https://github.com/jinndi/SKeen/compare/SKeen-v4.11.5...SKeen-v4.12.0) (2026-05-07)


### 🚀 Feat

* **install:** add mirror support for installation ([ec763c2](https://github.com/jinndi/SKeen/commit/ec763c28098a2b131c033481a86834a6c452856d))


### 🤖 CI/CD

* add mirror-sb workflow for static branch synchronization ([df9bb8e](https://github.com/jinndi/SKeen/commit/df9bb8e46b3d6de2fda6cf1a07619a8a2bec3766))
* **mirror-sb:** filter OpenWrt packages by target architecture ([df1dab9](https://github.com/jinndi/SKeen/commit/df1dab9d3e0653d980bf90bdcfb4ac1ef2e6b939))
* **sync-static-branch:** preserve .git and sing-box directories during cleanup ([874bae7](https://github.com/jinndi/SKeen/commit/874bae7aaf318d2469c5481fe89abe42fb3ccb95))
* **sync-static-branch:** prevent README.md deletion during static branch sync ([243e85f](https://github.com/jinndi/SKeen/commit/243e85f4c4e0f7332ba6e820378bfab2efc0e555))
* update checkout action to v4 and add sync-static-branch workflow ([eb8ffca](https://github.com/jinndi/SKeen/commit/eb8ffca6343bf279d8409466fbb028215bd948b3))

## [4.11.5](https://github.com/jinndi/SKeen/compare/SKeen-v4.11.4...SKeen-v4.11.5) (2026-05-06)


### 🛠 Refactor

* **network:** optimize network stack and conntrack limits (if enable network.tuning) ([3a57427](https://github.com/jinndi/SKeen/commit/3a57427b94d980db7645163ac09647fc4faa8824))

## [4.11.4](https://github.com/jinndi/SKeen/compare/SKeen-v4.11.3...SKeen-v4.11.4) (2026-05-04)


### 🐛 Fix

* **update:** streamline update logic for SKeen script ([dd5ab0e](https://github.com/jinndi/SKeen/commit/dd5ab0ecf86a6a1c898a323e2dc08e04a55e3923))

## [4.11.3](https://github.com/jinndi/SKeen/compare/SKeen-v4.11.2...SKeen-v4.11.3) (2026-05-04)


### 🐛 Fix

* **update:** correct version variable scope and naming consistency ([d2c5cdc](https://github.com/jinndi/SKeen/commit/d2c5cdc27048a3c678e5e4eb4214cd148148ee1b))

## [4.11.2](https://github.com/jinndi/SKeen/compare/SKeen-v4.11.1...SKeen-v4.11.2) (2026-05-03)


### 🐛 Fix

* **firewall:** improve DNS mode handling and iptables rule management ([aa4f19c](https://github.com/jinndi/SKeen/commit/aa4f19cc0c0b916c1ba9221a24bd4a48c2ae0eab))

## [4.11.1](https://github.com/jinndi/SKeen/compare/SKeen-v4.11.0...SKeen-v4.11.1) (2026-05-03)


### 🐛 Fix

* **redirect_dns:** add conditional DNS acceptance rule based on SKEEN_REDIRECT_DNS_ENABLE flag ([bb985f1](https://github.com/jinndi/SKeen/commit/bb985f1495332e197e70523aaa46a34104c6ec85))
* **update:** extend service control logic to include FIREWALL_PROXY_ROUTER flag ([fcb7a36](https://github.com/jinndi/SKeen/commit/fcb7a3606b9eac73af702a554b62bed6c609cb64))


### 🛠 Refactor

* **firewall:** extract chain existence check into reusable function ([d240820](https://github.com/jinndi/SKeen/commit/d240820cf9b3114a09b1abbeb197af6828786b29))
* **firewall:** separate protocol parameter in DNS redirect rules ([74de9d2](https://github.com/jinndi/SKeen/commit/74de9d26c7d8f5cd25db4487dee534542881fff6))

## [4.11.0](https://github.com/jinndi/SKeen/compare/SKeen-v4.10.0...SKeen-v4.11.0) (2026-05-02)


### 🚀 Feat

* **firewall:** implement protocol-aware rule generation ([91b16a1](https://github.com/jinndi/SKeen/commit/91b16a15800591e351299f65c7c62bfee985240d))
* **firewall:** use ipset for port lists ([1f4bde6](https://github.com/jinndi/SKeen/commit/1f4bde6894e3c3f4c479c214fadcd66511ca1c33))


### 🐛 Fix

* **firewall:** apply connmark rules unconditionally in PREROUTING chain ([91318a7](https://github.com/jinndi/SKeen/commit/91318a747a2f0fec6e9d7e8e7af1eeef2d12ee5a))
* **firewall:** apply socket MARK and ACCEPT rules only for TCP in SKEEN_TPROXY_NETWORK ([271367a](https://github.com/jinndi/SKeen/commit/271367a0e2e3c592d7560d196457a6bf953f564f))
* **firewall:** ensure TABLE_MARK filter only applies with active mark policy ([54f9c44](https://github.com/jinndi/SKeen/commit/54f9c44e26ee4577644e13c28201d25a3822f8d0))
* **firewall:** improve cleanup reliability with comment-based rule removal ([ebdecd9](https://github.com/jinndi/SKeen/commit/ebdecd9959c7d21ad13dad792a4ab19c788b06d0))
* **firewall:** use connmark instead of mark in PREROUTING router rule ([904d018](https://github.com/jinndi/SKeen/commit/904d0182d51be95746195fc1d16ea36119652444))


### 🛠 Refactor

* **firewall:** move mark and gid filters inside chains ([03e6f92](https://github.com/jinndi/SKeen/commit/03e6f9268513880e0f9d4c5f7f03947ae97d6ee5))
* **firewall:** simplify chain cleanup using rule command output ([8833333](https://github.com/jinndi/SKeen/commit/8833333705af1be19886eab9087ad5855c5eb3b8))


### 🧰 Chore

* **config:** update default excluded ports format and values ([b050b7a](https://github.com/jinndi/SKeen/commit/b050b7a95779fe96cd9be271955d5caf0956a718))
* **firewall:** add ACCEPT rule for marked TPROXY traffic in mangle table ([7bc8ea8](https://github.com/jinndi/SKeen/commit/7bc8ea80e4f06c0756e37b3a290ad8469dc7f308))

## [4.10.0](https://github.com/jinndi/SKeen/compare/SKeen-v4.9.0...SKeen-v4.10.0) (2026-05-01)


### 🚀 Feat

* **firewall:** add proxy router option ([0d145a5](https://github.com/jinndi/SKeen/commit/0d145a5e51550fac9bf77aa29ea843aa0981086d))


### 🐛 Fix

* **firewall:** extend route rule bypass for tun and none modes ([3324b43](https://github.com/jinndi/SKeen/commit/3324b43a9007b741f7ad92d70c6ec456ea152d61)), closes [#151](https://github.com/jinndi/SKeen/issues/151)
* **firewall:** skip route rule set when firewall mode is redirect ([0dc1f6e](https://github.com/jinndi/SKeen/commit/0dc1f6e19b7e30e15a988bef77d932d5603cc616))


### 🛠 Refactor

* **firewall:** consolidate port rule logic with unified dispatch system ([466aabe](https://github.com/jinndi/SKeen/commit/466aabe5b16dbf393ce5ed1c4a22b568cb7d768e))
* simplify chain rule logic with case-based dispatch ([e31060e](https://github.com/jinndi/SKeen/commit/e31060e6c718c320c058bfdcf09f34d4807185ba))

## [4.9.0](https://github.com/jinndi/SKeen/compare/SKeen-v4.8.4...SKeen-v4.9.0) (2026-04-30)


### 🚀 Feat

* **firewall:** add DNS redirect configuration and rule management ([5802050](https://github.com/jinndi/SKeen/commit/5802050c097da7c91306eb83692778011cbf5cee))


### 🐛 Fix

* **tproxy:** correct protocol selection logic for prerouting rules ([2a9fc31](https://github.com/jinndi/SKeen/commit/2a9fc315e5c86d39c793e4981c46e1417d24f6be))


### 🛠 Refactor

* **kernel:** optimize module loading and owner module detection ([11041b9](https://github.com/jinndi/SKeen/commit/11041b9ba69655c6fa69a09e5eecb7a41136b944))
* **tproxy:** restructure transparent proxy rule generation logic ([314ec63](https://github.com/jinndi/SKeen/commit/314ec63468fd9def616c8da7646ba70e91514983))


### 🧰 Chore

* **firewall:** remove unused case option from firewall preparation ([4ce8404](https://github.com/jinndi/SKeen/commit/4ce84049310cc5a2ea598f388bb776aa9d33728a))

## [4.8.4](https://github.com/jinndi/SKeen/compare/SKeen-v4.8.3...SKeen-v4.8.4) (2026-04-29)


### 🛠 Refactor

* **menu:** restructure conditional logic for firewall status display ([b063699](https://github.com/jinndi/SKeen/commit/b0636999044a8192a71b80688aee9941665e5fef))


### 📦 Deps

* replace ip with ip-full package for enhanced network functionality ([f4ecfc1](https://github.com/jinndi/SKeen/commit/f4ecfc10673bc8f7e835f3d9b824852dd9cb50ea))

## [4.8.3](https://github.com/jinndi/SKeen/compare/SKeen-v4.8.2...SKeen-v4.8.3) (2026-04-29)


### 🐛 Fix

* **iptables:** improve IPv6 detection logic for global addresses ([a53a774](https://github.com/jinndi/SKeen/commit/a53a774f11243822b1116496806e44c75b90c34d))


### 🎨 Style

* **i18n:** enhance test logging with iptables binary context ([1cc0be1](https://github.com/jinndi/SKeen/commit/1cc0be155aee85c34ac1176cc0f738dd0b143d3a))


### 🛠 Refactor

* **cli:** enhance network interface display with comprehensive system metrics (`iface` command) ([d7e2bc7](https://github.com/jinndi/SKeen/commit/d7e2bc7c4b81009fb56bd11d39d63f5656607740))

## [4.8.2](https://github.com/jinndi/SKeen/compare/SKeen-v4.8.1...SKeen-v4.8.2) (2026-04-28)


### 🐛 Fix

* **iptables:** improve IPv6 detection logic ([1f84b40](https://github.com/jinndi/SKeen/commit/1f84b403ddc3fda04b03108d074ed5dbd756601f))

## [4.8.1](https://github.com/jinndi/SKeen/compare/SKeen-v4.8.0...SKeen-v4.8.1) (2026-04-28)


### ⚡ Perf

* **tun:** configure txqueuelen for opkgtun devices ([534bdcf](https://github.com/jinndi/SKeen/commit/534bdcf4fef4ac1687c8a62fce12a7ab5647f631))


### 🧰 Chore

* **cli:** add iface command to display network interface table ([4abb671](https://github.com/jinndi/SKeen/commit/4abb6710d5a888f253e38a21940b1d80e4e45d4f))

## [4.8.0](https://github.com/jinndi/SKeen/compare/SKeen-v4.7.5...SKeen-v4.8.0) (2026-04-28)


### 🚀 Feat

* **firewall:** implement tun chain and rules management ([d49d2eb](https://github.com/jinndi/SKeen/commit/d49d2eb6192b3a68395c6ea69079869c0c921eb6))
* **test:** restructure test logic for tun mode support and fix port exclusion check ([c125d6c](https://github.com/jinndi/SKeen/commit/c125d6c76f498d83e09387fa6793758048329e7b))


### 🎨 Style

* **menu:** add tun interface status display to menu output ([2e22a05](https://github.com/jinndi/SKeen/commit/2e22a057075d2befd2bc44f363749cb7e05e577d))
* **menu:** export and display SKEEN_POLICY_NAME consistently ([10ee81c](https://github.com/jinndi/SKeen/commit/10ee81cd37b1f4d036408f7795306ff855122400))

## [4.7.5](https://github.com/jinndi/SKeen/compare/SKeen-v4.7.4...SKeen-v4.7.5) (2026-04-27)


### 🧰 Chore

* v4.7.4 update supplement ([851df68](https://github.com/jinndi/SKeen/commit/851df68f97cf39d0dddee14f0303fb336434c474))

## [4.7.4](https://github.com/jinndi/SKeen/compare/SKeen-v4.7.3...SKeen-v4.7.4) (2026-04-27)


### 🐛 Fix

* **tun:** implement iptables NAT masquerade and cleanup for tunnel interfaces ([98d2ce4](https://github.com/jinndi/SKeen/commit/98d2ce449a789589cbfcd2c13f071659562cf5c1))


### 🛠 Refactor

* **route:** simplify route rule logic and improve default route validation ([ec3a4c1](https://github.com/jinndi/SKeen/commit/ec3a4c1d6e02b9a4a8a0298631103f0c961c9c83))

## [4.7.3](https://github.com/jinndi/SKeen/compare/SKeen-v4.7.2...SKeen-v4.7.3) (2026-04-27)


### 🐛 Fix

* **tun:** disable auto_route and improve route table validation logic ([6f3bcb4](https://github.com/jinndi/SKeen/commit/6f3bcb4e3aaf0a0a901cb0c17e935d487de6af36))

## [4.7.2](https://github.com/jinndi/SKeen/compare/SKeen-v4.7.1...SKeen-v4.7.2) (2026-04-26)


### 🐛 Fix

* improve group file handling in get_free_gid function ([a3ac434](https://github.com/jinndi/SKeen/commit/a3ac4346ba997668f71a19daf8e0ef97841ace75))
* **policy:** synchronize policy mark extraction using parallel file descriptors ([0d0bbc6](https://github.com/jinndi/SKeen/commit/0d0bbc61a5821ef99e55cef729fce75978be6df3))
* **tun:** update TUN configuration comments and streamline OpkgTun ID generation ([04b55e2](https://github.com/jinndi/SKeen/commit/04b55e20a9d47078676fc9ee48577ed8002e86a8))


### ⚡ Perf

* **policy:** optimize mark retrieval with printf and conditional returns ([a54211d](https://github.com/jinndi/SKeen/commit/a54211ded27bb523fe0f2098368a4d6dc8ffda6f))

## [4.7.1](https://github.com/jinndi/SKeen/compare/SKeen-v4.7.0...SKeen-v4.7.1) (2026-04-24)


### 🧰 Chore

* add disk space validation for install, update, and backup operations ([1e8009b](https://github.com/jinndi/SKeen/commit/1e8009b48ef9c2f1492bb0f778c46b9a11f99157))

## [4.7.0](https://github.com/jinndi/SKeen/compare/SKeen-v4.6.4...SKeen-v4.7.0) (2026-04-24)


### 🚀 Feat

* **cli:** add clean cache command to clear sing-box cache file ([3bda72f](https://github.com/jinndi/SKeen/commit/3bda72f47abe0bd4d9f9a551c6d7bd03f83d3fd1))
* update rci function to support POST ([f87b2f7](https://github.com/jinndi/SKeen/commit/f87b2f72a37d17aeca3a6e52fdbd41cd64ca7ca2))

## [4.6.4](https://github.com/jinndi/SKeen/compare/SKeen-v4.6.3...SKeen-v4.6.4) (2026-04-20)


### 🐛 Fix

* **cli:** improve config creation logic with force option and better messaging ([9dfc35d](https://github.com/jinndi/SKeen/commit/9dfc35d8a0bb0daf9bff49a4372c0319c1c897c7))

## [4.6.3](https://github.com/jinndi/SKeen/compare/SKeen-v4.6.2...SKeen-v4.6.3) (2026-04-20)


### 🧰 Chore

* **cli:** improve output formatting ([ec17022](https://github.com/jinndi/SKeen/commit/ec17022f0c02e2424100b65cb47c156737eddd5e))

## [4.6.2](https://github.com/jinndi/SKeen/compare/SKeen-v4.6.1...SKeen-v4.6.2) (2026-04-20)


### 🐛 Fix

* conditionally create config based on `sing_config` (update core) ([c996717](https://github.com/jinndi/SKeen/commit/c99671719537705ce921f5a292d57e62d6646a1f))
* download sing-box ([8e76eca](https://github.com/jinndi/SKeen/commit/8e76eca57ba8b5055cd48c8cd9e5b425eeb4cd6b))

## [4.6.1](https://github.com/jinndi/SKeen/compare/SKeen-v4.6.0...SKeen-v4.6.1) (2026-04-19)


### 🐛 Fix

* improve messaging ([d78c905](https://github.com/jinndi/SKeen/commit/d78c905b694863d9947a3d0f5984ecc77d8eb8df))

## [4.6.0](https://github.com/jinndi/SKeen/compare/SKeen-v4.5.6...SKeen-v4.6.0) (2026-04-19)


### 🚀 Feat

* **install:** separate installation scripts by language ([6f4f8e9](https://github.com/jinndi/SKeen/commit/6f4f8e98c05a51ffc1b80edd552d370feefbbeed))


### 🧰 Chore

* improve DNS rule handling in hybrid and tproxy modes ([1b5d41a](https://github.com/jinndi/SKeen/commit/1b5d41aa29aa2940decf599e376544f2b4ff7f14))

## [4.5.6](https://github.com/jinndi/SKeen/compare/SKeen-v4.5.5...SKeen-v4.5.6) (2026-04-18)


### ⚡ Perf

* add explicit rules for DNS traffic in hybrid and tproxy modes ([6086fcd](https://github.com/jinndi/SKeen/commit/6086fcde2bcd67fd8e74e0f7b8dff73195faba8b))

## [4.5.5](https://github.com/jinndi/SKeen/compare/SKeen-v4.5.4...SKeen-v4.5.5) (2026-04-18)


### 🐛 Fix

* **tproxy:** apply socket match only for TCP, drop UDP socket lookup ([ede731b](https://github.com/jinndi/SKeen/commit/ede731b92de26fa4559052fda7198b447d034413))


### ⚡ Perf

* update tproxy rules and kernel modules (socket) ([a811cc1](https://github.com/jinndi/SKeen/commit/a811cc1c2b57dafa712c38d61f6442eac826a6d9))

## [4.5.4](https://github.com/jinndi/SKeen/compare/SKeen-v4.5.3...SKeen-v4.5.4) (2026-04-18)


### ⚡ Perf

* improve script robustness and shell efficiency ([c7a7d2f](https://github.com/jinndi/SKeen/commit/c7a7d2f599471ffa4f9f32246860befaa2156c53))
* simplify is_tty implementation ([17559f2](https://github.com/jinndi/SKeen/commit/17559f2fc712ff621e2af47fd771fc1e93154cb5))

## [4.5.3](https://github.com/jinndi/SKeen/compare/SKeen-v4.5.2...SKeen-v4.5.3) (2026-04-18)


### 🧰 Chore

* update service stop logic ([65ba0b7](https://github.com/jinndi/SKeen/commit/65ba0b7cfbcd4ffd57f453ba70928bd0a8d345e2))

## [4.5.2](https://github.com/jinndi/SKeen/compare/SKeen-v4.5.1...SKeen-v4.5.2) (2026-04-18)


### 🐛 Fix

* restore WEB CLI functionality ([8105409](https://github.com/jinndi/SKeen/commit/8105409184977d8001984896d6e134f52b6dc38e))


### 🛠 Refactor

* optimize curl proxy handling and script structure ([61f8fc2](https://github.com/jinndi/SKeen/commit/61f8fc28380c4af154bad6adb2e8bfcd7a7ed980))

## [4.5.1](https://github.com/jinndi/SKeen/compare/SKeen-v4.5.0...SKeen-v4.5.1) (2026-04-17)


### 🐛 Fix

* **iptables:** correct include/exclude ports handling from skeen.json ([9a608c2](https://github.com/jinndi/SKeen/commit/9a608c244c834e9b93ae3ea9cf8d3e6def912af0))


### 🧰 Chore

* Fixes and improvements ([ed21f41](https://github.com/jinndi/SKeen/commit/ed21f41e7c49faa3ccb9bd14335beca725c7aebb))

## [4.5.0](https://github.com/jinndi/SKeen/compare/SKeen-v4.4.7...SKeen-v4.5.0) (2026-04-17)


### 🚀 Feat

* simplify configuration (Remove the "firewall-only" ) ([84ef57b](https://github.com/jinndi/SKeen/commit/84ef57b5d27457bfaeb0f405dbbc12ee74e43f1c))

## [4.4.7](https://github.com/jinndi/SKeen/compare/SKeen-v4.4.6...SKeen-v4.4.7) (2026-04-15)


### 🧰 Chore

* **config:** add mobile example and update configs ([eb97d18](https://github.com/jinndi/SKeen/commit/eb97d18631f032e2613deaaa31dbaf8ab6a98967))

## [4.4.6](https://github.com/jinndi/SKeen/compare/SKeen-v4.4.5...SKeen-v4.4.6) (2026-04-09)


### 🐛 Fix

* **network:** keep IPv6 enabled on t2s* interfaces when disabling global IPv6 ([ae52adc](https://github.com/jinndi/SKeen/commit/ae52adc12f2b7e55bb586485377555eae8094b88))


### 🧰 Chore

* **help:** update command table formatting and help output ([db9b5b0](https://github.com/jinndi/SKeen/commit/db9b5b0451ae583af6d899bd20dabc9834e92692))

## [4.4.5](https://github.com/jinndi/SKeen/compare/SKeen-v4.4.4...SKeen-v4.4.5) (2026-04-09)


### 🐛 Fix

* add check_tty to update routine ([ecbbb20](https://github.com/jinndi/SKeen/commit/ecbbb2031d4c4f6c6adae536251c1a609396939d))
* update command table and add firewall-only checks ([cdcd19b](https://github.com/jinndi/SKeen/commit/cdcd19bb52ed9dd5d5e05da3e7746251aba29cd5))

## [4.4.4](https://github.com/jinndi/SKeen/compare/SKeen-v4.4.3...SKeen-v4.4.4) (2026-04-08)


### 🧰 Chore

* **example:** update config with dns hosts and logical routing rules ([9ec0b76](https://github.com/jinndi/SKeen/commit/9ec0b761f77b3483d33f025a2131b6bf48edefe4))

## [4.4.3](https://github.com/jinndi/SKeen/compare/SKeen-v4.4.2...SKeen-v4.4.3) (2026-04-07)


### 🧰 Chore

* add optional `sync_url` for `sing_config` remote sync ([d798a11](https://github.com/jinndi/SKeen/commit/d798a1173b4b2abd869701f7db60d95a91df7d4e))
* Added `user` and `pass` fields to `service_proxy` for proxy auth, updated ([0326680](https://github.com/jinndi/SKeen/commit/0326680b2c5325f1773fc2d1d65eaed752290b19))

## [4.4.2](https://github.com/jinndi/SKeen/compare/SKeen-v4.4.1...SKeen-v4.4.2) (2026-04-06)


### 🛠 Refactor

* refactor module loader ([3a56460](https://github.com/jinndi/SKeen/commit/3a564608387762a1d63140669b9614b13df848a4))
* simplify config sync path handling ([f4245e7](https://github.com/jinndi/SKeen/commit/f4245e7ab30ad1c2572e04707c319f6f228ad648))


### ↩️ Revert

* remove lock file handling ([8d5b555](https://github.com/jinndi/SKeen/commit/8d5b555c76a3c36929e7aa449a0482ff67b8eae1))

## [4.4.1](https://github.com/jinndi/SKeen/compare/SKeen-v4.4.0...SKeen-v4.4.1) (2026-04-06)


### 🐛 Fix

* avoid duplicate netfilter runs via lock file ([09b9e96](https://github.com/jinndi/SKeen/commit/09b9e96ed048ed1da8afc0b79410559d6e96c252))
* previously referenced the literal string “CONFIG_DIR” instead of the $CONFIG_DIR variable ([ee0fcf8](https://github.com/jinndi/SKeen/commit/ee0fcf8fe4d4e6f6be5d7f66a205a12d3fa31eef))

## [4.4.0](https://github.com/jinndi/SKeen/compare/SKeen-v4.3.2...SKeen-v4.4.0) (2026-04-03)


### 🚀 Feat

* add support for a local proxy for update and sync commands ([5f05adf](https://github.com/jinndi/SKeen/commit/5f05adf9c596a660c1fab52170a565a9062db65c))


### ⚡ Perf

* optimize opkg list execution in install_dependencies ([b63caa1](https://github.com/jinndi/SKeen/commit/b63caa1b4450cc492edef7a84e717338f89219d7))

## [4.3.2](https://github.com/jinndi/SKeen/compare/SKeen-v4.3.1...SKeen-v4.3.2) (2026-04-02)


### 🐛 Fix

* detection of firewall mode and the presence of DNS settings when the `sing_config.enable` option is enabled ([9923b2f](https://github.com/jinndi/SKeen/commit/9923b2f02da6815f7d8824296e5f49defefc87d3))

## [4.3.1](https://github.com/jinndi/SKeen/compare/SKeen-v4.3.0...SKeen-v4.3.1) (2026-04-02)


### 🐛 Fix

* function to get the version during an update (update command) could receive unnecessary text when the request failed ([9214a10](https://github.com/jinndi/SKeen/commit/9214a1062445f8431f74e0a7de21e2244f48048c))
* increase sing-box download timeout from 90 to 720 seconds ([067c7ca](https://github.com/jinndi/SKeen/commit/067c7caec7a6845521782b6d349f090af5345837))
* reset and restore config and update default sing-box configuration ([46b12e6](https://github.com/jinndi/SKeen/commit/46b12e692160bbf69a672cf6e88403a725113e06))

## [4.3.0](https://github.com/jinndi/SKeen/compare/SKeen-v4.2.1...SKeen-v4.3.0) (2026-04-02)


### 🚀 Feat

* add process uptime tracking to status output ([ee9575d](https://github.com/jinndi/SKeen/commit/ee9575d8fae976eb37dd77f29fc0c14d0352a0a0))
* **backup:** add support for passing archive name as parameter to restore command ([500eda1](https://github.com/jinndi/SKeen/commit/500eda1fcd1a43013d5f355dec5c8d0428f39839))
* **sync:** add configuration synchronization command and update documentation ([6640744](https://github.com/jinndi/SKeen/commit/6640744790ca5b9c0a762fa2a627bdcd1d1049de))


### 🛠 Refactor

* optimize terminal detection and logging functions ([4fc82de](https://github.com/jinndi/SKeen/commit/4fc82ded02c59f183f83f9e2f00fe6d01b39fb8e))
* RCI functionality policy mark retrieval ([e80da73](https://github.com/jinndi/SKeen/commit/e80da73578cc6f3aca8f1bc8c30f182f04ba4024))

## [4.2.1](https://github.com/jinndi/SKeen/compare/SKeen-v4.2.0...SKeen-v4.2.1) (2026-04-01)


### 🐛 Fix

* add setting of SINGBOX_ARGS during reload when the sing_config.enable parameter is enabled ([7f4276e](https://github.com/jinndi/SKeen/commit/7f4276e2675b758bc5a7b45ad4cfe8a8758919dd))


### 🧰 Chore

* add file descriptors count to status output ([9c8d1c7](https://github.com/jinndi/SKeen/commit/9c8d1c7d1859523a8e24d662e38166b2be8622aa))

## [4.2.0](https://github.com/jinndi/SKeen/compare/SKeen-v4.1.0...SKeen-v4.2.0) (2026-03-31)


### 🚀 Feat

* **config:** add sing-box configuration support with enable and path options ([7874203](https://github.com/jinndi/SKeen/commit/78742036ec72b3732488b54fa6f18b96026fb5d3))


### 🧰 Chore

* **README:** update sing-box advantages and installation requirements + sync plugin link ([8d85237](https://github.com/jinndi/SKeen/commit/8d85237484d274e0a80380dfcbc7fc8dc0103a25))

## [4.1.0](https://github.com/jinndi/SKeen/compare/SKeen-v4.0.3...SKeen-v4.1.0) (2026-03-31)


### 🚀 Feat

* add `backups` command and refactor `test` command output logs ([bbb805f](https://github.com/jinndi/SKeen/commit/bbb805f1fc222e59b54186b896acb75db2978142))


### 🛠 Refactor

* replace direct FIREWALL_ONLY_ENABLE checks with is_fw_only function ([15fdafe](https://github.com/jinndi/SKeen/commit/15fdafed72c97f5ea7db085ec44e0d4207aea8fd))
* update logging format and test output styling ([5453ac0](https://github.com/jinndi/SKeen/commit/5453ac02d1c5f36f2a3b57fa049d970db078a4f3))

## [4.0.3](https://github.com/jinndi/SKeen/compare/SKeen-v4.0.2...SKeen-v4.0.3) (2026-02-15)


### 🧰 Chore

* add architecture detection for ELF binaries in install script ([2bc01e0](https://github.com/jinndi/SKeen/commit/2bc01e0547eea5b838e2280948a950ad6d21788b))

## [4.0.2](https://github.com/jinndi/SKeen/compare/SKeen-v4.0.1...SKeen-v4.0.2) (2026-02-14)


### 🧰 Chore

* Update dependencies and improve port occupancy check in installation script ([f3e7b77](https://github.com/jinndi/SKeen/commit/f3e7b77f891a7813d6742fed5e87e3ef91377a4b))

## [4.0.1](https://github.com/jinndi/SKeen/compare/SKeen-v4.0.0...SKeen-v4.0.1) (2026-02-11)


### 🐛 Fix

* **singbox:** fix update loop and add missing checks ([5d7bf35](https://github.com/jinndi/SKeen/commit/5d7bf3501aa83f51b4e58c9d258932e78d6d7ead))

## [4.0.0](https://github.com/jinndi/SKeen/compare/SKeen-v3.10.7...SKeen-v4.0.0) (2026-02-10)


### ⚠ BREAKING CHANGES

* **firewall:** add firewall-only mode. See 'firewall.only' in README

### 🚀 Feat

* **firewall:** add firewall-only mode. See 'firewall.only' in README ([ccf3bc9](https://github.com/jinndi/SKeen/commit/ccf3bc91dfc624dabb6d696bfdf8c10390c6f66d))


### 🛠 Refactor

* **firewall:** move port validation to prepare_firewall function ([fdd7401](https://github.com/jinndi/SKeen/commit/fdd74010ecc3068c87c1bd3942084fb8b45cca66))
* **start:** refactor group creation logic to use return codes for delimiter handling ([0f8eeac](https://github.com/jinndi/SKeen/commit/0f8eeac42d56b4f39cb8b876a57984305a33a489))

## [3.10.7](https://github.com/jinndi/SKeen/compare/SKeen-v3.10.6...SKeen-v3.10.7) (2026-02-09)


### 📦 Deps

* **tproxy:** remove unused xt_socket module from loading ([80ee921](https://github.com/jinndi/SKeen/commit/80ee9217183959ac4304648d58879cf4e1c3b4f4))

## [3.10.6](https://github.com/jinndi/SKeen/compare/SKeen-v3.10.5...SKeen-v3.10.6) (2026-02-09)


### 🛠 Refactor

* **tproxy:** simplify network rule handling with loop iteration ([12b3135](https://github.com/jinndi/SKeen/commit/12b31356c6bad5acb807daf8df11e9b9ae4fe109))

## [3.10.5](https://github.com/jinndi/SKeen/compare/SKeen-v3.10.4...SKeen-v3.10.5) (2026-02-08)


### 🐛 Fix

* **tproxy:** Fix UDP handling and apply minor tweaks ([bc1a499](https://github.com/jinndi/SKeen/commit/bc1a499d3cba87d696dc36af51905fb945f09bee))

## [3.10.4](https://github.com/jinndi/SKeen/compare/SKeen-v3.10.3...SKeen-v3.10.4) (2026-02-08)


### 🛠 Refactor

* extract TUN interface rules into dedicated function and mode ([a29e81a](https://github.com/jinndi/SKeen/commit/a29e81a46e92a1e10879c18da162074c67bb255c))

## [3.10.3](https://github.com/jinndi/SKeen/compare/SKeen-v3.10.2...SKeen-v3.10.3) (2026-02-07)


### 🐛 Fix

* **tun:** add IP address conflict detection in tunnel creation ([d2a17cf](https://github.com/jinndi/SKeen/commit/d2a17cf2213841ae1108945c041b96e01df81ff8))

## [3.10.2](https://github.com/jinndi/SKeen/compare/SKeen-v3.10.1...SKeen-v3.10.2) (2026-02-07)


### 🐛 Fix

* **tun:** add error handling with cleanup on tunnel creation failures ([8064b4e](https://github.com/jinndi/SKeen/commit/8064b4eea3af62100a9cf1146184303d23cc2554))

## [3.10.1](https://github.com/jinndi/SKeen/compare/SKeen-v3.10.0...SKeen-v3.10.1) (2026-02-07)


### 🐛 Fix

* **tun:** replace IP validation with name validation in tun_create ([a13dde3](https://github.com/jinndi/SKeen/commit/a13dde34561acc684ab4fa682f5bf97ccbaeb23f))

## [3.10.0](https://github.com/jinndi/SKeen/compare/SKeen-v3.9.5...SKeen-v3.10.0) (2026-02-07)


### 🚀 Feat

* **tun:** add OpkgTun manager commands for KeeneticOS v5+ ([006a0e0](https://github.com/jinndi/SKeen/commit/006a0e06fdcbc5468ee8a603cd09b2cc1aba2972))


### ⚙️ Config

* **examples:** update TUN interface example configuration ([2b11f45](https://github.com/jinndi/SKeen/commit/2b11f453b346dbe44c548e74ea3919cf987261c3))

## [3.9.5](https://github.com/jinndi/SKeen/compare/SKeen-v3.9.4...SKeen-v3.9.5) (2026-02-06)


### 🛠 Refactor

* **cli:** extract version display to named function ([ca6d135](https://github.com/jinndi/SKeen/commit/ca6d13550615aa75089010bb51b34fecc735b139))
* **show_menu:** refactor menu display to use accumulated output string ([a2b652e](https://github.com/jinndi/SKeen/commit/a2b652e26ae6a79af083f729c7ff9e859c733fb5))


### ⚙️ Config

* **examples:** add examples directory ([53f5d42](https://github.com/jinndi/SKeen/commit/53f5d426b5682c446ad5aa03c81337cbe4c21dcd))
* **examples:** add inbounds_tun example ([ce17484](https://github.com/jinndi/SKeen/commit/ce17484a047faf7dc82be69199703dc30709ce07))
* Reduce UDP timeout from 5m to 3m and remove tcp_multi_path option from redirect inbound configuration for improved connection handling efficiency. ([f465c23](https://github.com/jinndi/SKeen/commit/f465c23893df5406ae14955f1236899bb4e83ba2))
* remove udp_fragment option from tproxy inbound ([f58da4f](https://github.com/jinndi/SKeen/commit/f58da4f53fd9f3b38df1879e2f809651189cd05d))

## [3.9.4](https://github.com/jinndi/SKeen/compare/SKeen-v3.9.3...SKeen-v3.9.4) (2026-02-05)


### 🛠 Refactor

* **menu:** move exit option from position 6 to 0 ([1ab1fc9](https://github.com/jinndi/SKeen/commit/1ab1fc9c466fd2f2f6e10c8b5321d0d13ccc00af))

## [3.9.3](https://github.com/jinndi/SKeen/compare/SKeen-v3.9.2...SKeen-v3.9.3) (2026-02-04)


### ⚙️ Config

* The old SKeen configuration format is no longer used. A new JSON-format configuration file will be created alongside the old one. Additional settings have also been added - see the README for details. https://github.com/jinndi/SKeen?tab=readme-ov-file#%EF%B8%8F-settigs ([ac25950](https://github.com/jinndi/SKeen/commit/ac259500ea5e45c32abc09ad0f97ca9284608ba2))

## [3.9.2](https://github.com/jinndi/SKeen/compare/SKeen-v3.9.1...SKeen-v3.9.2) (2026-02-04)


### 🐛 Fix

* do not reload user config on every menu invocation ([08e44e0](https://github.com/jinndi/SKeen/commit/08e44e008355ead3f635b6bf54300f2535d83660))


### ⚡ Perf

* added Skeen NETWORK_TUNING configuration option, see README ([3e4e5ab](https://github.com/jinndi/SKeen/commit/3e4e5ab77cfd641090a9ddf4ecc1e63cdcbc746a))


### 🧰 Chore

* extracted the file descriptor count retrieval into a separate function ([291ef38](https://github.com/jinndi/SKeen/commit/291ef38e2fe608a76077504f861da86db635e9b2))
* reworked the logic for loading skeen.conf configuration ([aa48913](https://github.com/jinndi/SKeen/commit/aa48913bc3333a80d36a228085615fa0e356e445))

## [3.9.1](https://github.com/jinndi/SKeen/compare/SKeen-v3.9.0...SKeen-v3.9.1) (2026-02-03)


### 🐛 Fix

* typo in the error log message "Check your internet connection" ([88ae7b1](https://github.com/jinndi/SKeen/commit/88ae7b153e7be2c589c5ddba807f4d6e22ea6b7c))


### 🧰 Chore

* don't require port 443 to be free for TProxy/Mixed modes 1 ([679e4a6](https://github.com/jinndi/SKeen/commit/679e4a6535fde79ece60477c547ed6f6eb055d4b))
* **shell:** make setup_bypass_ipset safer and more reliable ([9a40b9b](https://github.com/jinndi/SKeen/commit/9a40b9b609d9bb33f03eb75986e28983b11977e8))

## [3.9.0](https://github.com/jinndi/SKeen/compare/SKeen-v3.8.4...SKeen-v3.9.0) (2026-02-02)


### 🚀 Feat

* add port availability check before start ([284ce92](https://github.com/jinndi/SKeen/commit/284ce92b32bac7687ee26be7fa6e4ad8945a508a))
* add UDP conntrack timeout settings for TProxy mode ([70b217c](https://github.com/jinndi/SKeen/commit/70b217c22fc5f8dfef1d761b5ded4328c3267344))
* improve status command (Show memory in MB with peak value and thread count) ([893f687](https://github.com/jinndi/SKeen/commit/893f68719f6328f8e4fd5ab43cdfd5dd3035427f))
* optimize connection tracking settings ([008e25f](https://github.com/jinndi/SKeen/commit/008e25f8a385be569199b5dd4fbe4bfd0a257096))
* optimize network tuning for better proxy performance ([4b3de43](https://github.com/jinndi/SKeen/commit/4b3de437f866fbcb4af93c0ff6d908840bb1316e))
* Optimize TCP and socket buffers for VPN/Proxy ([509ad4d](https://github.com/jinndi/SKeen/commit/509ad4da01f8dec105683b1667c946d159e60bcb))


### 🐛 Fix

* improve backup restore logic in download_skeen_script ([fdfb39a](https://github.com/jinndi/SKeen/commit/fdfb39a0390db4cda20aa5455a84326677a701fd))

## [3.8.4](https://github.com/jinndi/SKeen/compare/SKeen-v3.8.3...SKeen-v3.8.4) (2026-02-01)


### 🐛 Fix

* **config:** correct typo in ADDRESSES variable ([ea1bc35](https://github.com/jinndi/SKeen/commit/ea1bc35ed0f3113ddb2c2e70b51780a20c5f801f))

## [3.8.3](https://github.com/jinndi/SKeen/compare/SKeen-v3.8.2...SKeen-v3.8.3) (2026-02-01)


### 🐛 Fix

* **iptables:** remove unused DNS rules ([c87dcad](https://github.com/jinndi/SKeen/commit/c87dcadcb3d32823e47a08c081d07dcb082aff5c))

## [3.8.2](https://github.com/jinndi/SKeen/compare/SKeen-v3.8.1...SKeen-v3.8.2) (2026-02-01)


### 🐛 Fix

* ask_and_update func ([b2158a7](https://github.com/jinndi/SKeen/commit/b2158a78db244388a9a430b51dd0cffabc64c95b))

## [3.8.1](https://github.com/jinndi/SKeen/compare/SKeen-v3.8.0...SKeen-v3.8.1) (2026-02-01)


### ⚡ Perf

* **dns:** Optimized mangle/nat rules for DNS handling in hybrid/tproxy modes ([ee814ec](https://github.com/jinndi/SKeen/commit/ee814ecc3e716f211251e6a8db5d45f70d2d2361))

## [3.8.0](https://github.com/jinndi/SKeen/compare/SKeen-v3.7.5...SKeen-v3.8.0) (2026-01-31)


### 🚀 Feat

* **firewall:** migrate bypass networks to ipset ([135e37f](https://github.com/jinndi/SKeen/commit/135e37f7338abfc32a80f8865b74d3ec73f0b57a))


### ⚡ Perf

* **iptables:** optimize CONNMARK efficiency using conntrack state ([e880d73](https://github.com/jinndi/SKeen/commit/e880d7386070f67a9875ad825cd7a8689bf5cec3))

## [3.7.5](https://github.com/jinndi/SKeen/compare/SKeen-v3.7.4...SKeen-v3.7.5) (2026-01-30)


### 🐛 Fix

* path /etc/group ([6192f88](https://github.com/jinndi/SKeen/commit/6192f8804adc27d66fcff4bc5aa756b613a6d09d))

## [3.7.4](https://github.com/jinndi/SKeen/compare/SKeen-v3.7.3...SKeen-v3.7.4) (2026-01-30)


### 🛠 Refactor

* replace SKeen user creation with group-only creation ([9995144](https://github.com/jinndi/SKeen/commit/999514474367cad6e0768380b331197b7922c7d3))
* simplify is_running implementation ([8e87525](https://github.com/jinndi/SKeen/commit/8e87525e49a49b4893e50ab8bab819cda0f39b50))
* unify update prompts and version checks ([d794d22](https://github.com/jinndi/SKeen/commit/d794d22bc247f7822d4b6751794bbd083c14ad7d))


### 🧰 Chore

* add check for skeen group existence before starting sing-box ([64a496d](https://github.com/jinndi/SKeen/commit/64a496db8532cada27970e8ca13d8dd5cbd6264e))

## [3.7.3](https://github.com/jinndi/SKeen/compare/SKeen-v3.7.2...SKeen-v3.7.3) (2026-01-30)


### 🐛 Fix

* **network:** remove redundant 192.88.99.2/32 subnet ([7c5771b](https://github.com/jinndi/SKeen/commit/7c5771b9eac23b8050070ba94d68dea1a70e383c))


### 🛠 Refactor

* **network:** wrap sysctl commands in a block with &gt;/dev/null 2&gt;&1 ([ff5cc5a](https://github.com/jinndi/SKeen/commit/ff5cc5aef946bfef7a4ac9ed4990332eadf456c4))

## [3.7.2](https://github.com/jinndi/SKeen/compare/SKeen-v3.7.1...SKeen-v3.7.2) (2026-01-30)


### ⚡ Perf

* **net:** add apply_sysctl_network_tuning() for network stack tuning ([9137bd6](https://github.com/jinndi/SKeen/commit/9137bd639d4f9f2dd6bbd0a743adf285cdbe2df2))

## [3.7.1](https://github.com/jinndi/SKeen/compare/SKeen-v3.7.0...SKeen-v3.7.1) (2026-01-29)


### 🐛 Fix

* **iptables:** ensure socket --transparent MARK and TPROXY are applied after exclude rules ([1a7c776](https://github.com/jinndi/SKeen/commit/1a7c776a9caf5d85ea6bf1a945d876684053f115))
* port validation to collect invalid ports and log them as a single list + registration of ports for firewall hook to ensure proper interception + IP exclude validation to collect invalid addresses and log them once ([f82d117](https://github.com/jinndi/SKeen/commit/f82d1174e40f3219cbbda0b1a2be2627dd7faa58))


### 🧰 Chore

* add default ports to bypass NTP ([e4726a9](https://github.com/jinndi/SKeen/commit/e4726a97cfdd4d3ce3225897f53a320f5b0799b3))
* add default ports to bypass SMB traffic ([cf4a8fc](https://github.com/jinndi/SKeen/commit/cf4a8fce0581f0c2c6757468fe56eac798cf60cd))
* enable net.ipv4.ip_forward=1 after sing-box start ([221af7e](https://github.com/jinndi/SKeen/commit/221af7e56eea5ab2e709ae49cf03faa3b87ddb57))

## [3.7.0](https://github.com/jinndi/SKeen/compare/SKeen-v3.6.10...SKeen-v3.7.0) (2026-01-29)


### 🚀 Feat

* now higher priority for module loading is given to modules located in the OS kernel ([90c0be6](https://github.com/jinndi/SKeen/commit/90c0be6130995bbab91abf1547acc02259b6e457))


### 🛠 Refactor

* simplified the style of the function that checks the owner module functionality ([74d239b](https://github.com/jinndi/SKeen/commit/74d239b0e31c16f4678c5ef27e573feb6f4ac0bb))


### 🧰 Chore

* check package availability before opkg install ([d7541ba](https://github.com/jinndi/SKeen/commit/d7541ba46d4dd30dee5eb66d1c7f75f80e622b39))
* do not trigger firewall rule application for the nat table in hybrid mode, since it will be applied via mangle as well ([fade749](https://github.com/jinndi/SKeen/commit/fade7494dbedcbbcc9ad0511f79c0f57bf74cc43))
* small improvements and fixes ([2009805](https://github.com/jinndi/SKeen/commit/20098052b9d0ef5ed4db18203b155aeabb6320fc))

## [3.6.10](https://github.com/jinndi/SKeen/compare/SKeen-v3.6.9...SKeen-v3.6.10) (2026-01-28)


### 🧰 Chore

* make sing-box ulimit calculation safer on BusyBox ([a299327](https://github.com/jinndi/SKeen/commit/a29932710d6dcf7642d29dc64e9467155b5527f1))

## [3.6.9](https://github.com/jinndi/SKeen/compare/SKeen-v3.6.8...SKeen-v3.6.9) (2026-01-28)


### 🐛 Fix

* check if port 443 is in use via telnet ([8bf24ac](https://github.com/jinndi/SKeen/commit/8bf24ac4c8ac1986fd62902de4917026351f0273))


### 🎨 Style

* do not display information about IP versions, network types, or DNS operations if the firewall mode is set to 'none' ([4e1fbfd](https://github.com/jinndi/SKeen/commit/4e1fbfd8a898d668a22d1317bf30f150698d54c7))

## [3.6.8](https://github.com/jinndi/SKeen/compare/SKeen-v3.6.7...SKeen-v3.6.8) (2026-01-27)


### 🐛 Fix

* fixed loading of the xt_owner.ko module on firmware version 5.0.4 of the router ([ba9ed8d](https://github.com/jinndi/SKeen/commit/ba9ed8db7832d8a95b8fd47ed5c77b9511d74d3c))


### ↩️ Revert

* ca-bundle dependency rollback not needed ([f43cc85](https://github.com/jinndi/SKeen/commit/f43cc85c300cf4a36b510f3a098eadcb529aaa27))

## [3.6.7](https://github.com/jinndi/SKeen/compare/SKeen-v3.6.6...SKeen-v3.6.7) (2026-01-26)


### 🐛 Fix

* ndm Opkg::Manager error: /opt/etc/ndm/netfilter.d/skeen_firewall.sh timed out. When the internet is inactive, the hook now simply skips applying firewall rules. ([aca67b4](https://github.com/jinndi/SKeen/commit/aca67b448650064b3b00459f5b9d47c0024cf639))

## [3.6.6](https://github.com/jinndi/SKeen/compare/SKeen-v3.6.5...SKeen-v3.6.6) (2026-01-26)


### 📦 Deps

* add ca-bundle for TLS verification ([27c1891](https://github.com/jinndi/SKeen/commit/27c1891c95efe13a132b7e442db944b3f2c82de1))

## [3.6.5](https://github.com/jinndi/SKeen/compare/SKeen-v3.6.4...SKeen-v3.6.5) (2026-01-25)


### 🧰 Chore

* adjust default sing-box configs (Clash mode rules, tag name selector) ([a7d2f23](https://github.com/jinndi/SKeen/commit/a7d2f23260807ffd2f60edd22689525867e3e357))

## [3.6.4](https://github.com/jinndi/SKeen/compare/SKeen-v3.6.3...SKeen-v3.6.4) (2026-01-25)


### 🐛 Fix

* stop the script installation on the first missing dependency ([9fcf618](https://github.com/jinndi/SKeen/commit/9fcf61861aad2830d2d95fba58fb49ce379f1009))


### 🎨 Style

* organize CLI help output into categories for better readability ([50e919e](https://github.com/jinndi/SKeen/commit/50e919e5ab78c6c512c740402e04790f53553fef))

## [3.6.3](https://github.com/jinndi/SKeen/compare/SKeen-v3.6.2...SKeen-v3.6.3) (2026-01-25)


### 🐛 Fix

* do not continue script execution when started from CLI if the configuration is invalid ([a2562e1](https://github.com/jinndi/SKeen/commit/a2562e12e4db257202f0860e8827e4bed5d10d2a))
* typo in sed command and INET_TEST_IPV ([551e28b](https://github.com/jinndi/SKeen/commit/551e28bc3d1977684b0425b989542953ad04e6fd))


### 🧰 Chore

* add `reload` CLI option to restart sing-box without touching firewall rules ([26f4e0c](https://github.com/jinndi/SKeen/commit/26f4e0cfee65e5bd15192d482aa43223f2a69fcb))
* improved behavior of the press_any_key_to_menu function and removed redundant code along with it ([f280242](https://github.com/jinndi/SKeen/commit/f2802424922c89dfea2cfb25102a8bbf6d66ce2d))
* remove firewall hook file and sing-box user on uninstall ([d3c4512](https://github.com/jinndi/SKeen/commit/d3c4512beed79542536b55f591b86df9bbcd5d21))

## [3.6.2](https://github.com/jinndi/SKeen/compare/SKeen-v3.6.1...SKeen-v3.6.2) (2026-01-24)


### 🐛 Fix

* remove 24kc_24kf cpu from mips arch ([87c7e66](https://github.com/jinndi/SKeen/commit/87c7e6681ff1bb1c7120e7ab1a69ffaea3829155))

## [3.6.1](https://github.com/jinndi/SKeen/compare/SKeen-v3.6.0...SKeen-v3.6.1) (2026-01-24)


### 🐛 Fix

* case remove mips64le ([60d8fd6](https://github.com/jinndi/SKeen/commit/60d8fd61cb0bf9c9f0b006b7b75fa40ca1751a36))
* detect mipsel/mipsle/mips  architecture + CPU ([550430b](https://github.com/jinndi/SKeen/commit/550430ba9f8fd1881ed7b2dd785ffbc0caff8366))

## [3.6.0](https://github.com/jinndi/SKeen/compare/SKeen-v3.5.4...SKeen-v3.6.0) (2026-01-24)


### 🚀 Feat

* support 64-bit MIPS and CPU-specific PKG_ARCH detection ([e978afd](https://github.com/jinndi/SKeen/commit/e978afde70b00f6f9f3b6557bebb5af69aa20246))

## [3.5.4](https://github.com/jinndi/SKeen/compare/SKeen-v3.5.3...SKeen-v3.5.4) (2026-01-23)


### 🐛 Fix

* fix config saving when formatting with built-in sing-box command ([6f49348](https://github.com/jinndi/SKeen/commit/6f49348ff43636b1d493b906fa78c557b89345da))

## [3.5.3](https://github.com/jinndi/SKeen/compare/SKeen-v3.5.2...SKeen-v3.5.3) (2026-01-23)


### 🧰 Chore

* Fixes and improvements ([93f5b45](https://github.com/jinndi/SKeen/commit/93f5b450e80e445739389bec95cfc37f76bfc463))
* logging stdout ([40a27ac](https://github.com/jinndi/SKeen/commit/40a27ac8881a5cd258148a462d98fcb43221fca6))

## [3.5.2](https://github.com/jinndi/SKeen/compare/SKeen-v3.5.1...SKeen-v3.5.2) (2026-01-23)


### 🐛 Fix

* improve SINGBOX start/stop handling and rename config variables ([d092eb3](https://github.com/jinndi/SKeen/commit/d092eb3d785272c0a45484bc9720b748ac8eeef6))

## [3.5.1](https://github.com/jinndi/SKeen/compare/SKeen-v3.5.0...SKeen-v3.5.1) (2026-01-23)


### 🐛 Fix

* apply firewall rules after router reboot ([8edac10](https://github.com/jinndi/SKeen/commit/8edac10428ea081e2f0d63ba7e90b3bee585c3df))

## [3.5.0](https://github.com/jinndi/SKeen/compare/SKeen-v3.4.7...SKeen-v3.5.0) (2026-01-22)


### 🚀 Feat

* **cli:** add check, format, help commands ([a16dc10](https://github.com/jinndi/SKeen/commit/a16dc100b7520a95f7ae13e5ef030231ed770df9))


### 🐛 Fix

* **menu:** prevent stuck cursor and repeated input after Ctrl+C ([1e17855](https://github.com/jinndi/SKeen/commit/1e178557b96232ea93b43c60974082448cfb8ab7))


### 🧰 Chore

* fix typos and grammatical errors ([3d5c33b](https://github.com/jinndi/SKeen/commit/3d5c33b98b41cbbfe040ad57917e097716f4f689))

## [3.4.7](https://github.com/jinndi/SKeen/compare/SKeen-v3.4.6...SKeen-v3.4.7) (2026-01-22)


### 🐛 Fix

* **firewall:** do not reload config when applying firewall rules ([8f024a7](https://github.com/jinndi/SKeen/commit/8f024a729fb9be9040625f2e4d5259cdcce4ce97))
* load configuration on restart from menu ([3b89a53](https://github.com/jinndi/SKeen/commit/3b89a537da2e132fb3d8baae0eafaef46fec4d1e))
* restore terminal echo on script exit to prevent input visibility loss ([8064bd0](https://github.com/jinndi/SKeen/commit/8064bd0e58330e830fa560ef6afdd829c00ed3cf))
* **shell:** make script safe with set -e -u ([4ae7cf7](https://github.com/jinndi/SKeen/commit/4ae7cf77a2b3d073d34c5b403326b2d6a65751f6))
* **shell:** validate IPv4 and IPv6 addresses and subnets safely ([051a4ca](https://github.com/jinndi/SKeen/commit/051a4ca965bf3f6948bd403a31e6b3d5cde3c182))


### 🛠 Refactor

* deduplicate add_output_rules ([afb6f90](https://github.com/jinndi/SKeen/commit/afb6f9021b5a15a80cb417c6d457d7c879c52bd8))

## [3.4.6](https://github.com/jinndi/SKeen/compare/SKeen-v3.4.5...SKeen-v3.4.6) (2026-01-22)


### 🐛 Fix

* bump version ([0c4332f](https://github.com/jinndi/SKeen/commit/0c4332f40e24399f821f15673415e684e99bf6b6))

## [3.4.5](https://github.com/jinndi/SKeen/compare/SKeen-v3.4.4...SKeen-v3.4.5) (2026-01-22)


### 📦 Build

* add minified skeen to release assets ([dcf670d](https://github.com/jinndi/SKeen/commit/dcf670d30634c55100978a882e0c5de6866d1074))

## [3.4.4](https://github.com/jinndi/SKeen/compare/SKeen-v3.4.3...SKeen-v3.4.4) (2026-01-22)


### 🛠 Refactor

* update SKeen script ([8ef978c](https://github.com/jinndi/SKeen/commit/8ef978cdb5505d8e47f2e2da02af29c5b9fc6623))

## [3.4.3](https://github.com/jinndi/SKeen/compare/SKeen-v3.4.2...SKeen-v3.4.3) (2026-01-22)


### 🐛 Fix

* wait ipv6 default route ([b1ae597](https://github.com/jinndi/SKeen/commit/b1ae5979255210d2f2b416ef708a00075236eacf))

## [3.4.2](https://github.com/jinndi/SKeen/compare/SKeen-v3.4.1...SKeen-v3.4.2) (2026-01-22)


### 🐛 Fix

* unpack ipk file sing-box ([1542dbe](https://github.com/jinndi/SKeen/commit/1542dbe418014fa88b2e4fe1bc90e457e77ca177))


### 🧰 Chore

* add IPv6 support for firewall tests ([bae3f43](https://github.com/jinndi/SKeen/commit/bae3f4352707864b568c53b8d8b9b33ef0a98279))

## [3.4.1](https://github.com/jinndi/SKeen/compare/SKeen-v3.4.0...SKeen-v3.4.1) (2026-01-21)


### 🐛 Fix

* apply CONNMARK to TPROXY networks ([aec7cfe](https://github.com/jinndi/SKeen/commit/aec7cfe1914043dfaa14a9cf2db6d24321db0360))

## [3.4.0](https://github.com/jinndi/SKeen/compare/SKeen-v3.3.4...SKeen-v3.4.0) (2026-01-21)


### 🚀 Feat

* **cli:** add update, backup, restore and reset options (see README) ([3f8b78c](https://github.com/jinndi/SKeen/commit/3f8b78c709ce93a15881ca57b8641f76c4a3ac4a))


### 🧰 Chore

* **sing-box:** update default DNS and routing configs ([00aa71d](https://github.com/jinndi/SKeen/commit/00aa71dd3b97796140c42a6ca27b99458ac50a74))

## [3.3.4](https://github.com/jinndi/SKeen/compare/SKeen-v3.3.3...SKeen-v3.3.4) (2026-01-20)


### 🐛 Fix

* update dependencies only after script update when triggered from menu ([e146a5c](https://github.com/jinndi/SKeen/commit/e146a5c593c2173c20d9e519573561baac624b3c))


### 🧰 Chore

* update logo to a compact version ([7538dbf](https://github.com/jinndi/SKeen/commit/7538dbf7dcc7e4ca24014d21a2ee420a92c24b37))

## [3.3.3](https://github.com/jinndi/SKeen/compare/SKeen-v3.3.2...SKeen-v3.3.3) (2026-01-20)


### 🐛 Fix

* diagnostic firewall ([7342c30](https://github.com/jinndi/SKeen/commit/7342c3021a7a854aec05122e250a028fc8bc70f4))

## [3.3.2](https://github.com/jinndi/SKeen/compare/SKeen-v3.3.1...SKeen-v3.3.2) (2026-01-20)


### 🧰 Chore

* miscellaneous fixes and minor improvements ([34a25e9](https://github.com/jinndi/SKeen/commit/34a25e94bd8b0f8d7869417327b33192706cfe6a))

## [3.3.1](https://github.com/jinndi/SKeen/compare/SKeen-v3.3.0...SKeen-v3.3.1) (2026-01-20)


### 🐛 Fix

* after update SKeen install deps ([b00a923](https://github.com/jinndi/SKeen/commit/b00a923ec53299cd14650b2826c4e83ca451c567))

## [3.3.0](https://github.com/jinndi/SKeen/compare/SKeen-v3.2.3...SKeen-v3.3.0) (2026-01-20)


### 🚀 Feat

* add check_deps option to verify all dependencies and install missing ones ([1642448](https://github.com/jinndi/SKeen/commit/16424481a6783cc4525b6b6ad071c15d58e6535d))
* add diagnostic option to check iptables rules for current operating mode ([1313acc](https://github.com/jinndi/SKeen/commit/1313accb6fb38839163c3bec37d1e07cb376a878))

## [3.2.3](https://github.com/jinndi/SKeen/compare/SKeen-v3.2.2...SKeen-v3.2.3) (2026-01-20)


### 🐛 Fix

* **iptables:** corrected application of interception and port exclusion rules ([b4a1bf7](https://github.com/jinndi/SKeen/commit/b4a1bf70176de110be35b1d5f313f346323e6563))
* removed script exit after failed internet connectivity checks on autostart ([2d4339b](https://github.com/jinndi/SKeen/commit/2d4339baa6aae73128ef2da3cf0163a720b8f496))

## [3.2.2](https://github.com/jinndi/SKeen/compare/SKeen-v3.2.1...SKeen-v3.2.2) (2026-01-20)


### 🐛 Fix

* error applying DNS rules during router reboot ([0a42995](https://github.com/jinndi/SKeen/commit/0a429952bde34aa7f388ce658bef4ba0a446a5d4))

## [3.2.1](https://github.com/jinndi/SKeen/compare/SKeen-v3.2.0...SKeen-v3.2.1) (2026-01-19)


### 🐛 Fix

* **firewall:** create OUTPUT chain to handle local TProxy traffic ([06ca4b2](https://github.com/jinndi/SKeen/commit/06ca4b2986f3dd7b76e3ee94650f886916f7b0e9))

## [3.2.0](https://github.com/jinndi/SKeen/compare/SKeen-v3.1.1...SKeen-v3.2.0) (2026-01-18)


### 🚀 Feat

* **firewall:** check if iptables owner module is available ([000a447](https://github.com/jinndi/SKeen/commit/000a447c2435ea10085f32344d15e17b670398bc))
* **firewall:** safely clean custom chains and routes ([38f4de1](https://github.com/jinndi/SKeen/commit/38f4de1545ef3c6af4e63b83f1ef95edcd168ec5))
* **firewall:** validate and normalize ports list for prerouting rules (INTERCEPT_PORTS + EXCLUDE_PORTS) ([22c2723](https://github.com/jinndi/SKeen/commit/22c27239cd9a9ca94b6657c710f542b3f929e828))
* **firewall:** validate user-provided exclude addresses ([8c07808](https://github.com/jinndi/SKeen/commit/8c07808efe8c874096580236e49419888277b560))


### 🛠 Refactor

* create routes and verify default route ([644d0e4](https://github.com/jinndi/SKeen/commit/644d0e458f7c64d02032d1688c7a3aca6624a192))
* loading modules ([b93ec73](https://github.com/jinndi/SKeen/commit/b93ec73f552c5a3a5e150b61d2160653e333e48b))

## [3.1.1](https://github.com/jinndi/SKeen/compare/SKeen-v3.1.0...SKeen-v3.1.1) (2026-01-17)


### 🐛 Fix

* echomsg style ([392f4a3](https://github.com/jinndi/SKeen/commit/392f4a38d920fdb9a773277ab421e68a931ed529))
* import var from FIREWALL_HOOK_FILE ([b561b22](https://github.com/jinndi/SKeen/commit/b561b2255321f03a3ed90678f83a19c1ca02feef))
* printf ([73c495f](https://github.com/jinndi/SKeen/commit/73c495fddcc4d48ea666cc54c323c63da001203b))
* Removing auto-start script ([f9e128e](https://github.com/jinndi/SKeen/commit/f9e128e5bea739a589928680339528c59c21bd31))
* wait input ([598ae68](https://github.com/jinndi/SKeen/commit/598ae68892feeaf47c6257187cc6ac2756923671))
* wait_input /dev/tty ([ab7736b](https://github.com/jinndi/SKeen/commit/ab7736b4368a8993d2a76416b5eaa24dafebe471))

## [3.1.0](https://github.com/jinndi/SKeen/compare/SKeen-v3.0.0...SKeen-v3.1.0) (2026-01-16)


### 🚀 Feat

* add checks for whether firewall rules need updating in the netfilter.d hook ([3b02938](https://github.com/jinndi/SKeen/commit/3b0293865b4c5fd10461c824922629814ed79c10))


### 🐛 Fix

* create FIREWALL_HOOK_FILE ([9bc535e](https://github.com/jinndi/SKeen/commit/9bc535e92133c05d694d9c10c2d9dd70428f828f))
* exclude ipv6 DNS remove ([fad7751](https://github.com/jinndi/SKeen/commit/fad775177aa906cf83501b211330b3c316fa1af1))
* shellcheck warn ([09ea603](https://github.com/jinndi/SKeen/commit/09ea6036ce4cfa45d9af0c1c99788ab4d56f5dff))


### ⚙️ Config

* remove creating socks Proxy interface ([aca3bd3](https://github.com/jinndi/SKeen/commit/aca3bd37432f047ca58a742e143680070394f8aa))


### 🧰 Chore

* add fake-ip DNS to template configs ([02d6d5e](https://github.com/jinndi/SKeen/commit/02d6d5ed7cc9b6ae255e92327b6d7debb7a2734b))
* add menu info firewall + log styles ([59094fc](https://github.com/jinndi/SKeen/commit/59094fc525db25bfbc2f83f64226bbe72fe1891a))

## [3.0.0](https://github.com/jinndi/SKeen/compare/SKeen-v2.1.5...SKeen-v3.0.0) (2026-01-15)


### ⚠ BREAKING CHANGES

* implement firewall modes: tproxy, redirect, hybrid

### 🚀 Feat

* implement firewall modes: tproxy, redirect, hybrid ([4411bee](https://github.com/jinndi/SKeen/commit/4411bee1402ec133b8c75dc511603765d1326e99))


### 🐛 Fix

* start (CALLER) ([7f888c0](https://github.com/jinndi/SKeen/commit/7f888c0093e12b773ffba94ba16ec44b2223cdd1))


### 🧰 Chore

* preparing for redirect mode and TProxy ([e8b2838](https://github.com/jinndi/SKeen/commit/e8b283829d140c056654d36befaf2f36c4f45a02))

## [2.1.5](https://github.com/jinndi/SKeen/compare/SKeen-v2.1.4...SKeen-v2.1.5) (2026-01-11)


### 🐛 Fix

* commands if not installed script ([ca9b112](https://github.com/jinndi/SKeen/commit/ca9b11236a887228750c5ed6ad332aed3e152978))

## [2.1.4](https://github.com/jinndi/SKeen/compare/SKeen-v2.1.3...SKeen-v2.1.4) (2026-01-11)


### 🐛 Fix

* start/stop use start-stop-daemon ([6ce75df](https://github.com/jinndi/SKeen/commit/6ce75df813fa1988b5536c7bea5bcbb59304310e))


### 🛠 Refactor

* var names ([2e7b024](https://github.com/jinndi/SKeen/commit/2e7b02447ec0e6c1ca5f80367cdc8dcb1fffef9c))

## [2.1.3](https://github.com/jinndi/SKeen/compare/SKeen-v2.1.2...SKeen-v2.1.3) (2026-01-10)


### 🐛 Fix

* exit ([20ed12c](https://github.com/jinndi/SKeen/commit/20ed12cb07b081f83dc32b47b35967dcd716dc00))


### 🧰 Chore

* refactor autostart/start/stop/restart, added settings.conf file and commands info in README ([2917b93](https://github.com/jinndi/SKeen/commit/2917b934c190a98fe2918f37a0d8eeeb8b6bae2b))

## [2.1.2](https://github.com/jinndi/SKeen/compare/SKeen-v2.1.1...SKeen-v2.1.2) (2026-01-09)


### 🐛 Fix

* prevent script hanging in background and high CPU usage ([a3f1dcc](https://github.com/jinndi/SKeen/commit/a3f1dcce8f5cc12102e90bbeb354befcf4cba1c7))

## [2.1.1](https://github.com/jinndi/SKeen/compare/SKeen-v2.1.0...SKeen-v2.1.1) (2026-01-09)


### 🐛 Fix

* update version SKeen ([f8cbf28](https://github.com/jinndi/SKeen/commit/f8cbf28f06930f94c02add001b42d33d868f20c3))

## [2.1.0](https://github.com/jinndi/SKeen/compare/SKeen-v2.0.1...SKeen-v2.1.0) (2026-01-09)


### 🚀 Feat

* update SKeen script, check config before starting/restarting sing-box, and other improvements ([15a81dd](https://github.com/jinndi/SKeen/commit/15a81dd385d603196fb87952b808119cedf9ffed))


### 🐛 Fix

* color printf ([40659bd](https://github.com/jinndi/SKeen/commit/40659bd7b1a41d990daa7a339a287a46a98486e1))


### 🧰 Chore

* **fix:** exit on get_latest_version, rename sing-box bin file and run directory ([d22b754](https://github.com/jinndi/SKeen/commit/d22b754d652f643f02798f13ca0ea19c42abc75b))

## [2.0.1](https://github.com/jinndi/SKeen/compare/SKeen-v2.0.0...SKeen-v2.0.1) (2026-01-08)


### 🐛 Fix

* path INIT_SCRIPT_DISABLE ([00e0472](https://github.com/jinndi/SKeen/commit/00e0472332eddce18510f85b35c2cbef6a8f78fb))
* skeen paths on example_config.json ([662a9b1](https://github.com/jinndi/SKeen/commit/662a9b1bc50369519c2b187ac0a7490afa5661ab))
* uninstall SKeen dir ([b34c2cd](https://github.com/jinndi/SKeen/commit/b34c2cdbf7f2627c440c2eb80780df97121bf420))
