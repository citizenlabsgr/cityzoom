INSTALL_FLAG := node_modules/.install

.PHONY: install
install: $(INSTALL_FLAG)
$(INSTALL_FLAG): package.json Makefile
	npm install --no-save @playwright/test
	npx playwright install chromium
	@ touch $(INSTALL_FLAG)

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

images/favicon.ico: src/logo.png scripts/build-icons.sh
	scripts/build-icons.sh

.PHONY: clean
clean:
	rm -rf node_modules
	rm -rf test-results
	rm -rf tests/snapshots
