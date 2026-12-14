# TapTap / TapSDK research (2026-12-09)

What TapTap offers a game developer today, what GMTapTap wraps, and what you need from TapTap to use it.
Sources are listed at the end. Versions were current on 2026-12-09.

## What TapTap is

TapTap (易玩 / XD) is a games store and community: the main Android store in mainland China (it hosts the
real-name / anti-addiction system for many CN games), a global app (taptap.io), a PC launcher (TapTap PC,
Windows) and, since 2024, mini-games that run inside the TapTap app. There are **two separate developer
centres** with different apps and keys:

| | China | Global |
|---|---|---|
| Developer centre | developer.taptap.cn | developer.taptap.io |
| SDK region | `TapTapRegion.CN` | `TapTapRegion.GLOBAL` |
| Services | everything below | Login, TapDB analytics, TapTap Payments (Android) |

## The SDKs (TapSDK v4)

| SDK | Version | Platforms | How it ships |
|---|---|---|---|
| TapSDK Android | **4.11.3** (2026-11-30) | Android 5.0+ (API 21) | Maven, group `com.taptap.sdk`, from TapTap's own repo `https://tapsdk-files.tapimg.com/android/maven` (Maven Central stops at 4.11.1). Kotlin 1.7.21+ |
| TapSDK iOS | **4.11.3** | iOS 12+ | SPM `github.com/taptap/tapsdk-frameworks`, or CocoaPods `pod 'TapTapSDK/<Module>', '4.11.3'` (the last version on CocoaPods). Static xcframeworks + resource bundles, mixed ObjC/Swift (all callable from ObjC) |
| TapSDK PC (C) | **4.6.1** (2026-09-14) | Windows x64 only | `taptap_api.dll` + C headers from github.com/taptap/tapsdk-pc-cpp. The game must be started by the TapTap PC client |
| TapTap mini-games | base library 2.x | inside the TapTap app (Android/iOS) | No SDK file: the TapTap runtime injects a global `tap` object (WeChat-style API). **H5 mini-games** are a normal web build (a folder with index.html), so a GameMaker HTML5 export can run there |

No macOS, Linux, console or plain-browser SDK exists. (TapTap login in a plain browser is only possible through
an undocumented OAuth device-code flow that TapTap's own tools use; GMTapTap does not use it.)

## Services and where they work

| Service | CN | Global | Android | iOS | PC (Windows) | H5 mini-game |
|---|---|---|---|---|---|---|
| Init (client id + token) | yes | yes | yes | yes | client id + public key | — (the runtime is already "inited") |
| Login (OAuth MAC token, openid/unionid, name, avatar) | yes | yes (+email) | yes | yes | yes (token + openid only) | `tap.login` code for your server |
| Compliance: real-name + anti-addiction (minors' play-time limits, payment limits) | **CN only** | — | yes | yes | yes (real-name window + actions the game shows) | platform enforces it, no API |
| Achievements | **CN only** | — | yes | yes | yes | yes |
| Leaderboards | CN | — | yes | yes | yes | yes |
| Cloud save (10 MB file + 512 KB cover per save) | CN | — | yes | yes | yes | yes (not wrapped, see below) |
| License (paid game) + DLC | CN | — | yes | — | yes (ownership + DLC store) | — |
| Moments (embedded community) | CN | — | yes | yes | — | — |
| TapDB analytics events | yes | yes | yes | yes | — | — |
| In-app update / review page | CN | — | yes | — | — | — |
| IAP (CN: WeChat/Alipay; Global: TapTap Payments) | yes | yes | Android only | — (use StoreKit) | — | closed beta, needs a 版号 |
| Friends (Relation), online battle, share, ads | CN | — | yes | yes | yes | yes |

## What GMTapTap wraps (v1.0.0)

Init, login, compliance, achievements, leaderboards, cloud save, license + DLC, moments (open + notifications),
TapDB events, update and review. **Not wrapped in v1:** IAP / TapTap Payments (needs a merchant account and a
server to verify orders), friends / Relation, online battle, share, ads, cloud save on H5 (needs the mini-game
file system). They are listed as follow-ups in the README.

## What the user needs from TapTap (never typed or created by these tools)

1. **A developer account** on developer.taptap.cn (China; company or individual with real-name verification) and/or
   developer.taptap.io (global). Creating it, accepting TapTap's agreements and the real-name step are the user's.
2. **A game (app) in the developer centre**: its **Client ID** and **Client Token** (游戏服务 > 应用配置). For TapTap PC
   also the **Client Public Key** and, for local tests, the **`taptap_client_id.txt`** file (游戏服务 > 启动校验).
3. **Each service turned on in the developer centre** (游戏服务 > 开发与构建): 合规认证 (compliance; asks whether the game
   has a 版号/ISBN), 成就 (achievements: create the achievement ids), 排行榜 (leaderboards: ids), 云存档 (cloud save),
   正版验证 / DLC (license; a paid game and DLC SKUs), 内嵌动态 (moments), TapDB.
4. **Android:** the app's package name and signing certificate SHA registered in the developer centre (init fails
   with 1001 CONFIG_ERROR otherwise). **iOS:** the bundle id registered.
5. **Test accounts on the whitelist** (商店 > 版本发布 > 测试 > 内部测试) for anything before release; TapTap PC tests also
   need TapTap PC installed and logged in.
6. **China rules:** a mainland release needs a 版号 (ISBN, game licence) for paid content and IAP, the compliance
   service on, and SDK init only after the player accepted the privacy policy. H5 mini-games need 前置备案 (filing
   merged with ICP, ~20 working days).

## Sources

- TapSDK v4 docs: https://developer.taptap.cn/docs/sdk/ (integration-guides/android, /ios; taptap-login, anti-addiction,
  achievement, tap-leaderboard, tap-cloudsave, copyright-verification, embedded-moments, tapdb development guides)
- Global docs: https://developer.taptap.io/docs/sdk/
- Release notes: https://developer.taptap.cn/docs/sdk/start/release-notes/android/ and /ios/
- Android Maven repo: https://tapsdk-files.tapimg.com/android/maven/com/taptap/sdk/
- iOS: https://github.com/taptap/tapsdk-frameworks, https://trunk.cocoapods.org/api/v1/pods/TapTapSDK
- PC: https://developer.taptap.cn/docs/pc/cpp-sdk/overview/ and https://github.com/taptap/tapsdk-pc-cpp
- Mini-games: https://developer.taptap.cn/minigameapidoc/
- OAuth (server side): https://developer.taptap.cn/docs/sdk/taptap-login/taptap-oauth/
