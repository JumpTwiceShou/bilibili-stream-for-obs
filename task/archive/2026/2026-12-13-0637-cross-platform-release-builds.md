# Add Cross-Platform Release Builds

## Scope

- Expand the GitHub Actions release workflow beyond Windows x64.
- Build and package macOS Universal and macOS x86_64 PKG files.
- Build and package Ubuntu 22.04 and Ubuntu 24.04 DEB/debug-symbol files.
- Build a Flatpak x86_64 bundle and Ubuntu-generated source archive.
- Create or update a draft GitHub release containing all platform assets and checksums.

## Exclusions

- No plugin runtime or API behavior changes.
- No mandatory signing secrets; macOS signing and notarization activate only when the repository secrets are present.
- No public release; tag builds remain drafts.
- No installation or support-policy changes beyond the new package identities required for packaging.

## Ordered Work

- [x] Inspect Zarosmm release assets and the existing local build infrastructure.
- [x] Replace the Windows-only workflow with a multi-platform build and release workflow.
- [x] Add macOS x86_64 presets and target-aware macOS packaging.
- [x] Add Flatpak and AppStream metadata.
- [x] Validate workflow YAML, metadata, scripts, and diff hygiene.
- [x] Archive this task.

## Acceptance Criteria

- Pull requests, `main` pushes, tags, and manual runs build every configured platform.
- Version tags fail if the tag does not match `buildspec.json`.
- A successful tag run collects Windows, two macOS PKGs, two Ubuntu DEB sets, Flatpak, and source assets.
- Release creation refuses to modify an already published release and writes `CHECKSUMS.txt`.

## Validation

- `actionlint` passed for `.github/workflows/build-release.yml`.
- `CMakePresets.json` and `buildspec.json` parse as JSON; the AppStream metadata parses as XML.
- Release asset patterns accept all expected Windows, macOS, Ubuntu, source, and Flatpak names.
- macOS build/package scripts and composite actions match the upstream multi-architecture implementation.
- `git diff --check` passed.
- Native platform builds were not run on this Windows host because CMake and the macOS/Linux/Flatpak toolchains are unavailable; GitHub Actions will perform those builds.

## Final Result

- The release workflow now builds Windows x64, macOS Universal/x86_64, Ubuntu 22.04/24.04, Flatpak x86_64, and a source archive.
- macOS packages are signed and notarized automatically when the standard signing secrets are configured.
- Version tags collect the platform assets, write `CHECKSUMS.txt`, and create or update a draft release only while it remains unpublished.
