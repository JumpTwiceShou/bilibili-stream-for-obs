# Fix Unix Build Script Permissions

## Scope

- Fix GitHub Actions failures caused by non-executable macOS and Ubuntu build/package scripts.
- Mark only the scripts directly invoked by composite actions as executable.
- Re-run the release workflow and fix any subsequent platform-specific failures.

## Ordered Work

- [x] Inspect failed jobs and identify exit code 126.
- [x] Mark macOS and Ubuntu build/package scripts executable in Git.
- [ ] Push the permission fix and verify the new workflow run.
- [ ] Archive this task.

## Validation

- The previous run failed before configuration because all four scripts had mode `100644`.
- A repeated permission failure should be absent after the mode changes are pushed.
