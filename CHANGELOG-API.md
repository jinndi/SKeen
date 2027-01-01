# SKeen API Changelog

<!-- Generated from Git history. Update with: node tools/api-changelog.js -->

## [2.3.1](https://github.com/jinndi/SKeen/compare/e8ffa4c0db28c6c3b2502564b8b97bb1b21a6d4a...3fa58005810d091cc95b2109f51d8f0d0f9b7f53) (2027-01-01)

* **api:** Bump API version to v2.3.1 ([3fa5800](https://github.com/jinndi/SKeen/commit/3fa58005810d091cc95b2109f51d8f0d0f9b7f53))
* **dashboard:** chore(docs): add a bilingual documentation site for GitHub Pages ([9464b53](https://github.com/jinndi/SKeen/commit/9464b53a6156c369846c85aab61120129895ac80))

## [2.3.0](https://github.com/jinndi/SKeen/compare/6d3b9f8958432cff4501d18b10e84a36f1bb34a0...e8ffa4c0db28c6c3b2502564b8b97bb1b21a6d4a) (2027-01-01)

* **api:** Bump API version to v2.3.0 ([e8ffa4c](https://github.com/jinndi/SKeen/commit/e8ffa4c0db28c6c3b2502564b8b97bb1b21a6d4a))
* **dashboard:** add rules to the command picker ([e028f91](https://github.com/jinndi/SKeen/commit/e028f91a14178d4ad1af86d9529c18bf26e8ec7d))
* **api:** expose firewall and routing diagnostics via rules ([d26f525](https://github.com/jinndi/SKeen/commit/d26f525d1dcb6f9ecaa2d27504d81683a745232a))

## [2.2.0](https://github.com/jinndi/SKeen/compare/9b1c0721d357f7e12f8133f5cf15488027e079f1...6d3b9f8958432cff4501d18b10e84a36f1bb34a0) (2026-12-31)

* **api:** Bump API version to v2.2.0 ([6d3b9f8](https://github.com/jinndi/SKeen/commit/6d3b9f8958432cff4501d18b10e84a36f1bb34a0))
* **dashboard:** bind proxy toggles to the current firewall schema ([c18d32c](https://github.com/jinndi/SKeen/commit/c18d32cac90f9c9317cd637e4cc48a39c3c8f3af))
* **dashboard:** add kill switch settings and default to br0 ([b1d22fe](https://github.com/jinndi/SKeen/commit/b1d22fe657c61e717589145530c80de2e19faad0))
* **dashboard:** chore: place firewall defaults before service defaults ([d7f622d](https://github.com/jinndi/SKeen/commit/d7f622db0c508edff6d40d9c83566706aeb55218))

## [2.1.1](https://github.com/jinndi/SKeen/compare/327091c8723a1a6f7a6a81f358bde7962a0f2882...9b1c0721d357f7e12f8133f5cf15488027e079f1) (2026-12-28)

* **api:** Bump API version to v2.1.1 ([9b1c072](https://github.com/jinndi/SKeen/commit/9b1c0721d357f7e12f8133f5cf15488027e079f1))
* **dashboard:** group router and IPv6 toggles under Proxying ([f6e6ddb](https://github.com/jinndi/SKeen/commit/f6e6ddb7ecc1d4f28e28f3edab38148a7d64a961))
* **dashboard:** show Firewall settings before Services ([c62af09](https://github.com/jinndi/SKeen/commit/c62af0973e306a28b9dd68b1684aa38a67934647))
* **dashboard:** expose the FakeIP client MAC filter toggle ([b29fe15](https://github.com/jinndi/SKeen/commit/b29fe1565d6556b21398a87228be6ede66f3c1bc))

## [2.1.0](https://github.com/jinndi/SKeen/compare/e858c82126f5b2683469e85651b039668f9e7ced...327091c8723a1a6f7a6a81f358bde7962a0f2882) (2026-12-25)

* **api:** Bump API version to v2.1.0 ([327091c](https://github.com/jinndi/SKeen/commit/327091c8723a1a6f7a6a81f358bde7962a0f2882))
* **dashboard:** improve navbar control contrast at low opacity ([847025d](https://github.com/jinndi/SKeen/commit/847025d40e2cf63166022bdfc00403b7f12c10ae))
* **api:** embed gzipped dashboard HTML as base64 ([ab7cb2c](https://github.com/jinndi/SKeen/commit/ab7cb2c2249177c79fe852773a995a73802da528))
* **dashboard:** refine transparency and interaction styles ([48b5d30](https://github.com/jinndi/SKeen/commit/48b5d305e6d17e9aad7ac577d10b18363dc69a36))
* **dashboard:** improve connection recovery and config editing ([695da9e](https://github.com/jinndi/SKeen/commit/695da9eb3e65e1ecaff4c108593f61cbd267b5ea))
* **dashboard:** mask sensitive configuration fields with visibility toggles ([e0b7d6e](https://github.com/jinndi/SKeen/commit/e0b7d6e2cc25040c58bbc4e7a20cc25ed0139b68))
* **dashboard:** conditionally display nested configuration fields ([293644b](https://github.com/jinndi/SKeen/commit/293644b09155ecc0620357508eb0ab9be8ceb274))
* **dashboard:** autofill connection url on input focus ([82cfde5](https://github.com/jinndi/SKeen/commit/82cfde56b719fa3438b6513c646aed18b163cec2))

## [2.0.0](https://github.com/jinndi/SKeen/compare/e1a2659232e83601c099abf3c8ea445f723689c7...e858c82126f5b2683469e85651b039668f9e7ced) (2026-12-25)

* **api:** Bump API version to v2.0.0 ([e858c82](https://github.com/jinndi/SKeen/commit/e858c82126f5b2683469e85651b039668f9e7ced))
* **dashboard:** flag weak API secrets in the settings form ([28daf2b](https://github.com/jinndi/SKeen/commit/28daf2bedb1b841c2639ccc1d45826c60419e886))
* **api:** reject invalid startup configuration and weak secrets ([508c2d5](https://github.com/jinndi/SKeen/commit/508c2d513b46e82128acdb3613725e0b192598d2))
* **dashboard:** add hostname masking for saved connection entries ([801e079](https://github.com/jinndi/SKeen/commit/801e0796059b2a515f8e1bbe2395e8752f183cf9))

## [1.13.1](https://github.com/jinndi/SKeen/compare/164d2f1ef07a5b3d850e8a9d14e4f5efdb3b9cef...e1a2659232e83601c099abf3c8ea445f723689c7) (2026-12-23)

* **api:** Bump API version to v1.13.1 ([e1a2659](https://github.com/jinndi/SKeen/commit/e1a2659232e83601c099abf3c8ea445f723689c7))
* **dashboard:** adjust min-height and padding for sk-select-option on small screens ([560b648](https://github.com/jinndi/SKeen/commit/560b648620405585e382bcfceb1532d1633980d5))
* **dashboard:** add support for cutting, pasting, and dragging folded JSON selections in the editor ([cb3ec7f](https://github.com/jinndi/SKeen/commit/cb3ec7fd1d7398a5a9dc9aeaac1e038261b34e6a))

## [1.13.0](https://github.com/jinndi/SKeen/compare/a67d6bcf1f525aa6b4900088facf8502c206a805...164d2f1ef07a5b3d850e8a9d14e4f5efdb3b9cef) (2026-12-22)

* **api:** Bump API version to v1.13.0 ([164d2f1](https://github.com/jinndi/SKeen/commit/164d2f1ef07a5b3d850e8a9d14e4f5efdb3b9cef))
* **api:** api(network): improve default network interface resolution from /proc/net/route ([8c4c8fb](https://github.com/jinndi/SKeen/commit/8c4c8fb6bef7b959276d2ef4d78440e701fddd94))
* **api:** api(gc): improve garbage collection management and error logging in client handling ([5cfe833](https://github.com/jinndi/SKeen/commit/5cfe833910a05724829fb0488f7a9e3bba3ef2e5))
* **api, dashboard:** send raw editor text when saving config files ([8f3695e](https://github.com/jinndi/SKeen/commit/8f3695e7ead678df42b09f44e7dc8b2a9c568c96))

## [1.12.3](https://github.com/jinndi/SKeen/compare/c0bb24089384be3b71239cab8b1aeb2d9aea6547...a67d6bcf1f525aa6b4900088facf8502c206a805) (2026-12-21)

* **api:** bump package version to 1.12.3 ([a67d6bc](https://github.com/jinndi/SKeen/commit/a67d6bcf1f525aa6b4900088facf8502c206a805))
* **dashboard:** add IPv6 proxying toggle to firewall settings ([f46d66c](https://github.com/jinndi/SKeen/commit/f46d66cd391f727bc27f40110f84ec36cd837223))
* **api:** read firewall hook info from runtime config ([074f4b4](https://github.com/jinndi/SKeen/commit/074f4b447f121355c0de558c5a2325d484a4c727))

## [1.12.2](https://github.com/jinndi/SKeen/compare/dc07ca6df13a5f65b7113266c43be1f993bc2e4f...c0bb24089384be3b71239cab8b1aeb2d9aea6547) (2026-12-17)

* **api:** Bump API version to v1.12.2 ([c0bb240](https://github.com/jinndi/SKeen/commit/c0bb24089384be3b71239cab8b1aeb2d9aea6547))
* **dashboard:** add tachyon channel option and correct update help texts ([51307da](https://github.com/jinndi/SKeen/commit/51307da80bb3ff7ae828e02c48ec471f6b9e75a3))

## [1.12.1](https://github.com/jinndi/SKeen/compare/6009a1ff33a559bd822e7456f600fd475e3788b9...dc07ca6df13a5f65b7113266c43be1f993bc2e4f) (2026-12-15)

* **api, dashboard:** add trace toggle to firewall settings ([dc07ca6](https://github.com/jinndi/SKeen/commit/dc07ca6df13a5f65b7113266c43be1f993bc2e4f))

## [1.12.0](https://github.com/jinndi/SKeen/compare/f46f9caadd21ff45bb95f5d6b919e9db8f5c8f92...6009a1ff33a559bd822e7456f600fd475e3788b9) (2026-12-14)

* **api:** Bump API version to v1.12.0 ([6009a1f](https://github.com/jinndi/SKeen/commit/6009a1ff33a559bd822e7456f600fd475e3788b9))
* **dashboard:** consolidate tone opacity vars and mix surfaces in oklab ([c29d348](https://github.com/jinndi/SKeen/commit/c29d34881613b4b7c7ba6f3e1e3dc98f295a1272))
* **dashboard:** render an inline spinner while a command executes ([ff67611](https://github.com/jinndi/SKeen/commit/ff6761149b7f800d4678cf267d82bbcc10afdfb8))
* **api:** refactor network interface and caching functions to accept time parameter ([8073630](https://github.com/jinndi/SKeen/commit/80736306c9fd2bfd524248cfb0a626f465bca356))
* **api:** log daemon lifecycle and unexpected request errors ([4a0caa2](https://github.com/jinndi/SKeen/commit/4a0caa27da3f76f9bd9eaa7b5634e6dee827c3b4))
* **api:** stream backup transfers through ltn12 pumps ([306bdd8](https://github.com/jinndi/SKeen/commit/306bdd82495b7e4aec6bc29b8daa38b31c875069))
* **api:** use monotonic clock for timeouts and bind-time port checks ([aac1b8c](https://github.com/jinndi/SKeen/commit/aac1b8cfb906c6be55cafae59c99b5d86fd1563a))

## [1.11.1](https://github.com/jinndi/SKeen/compare/2d8162da1d42ba5309ecfcaef7d753b70f622abe...f46f9caadd21ff45bb95f5d6b919e9db8f5c8f92) (2026-12-13)

* **api:** Bump API version to v1.11.1 ([f46f9ca](https://github.com/jinndi/SKeen/commit/f46f9caadd21ff45bb95f5d6b919e9db8f5c8f92))
* **dashboard:** unbind surface-2 tone tint and retire badge blur ([ed6c5ff](https://github.com/jinndi/SKeen/commit/ed6c5ff9bd8298f233545d20e36b9ef2725e14f9))
* **dashboard:** correct overlay and surface opacity, speed up shine ([751560e](https://github.com/jinndi/SKeen/commit/751560e7fb70f0c7db34576343bfece96936f10c))

## [1.11.0](https://github.com/jinndi/SKeen/compare/8dedc86b7ebbbfde551a862ff680d267fba8ea79...2d8162da1d42ba5309ecfcaef7d753b70f622abe) (2026-12-12)

* **api:** Bump API version to v1.11.0 ([2d8162d](https://github.com/jinndi/SKeen/commit/2d8162da1d42ba5309ecfcaef7d753b70f622abe))
* **dashboard:** extend shine sweep to select options via timing vars ([77aab3d](https://github.com/jinndi/SKeen/commit/77aab3db1f056092ab592f58aa591959bf977035))
* **dashboard:** memoize action bar rendering and tokenize button sheen ([c8a5f90](https://github.com/jinndi/SKeen/commit/c8a5f9084db6c41dfebb0bd5443de6238f3b9273))
* **dashboard:** surface opacity setting ([9d93c4d](https://github.com/jinndi/SKeen/commit/9d93c4de870cf0ba18249fefb43e9ff2b4051add))
* **api, dashboard:** isolate polling from command rate limits ([33fb0b8](https://github.com/jinndi/SKeen/commit/33fb0b821f2cddf6acc6b802c1b82a1b8c8227ad))

## [1.10.4](https://github.com/jinndi/SKeen/compare/f71e5a8254f8013fdc352bcc453aad728daf4742...8dedc86b7ebbbfde551a862ff680d267fba8ea79) (2026-12-12)

* **api:** Bump API version to v1.10.4 ([8dedc86](https://github.com/jinndi/SKeen/commit/8dedc86b7ebbbfde551a862ff680d267fba8ea79))
* **dashboard:** reset incompatible extra params for service actions ([701d46b](https://github.com/jinndi/SKeen/commit/701d46b36a5b05dba4604ddb44bf1fea37671f3c))
* **dashboard:** validate FakeIP clients as MAC addresses ([693013c](https://github.com/jinndi/SKeen/commit/693013ccb048b60f8a5493bd658e8825d83451c4))

## [1.10.3](https://github.com/jinndi/SKeen/compare/ca81976168237db25ffcb99117d37d109af42acc...f71e5a8254f8013fdc352bcc453aad728daf4742) (2026-12-11)

* **api:** Bump API version to v1.10.3 ([f71e5a8](https://github.com/jinndi/SKeen/commit/f71e5a8254f8013fdc352bcc453aad728daf4742))
* **dashboard:** tune navbar surfaces, glass blur, and radii ([6f47b66](https://github.com/jinndi/SKeen/commit/6f47b6687ef0b132daf8e96ac5a2f949076a8a84))

## [1.10.2](https://github.com/jinndi/SKeen/compare/bad79c4e1c03ce5d9f6efc907e3d152a4069bc53...ca81976168237db25ffcb99117d37d109af42acc) (2026-12-10)

* **api:** Bump API version to v1.10.2 ([ca81976](https://github.com/jinndi/SKeen/commit/ca81976168237db25ffcb99117d37d109af42acc))
* **dashboard:** derive surface colors through a shared tone pass ([1f39dd4](https://github.com/jinndi/SKeen/commit/1f39dd40c207510ae32a8b51140849a22c3c4f6f))
* **dashboard:** go edge-to-edge on narrow viewports ([1ecf03b](https://github.com/jinndi/SKeen/commit/1ecf03b2dc8b65232eff23700eb1aa695db552c1))
* **dashboard:** add skeleton buttons for loading state in dynamic actions ([5d63650](https://github.com/jinndi/SKeen/commit/5d636509cfe1e97789b00462fe73e5877b007622))
* **dashboard:** turn the status banner into an animated centered toast ([7dd9a9c](https://github.com/jinndi/SKeen/commit/7dd9a9c9ceb1185aab048cff325a3179961e230d))
* **dashboard:** retune source select box and credential autofill hint ([4aa4735](https://github.com/jinndi/SKeen/commit/4aa473565662f858dd9baea552c462422fbb9d4a))
* **dashboard:** align checkbox and toggle vertical metrics ([d60a735](https://github.com/jinndi/SKeen/commit/d60a73515d9ad33cbaf571061eb718f6ff9141fa))
* **dashboard:** dashboard(fix): reset background opacity and blur when clearing image ([286ceb0](https://github.com/jinndi/SKeen/commit/286ceb0141053d02ad2e2cf533bc1af3127414d9))

## [1.10.1](https://github.com/jinndi/SKeen/compare/ced69e659da71a99e3e4b2cb10aba8ccfe3d62c4...bad79c4e1c03ce5d9f6efc907e3d152a4069bc53) (2026-12-07)

* **api:** Bump API version to v1.10.1 ([bad79c4](https://github.com/jinndi/SKeen/commit/bad79c4e1c03ce5d9f6efc907e3d152a4069bc53))
* **dashboard:** dashboard(sub-lite): add standalone app and dashboard integration ([c85cf36](https://github.com/jinndi/SKeen/commit/c85cf367597456e5a86214de54c2e9efe7adcc7b))

## [1.10.0](https://github.com/jinndi/SKeen/compare/b95944d94e1a31037b98a98080b45b47ed9a7acf...ced69e659da71a99e3e4b2cb10aba8ccfe3d62c4) (2026-12-07)

* **api:** Bump API version to v1.10.0 ([ced69e6](https://github.com/jinndi/SKeen/commit/ced69e659da71a99e3e4b2cb10aba8ccfe3d62c4))
* **dashboard:** add backup archive import and export controls ([f1ea6ba](https://github.com/jinndi/SKeen/commit/f1ea6ba3ce93c423f2efeb8a086cee0b56856050))
* **api:** support streaming backup transfers ([81515ce](https://github.com/jinndi/SKeen/commit/81515cec3498c463957c86fe12d8a91153606e21))

## [1.9.0](https://github.com/jinndi/SKeen/compare/0f632e5704ceeabf0b4e1dd2b140768588aa6815...b95944d94e1a31037b98a98080b45b47ed9a7acf) (2026-12-07)

* **api:** Bump API version to v1.9.0 ([b95944d](https://github.com/jinndi/SKeen/commit/b95944d94e1a31037b98a98080b45b47ed9a7acf))
* **dashboard:** add a backup management panel ([1e2bb0f](https://github.com/jinndi/SKeen/commit/1e2bb0f77a894ee3e6401ee90227ab8c5e9f5d8c))
* **api:** expose backup management through a dedicated handler ([2111cf1](https://github.com/jinndi/SKeen/commit/2111cf1797f5738421654b28946f09e1f0c867ac))

## [1.8.0](https://github.com/jinndi/SKeen/compare/9740c56d5539fefcc7ac0b85be04173b57b7a284...0f632e5704ceeabf0b4e1dd2b140768588aa6815) (2026-12-05)

* **api:** Bump API version to v1.8.0 ([0f632e5](https://github.com/jinndi/SKeen/commit/0f632e5704ceeabf0b4e1dd2b140768588aa6815))
* **api, dashboard:** api(feat): implement PWA support and asset embedding ([10bf362](https://github.com/jinndi/SKeen/commit/10bf36243d404ab174701f97486065a8d03f3ad9))
* **dashboard:** enhance connection management and telemetry stability ([afa9162](https://github.com/jinndi/SKeen/commit/afa9162d2f73eb95c3a1ffee8c5f3b5dd24bdbcb))
* **dashboard:** update service labels in dashboard index ([6c9ff7c](https://github.com/jinndi/SKeen/commit/6c9ff7c4d8d48edcf4b11aa8fb7a3a8079cbe09b))
* **dashboard:** remove Razord from dashboard examples and documentation ([f777bbf](https://github.com/jinndi/SKeen/commit/f777bbf8af3a66cb0b51c84372d87ca7be7f042e))
* **dashboard:** adjust dropdown menu alignment ([4fee2c9](https://github.com/jinndi/SKeen/commit/4fee2c93772d6f3cb25f49667cfdeca810eaf8e6))
* **dashboard:** refactor update progress logic to use phase-based steps ([34c5d30](https://github.com/jinndi/SKeen/commit/34c5d301335fd6f9d99ceced55dc2be2e3bb75f7))
* **dashboard:** improve progress bar styling and remove unused CSS ([b113aaf](https://github.com/jinndi/SKeen/commit/b113aafde945ab3c8afbc0a26ce0a6fa8a1610b3))
* **dashboard:** update help text and add panel access documentation ([b27a374](https://github.com/jinndi/SKeen/commit/b27a374f6911263f2d8d54da03aed71e6ff5668b))
* **dashboard:** enhance service selection logic and URL display ([045cd28](https://github.com/jinndi/SKeen/commit/045cd28db735b70f817ef6e1d1dc55535a9fdebe))
* **dashboard:** implement PWA support and Firebase hosting build ([dacef80](https://github.com/jinndi/SKeen/commit/dacef80bd1613e76d44458725caf39fdd8481013))

## [1.7.1](https://github.com/jinndi/SKeen/compare/5a5b689949e0e7e229ea86fe593b9857009e824e...9740c56d5539fefcc7ac0b85be04173b57b7a284) (2026-12-03)

* **api:** Bump API version to v1.7.1 ([9740c56](https://github.com/jinndi/SKeen/commit/9740c56d5539fefcc7ac0b85be04173b57b7a284))
* **dashboard:** implement command execution state tracking and update queue ([9c80a52](https://github.com/jinndi/SKeen/commit/9c80a5217cc96dae6a724b209b8035660082d3a3))
* **dashboard:** synchronize updates panel state with connection changes ([e5a0186](https://github.com/jinndi/SKeen/commit/e5a018610e7c1a245191c43ed03bb9864644d787))

## [1.7.0](https://github.com/jinndi/SKeen/compare/aea2971d5382eb0a058facfbff9834b679fb4d06...5a5b689949e0e7e229ea86fe593b9857009e824e) (2026-12-03)

* **api:** Bump API version to v1.7.0 ([5a5b689](https://github.com/jinndi/SKeen/commit/5a5b689949e0e7e229ea86fe593b9857009e824e))
* **dashboard:** add styles for updates panel and component grid ([ef7c139](https://github.com/jinndi/SKeen/commit/ef7c13908b9bfcd964f649b7682a87ec86ba6cfd))
* **api:** decommission self-update logic in favor of serialized updates ([f3d7e46](https://github.com/jinndi/SKeen/commit/f3d7e46e9cc1b9e59a88fb6d873378b307ed3a07))
* **api:** use package.json for API version management ([2832213](https://github.com/jinndi/SKeen/commit/2832213986e8e220f901f65d3307ad4615719497))
* **dashboard:** implement interactive background adjustment logic ([2dc51d8](https://github.com/jinndi/SKeen/commit/2dc51d80d6f911a30df41c347d3510b37e81db04))
* **dashboard:** update dashboard CSS variables and button styles ([4ac78dd](https://github.com/jinndi/SKeen/commit/4ac78dd45d6ec1c6b96b9414e770abd9f4c73746))

## [1.6.1](https://github.com/jinndi/SKeen/compare/541fdcd305f9e8523a5154e1f7db1538bcd61c18...aea2971d5382eb0a058facfbff9834b679fb4d06) (2026-12-02)

* **api:** Bump API version to v1.6.1 ([aea2971](https://github.com/jinndi/SKeen/commit/aea2971d5382eb0a058facfbff9834b679fb4d06))
* **dashboard:** decouple surface opacity and introduce control variables ([b154bb8](https://github.com/jinndi/SKeen/commit/b154bb81a93fdf7a8b86af525418dc570b47c58f))

## [1.6.0](https://github.com/jinndi/SKeen/compare/070e1b496424b88fd79834d6aa169c1dd20e0165...541fdcd305f9e8523a5154e1f7db1538bcd61c18) (2026-12-01)

* **api:** Bump API version to v1.6.0 ([541fdcd](https://github.com/jinndi/SKeen/commit/541fdcd305f9e8523a5154e1f7db1538bcd61c18))
* **dashboard:** enable dynamic surface opacity and background layering ([c61e865](https://github.com/jinndi/SKeen/commit/c61e8659b2e3a5d3ed5bdd2e75bde0494c9f3d91))
* **dashboard:** prevent flickering of service frame during initialization ([79b8292](https://github.com/jinndi/SKeen/commit/79b8292e614ee6d0a3a16ec49c6b3daaa209c268))
* **dashboard:** optimize editor rendering and variable naming ([69efd73](https://github.com/jinndi/SKeen/commit/69efd73bc537af1658fe4c99967b66f7f6998abc))
* **dashboard:** implement fold range caching in json editor ([aa1bd12](https://github.com/jinndi/SKeen/commit/aa1bd12221cd1c977ff72eed195ba9b2383eee51))
* **dashboard:** improve scroll synchronization in json editor ([798ace9](https://github.com/jinndi/SKeen/commit/798ace946b95c081db2856b00367f0302ba4bb54))

## [1.5.0](https://github.com/jinndi/SKeen/compare/70e891d5b55080e99004c8b73193cbeb2cc2bb72...070e1b496424b88fd79834d6aa169c1dd20e0165) (2026-12-01)

* **api:** Bump API version to v1.5.0 ([070e1b4](https://github.com/jinndi/SKeen/commit/070e1b496424b88fd79834d6aa169c1dd20e0165))
* **api:** replace base64 encoding with decimal escapes for embedded HTML in api (perf) ([2b6c357](https://github.com/jinndi/SKeen/commit/2b6c3576781bd22c87a0c87ae16818f9c15b81ee))
* **dashboard:** refactor accordion border logic ([9f24b6d](https://github.com/jinndi/SKeen/commit/9f24b6dde837c1d6736cd847e8bdd4cd1b0a3058))
* **dashboard:** simplify help documentation ([4e80ff5](https://github.com/jinndi/SKeen/commit/4e80ff5b7f5b17c7d03d050f995fc19e2072b48a))
* **dashboard:** minify hex colors and remove unused meta tag ([37500e4](https://github.com/jinndi/SKeen/commit/37500e488119f1a682840caba50769f752a02ffb))
* **dashboard:** migrate preference storage from localStorage to IndexedDB ([607df05](https://github.com/jinndi/SKeen/commit/607df0527b0bb5aa0830dc015225b123fafa6630))
* **dashboard:** cleanup redundant CSS rules and simplify class usage ([69edd1c](https://github.com/jinndi/SKeen/commit/69edd1ceb4a22d3c2b9d332d956a422eb8ffcdd9))
* **dashboard:** modularize form rendering logic ([9a898e1](https://github.com/jinndi/SKeen/commit/9a898e15609d1d9003bd6de22b7d656d6b33d65e))
* **dashboard:** implement animated tab indicator ([a500532](https://github.com/jinndi/SKeen/commit/a50053252f77c65bc93af960f4f7e759262a42b6))
* **dashboard:** docs: update dashboard URL and remove GitHub Pages workflow ([5196130](https://github.com/jinndi/SKeen/commit/519613050592b2aaeb9b4ff2ab37485b271f21db))

## [1.4.6](https://github.com/jinndi/SKeen/compare/e7d05988dcc8bd2343a44cceacd566778d9b4d6f...70e891d5b55080e99004c8b73193cbeb2cc2bb72) (2026-11-29)

* **api, dashboard:** Bump API version to v1.4.6 and overhaul dashboard design system ([70e891d](https://github.com/jinndi/SKeen/commit/70e891d5b55080e99004c8b73193cbeb2cc2bb72))

## [1.4.5](https://github.com/jinndi/SKeen/compare/377863367b5b4d8f9be08f5bf5a245975870ba97...e7d05988dcc8bd2343a44cceacd566778d9b4d6f) (2026-11-29)

* **api:** Bump API version to v1.4.5 ([e7d0598](https://github.com/jinndi/SKeen/commit/e7d05988dcc8bd2343a44cceacd566778d9b4d6f))
* **dashboard:** update dashboard typography and layout spacing ([7d92c2c](https://github.com/jinndi/SKeen/commit/7d92c2cf455fd4ba430c8e6821cab06fd319a803))
* **dashboard:** increase polling interval for service status ([83baddc](https://github.com/jinndi/SKeen/commit/83baddc6596de99842276505dd079746c4644f6c))
* **dashboard:** replace remote Zashboard with local Zashboard ([4225f70](https://github.com/jinndi/SKeen/commit/4225f7041a41a86472d7bb7324c8e42dc3df165b))

## [1.4.4](https://github.com/jinndi/SKeen/compare/7618906aa98909fb8678e84e0f41f1005ec71a64...377863367b5b4d8f9be08f5bf5a245975870ba97) (2026-11-27)

* **api:** Bump API version to v1.4.4 ([3778633](https://github.com/jinndi/SKeen/commit/377863367b5b4d8f9be08f5bf5a245975870ba97))
* **dashboard:** switch default dashboard to zashboard and update port, remove http://board.zash.run.place ([32a566b](https://github.com/jinndi/SKeen/commit/32a566b333568d69abfe71a71bbed2046e609071))

## [1.4.3](https://github.com/jinndi/SKeen/compare/01848cba37fdf86dd83bc7ec31c4843361c43191...7618906aa98909fb8678e84e0f41f1005ec71a64) (2026-11-27)

* **api:** Bump version ([7618906](https://github.com/jinndi/SKeen/commit/7618906aa98909fb8678e84e0f41f1005ec71a64))
* **dashboard:** chore(docs): add sing-box channel documentation and update configuration guides ([5832e35](https://github.com/jinndi/SKeen/commit/5832e35281972da677957b4143576ff4eac4a059))
* **dashboard:** add sing-box update channel selection ([dd14a8b](https://github.com/jinndi/SKeen/commit/dd14a8bbe1ca656a1816d6a0a6cc04c5e2df60dd))

## [1.4.2](https://github.com/jinndi/SKeen/compare/c40b8789bec7a31ef3a305110278513058320a71...01848cba37fdf86dd83bc7ec31c4843361c43191) (2026-11-21)

* **api:** Bump API version to v1.4.2 ([01848cb](https://github.com/jinndi/SKeen/commit/01848cba37fdf86dd83bc7ec31c4843361c43191))
* **api:** optimize response caching and serialization in api ([9445a1d](https://github.com/jinndi/SKeen/commit/9445a1d610f9b1c4630ecab8f1f613891fae6283))
* **api:** decouple socket reading logic from client handler шт api ([d7ab3e7](https://github.com/jinndi/SKeen/commit/d7ab3e7c0c1a434f0903cc857e33532aa23ff205))
* **dashboard:** adjust label padding and update security help text ([179a863](https://github.com/jinndi/SKeen/commit/179a863b7b7521723f117c2242aac7009e1cec0b))
* **dashboard:** refine service detail styling ([65850f1](https://github.com/jinndi/SKeen/commit/65850f11b63120bfff31c404ea9d0d479447b01f))
* **dashboard:** implement debounced custom select refresh ([c3f44ff](https://github.com/jinndi/SKeen/commit/c3f44ffd5312b521a892cd53307965672c6d301b))

## [1.4.1](https://github.com/jinndi/SKeen/compare/b8ee600ebf644edc0465f66b108f2fe1667530a0...c40b8789bec7a31ef3a305110278513058320a71) (2026-11-17)

* **api:** Bump API version to v1.4.1 ([c40b878](https://github.com/jinndi/SKeen/commit/c40b8789bec7a31ef3a305110278513058320a71))
* **dashboard:** synchronize api version display logic ([2bb0e49](https://github.com/jinndi/SKeen/commit/2bb0e4903396d51c73b05b85f2b5aad90314c95d))
* **api:** update api status endpoint logic and documentation ([e79a854](https://github.com/jinndi/SKeen/commit/e79a854d05a4277618858b6d139e2f067e533900))
* **dashboard:** update dashboard styles and layout ([3a4e4f0](https://github.com/jinndi/SKeen/commit/3a4e4f023490709ed3e5db053559f0af9ee2c66e))
* **api:** implement caching for files-list api endpoint ([92ffd15](https://github.com/jinndi/SKeen/commit/92ffd1552a0ec16dff03751b24d824961ace81b0))
* **dashboard:** reduce padding and font weight in connection pane ([93ce7a8](https://github.com/jinndi/SKeen/commit/93ce7a851657fae529083deb3bbd80269b021bea))
* **dashboard:** adjust dashboard connection list layout and spacing ([e58c76c](https://github.com/jinndi/SKeen/commit/e58c76c37d8abdb5ad3296e57f31700d97e6560b))

## [1.4.0](https://github.com/jinndi/SKeen/compare/6544ebd0d37df304d95eb3ed81da365c6c9849d0...b8ee600ebf644edc0465f66b108f2fe1667530a0) (2026-11-16)

* **api:** Bump API version to v1.4.0 ([b8ee600](https://github.com/jinndi/SKeen/commit/b8ee600ebf644edc0465f66b108f2fe1667530a0))
* **dashboard:** refactor dashboard styles and expand icon registry ([89a69d6](https://github.com/jinndi/SKeen/commit/89a69d6c95789d7b9ced81630e3bea9872ffc7ab))
* **dashboard:** improve connection list styling and add cancel button ([e6bdfac](https://github.com/jinndi/SKeen/commit/e6bdfac395d324dfde6f952bfbc9403ca1d55b2f))
* **api:** refactor OPTIONS response header construction api ([a6e64fc](https://github.com/jinndi/SKeen/commit/a6e64fc0ff901a47ceacfc5ec5fb5fac1abd8f6a))
* **api:** replace custom JSON comment  api stripping with `jsonfilter` ([982f4b8](https://github.com/jinndi/SKeen/commit/982f4b88b667dd3cf96b4df1005c38e22684cd71))
* **api:** improve api security and robustness of request handling ([edb76f1](https://github.com/jinndi/SKeen/commit/edb76f1ec24dd5146b30fbb64feff3fcca197836))
* **dashboard:** refactor telemetry section styles ([53c8325](https://github.com/jinndi/SKeen/commit/53c8325feaa5951d42c23e5618508ca3a8d9ab65))
* **dashboard:** add latency display to connection list ([0f18107](https://github.com/jinndi/SKeen/commit/0f18107f86616e3a64707b75cc0227daa8ddf2f0))
* **dashboard:** update connection list styling and localization ([60860b6](https://github.com/jinndi/SKeen/commit/60860b69d53d302a7effc2526ae5e8e861353335))
* **dashboard:** refine connection modal layout and component styles ([4653262](https://github.com/jinndi/SKeen/commit/4653262bbc04626cf5791b9cdbd7c0cc8e942fde))
* **dashboard:** simplify telemetry modal structure and styles ([5bd220c](https://github.com/jinndi/SKeen/commit/5bd220cbc7c02b68bcfe5cdfd7c64f5aefd0f5c1))
* **dashboard:** reorganize stylesheet structure and simplify input selectors ([ad2a254](https://github.com/jinndi/SKeen/commit/ad2a254fa945b9199ac59c95a3c41dccc58fba26))
* **dashboard:** implement surface component system and refactor styles ([f2ed297](https://github.com/jinndi/SKeen/commit/f2ed29728ab5c7b731c3ec585892acf278d91a2d))

## [1.3.5](https://github.com/jinndi/SKeen/compare/27a23c5a16287191e595d54a642606c2986836c8...6544ebd0d37df304d95eb3ed81da365c6c9849d0) (2026-11-15)

* **api:** Bump API version to v1.3.5 ([6544ebd](https://github.com/jinndi/SKeen/commit/6544ebd0d37df304d95eb3ed81da365c6c9849d0))
* **dashboard:** add password visibility toggle to connection form ([09c55e0](https://github.com/jinndi/SKeen/commit/09c55e00574b6fc979045809bacc9a4017e7afd0))
* **dashboard:** add dynamic theme accent color picker with custom HEX support, standardize typography and refine component layouts ([10f6e10](https://github.com/jinndi/SKeen/commit/10f6e107f96520b90ed1ac544ad4166c4ec4eff2))
* **dashboard:** improve connection form structure and URL auto-fill logic ([bd30d2b](https://github.com/jinndi/SKeen/commit/bd30d2badfff81e6213ba694c70a13b770a245bf))

## [1.3.4](https://github.com/jinndi/SKeen/compare/a36d61826ad6413506dc5c60b2246704a4fc1054...27a23c5a16287191e595d54a642606c2986836c8) (2026-11-15)

* **api:** Bump API version to v1.3.4 ([27a23c5](https://github.com/jinndi/SKeen/commit/27a23c5a16287191e595d54a642606c2986836c8))
* **dashboard:** update help text descriptions and instructions ([ecdcec4](https://github.com/jinndi/SKeen/commit/ecdcec448911bc7426fc281175599164ae9ab7a1))
* **dashboard:** adjust input padding and label typography ([7054061](https://github.com/jinndi/SKeen/commit/7054061dfc665d7c31b3b0c196c00aab69f8074a))
* **dashboard:** implement sk-input and sk-switch component styles ([9991d18](https://github.com/jinndi/SKeen/commit/9991d183c8266c51805f2c590fc1f873e2c2159b))

## [1.3.3](https://github.com/jinndi/SKeen/compare/ac7d7a44873093c816d5dea125e8bbf67fc662a7...a36d61826ad6413506dc5c60b2246704a4fc1054) (2026-11-14)

* **api:** Bump API version to v1.3.3 ([a36d618](https://github.com/jinndi/SKeen/commit/a36d61826ad6413506dc5c60b2246704a4fc1054))
* **dashboard:** standardize telemetry class names in dashboard ([4c20791](https://github.com/jinndi/SKeen/commit/4c20791487a29d95f1b5cb238a6ed9f77e16c213))
* **dashboard:** refine input styles and select component layout ([c44039a](https://github.com/jinndi/SKeen/commit/c44039a0e9a38f376425e248be5f4aa5e00be5ab))
* **dashboard:** migrate navigation and action icons to data-icon system ([62210ce](https://github.com/jinndi/SKeen/commit/62210cea69dc7ccbbdb7b622d52f686ac32097b9))
* **dashboard:** update custom select class names to sk-select namespace ([4de5d29](https://github.com/jinndi/SKeen/commit/4de5d29db741e4d4964637953232b185e8912e6b))
* **dashboard:** adjust responsive breakpoints and icon attributes ([4852c3e](https://github.com/jinndi/SKeen/commit/4852c3e9bec30e1046ebbe64f12a8f35daf891f1))
* **dashboard:** update fullscreen and restore icons ([e7db239](https://github.com/jinndi/SKeen/commit/e7db2393deab40464c72b3a0208d8a2665dd6a2f))

## [1.3.2](https://github.com/jinndi/SKeen/compare/9d60a46714d2b2aa120b1fd5db9feebd4724b738...ac7d7a44873093c816d5dea125e8bbf67fc662a7) (2026-11-14)

* **api:** Bump API version to v1.3.2 ([ac7d7a4](https://github.com/jinndi/SKeen/commit/ac7d7a44873093c816d5dea125e8bbf67fc662a7))
* **dashboard:** enhance custom select component functionality and styling ([246c087](https://github.com/jinndi/SKeen/commit/246c08761e32cefef9339cede733452bb5159214))
* **dashboard:** add custom select component styles and color-scheme support ([7a85944](https://github.com/jinndi/SKeen/commit/7a85944430ce855d8f72ce71df14c124bdcaf43a))
* **dashboard:** implement connection-aware file list loading ([5bef266](https://github.com/jinndi/SKeen/commit/5bef266f313aec4ab96adf5f7a939ad0893a622e))
* **dashboard:** refine layout spacing and theme color values ([ecfe3d0](https://github.com/jinndi/SKeen/commit/ecfe3d00f9ca29033a4f83d551e9590ec78a0e98))

## [1.3.1](https://github.com/jinndi/SKeen/compare/7cc731526df7723240b61b4fc80172557c6ce25e...9d60a46714d2b2aa120b1fd5db9feebd4724b738) (2026-11-13)

* **api:** Bump API version to v1.3.1 ([9d60a46](https://github.com/jinndi/SKeen/commit/9d60a46714d2b2aa120b1fd5db9feebd4724b738))
* **dashboard:** enable skeen api and proxy router by default ([f306116](https://github.com/jinndi/SKeen/commit/f3061163cfc3ddfdd29167982f3f009562eefc0d))
* **api:** wrap dashboard embedding logic in conditional block ([dfa8104](https://github.com/jinndi/SKeen/commit/dfa81047284fa65a5ea18e2e216695684f744a4c))
* **dashboard:** update Sub-Store external link URL ([8f6c6a2](https://github.com/jinndi/SKeen/commit/8f6c6a220a68b89e232423b42382ca78aadad13b))

## [1.3.0](https://github.com/jinndi/SKeen/compare/555f72ccd1db2a68dbb5b176a45fb2fcdefb4116...7cc731526df7723240b61b4fc80172557c6ce25e) (2026-11-13)

* **api:** chore(release): bump API version to v1.3.0 & SKeen to 5.13.0 ([7cc7315](https://github.com/jinndi/SKeen/commit/7cc731526df7723240b61b4fc80172557c6ce25e))
* **api:** implement gzip compression for embedded dashboard ([3ed54ad](https://github.com/jinndi/SKeen/commit/3ed54ad5f0748846314342b09081186cedc83484))
* **dashboard:** optimize service polling and initialization logic ([7c93a44](https://github.com/jinndi/SKeen/commit/7c93a44a3726a7bcaad3fca924051ae40e0acee5))
* **dashboard:** implement design tokens and mobile viewport optimizations ([cbc18cc](https://github.com/jinndi/SKeen/commit/cbc18cc7a86dc7c9e7a994d9f653694e58317688))
* **dashboard:** implement service drawer and responsive design and ([583b212](https://github.com/jinndi/SKeen/commit/583b212f1ab63f3f180bb67db5787952c0e30b65))
* **api:** add dash endpoint to expose API links ([dd17365](https://github.com/jinndi/SKeen/commit/dd173655cbf8e5871e7537489af5426109737944))

## [1.2.4](https://github.com/jinndi/SKeen/compare/aa89db9a310d2c5705bd18bae4609113193dbcec...555f72ccd1db2a68dbb5b176a45fb2fcdefb4116) (2026-11-09)

* **api:** chore: bump version to 1.2.4 and 5.12.0 ([555f72c](https://github.com/jinndi/SKeen/commit/555f72ccd1db2a68dbb5b176a45fb2fcdefb4116))
* **api:** prevent duplicate daemon processes ([5c0b62d](https://github.com/jinndi/SKeen/commit/5c0b62de01dd8102a97cce181ffc860d5aa427ff))
* **api, dashboard:** add device model, uptime, and load average to telemetry ([3537cf4](https://github.com/jinndi/SKeen/commit/3537cf4c81577976c68c374265d59f41cb337ff9))
* **api:** improve cpu load calculation logic ([e69fcc3](https://github.com/jinndi/SKeen/commit/e69fcc3124e806f5886e0c77f352f186fd02ba31))
* **api, dashboard:** add cpu temperature display to dashboard ([74da793](https://github.com/jinndi/SKeen/commit/74da79315afbec50549d01cb8726c58011831360))

## [1.2.3](https://github.com/jinndi/SKeen/compare/c286258b393d633f52ce5ae6165e05e533c374db...aa89db9a310d2c5705bd18bae4609113193dbcec) (2026-11-04)

* **api:** implement request rate limiting & bump version to 1.2.3 ([aa89db9](https://github.com/jinndi/SKeen/commit/aa89db9a310d2c5705bd18bae4609113193dbcec))

## [1.2.2](https://github.com/jinndi/SKeen/compare/5ffa4ae8c3365c3282874526a82c529dca16ca41...c286258b393d633f52ce5ae6165e05e533c374db) (2026-11-03)

* **api:** Bump version to 1.2.2 and 5.11.0 ([c286258](https://github.com/jinndi/SKeen/commit/c286258b393d633f52ce5ae6165e05e533c374db))
* **dashboard:** remove obsolete startup settings ([f41d6c0](https://github.com/jinndi/SKeen/commit/f41d6c02fbb8165aa5a2010bd09d80b0f9e7c13f))
* **dashboard:** remove legacy index.html ([da5eab5](https://github.com/jinndi/SKeen/commit/da5eab5a4a0df8248aebecb5813938010c06315a))

## [1.2.1](https://github.com/jinndi/SKeen/compare/678bbe063300683b88701bfa11350c86b50d7cc7...5ffa4ae8c3365c3282874526a82c529dca16ca41) (2026-11-02)

* **api:** Bump API version to v1.2.1 ([5ffa4ae](https://github.com/jinndi/SKeen/commit/5ffa4ae8c3365c3282874526a82c529dca16ca41))
* **dashboard:** refactor build pipeline and migrate dashboard to standalone package ([8007e75](https://github.com/jinndi/SKeen/commit/8007e7570070146929a2b4d8a655ed82750dbb96))
* **api, dashboard:** update documentation and web UI for automatic update reloading ([96a5f55](https://github.com/jinndi/SKeen/commit/96a5f5571592e953c534f7bcd4fcf9cf51aeca7e))
* **api:** Add Cache-Control headers with no-store, no-cache, and must-revalidate ([508ccb8](https://github.com/jinndi/SKeen/commit/508ccb8dda96d5ac5ba3fb51c52f50083e642785))
* **api:** enhance security validation for sync command URLs ([04a0475](https://github.com/jinndi/SKeen/commit/04a047589f22006ef5b12b866fb1afb9448a57a8))

## [1.2.0](https://github.com/jinndi/SKeen/compare/33074be321e7e5dd1ac70406b99791c569730910...678bbe063300683b88701bfa11350c86b50d7cc7) (2026-11-02)

* **api:** Bump API version to v1.2.0 ([678bbe0](https://github.com/jinndi/SKeen/commit/678bbe063300683b88701bfa11350c86b50d7cc7))
* **api:** add remote file and command execution capabilities ([34e418a](https://github.com/jinndi/SKeen/commit/34e418aa9e1a319da861a1794a0d85d493995f56))
* **dashboard:** reorganize state management into structured objects ([bfacc34](https://github.com/jinndi/SKeen/commit/bfacc3433d9d8e77bf6a3679d3ed1855f6f9d2f1))
* **api:** sanitize sync command arguments ([47c34a1](https://github.com/jinndi/SKeen/commit/47c34a1fd3f48619d4ce7bea711a9cd3fa567b40))
* **dashboard:** enhance connection management interface ([ff37b39](https://github.com/jinndi/SKeen/commit/ff37b39ffcfd6965cdeca2430846b2ff0d94ec6e))
* **dashboard:** implement code folding and active line highlighting ([2bc934e](https://github.com/jinndi/SKeen/commit/2bc934e25b8867edb90d394f7290549378251c0d))
* **dashboard:** improve security and editor highlighting ([b6ffbe6](https://github.com/jinndi/SKeen/commit/b6ffbe6addd7ee8e977ae89656ea4c532b988d4c))

## [1.1.1](https://github.com/jinndi/SKeen/compare/696a0cbfdb4afee9da503099e467185f245fafb6...33074be321e7e5dd1ac70406b99791c569730910) (2026-11-01)

* **api, dashboard:** Bump API version to v1.1.1 and fix invalidate status cache on service control commands and ([33074be](https://github.com/jinndi/SKeen/commit/33074be321e7e5dd1ac70406b99791c569730910))
* **dashboard:** optimize telemetry polling and visibility handling ([ead8d35](https://github.com/jinndi/SKeen/commit/ead8d35e59a4ef5c67ebafa1afbfd93979205fa6))

## [1.1.0](https://github.com/jinndi/SKeen/compare/0f38cb8059e1eb46439303e02666d844a6249bca...696a0cbfdb4afee9da503099e467185f245fafb6) (2026-11-01)

* **api:** chore: bump version to v1.1.0  and 5.10.0 ([696a0cb](https://github.com/jinndi/SKeen/commit/696a0cbfdb4afee9da503099e467185f245fafb6))
* **dashboard:** add system telemetry modal and metrics visualization ([c725f13](https://github.com/jinndi/SKeen/commit/c725f1383f044a43049055bb3fd7ed67bac768a8))
* **api:** add /api/system/status endpoint and implement memory-cached script execution for skeen commands ([5c7317f](https://github.com/jinndi/SKeen/commit/5c7317ff6ea7acbfd7e7a649232b1ceed3a4319b))

## [1.0.4](https://github.com/jinndi/SKeen/compare/a5f07a2fbf6447a7b4180eedf4af8826313fc2b8...0f38cb8059e1eb46439303e02666d844a6249bca) (2026-10-30)

* **api:** Bump API version to v1.0.4 ([0f38cb8](https://github.com/jinndi/SKeen/commit/0f38cb8059e1eb46439303e02666d844a6249bca))
* **api, dashboard:** add aupdate command and improve reload logic ([e3c6fa1](https://github.com/jinndi/SKeen/commit/e3c6fa1b6f17b6894f8d832b93f3dc40a3100120))
* **dashboard:** cleanup localization and normalize input dimensions ([447c94c](https://github.com/jinndi/SKeen/commit/447c94c2831bc8670908bec5357f00410329c15a))
* **dashboard:** rename jsonTab to configTab for consistency ([e66cb14](https://github.com/jinndi/SKeen/commit/e66cb148b298c2c1b3ddcdc5900d640eecdfc9ac))
* **dashboard:** encode favicon as base64 string ([cc0657e](https://github.com/jinndi/SKeen/commit/cc0657e0bc4dc9e6efb678f1584b10e1ddcc5cca))
* **dashboard:** refine connection item styles and layout ([ff6773a](https://github.com/jinndi/SKeen/commit/ff6773abcd2d5ea32dc556c41c8be3ac3fcef14c))

## [1.0.3](https://github.com/jinndi/SKeen/compare/51c83b15caf6d142a69cb6d1fe89ebd3b233112c...a5f07a2fbf6447a7b4180eedf4af8826313fc2b8) (2026-10-30)

* **api:** Bump API version to v1.0.3 ([a5f07a2](https://github.com/jinndi/SKeen/commit/a5f07a2fbf6447a7b4180eedf4af8826313fc2b8))
* **dashboard:** implement unified page preloader ([d9e124c](https://github.com/jinndi/SKeen/commit/d9e124c0bc54c0f8ce5a0e73936e0145f9383578))
* **dashboard:** refine ui styles ([d4d73cf](https://github.com/jinndi/SKeen/commit/d4d73cf776851af37efd7e98d039e97af98d8194))
* **dashboard:** hide scrollbars for form editor container ([d27a0c6](https://github.com/jinndi/SKeen/commit/d27a0c62755cf5bf6c34f669c17bc294d413e0c3))
* **dashboard:** reduce API execution timeout from 30s to 25s ([9c69e52](https://github.com/jinndi/SKeen/commit/9c69e52237a197e468a591f148aabbb01488cc26))
* **dashboard:** refactor utility classes and update component styles ([9917b2a](https://github.com/jinndi/SKeen/commit/9917b2adfb69443bd64da0dff9b818dd9500aa31))

## [1.0.2](https://github.com/jinndi/SKeen/compare/0a9be460acca62b8810ce02c3067a72be7c5ae52...51c83b15caf6d142a69cb6d1fe89ebd3b233112c) (2026-10-30)

* **api:** Bump API version to v1.0.2 ([51c83b1](https://github.com/jinndi/SKeen/commit/51c83b15caf6d142a69cb6d1fe89ebd3b233112c))
* **dashboard:** add mime type to favicon link ([ab984e9](https://github.com/jinndi/SKeen/commit/ab984e94296fd0873656eb228a30e44deebd8aba))
* **dashboard:** extract utility classes to CSS ([ea5df1f](https://github.com/jinndi/SKeen/commit/ea5df1f1e1baca8ee5ebfb06c732760c9e26213b))
* **dashboard:** implement unsaved changes guard for config file loading ([93ca8e8](https://github.com/jinndi/SKeen/commit/93ca8e8c2106875e374d253209b962a06d032736))
* **dashboard:** optimize service status polling logic ([2cad452](https://github.com/jinndi/SKeen/commit/2cad452fa3a0916bec9f1a3e20cc8f578efbd89f))
* **dashboard:** improve layout spacing and add i18n attributes ([dd7eb89](https://github.com/jinndi/SKeen/commit/dd7eb89ca8bd9cae7fcee22e274ecdc86dc3e668))
* **dashboard:** rewrite indentation logic for better precision ([71cb770](https://github.com/jinndi/SKeen/commit/71cb770fdffab3409d0ee2ab2cd34558cbe41b67))
* **dashboard:** improve layout and text selection styling in index.html ([1dce16c](https://github.com/jinndi/SKeen/commit/1dce16c42cf3383fe755af347d31687819a0e6be))

## [1.0.1](https://github.com/jinndi/SKeen/compare/3122fab55f857028163ea1afce264ffee28e2abb...0a9be460acca62b8810ce02c3067a72be7c5ae52) (2026-10-29)

* **api:** enhance security, resilience, and performance (Update version to 1.0.1) ([0a9be46](https://github.com/jinndi/SKeen/commit/0a9be460acca62b8810ce02c3067a72be7c5ae52))
* **api, dashboard:** refactor(config): update sing-box configuration management ([58904ba](https://github.com/jinndi/SKeen/commit/58904ba4cc7f0d08016fd6c72e0af318c03ac243))
* **api:** chore(docs): update documentation for SKeen API and configuration ([5673cef](https://github.com/jinndi/SKeen/commit/5673cef68d0faddc1e4edf1e84ac90a37a002278))
* **api:** improve daemon lifecycle management ([1a2d482](https://github.com/jinndi/SKeen/commit/1a2d482a9c8141e5ea45b56eb201c93967cdaea2))
* **api, dashboard:** feat(core): integrate skeen-api as dependency and add API reload from dashboard ([7e231cd](https://github.com/jinndi/SKeen/commit/7e231cdc189a6dfe2d5bfa380045dba4cd8ee03d))
* **api:** add update mechanism and enhance daemon status reporting ([8e0bffb](https://github.com/jinndi/SKeen/commit/8e0bffbff8347bf1dd66996335e02faf31743744))
* **api:** implement daemon management and CLI interface ([2802f54](https://github.com/jinndi/SKeen/commit/2802f546e7bc254489526ea82b76d99276548037))
* **dashboard:**  localization for status messages in index.html ([6595eae](https://github.com/jinndi/SKeen/commit/6595eae6e43978b9271e3cc9c16a8a19d4b0942b))
* **dashboard:** feat: add SKeen dashboard ([2adf1d5](https://github.com/jinndi/SKeen/commit/2adf1d5ce99f6ebd5f8afbaae3777172aecbd943))

## [1.0.0](https://github.com/jinndi/SKeen/commit/3122fab55f857028163ea1afce264ffee28e2abb) (2026-10-27)

* **api:** implement core API module ([3122fab](https://github.com/jinndi/SKeen/commit/3122fab55f857028163ea1afce264ffee28e2abb))
