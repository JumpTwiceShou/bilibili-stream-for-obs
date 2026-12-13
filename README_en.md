# OBS Bilibili Streaming Plugin

This is an OBS Studio plugin for Bilibili live streaming. It supports QR-code login, reading and updating live-room information, starting a Bilibili live session, and retrieving the RTMP server and stream key for OBS.

The first public release of this repository is `1.0.0`. The basic workflow follows [Zarosmm/obs-bilibili-stream](https://github.com/Zarosmm/obs-bilibili-stream), with additional behavior inspired by [lanyangyin/OBSscripts-bilibili-live](https://github.com/lanyangyin/OBSscripts-bilibili-live).

## Changes in 1.3.6

Windows users can choose the installer or ZIP. Both support the OBS 33 plugin layout and the earlier DLL location. Thanks to [@OldGodShen](https://github.com/OldGodShen) for the layout, installer and cross-platform builds in [PR #1](https://github.com/JumpTwiceShou/bilibili-stream-for-obs/pull/1).

Upgrades keep existing login and proxy settings. On Windows, proxy settings appear after a stream-start error mentions both IP and follower count. Previously unlocked or configured installations keep the menu entry. Direct requests ignore environment proxies. If a configured proxy is unavailable, the plugin blocks the affected requests.

## Changes in 1.3.5

- Restore the saved Bilibili account and room at OBS startup so the start action is available immediately.
- Read the room status and category together before starting. Offer QR sign-in when Bilibili reports that the session expired or requires sign-in.
- Show the current Bilibili identity verification QR in the native window and retry the start when Bilibili confirms verification.
- Keep manual retry available after a livestream version lookup times out. The login menu can refresh login and room status.
- Check for plugin updates in the background after a failed stream start and offer a link to the latest release when an update is available.

## Changes in 1.3.1

- Independent, automatically saved OBS start/stop synchronization switches.
- Stable face-verification status with automatic continuation after success.
- Updated QR login, clearer room status and account isolation.
- Stream route recommendations, copy actions and one-click OBS configuration.
- Room update retries, build identification and request cancellation improvements.

## 1.3.0 withdrawn

Version 1.3.0 has been withdrawn because completion of face verification could not be detected reliably. Download the [latest release](https://github.com/JumpTwiceShou/bilibili-stream-for-obs/releases/latest). The withdrawn version's changes are retained below.

- Independent, automatically saved OBS start/stop synchronization switches.
- Stable face-verification status with automatic continuation after success.
- Updated QR login, clearer room status and account isolation.
- Stream route recommendations, copy actions and one-click OBS configuration.
- Room update retries, build identification and request cancellation improvements.

## Changes in 1.2.0

- Fixed the face-verification QR window repeatedly closing and reopening when the verification-status and start-live responses disagree.
- The plugin now keeps one face-verification window open until start-live succeeds or a terminal error occurs.

## Changes in 1.1.0

- Starting a live session reads the current Bilibili room category instead of overwriting it with a hard-coded default.
- The room-info dialog preloads the current title and category.
- The room-info dialog submits changed title/category fields with one Apply button and shows their results in place. Failed inputs are retained; retries submit only unfinished changes. A separate Close button exits the dialog.
- When OBS native streaming stops, the plugin only checks and stops a still-managed Bilibili session that this plugin started. It does not stop sessions started by another device or workflow.
- When Bilibili requires face verification, the plugin shows the QR code, polls the verification status, and automatically continues starting the live session after verification succeeds.
- Login, start/stop, room updates, and verification polling run in the background without blocking the OBS UI thread.

## Installation

### Windows

1. Close OBS. Download and run `*-windows-x64-Installer.exe` from the [latest release](https://github.com/JumpTwiceShou/bilibili-stream-for-obs/releases/latest).
2. Confirm the plugin directory in the setup wizard. The default is:

   ```text
   C:\ProgramData\obs-studio\plugins\bilibili-stream-for-obs
   ```

3. For portable OBS 33 or later, change the destination to `plugins\bilibili-stream-for-obs` under the OBS installation directory.
4. Start OBS Studio after installation. Uninstall from Windows Apps & Features or by running `uninstall.exe` in the plugin directory.

The ZIP remains available for manual installation. Place the extracted `bilibili-stream-for-obs` folder under the OBS plugin directory and verify the structure:

   ```text
   C:\ProgramData\obs-studio\plugins\
   └── bilibili-stream-for-obs\
       ├── bilibili-stream-for-obs.dll
       ├── bin\64bit\bilibili-stream-for-obs.dll
       └── data\
           ├── locale\
           └── proxy\
   ```

Keep the whole folder. OBS 33 and later prefer the root DLL and skip its identical legacy copy. Older OBS versions use `bin\64bit`. See the [OBS plugin layout guide](https://obsproject.com/kb/legacy-plugin-developer-info).

Restart OBS Studio. The plugin is loaded when the `Bilibili直播` menu appears.

Scan the QR code in the plugin window with the Bilibili mobile app. The plugin retries the start after Bilibili confirms verification. If the livestream version lookup times out, use the manual retry button in the same window. Other security challenges can be completed in Bilibili Live Center.

## Usage

1. Open `Bilibili直播` -> `登录` and scan the QR code with the Bilibili mobile app.
2. To sign out, open `Bilibili直播` -> `登录` -> `退出登录`. This only removes credentials saved by this plugin and does not sign out other devices. Stop any plugin-managed live session first.
3. Open `Bilibili直播` -> `更新直播间信息` to edit the current room title and category.
4. With start synchronization enabled, click the native OBS start button to start Bilibili, complete any face verification and continue OBS output automatically. The stream-address menu provides route recommendations, address/key copy and one-click OBS configuration while output is stopped. Start/stop synchronization switches save independently.
5. Click OBS native `停止直播` to stop streaming. The plugin will automatically synchronize the stop-live request to Bilibili. The plugin menu still provides a manual stop option if synchronization fails.

## Face Verification

If Bilibili requires face verification, scan the QR code shown by the plugin. After verification succeeds, the plugin detects the verification status and continues starting the live session automatically. The QR window closes only after start-live succeeds; if Bilibili still requires verification, the same window remains open and continues waiting.

This verification-status check uses a non-public Bilibili endpoint and may stop working if the platform changes its APIs.

## Notes

- This plugin depends on Bilibili live APIs, which may change without notice.
- Plugin state is stored in the current user's OBS configuration directory. On Windows, login cookies are encrypted with user-bound DPAPI. macOS/Linux currently use an owner-only compatibility store, so use the plugin only on trusted machines.
- Login cookies, CSRF values, and RTMP stream keys are not written to ordinary logs; CSRF values are not persisted. The recent stream address, key and selected route are saved in the per-user configuration using the same protection as login credentials. Still inspect configuration and logs before sharing them.
- Follow Bilibili platform rules and applicable laws.

OBS logs:

```text
Windows: C:\Users\<YourUser>\AppData\Roaming\obs-studio\logs
macOS: ~/Library/Logs/obs-studio/
Linux: ~/.config/obs-studio/logs/
```

## Build

Windows build requirements:

- OBS Studio 30.0 or later.
- Visual Studio Build Tools with the C++ desktop toolchain.
- CMake.

Example:

```powershell
cmake --preset windows-x64
cmake --build --preset windows-x64 --parallel
cmake --install build_x64 --prefix release/RelWithDebInfo --config RelWithDebInfo
```

Windows validation including offline regression tests:

```powershell
cmake --preset windows-ci-x64
cmake --build --preset windows-ci-x64 --parallel
ctest --preset windows-ci-x64
```

Windows builds fetch and verify the public [sing-box 1.14.3](https://github.com/SagerNet/sing-box/releases/tag/v1.14.3) binary and license. No personal profiles are required. Other platform packages do not include a proxy runtime.

GitHub Actions builds Windows x64, macOS, Ubuntu and Flatpak packages for pull requests, `release/**` branches, version tags and manual runs. Version tags create a draft with `CHECKSUMS.txt`. A manual run on `main` can explicitly publish a preview for one commit.

## License

This repository is released under the GNU General Public License v3.0. See [LICENSE](LICENSE).

Third-party components keep their original licenses:

- `src/json11`: Copyright (c) 2013 Dropbox, Inc., MIT License.
- `src/qrcodegen`: Copyright (c) Project Nayuki, MIT License.
