.PHONY: install
install:
	npm install --no-save @playwright/test
	npx playwright install chromium

.PHONY: all
all: format build test

.PHONY: format
format:
	npx --yes prettier --write . --log-level=silent
ifdef CI
	git diff --exit-code
endif

.PHONY: test
test: install
ifdef CI
	npx playwright test --grep-invert="@snapshot"
else
	npx playwright test --update-snapshots
endif

.PHONY: dev
dev: install
	npx --yes nodemon --ext js,json,html,css --watch . --exec "clear; make all; printf '\n🚀\n\n'"

.PHONY: run
run:
	npx --yes live-server --no-browser --watch=index.html,src

.PHONY: build
build: images/favicon.ico
images/favicon.ico: src/logo.png
	rm -f images/*.png images/*.ico
	npx --yes pwa-asset-generator@latest src/logo.png images \
		--icon-only \
		--favicon \
		--type png \
		--padding "0" \
		--opaque true \
		--background "#e9e1c2" \
		--manifest images/site.webmanifest \
		--path /images \
		--path-override /images
	convert images/favicon-196.png -define icon:auto-resize=48,32,16 images/favicon.ico

.PHONY: clean
clean:
	rm -rf node_modules
	rm -rf test-results
	rm -rf tests/snapshots
