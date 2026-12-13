# Align Windows Plugin Output With OBS 34 Layout

## Scope

- Update the Windows CMake install and `rundir` output to the OBS 34+ third-party plugin layout.
- Keep the DLL directly inside `plugins/<plugin>/` and resources inside `plugins/<plugin>/data/`.
- Update Chinese and English installation documentation, including portable OBS placement.

## Exclusions

- No macOS or Linux layout changes; OBS documents macOS as unchanged and Linux as pending.
- No plugin runtime behavior, version metadata, release tag, package publication, or OBS installation changes.

## Ordered Work

- [x] Read the OBS legacy plugin developer information and inspect the current Windows CMake layout.
- [x] Move Windows DLL/PDB install destinations from `bin/64bit` to the plugin root.
- [x] Mirror the new layout in `rundir`, including `data/` resources.
- [x] Update Windows installation trees and portable-mode guidance in both README files.
- [x] Validate CMake formatting, Markdown diffs, and whitespace; archive this task.

## Acceptance Criteria

- CMake installs `bilibili-stream-for-obs.dll` as `plugins/bilibili-stream-for-obs/bilibili-stream-for-obs.dll`.
- CMake installs resources as `plugins/bilibili-stream-for-obs/data/*`.
- `rundir` contains `bilibili-stream-for-obs/bilibili-stream-for-obs.dll` and `bilibili-stream-for-obs/data/*`.
- Installation documentation matches the generated layout and warns portable users away from legacy `obs-plugins`.

## Validation

- `gersemi --check cmake/windows/helpers.cmake` passed.
- `git diff --check` passed.
- Full compilation was not run because this Windows workspace has no CMake, Visual Studio, or compiler toolchain installed.

## Final Result

- Windows build/install output now follows the new OBS plugin folder structure.
- macOS and Linux output rules remain unchanged.
