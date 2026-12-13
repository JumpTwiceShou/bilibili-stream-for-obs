# Fix Cross-Platform Release Workflow Failures

## Scope

- Fix GitHub Actions failures caused by non-executable macOS and Ubuntu build/package scripts.
- Remove Homebrew toolchain pollution from Ubuntu jobs.
- Fix the `plugin-support` link order and macOS range-loop warnings.
- Re-run the release workflow and fix any subsequent platform-specific failures.

## Ordered Work

- [x] Inspect failed jobs and identify exit code 126.
- [x] Mark macOS and Ubuntu build/package scripts executable in Git.
- [x] Replace Homebrew dependencies with Ubuntu apt packages.
- [x] Fix Ubuntu test link order and macOS warning-as-error failures.
- [x] Push fixes and verify a successful workflow run.
- [x] Archive this task.

## Validation

- The first run failed before configuration because all four scripts had mode `100644`.
- The second run reached compilation: Ubuntu linked against incompatible Homebrew binaries and macOS hit `-Wrange-loop-bind-reference`.
- Run `49041239809` completed successfully for Windows x64, macOS Universal/x86_64, Ubuntu 22.04/24.04, and Flatpak x86_64.
- Windows setup build and silent install/uninstall smoke tests passed in CI.

## Final Result

- Unix build/package scripts are executable in Git.
- Ubuntu builds use the distribution toolchain instead of Homebrew.
- Static `plugin-support` references resolve before `libobs` is linked.
- macOS compiles cleanly under warnings-as-errors.
