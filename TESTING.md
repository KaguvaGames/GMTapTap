# Testing GMTapTap

## What runs without a TapTap account (the autotest)

The demo project (`source/GMTapTap_gml/GMTapTap.yyp`) has an **Autotest** configuration: built with it, the game goes
straight to `rm_tt_tests` and checks everything that does not need TapTap's servers or a person:

- version, backend name, `taptap_is_supported`, `taptap_get_last_error`;
- every call before `taptap_init`: the right status, and each one-shot callback called **exactly once** with
  `success`, `status`, `error_code`, `error_message` and every field the call's success would carry;
- bad configs (empty `client_id`, an unknown region, Windows without `pc_public_key`);
- `taptap_init` with placeholder keys: Windows answers `PlatformNotFound` (no `taptap_api.dll`, or TapTap PC not
  running), HTML5 outside TapTap answers `PlatformNotFound`, macOS / Linux `NotSupported`;
- listeners set before init, `taptap_remove_listener`, `taptap_shutdown`;
- HTML5 with `?taptap_mock=1`: GMTapTap's fake `tap` object runs the H5 success paths (login code, Busy on a second
  login, achievements through the listener, every leaderboard call, an unknown board failing with TapTap's 500001).

Results go to the screen, the debug output (`GMTT: ` lines) and `gmtaptap_autotest_log.txt` in the save folder,
ending with `RESULT <passed> passed, <failed> failed, <skipped> skipped`.

| Platform | How | Last result (2026-12-10) |
|---|---|---|
| Windows | `tools/windows/tt_task.ps1 -Root <repo copy>` on a Windows PC (scheduled task in the desktop session) | **46 passed, 0 failed** without `taptap_api.dll`; **46 passed, 0 failed** with the official TapSDK PC 4.6.1 DLL beside the game (`-SdkDll`): the real SDK loaded and answered "no TapTap client" |
| HTML5 | `bash tools/web/run_web.sh` (Igor HTML5 build, headless Edge, two runs) | plain **44 passed, 0 failed**; with `?taptap_mock=1` **85 passed, 0 failed** |
| Android | `tools/build_android.ps1 -Config Autotest`, then install on a device | demo APK built (Default config); not run: no device or emulator was used |
| iOS | `tools/mac/tt_ios_app.sh` (builds only) | the xcframework and the demo app build for the simulator with TapSDK 4.11.3 linked; not run |
| macOS / Linux | macOS: `tools/mac/tt_run_mac.sh` | macOS: 44 passed, 0 failed (every call answers `NotSupported`). Linux: not built |

## What needs your TapTap account (do these by hand)

Prerequisites: a game in the TapTap developer centre (developer.taptap.cn for CN services), its **Client ID** and
**Client Token** in the extension options, your test TapTap account on the game's test whitelist, and each service
turned on in the developer centre. Android: the package name and signing SHA registered. iOS: the bundle id.
Windows: the **Client Public Key**, `taptap_api.dll` (TapSDK PC release) next to the game's exe, and TapTap PC
installed and logged in. Run the **Default** configuration (the demo with buttons) and watch the log.

| # | Check | Platforms | Expect |
|---|---|---|---|
| 1 | **Init** | all | `INIT: success=1`; on Windows started outside TapTap PC with `pc_restart_if_necessary` on: `RestartRequired` and the game relaunches through TapTap PC |
| 2 | **Log in** | Android, iOS, Windows | TapTap's login (app or web) opens; `LOGIN: success=1 account={open_id=... name=...}`. Cancel it once: `status=-8` (Cancelled). Tap twice fast: the second answers Busy |
| 3 | **Current account / log out** | Android, iOS, Windows | after login `logged_in=1`; after `taptap_logout` `logged_in=0` |
| 4 | **Compliance** (CN app) | Android, iOS, Windows | after login press *Compliance*: the real-name window; with an adult test account the listener gets `code=500`. Closing the window: `9002`. Windows: actions arrive as `code=8002` with `action`, `title`, `description` (the game shows them; `action=3` means quit) |
| 5 | **Payment limit** | Android, iOS, Windows | with a minor test account `taptap_compliance_check_payment_limit(600)` answers `allow=false` with TapTap's title / description |
| 6 | **Achievements** | Android, iOS, Windows, H5 | create `demo_first_win` in the developer centre; *Unlock achievement*: the achievement listener gets `success=1 achievement_id=demo_first_win`, and a toast shows (toast: Android/iOS/H5). *Show achievements* opens TapTap's page |
| 7 | **Leaderboards** | Android, iOS, Windows, H5 | create `demo_board`; *Submit score* answers `new_best`/`raw_score`; *Load scores* lists your score with rank 1; *Open leaderboard* opens TapTap's page (not on Windows) |
| 8 | **Cloud save** | Android, iOS, Windows | *Cloud save: upload* answers an `archive` with a `uuid` and `file_id`; *Cloud save: list* shows it; `taptap_cloudsave_get_data(uuid, file_id, path)` writes the same bytes back |
| 9 | **License / DLC** (paid game) | Android, Windows | *License check*: the ownership listener gets `kind=game owned=1` for a buyer; `taptap_dlc_query("<sku>")` lists the DLC with `owned`; `taptap_dlc_purchase` opens TapTap's store page |
| 10 | **Moments** | Android, iOS (CN) | *Moments* opens the embedded community; closing it gives moment listener codes |
| 11 | **Events** | Android, iOS | `taptap_event_log("gm_test", "{\"a\":1}")` shows in TapDB's real-time view within minutes |
| 12 | **H5 mini-game** | TapTap app | upload the HTML5 build as an H5 mini-game (test version), open it in the TapTap app: init `Ok`, login gives a `code` (exchange it on your server with code2Session), achievements and leaderboards as in 6 and 7 |
| 13 | **Global app** | Android, iOS | with `Global` on in the extension options: init and login work; CN-only services answer `NotSupported` |

## Known limits of the checks above

- Android and iOS have only been built / written, never run: their first run on a device is check 1.
- iOS: the demo app was linked with TapTap's frameworks by hand, because the Mac has no CocoaPods. `pod install` with the
  pods in the extension, a signed device build and TapSDK's resource bundles (login / compliance windows) are unchecked.
- On iOS, leaderboard `rank` and `score` are parsed from TapTap's display texts (TapSDK does not expose the numbers
  to Objective-C); `submitted_time` is 0.
