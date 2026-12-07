.PHONY: build build-skeen build-api changelog-api sync-sub-lite-templates update-sub-lite-proxy-utils
.PHONY: build-sub-lite deploy-sub-lite

# Build all release artifacts under dist/.
build: build-skeen build-api

# Requires Go and shfmt.
build-skeen:
	sh .github/build-shell-scripts.sh dist

# Installs dashboard dependencies when needed, then builds dist/skeen-api.
build-api: dashboard/node_modules
	npm --prefix dashboard run build:api

# Regenerate CHANGELOG-API.md from Git history.
changelog-api:
	node tools/api-changelog.js

# Replace Sub-Lite's templates with the current Sub-Store templates.
sync-sub-lite-templates:
	sh tools/sync-sub-lite-templates.sh

# Requires curl, jq and sha256sum.
update-sub-lite-proxy-utils:
	sh tools/update-sub-lite-proxy-utils.sh

# Stage only the files served by Sub-Lite. Use the explicit update target to refresh an existing module.
build-sub-lite: sync-sub-lite-templates sub-lite/proxy-utils.esm.mjs
	rm -rf sub-lite/dist
	mkdir -p sub-lite/dist/templates
	cp sub-lite/index.html sub-lite/style.css sub-lite/favicon.svg sub-lite/app.mjs sub-lite/config.mjs sub-lite/countries.mjs sub-lite/i18n.mjs sub-lite/proxy-utils.esm.mjs sub-lite/dist/
	cp sub-lite/templates/*.json sub-lite/dist/templates/

sub-lite/proxy-utils.esm.mjs:
	sh tools/update-sub-lite-proxy-utils.sh

deploy-sub-lite: build-sub-lite
	firebase deploy --config sub-lite/firebase.json --project skeen-dash --only hosting --non-interactive

dashboard/node_modules: dashboard/package.json dashboard/package-lock.json
	npm ci --prefix dashboard
