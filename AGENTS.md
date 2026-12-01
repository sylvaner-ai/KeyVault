# Lokalite — agent notes

## Release runbook

1. Pre-flight: clean tree on `main`, `swift test` green, QA report with no open issues. Prepend the `CHANGELOG.md` entry and commit it (the release script refuses a dirty tree; the link-reference list at the bottom of the changelog is stale, skip it).
2. **Push `main` before releasing.** `scripts/release.sh [patch|minor|major]` only pushes the tag, and its safety check only catches being *behind* `origin/main`, not *ahead* — unpushed local commits would otherwise exist only under the tag.
3. The tag triggers `.github/workflows/release.yml`: xcodebuild build, DMG/PKG/ZIP + `SHA256SUMS`, GitHub Release, and a `homebrew/vX.Y.Z` branch updating `Formula/` and `Casks/`. There is no in-app updater (Sparkle was removed).
4. Homebrew formula and cask merge together in one PR off that branch. With `HOMEBREW_PR_TOKEN` set, the workflow opens it and auto-merges (squash) once `build-and-test` passes; if unset, open and merge manually. Until it merges, `brew` users get the previous version.
5. Record the release in the roadmap (Shipped section, version + date).

## Non-obvious constraints

- Signing identity is discovered from the imported cert at build time (no name hardcoded). `LokaliteApp.entitlements` is intentionally empty: not sandboxed (Carbon hotkey + Unix socket), no entitlement needed under hardened runtime.
- If signing/notarization secrets are missing, the workflow falls back to ad-hoc, un-notarized artifacts (users then need `xattr -cr`).

## Signing & notarization secrets (Team `67S22M7P3P`, account-wide Developer ID)

Canonical copies live in the `lokalite` vault's `Global` project; GitHub Actions secrets are the CI mirror (names match vault). Notarization runs only when both the app cert and the App Store Connect key are present.

- `MACOS_SIGN_P12`/`..._PASSWORD` — Developer ID **Application** cert (signs app bundle, nested `.bundle` resources, CLI binary).
- `MACOS_NOTARY_KEY`/`..._KEY_ID`/`..._ISSUER_ID` — App Store Connect API key (base64 `.p8`) for `notarytool`.
- `MACOS_SIGN_INSTALLER_P12`/`..._PASSWORD` — Developer ID **Installer** cert for `productsign`ing the CLI `.pkg` (issued 2026-07-03, exp 2031-07-04; the `.p12` bundles leaf + key + Apple G2 intermediate so the chain validates in CI).
- `HOMEBREW_PR_TOKEN` — PAT (repo scope) enabling the auto-merged Homebrew PR; see runbook step 4.

<!-- doctier:begin -->
## Project context

Managed by doctier — do not edit between the markers.

Entry points (read these first):

- `.rubstack/engineering/architecture.md`
- `.rubstack/engineering/implementation-plan.md`
- `.rubstack/product/product.md`

Further docs, by directory:

- `.rubstack/adr/` (25 docs)
- `.rubstack/engineering/` (1 docs)
- `.rubstack/product/` (4 docs)
- `.rubstack/qa/` (5 docs)
<!-- doctier:end -->
