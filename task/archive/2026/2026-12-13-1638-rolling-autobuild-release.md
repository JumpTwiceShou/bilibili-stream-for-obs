# Add Rolling AutoBuild Prerelease

## Scope

- Publish or update a prerelease under the fixed `autobuild` tag after every successful `main` build.
- Allow manual workflow dispatch to publish the current build to the rolling prerelease.
- Replace platform assets in place and remove obsolete files from the rolling release.
- Keep version-tag draft releases independent from the rolling channel.

## Exclusions

- No stable release is automatically published.
- No schedule or external updater service is added.
- No signing behavior changes.

## Ordered Work

- [x] Inspect the Clash Verge Rev AutoBuild release strategy.
- [x] Add the rolling release job and manual publish option.
- [x] Document the AutoBuild channel.
- [x] Validate workflow syntax and run the rolling release.
- [x] Archive this task.

## Acceptance Criteria

- A successful `main` build creates or updates the `autobuild` prerelease.
- The release contains the same complete platform asset set as version releases.
- The body identifies the source commit, build time, workflow run, and checksums.
- Assets not present in the current build are removed without touching other releases.
- Version-tag builds continue to create draft releases only.

## Validation

- Workflow run `49088704054` completed successfully across all build platforms and the rolling release job.
- `autobuild` is a published prerelease containing the full current platform asset set and `CHECKSUMS.txt`.
- The release body records the source commit, UTC build time, workflow run URL, and checksums.

## Final Result

- Every successful `main` push now creates or updates the fixed `autobuild` prerelease.
- Workflow dispatch can publish the current build to AutoBuild with the `publish_rolling` option.
- Version-tag draft releases remain independent.
