# Add Automated Windows Build And Package Workflow

## Scope

- Add a GitHub Actions workflow for Windows x64 build and ZIP packaging.
- Trigger on `main` pushes, version tags, pull requests, and manual dispatch.
- Upload the ZIP as a workflow artifact.
- Create or update a draft GitHub release for version tags with `CHECKSUMS.txt`.
- Document the automation in both README files.

## Exclusions

- No macOS or Linux CI jobs in this change; current public release assets are Windows x64 only.
- No automatic published release; tag builds create drafts only.
- No plugin runtime, version, package layout, or credential changes.

## Ordered Work

- [x] Inspect existing build/package scripts and reusable GitHub actions.
- [x] Add the Windows workflow and include `.github/workflows` in the repository.
- [x] Document workflow triggers and release behavior.
- [x] Validate YAML and diff hygiene; archive this task.
- [x] Commit and push the workflow.

## Acceptance Criteria

- `main` pushes, version tags, pull requests, and manual runs build the Windows x64 plugin.
- The packaged ZIP is uploaded as a GitHub Actions artifact.
- Version tags generate `CHECKSUMS.txt` and create/update only a draft Release.
- A tag that does not match `buildspec.json` fails before packaging.
- Existing Windows package naming remains unchanged.

## Validation

- Workflow YAML parses successfully and `actionlint` passed.
- `git diff --check` passed.
- First workflow run built the plugin and all test executables with 0 warnings and 0 errors.
- The first install step failed because CI has no optional personal proxy core; CMake now installs it only when both bundled files exist.

## Final Result

- Automated Windows x64 build/package workflow is tracked under `.github/workflows`.
- Version tags produce a draft release with the ZIP and checksum file.
- Public CI builds no longer require the local personal proxy core.
