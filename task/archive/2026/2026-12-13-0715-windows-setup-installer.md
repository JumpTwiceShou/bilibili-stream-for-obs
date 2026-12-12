# Add Windows Setup Installer

## Scope

- Add an NSIS setup executable modelled after `sorayuki/obs-multi-rtmp`.
- Install the OBS 34 plugin folder under `ProgramData\obs-studio\plugins` by default.
- Support custom install locations for portable OBS.
- Register a standard Windows uninstaller and publish the setup in the draft release.
- Smoke-test silent installation and uninstallation in GitHub Actions.

## Exclusions

- No plugin runtime or configuration changes.
- No bundled OBS files.
- No public release or installer signing.
- No Linux or macOS installer changes.

## Ordered Work

- [x] Inspect the `obs-multi-rtmp` NSIS installer and release asset naming.
- [x] Add the NSIS script and Windows packaging script.
- [x] Integrate setup creation, upload, release detection, and CI smoke tests.
- [x] Document setup and ZIP installation paths.
- [x] Validate scripts, workflow, release patterns, and diff hygiene.
- [x] Archive this task.

## Acceptance Criteria

- Windows builds produce `bilibili-stream-for-obs-<version>-windows-x64-Installer.exe`.
- The installer copies the complete plugin folder to the selected OBS plugin directory.
- The setup creates a working uninstaller without deleting user configuration.
- GitHub Actions installs and uninstalls the setup silently as a smoke test.
- Draft releases contain both the setup executable and the portable ZIP.

## Validation

- NSIS 3.13 compiled the setup successfully on Windows.
- Silent install and uninstall completed with exit code 0; installed files were present and the uninstaller removed the plugin directory and registry entry.
- `Package-Windows-Installer.ps1` produced the expected versioned `-Installer.exe` from a staged plugin fixture.
- `actionlint`, PowerShell parser checks, workflow YAML parsing, and `git diff --check` passed.

## Final Result

- Windows releases now include both the NSIS setup executable and portable ZIP.
- The setup installs into the OBS 34 plugin directory, supports custom destinations, and registers a standard Windows uninstaller.
- GitHub Actions silently installs and uninstalls the generated setup as a release smoke test.
