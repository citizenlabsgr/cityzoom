# Agent Notes

## Formatting

**Run `make format` after editing code** (or `npx prettier --write .`).

The repo uses Prettier; CI fails if formatted files are not committed. Format before finishing a task that touched source, tests, or config.

## Building

**Run `make build` after changing `src/logo.png`.**

`src/logo.png` is the source artwork. `make build` regenerates favicons and PWA/Apple touch icons into `images/` (and updates `images/site.webmanifest`). Do not hand-edit files under `images/` — treat that directory as build output.

`src/preview.png` is the Open Graph share image (also source, not generated). Make only rebuilds when `src/logo.png` is newer than `images/favicon.ico`.

## Testing

**Check snapshots after changing anything that affects how the page looks.**  
The project has Playwright visual snapshots for multiple viewports (`tests/snapshots/`). If you change layout, controls, or styles:

1. Run snapshot tests: `npx playwright test --update-snapshots` (or `make snapshot` if available).
2. Commit updated snapshot images if the change is intentional.

Otherwise snapshot tests may fail in CI or for others.
