# GMTapTap

[TapTap](https://www.taptap.cn) (China and global games store, community and PC launcher) for GameMaker: TapSDK v4
login, compliance (China real-name and anti-addiction), achievements, leaderboards, cloud save, license and DLC,
moments (embedded community), TapDB events, in-app update and review. One GML API (`taptap_*`) on every platform;
every result comes back through a callback on the game thread.

What TapTap offers and what you need from TapTap (developer account, keys, services to turn on): [docs/RESEARCH.md](docs/RESEARCH.md).
What has been checked and how to check the rest with your account: [TESTING.md](TESTING.md).

| Platform | TapSDK | Built | Autotest (no TapTap account) |
|---|---|---|---|
| Android | TapSDK Android **4.11.3** (Gradle, TapTap's Maven repo) | demo APK (Igor + Gradle, debug key, 53.5 MB); `GMTapTap` and TapSDK are in `classes.dex` | not run: no device or emulator was used |
| iOS | TapSDK iOS **4.11.3** (`pod 'TapTapSDK/<Module>'`) | `iOSSourceFromMac/GMTapTap.zip` (device arm64 + simulator); the demo app builds and links with TapSDK for the simulator (frameworks linked by hand, no CocoaPods) | not run: no device, and the iOS 27 simulator can't launch GameMaker 2024.14 games |
| Windows | TapSDK PC **4.6.1** (`taptap_api.dll`, loaded at run time) | DLL (MSVC, x64) | **46 passed, 0 failed**, both without the DLL and with the official DLL (no TapTap PC client running) |
| HTML5 | TapTap **H5 mini-games** (the `tap` object TapTap injects) | yes | **44 passed** plain; **85 passed** with the test mock (`?taptap_mock=1`) |
| macOS, Linux | no TapSDK exists: every call answers `NotSupported` | macOS: `libGMTapTap.dylib` (arm64 + x86_64). Linux: not built | macOS autotest 44 passed, 0 failed. Linux: not run |

Nothing has run against a real TapTap app yet: that needs your Client ID / Token (and a device, or TapTap PC).

## When to use it

**A good choice for:**

- Games for the TapTap store in China: login, real-name and play-time checks, achievements and cloud saves.
- One set of functions for Android, iPhone, TapTap's Windows program and its web mini-games.

**Better with something else:**

- Games sold only outside China: most of TapTap's services, such as achievements and leaderboards, work only in its Chinese store.
- In-app purchases through TapTap: they are not in this version, so you would have to use TapTap's own SDK for them.
- A quick release without testing time: nothing has run against a real TapTap game yet, only without an account or with a stand-in.

## Quick start

1. Put the extension in your game: the `GMTapTap` and `ExtensionCore` extensions and the scripts `GMTapTap_API`,
   `GMTapTap_Tools`, `GMTapTap_web`, `ExtensionCore_api`, `ExtensionCore_exports`.
2. Extension options: **ClientId**, **ClientToken** (developer centre > 游戏服务 > 应用配置), **Global** (on for a
   developer.taptap.io app), and for Windows **PcPublicKey**.
3. Windows: copy `taptap_api.dll` from TapTap's TapSDK PC release next to the game's exe (it is not bundled).
4. In the first object of your first room:

```gml
// Listeners first: TapTap may call back during init. Bind them to a struct, not an instance.
taptap_compliance_set_listener(function(_r) {
    if (_r.code == TapTapComplianceCode.LoginSuccess) start_game();
    if (_r.code == TapTapComplianceCode.Action && _r.action == TapTapComplianceAction.Exit) game_end();   // TapTap PC
});

var _config = taptap_config_from_options();            // ClientId, ClientToken, Global, PcPublicKey
_config.enable_log = true;
taptap_init(_config, function(_r) {
    if (!_r.success) show_debug_message("TapTap: " + _r.error_message);
});
```

Log in, then (CN apps) start the real-name / anti-addiction check with the player's `open_id`:

```gml
taptap_login("public_profile", function(_r) {
    if (_r.success) taptap_compliance_startup(_r.account.open_id);
    else if (_r.status == TapTapStatus.Cancelled) show_debug_message("cancelled");
});
```

Results of one-shot calls come in one callback, called exactly once, with `success`, `status` (`TapTapStatus`),
`error_code` (TapTap's own code, 0 when there is none) and `error_message`, plus the call's own fields:

```gml
taptap_leaderboard_submit_score("my_board", 1200, function(_r) { if (_r.success && _r.new_best) show_debug_message("best!"); });
taptap_leaderboard_load_scores("my_board", TapTapCollection.Public, "", "", function(_r) {
    if (_r.success) for (var _i = 0; _i < array_length(_r.scores); _i++) show_debug_message(_r.scores[_i].name + " " + _r.scores[_i].score_display);
});
```

## The API

Every function returns a `TapTapStatus` right away (`Ok`, `NotInitialized`, `NotSupported`, `InvalidArgument`,
`AlreadyInitialized`, `NoActivity`, `Busy`, `NotLoggedIn`, `Cancelled`, `RestartRequired`, `PlatformNotFound`,
`SdkError`); `taptap_get_last_error()` says why it was not `Ok`.

| Group | Functions |
|---|---|
| Setup | `taptap_init(TapTapConfig, cb)`, `taptap_is_initialized`, `taptap_is_supported`, `taptap_get_backend` (`android`, `ios`, `pc`, `minigame`, `none`), `taptap_get_version`, `taptap_get_last_error`, `taptap_shutdown` |
| Listeners (called every time) | `taptap_set_system_listener` (TapTap PC state), `taptap_compliance_set_listener`, `taptap_achievement_set_listener`, `taptap_leaderboard_set_listener`, `taptap_cloudsave_set_listener`, `taptap_license_set_listener`, `taptap_moment_set_listener`, `taptap_remove_listener(TapTapListener)` |
| Login | `taptap_login(scopes, cb)`, `taptap_get_current_account(cb)`, `taptap_logout` |
| Compliance (CN) | `taptap_compliance_startup(open_id)`, `taptap_compliance_exit`, `taptap_compliance_get_age_range`, `taptap_compliance_get_remaining_time`, `taptap_compliance_check_payment_limit(fen, cb)`, `taptap_compliance_submit_payment(fen, cb)` |
| Achievements (CN) | `taptap_achievement_unlock(id)`, `taptap_achievement_increment(id, steps)`, `taptap_achievement_show`, `taptap_achievement_set_toast_enabled` — results arrive in the achievement listener |
| Leaderboards (CN) | `taptap_leaderboard_open(id, collection)`, `_submit_score(id, score, cb)`, `_load_scores(id, collection, page, period, cb)`, `_load_player_score`, `_load_centered_scores(…, max_count, cb)`, `_show_user_profile(open_id, union_id)` |
| Cloud save (CN) | `taptap_cloudsave_list(cb)`, `_create(TapTapArchiveMeta, data_path, cover_path, cb)`, `_update(uuid, …)`, `_delete(uuid, cb)`, `_get_data(uuid, file_id, target_path, cb)`, `_get_cover(…)` — files, not buffers: `taptap_save_path("slot1.sav")` |
| License and DLC (CN) | `taptap_license_check(force)`, `taptap_dlc_query("a,b", cb)`, `taptap_dlc_purchase(id, cb)` |
| Moments (CN) | `taptap_moment_open(scene)`, `_close`, `_fetch_notification`, `_publish(text, image_path)` |
| Events (TapDB) | `taptap_event_log(name, json)`, `taptap_event_set_user(id, json)`, `taptap_event_clear_user`, `taptap_event_add_common(json)` |
| Update / review (CN, Android) | `taptap_update_check_force`, `taptap_update_open`, `taptap_review_open` |
| Helpers (`GMTapTap_Tools`) | `taptap_config_from_options()`, `taptap_status_name(status)`, `taptap_save_path(name)` |

Arguments, fields and callback payloads are documented in `extensions/GMTapTap/source/spec.gmidl` and the
generated `GMTapTap_API` script. Services marked CN answer `NotSupported` in a Global app.

### Rules that hold everywhere

- **Callbacks are the queue.** Nothing to poll. One-shot callbacks run exactly once, also on failure and on platforms
  without TapSDK, and a failed result still has every field (empty values, `undefined` structs, `[]` arrays).
- **Listeners keep what arrives before you set them** (up to 32 payloads each) and deliver it when you set them.
- A second login (or DLC purchase / query) while one runs answers `Busy`.

### Per platform

| | Android | iOS | Windows (TapTap PC) | HTML5 (H5 mini-game) |
|---|---|---|---|---|
| Login | full account | full account | `open_id` + token (no name / avatar) | `code` only: exchange it on your server |
| Compliance | yes | yes | real-name window; play-time actions arrive as `code=8002` for the game to show | TapTap enforces it; `NotSupported` |
| Achievements, leaderboards | yes | yes (`rank` / `score` parsed from TapTap's display text) | yes (no toast, no leaderboard UI) | yes |
| Cloud save | yes | yes | yes | `NotSupported` |
| License / DLC | yes | `NotSupported` (no iOS module) | yes (purchase opens the store page) | `NotSupported` |
| Moments, events | yes | yes | `NotSupported` | `NotSupported` |
| Update, review | yes | `NotSupported` | `NotSupported` | `NotSupported` |

**Windows:** the game must be started by TapTap PC. With `pc_restart_if_necessary` (default on) `taptap_init`
answers `RestartRequired` when it was not: TapTap PC relaunches it, so end the game. For local tests put TapTap's
`taptap_client_id.txt` next to the exe. Without `taptap_api.dll` or TapTap PC every call answers `PlatformNotFound`.

**HTML5:** only inside the TapTap app as an H5 mini-game; in an ordinary browser `taptap_init` answers
`PlatformNotFound`. For tests, `?taptap_mock=1` in the URL installs a small fake `tap` (never inside TapTap).

## Building

Made with extgen (YoYo's extension generator). Edit only `spec.gmidl`, `source/src/`, `AndroidSource/Java/GMTapTap.java`
and `GMTapTap.js`, then regenerate:

| What | How |
|---|---|
| GML wrappers, C++ / Java / ObjC glue | `tools/windows/tt_extgen.sh` (runs extgen on the Windows PC on a copy, then `tools/patch_extcore_web.pl`) |
| Windows DLL | Windows PC: `tools/windows/tt_build.ps1 -Root <repo copy>` (CMake preset `win-x64-release`) |
| iOS xcframework + demo app | Mac: `tools/mac/fetch_tapsdk_ios.sh` once, then `tools/mac/tt_ios_app.sh` |
| macOS dylib + autotest | Mac: `tools/mac/tt_run_mac.sh` |
| Android | nothing to build: the Java compiles with the game. Demo APK: `tools/build_android.ps1 [-Config Autotest]` |
| Demo project files | `python tools/gen_demo_yy.py source/GMTapTap_gml` (never gm-cli resourcetool) |

Autotests (`Autotest` configuration): `tools/windows/tt_task.ps1 [-SdkDll taptap_api.dll]` (Windows PC),
`tools/web/run_web.sh` (HTML5, laptop, headless Edge).

## Not in v1.0.0

IAP / TapTap Payments (needs a merchant account and order verification on a server), friends (Relation), online
battle, share, ads, H5 cloud save (TapTap's mini-game file system), a macOS / Linux backend (TapTap has none).

**Never tried with a real TapTap game.** TapTap gives test keys only to verified developers, so everything above ran on
a simulated SDK or without an account.

## Support

GMTapTap is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva Games
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.

## License

GMTapTap: free to use, also in games you sell. Your game's credits must say "Uses GMTapTap by Kaguva Games". See [LICENSE](LICENSE).
TapSDK is TapTap's, under its own terms; it is fetched by Gradle and CocoaPods or
copied by you (`taptap_api.dll`), never bundled here.
