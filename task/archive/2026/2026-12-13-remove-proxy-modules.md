# Remove Unused Proxy And VPN Modules

## Scope

- Remove the unused personal proxy, VPN, relay, API gate and RTMP rewrite implementation.
- Restore direct-only Bilibili API and OBS stream routing.
- Keep the existing Windows build/package workflow and OBS 34 plugin layout.
- Remove proxy configuration persistence, menu entry, localized text and CI resource installation.

## Exclusions

- No change to login, start/stop, room update, face verification or stream-route behavior.
- No published release or tag.
- No macOS or Linux packaging jobs.

## Ordered Work

- [x] Remove `src/proxy`, proxy dialogs and proxy-only tests.
- [x] Remove proxy state from `HttpClient`, plugin lifecycle and Bilibili configuration.
- [x] Remove proxy CMake sources, tests and bundled `sing-box` installation.
- [x] Update stream-route UI/API and regression tests for direct-only routing.
- [x] Update README notes and locale files.
- [x] Validate residual references, workflow syntax and diff hygiene.
- [x] Commit and push `main`; verify GitHub Actions.

## Validation

- Global source search has no proxy feature references.
- `actionlint` passed for the Windows workflow.
- `git diff --check` passed.
- GitHub Actions Windows x64 build/package is the final compile and packaging validation.

## Final Result

- The plugin no longer ships or references proxy/VPN components.
- `data/proxy` had no tracked source content; it was only a CMake install destination for the optional `sing-box` core and is no longer produced.
- Direct Bilibili API requests and OBS stream routes remain unchanged.
