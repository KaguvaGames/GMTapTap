// GMTapTap on iOS: the generated GMTapTapInterface over TapSDK iOS 4.11.3 (Objective-C and Swift-generated headers).
//
// The game gets TapSDK from CocoaPods (the extension's <YYIosCocoaPods> injection); this static library is compiled
// against the same version's headers only (third_party/tapsdk_ios). Objective-C messages bind at run time.
//
// Threads: GameMaker calls these methods on the main thread; TapSDK answers on its own queues or the main thread.
// gm::wire::GMFunction is thread-safe and ExtensionCore queues every call for the game's thread.
// Every one-shot callback is called exactly once, also when the call fails before reaching TapSDK.
//
// TapSDK iOS has no license / DLC, in-app update or review modules: those answer NotSupported (Android and Windows
// have them). Leaderboard scores expose only their display texts to Objective-C: rank and score are parsed from
// rankDisplay / scoreDisplay (0 when they hold no number); submitted_time is 0.
//
// Achievements live in GMTapTap_ios_achievement.mm (two TapSDK headers clash).

#import "GMTapTap_ios.h"
#import "GMTapTap_ios_achievement.h"

#import <UIKit/UIKit.h>
#import <WebKit/WebKit.h>
#import <objc/runtime.h>
#import <TapTapCoreSDK/TapTapCoreSDK.h>
#import <TapTapCoreSDK/TapTapSDK.h>
#import <TapTapCoreSDK/TapTapEvent.h>
#import <TapTapLoginSDK/TapTapLoginSDK-Swift.h>
#import <TapTapComplianceSDK/TapTapCompliance.h>
#import <TapTapComplianceSDK/TapTapComplianceOptions.h>
#import <TapTapLeaderboardSDK/TapTapLeaderboardSDK-Swift.h>
#import <TapTapCloudSaveSDK/TapTapCloudSaveSDK-Swift.h>
#import <TapTapMomentSDK/TapTapMomentSDK.h>
#import <TapTapMomentSDK/TapTapMomentPostData.h>

#include "common/GMTapTap_common.h"

#include <atomic>
#include <memory>
#include <string>
#include <vector>

using gm::wire::ArrayStream;
using gm::wire::GMFunction;
using gm::wire::StructStream;
using namespace gm_enums;
using namespace gm_structs;

namespace
{
    constexpr int64_t kInitFallbackSeconds = 10;

    std::string str(NSString* s) { return s && s.UTF8String ? std::string(s.UTF8String) : std::string(); }

    NSString* ns(std::string_view s)
    {
        NSString* r = [[NSString alloc] initWithBytes:s.data() length:s.size() encoding:NSUTF8StringEncoding];
        return r ? r : @"";
    }

    // "" -> @{} (good); a JSON object -> it; anything else -> nil, good = false
    NSDictionary* json_object(std::string_view text, bool& good)
    {
        good = true;
        if (text.empty()) return @{};
        NSData* d = [ns(text) dataUsingEncoding:NSUTF8StringEncoding];
        id o = d ? [NSJSONSerialization JSONObjectWithData:d options:0 error:nil] : nil;
        if (![o isKindOfClass:[NSDictionary class]]) { good = false; return nil; }
        return o;
    }

    // ------------------------------------------------------------------------------------------------ state

    std::mutex g_lock;
    bool g_initialized = false;                // under g_lock
    bool g_init_running = false;               // under g_lock
    bool g_is_cn = true;
    std::shared_ptr<GMFunction> g_login;       // under g_lock: the running login's callback
    gmtt::Listeners g_listeners;

    enum : int { L_SYSTEM = 0, L_COMPLIANCE, L_ACHIEVEMENT, L_LEADERBOARD, L_CLOUDSAVE, L_OWNERSHIP, L_MOMENT };

    bool initialized()
    {
        std::lock_guard<std::mutex> lock(g_lock);
        return g_initialized;
    }

    TapTapStatus ok()
    {
        gmtt::set_last_error(std::string());
        return TapTapStatus::Ok;
    }

    TapTapStatus fail(TapTapStatus status, const char* fn, const std::string& what)
    {
        std::string text = std::string(fn) + ": " + what;
        NSLog(@"GMTapTap: %s", text.c_str());
        gmtt::set_last_error(text);
        return status;
    }

    using Extra = void (*)(StructStream&);

    TapTapStatus fail_cb(TapTapStatus status, const char* fn, const std::string& what, const GMFunction& cb, Extra extra,
                         double code = 0)
    {
        fail(status, fn, what);
        StructStream r = gmtt::make_result((std::int32_t)status, gmtt::last_error(), code);
        extra(r);
        cb.call(r);
        return status;
    }

    TapTapStatus not_init(const char* fn) { return fail(TapTapStatus::NotInitialized, fn, "call taptap_init first"); }
    TapTapStatus need_cn(const char* fn)
    {
        return fail(TapTapStatus::NotSupported, fn, "this TapTap service is for mainland China (TapTapRegion.CN) apps only");
    }
    TapTapStatus no_module(const char* fn) { return fail(TapTapStatus::NotSupported, fn, "TapSDK iOS has no such module"); }

    // ---- the fields each result carries when it failed (the same as the other platforms)
    void x_none(StructStream&) {}
    void x_init(StructStream& r) { r.add("restart_required", false); }
    void x_login(StructStream& r) { r.addUndefined("account"); r.add("code", std::string()); }
    void x_account(StructStream& r) { r.add("logged_in", false); r.addUndefined("account"); }
    void x_payment(StructStream& r) { r.add("allow", false); r.add("title", std::string()); r.add("description", std::string()); }
    void x_submit(StructStream& r)
    {
        r.add("leaderboard_id", std::string()); r.add("period_token", std::string()); r.add("new_best", false);
        r.add("raw_score", 0.0); r.add("score_display", std::string());
    }
    void x_scores(StructStream& r) { r.addUndefined("board"); r.add("scores", ArrayStream()); r.add("next_page", std::string()); }
    void x_player_score(StructStream& r) { r.addUndefined("board"); r.addUndefined("score"); }
    void x_centered(StructStream& r) { r.addUndefined("board"); r.add("scores", ArrayStream()); }
    void x_saves(StructStream& r) { r.add("saves", ArrayStream()); }
    void x_archive(StructStream& r) { r.addUndefined("archive"); }
    void x_uuid(StructStream& r) { r.add("uuid", std::string()); }
    void x_file(StructStream& r) { r.add("path", std::string()); r.add("size", 0.0); }
    void x_dlcs(StructStream& r) { r.add("dlcs", ArrayStream()); }
    void x_purchase(StructStream& r) { r.add("dlc_id", std::string()); r.add("purchased", false); }

    // A one-shot answer: whichever path answers first wins
    struct Once
    {
        GMFunction cb;
        std::atomic<bool> done{false};
        explicit Once(const GMFunction& f) : cb(f) {}
        bool take() { return !done.exchange(true); }
        void send(const StructStream& r) { if (take()) cb.call(r); }
        void fail(TapTapStatus status, const char* fn, const std::string& what, Extra extra, double code = 0)
        {
            if (!take()) return;
            std::string text = std::string(fn) + ": " + what;
            gmtt::set_last_error(text);
            StructStream r = gmtt::make_result((std::int32_t)status, text, code);
            extra(r);
            cb.call(r);
        }
    };
    using OncePtr = std::shared_ptr<Once>;

    void on_main(dispatch_block_t b)
    {
        if ([NSThread isMainThread]) b();
        else dispatch_async(dispatch_get_main_queue(), b);
    }

    // ------------------------------------------------------------------------------------------------ structs

    StructStream account_struct(TapTapAccount* a)
    {
        UserInfo* u = a.userInfo;
        AccessToken* t = a.accessToken;
        std::string scopes = t.scopeArray ? str([t.scopeArray componentsJoinedByString:@","]) : str(t.scope);
        StructStream s;
        s.add("open_id", str(u.openId));
        s.add("union_id", str(u.unionId));
        s.add("name", str(u.name));
        s.add("avatar", str(u.avatar));
        s.add("email", str(u.email));
        s.add("kid", str(t.kid));
        s.add("mac_key", str(t.macKey));
        s.add("token_type", str(t.tokenType));
        s.add("mac_algorithm", str(t.macAlgorithm));
        s.add("scopes", scopes);
        return s;
    }

    double number_in(NSString* text)
    {
        if (!text.length) return 0;
        NSCharacterSet* other = [[NSCharacterSet characterSetWithCharactersInString:@"-0123456789."] invertedSet];
        return [[text componentsSeparatedByCharactersInSet:other] componentsJoinedByString:@""].doubleValue;
    }

    StructStream score_struct(TapTapLeaderboardScore* sc)
    {
        TapTapLeaderboardUser* u = sc.user;
        StructStream s;
        s.add("rank", number_in(sc.rankDisplay));
        s.add("rank_display", str(sc.rankDisplay));
        s.add("score", number_in(sc.scoreDisplay));
        s.add("score_display", str(sc.scoreDisplay));
        s.add("submitted_time", 0.0);
        s.add("name", str(u.name));
        s.add("avatar", str(u.avatar));
        s.add("open_id", str(u.openId));
        s.add("union_id", str(u.unionId));
        return s;
    }

    void add_board(StructStream& r, TapTapLeaderboardInfo* b)
    {
        if (!b) { r.addUndefined("board"); return; }
        StructStream s;
        s.add("leaderboard_id", str(b.id));
        s.add("name", str(b.name));
        s.add("period_token", str(b.period.periodToken));
        s.add("period_display", str(b.period.display));
        r.add("board", s);
    }

    ArrayStream scores_array(NSArray<TapTapLeaderboardScore*>* list)
    {
        ArrayStream a;
        NSUInteger n = 0;
        for (TapTapLeaderboardScore* sc in list) {
            if (++n > 1000) break;
            a.push(score_struct(sc));
        }
        return a;
    }

    StructStream archive_struct(ArchiveData* a)
    {
        StructStream s;
        s.add("uuid", str(a.uuid));
        s.add("file_id", str(a.fileId));
        s.add("name", str(a.name));
        s.add("summary", str(a.summary));
        s.add("extra", str(a.extra));
        s.add("playtime", (double)a.playtime);
        s.add("save_size", (double)a.saveSize);
        s.add("cover_size", (double)a.coverSize);
        s.add("created_time", (double)a.createdTime);
        s.add("modified_time", (double)a.modifiedTime);
        return s;
    }

    TapTapLeaderboardCollection* collection(TapTapCollection c)
    {
        return c == TapTapCollection::Friends ? [TapTapLeaderboardCollection friends] : [TapTapLeaderboardCollection public];
    }

    bool file_exists(std::string_view path)
    {
        BOOL dir = NO;
        return !path.empty() && [[NSFileManager defaultManager] fileExistsAtPath:ns(path) isDirectory:&dir] && !dir;
    }

    // Leaderboard and cloud-save calls answer NotInitialized / NotSupported (Global apps) through their callback
    bool ready_cb(const char* fn, const GMFunction& cb, Extra extra)
    {
        if (!initialized()) { fail_cb(TapTapStatus::NotInitialized, fn, "call taptap_init first", cb, extra); return false; }
        if (!g_is_cn) {
            fail_cb(TapTapStatus::NotSupported, fn, "this TapTap service is for mainland China (TapTapRegion.CN) apps only", cb, extra);
            return false;
        }
        return true;
    }
}

// ====================================================================================================================
// TapSDK delegates and request callbacks
// ====================================================================================================================

@interface GMTTInitCallback : NSObject <TapInitCallback>
@property (nonatomic, copy) void (^onDone)(NSInteger code, NSString* message, BOOL success);
@end
@implementation GMTTInitCallback
- (void)onInitSuccess { if (self.onDone) self.onDone(0, @"", YES); }
- (void)onInitFail:(NSInteger)errorCode errorMsg:(NSString*)errorMsg { if (self.onDone) self.onDone(errorCode, errorMsg, NO); }
@end

@interface GMTTServiceDelegate : NSObject <TapTapComplianceDelegate, TapTapLeaderboardCallback,
                                           TapTapCloudSaveCallback, TapTapMomentDelegate>
@end
@implementation GMTTServiceDelegate
- (void)complianceCallbackWithCode:(TapComplianceResultHandlerCode)code extra:(NSString*)extra
{
    StructStream p;
    p.add("code", (std::int32_t)code);
    p.add("extra", str(extra));
    p.add("action", (std::int32_t)0);
    p.add("title", std::string());
    p.add("description", std::string());
    p.add("duration_seconds", 0.0);
    g_listeners.deliver(L_COMPLIANCE, p);
}
- (void)onLeaderboardResultWithCode:(NSInteger)code message:(NSString*)message
{
    StructStream p;
    p.add("code", (std::int32_t)code);
    p.add("message", str(message));
    g_listeners.deliver(L_LEADERBOARD, p);
}
- (void)onResult:(NSInteger)resultCode
{
    StructStream p;
    p.add("code", (std::int32_t)resultCode);
    g_listeners.deliver(L_CLOUDSAVE, p);
}
- (void)onMomentCallbackWithCode:(NSInteger)code msg:(NSString*)msg
{
    StructStream p;
    p.add("code", (std::int32_t)code);
    p.add("message", str(msg));
    g_listeners.deliver(L_MOMENT, p);
}
@end

typedef bool (*GMTTBuild)(id data, StructStream& r);

// One leaderboard request: build turns TapSDK's data into the result fields
@interface GMTTLeaderboardRequest : NSObject <TapTapLeaderboardResponseCallback>
{
    @public
    OncePtr once;
    const char* fn;
    Extra extra;
    GMTTBuild build;
}
@end
@implementation GMTTLeaderboardRequest
- (void)onSuccessWithData:(id)data
{
    StructStream r = gmtt::ok_result();
    if (!build(data, r)) { once->fail(TapTapStatus::SdkError, fn, "unexpected TapSDK answer", extra); return; }
    once->send(r);
}
- (void)onFailureWithCode:(NSInteger)code message:(NSString*)message
{
    once->fail(code == 500102 ? TapTapStatus::NotLoggedIn : TapTapStatus::SdkError, fn, str(message), extra, (double)code);
}
@end

// One cloud-save request
@interface GMTTSaveRequest : NSObject <TapTapCloudSaveRequestCallback>
{
    @public
    OncePtr once;
    const char* fn;
    Extra extra;
    std::string target;
}
@end
@implementation GMTTSaveRequest
- (void)archive:(ArchiveData*)a
{
    StructStream r = gmtt::ok_result();
    if (a) r.add("archive", archive_struct(a)); else r.addUndefined("archive");
    once->send(r);
}
- (void)onArchiveCreatedWithArchive:(ArchiveData*)archive { [self archive:archive]; }
- (void)onArchiveUpdatedWithArchive:(ArchiveData*)archive { [self archive:archive]; }
- (void)onArchiveDeletedWithArchive:(ArchiveData*)archive
{
    StructStream r = gmtt::ok_result();
    r.add("uuid", str(archive.uuid));
    once->send(r);
}
- (void)onArchiveListResultWithArchives:(NSArray<ArchiveData*>*)archives
{
    ArrayStream a;
    NSUInteger n = 0;
    for (ArchiveData* d in archives) { if (++n > 1000) break; a.push(archive_struct(d)); }
    StructStream r = gmtt::ok_result();
    r.add("saves", a);
    once->send(r);
}
- (void)file:(NSData*)data
{
    NSString* path = ns(target);
    [[NSFileManager defaultManager] createDirectoryAtPath:[path stringByDeletingLastPathComponent]
                              withIntermediateDirectories:YES attributes:nil error:nil];
    if (![(data ? data : [NSData data]) writeToFile:path atomically:YES]) {
        once->fail(TapTapStatus::InvalidArgument, fn, "could not write " + target, extra);
        return;
    }
    StructStream r = gmtt::ok_result();
    r.add("path", target);
    r.add("size", (double)data.length);
    once->send(r);
}
- (void)onArchiveDataResultWithArchiveUUID:(NSString*)u archiveFileID:(NSString*)f data:(NSData*)data { [self file:data]; }
- (void)onArchiveCoverResultWithArchiveUUID:(NSString*)u archiveFileID:(NSString*)f coverData:(NSData*)coverData { [self file:coverData]; }
- (void)onRequestErrorWithErrorCode:(NSInteger)errorCode errorMessage:(NSString*)errorMessage
{
    once->fail(TapTapStatus::SdkError, fn, str(errorMessage), extra, (double)errorCode);
}
@end

static GMTTServiceDelegate* g_delegate = nil;         // TapSDK may keep delegates weak: kept alive here
static GMTTInitCallback* g_init_callback = nil;
static NSMutableSet* g_requests = nil;                // request callbacks, kept alive until the next 256

static void keep(id request)
{
    @synchronized([GMTTServiceDelegate class]) {
        if (!g_requests) g_requests = [NSMutableSet set];
        if (g_requests.count > 256) [g_requests removeAllObjects];
        [g_requests addObject:request];
    }
}

static GMTTLeaderboardRequest* lb_request(const char* fn, const GMFunction& cb, Extra extra, GMTTBuild build)
{
    GMTTLeaderboardRequest* r = [GMTTLeaderboardRequest new];
    r->once = std::make_shared<Once>(cb);
    r->fn = fn;
    r->extra = extra;
    r->build = build;
    keep(r);
    return r;
}

static GMTTSaveRequest* save_request(const char* fn, const GMFunction& cb, Extra extra, std::string target = std::string())
{
    GMTTSaveRequest* r = [GMTTSaveRequest new];
    r->once = std::make_shared<Once>(cb);
    r->fn = fn;
    r->extra = extra;
    r->target = std::move(target);
    keep(r);
    return r;
}

static ArchiveMetadata* metadata(const TapTapArchiveMeta& m)
{
    return [[ArchiveMetadata alloc] initWithName:ns(m.name) summary:ns(m.summary) extra:ns(m.extra.value_or(std::string()))
                                        playtime:(int64_t)m.playtime.value_or(0)];
}

// The TapTap app answers a login through the game's openURL: GMTapTap adds itself to the app delegate
static void hook_app_delegate()
{
    static bool hooked = false;
    if (hooked) return;
    id<UIApplicationDelegate> delegate = UIApplication.sharedApplication.delegate;
    if (!delegate) return;
    hooked = true;
    Class cls = [delegate class];
    SEL sel = @selector(application:openURL:options:);
    Method m = class_getInstanceMethod(cls, sel);
    IMP original = m ? method_getImplementation(m) : nullptr;
    IMP replacement = imp_implementationWithBlock(^BOOL(id self_, UIApplication* app, NSURL* url, NSDictionary* options) {
        if ([TapTapLogin openWithUrl:url]) return YES;
        if (original) return ((BOOL(*)(id, SEL, UIApplication*, NSURL*, NSDictionary*))(void*)original)(self_, sel, app, url, options);
        return NO;
    });
    if (!class_addMethod(cls, sel, replacement, "B@:@@@")) method_setImplementation(m, replacement);
}

@interface GMTTLinkHook : NSObject
@end
@implementation GMTTLinkHook
+ (void)load
{
    [[NSNotificationCenter defaultCenter] addObserverForName:UIApplicationDidFinishLaunchingNotification object:nil
                                                       queue:nil usingBlock:^(NSNotification*) { hook_app_delegate(); }];
}
@end

// ====================================================================================================================
// GMTapTap
// ====================================================================================================================

@implementation GMTapTap

- (bool)taptap_is_supported { return true; }
- (std::string)taptap_get_version { return std::string("GMTapTap " GMTAPTAP_VERSION " (iOS, TapSDK ") + str([TapTapSDK version]) + ")"; }
- (std::string)taptap_get_backend { return "ios"; }
- (std::string)taptap_get_last_error { return gmtt::last_error(); }
- (bool)taptap_is_initialized { return initialized(); }

- (TapTapStatus)taptap_init:(const TapTapConfig&)c callback:(GMFunction)callback
{
    const char* fn = "taptap_init";
    {
        std::lock_guard<std::mutex> lock(g_lock);
        if (g_initialized || g_init_running)
            return fail_cb(TapTapStatus::AlreadyInitialized, fn, "already initialized", callback, x_init);
    }
    if (c.client_id.empty()) return fail_cb(TapTapStatus::InvalidArgument, fn, "client_id is empty", callback, x_init);
    if (c.client_token.empty()) return fail_cb(TapTapStatus::InvalidArgument, fn, "client_token is empty", callback, x_init);
    if (c.region != (std::int32_t)TapTapRegion::CN && c.region != (std::int32_t)TapTapRegion::Global)
        return fail_cb(TapTapStatus::InvalidArgument, fn, "region must be TapTapRegion.CN or TapTapRegion.Global", callback, x_init);
    {
        std::lock_guard<std::mutex> lock(g_lock);
        g_init_running = true;
    }
    g_is_cn = c.region == (std::int32_t)TapTapRegion::CN;
    OncePtr once = std::make_shared<Once>(callback);
    void (^finish)(BOOL, NSInteger, NSString*) = ^(BOOL success, NSInteger code, NSString* message) {
        {
            std::lock_guard<std::mutex> lock(g_lock);
            if (once->done) return;
            g_init_running = false;
            if (success) g_initialized = true;
        }
        if (success) {
            StructStream r = gmtt::ok_result();
            r.add("restart_required", false);
            once->send(r);
        } else {
            once->fail(TapTapStatus::SdkError, "taptap_init", str(message), x_init, (double)code);
        }
    };
    TapTapConfig config = c;
    on_main(^{
        @try {
            hook_app_delegate();
            TapTapSdkOptions* o = [TapTapSdkOptions new];
            o.clientId = ns(config.client_id);
            o.clientToken = ns(config.client_token);
            o.region = g_is_cn ? TapTapRegionTypeCN : TapTapRegionTypeOverseas;
            o.preferredLanguage = (TapLanguageType)config.preferred_language.value_or(0);
            if (config.game_version && !config.game_version->empty()) o.gameVersion = ns(*config.game_version);
            o.enableLog = config.enable_log.value_or(false);
            if (config.portrait)
                o.screenOrientation = *config.portrait ? TapTapScreenOrientationPortrait : TapTapScreenOrientationLandscape;

            NSMutableArray* other = [NSMutableArray array];
            TapTapEventOptions* ev = [TapTapEventOptions new];
            ev.enableTapTapEvent = config.enable_event.value_or(true);
            if (config.channel && !config.channel->empty()) ev.channel = ns(*config.channel);
            [other addObject:ev];
            if (g_is_cn) {
                TapTapComplianceOptions* co = [TapTapComplianceOptions new];
                co.showSwitchAccount = config.compliance_show_switch_account.value_or(false);
                co.useAgeRange = config.compliance_use_age_range.value_or(true);
                [other addObject:co];
                [other addObject:gmtt_ios_achievement::options(config.achievement_toast.value_or(true))];
            }

            g_init_callback = [GMTTInitCallback new];
            g_init_callback.onDone = ^(NSInteger code, NSString* message, BOOL success) { finish(success, code, message); };
            [TapTapSDK addInitCallback:g_init_callback];
            [TapTapSDK initWithOptions:o otherOptions:other];

            if (!g_delegate) {
                g_delegate = [GMTTServiceDelegate new];
                if (g_is_cn) {
                    [TapTapCompliance registerComplianceDelegate:g_delegate];
                    gmtt_ios_achievement::register_callback([](StructStream& p) { g_listeners.deliver(L_ACHIEVEMENT, p); });
                    [TapTapLeaderboard registerLeaderboardCallbackWithCallback:g_delegate];
                    [TapTapCloudSave registerCloudSaveCallback:g_delegate];
                    [TapTapMoment setDelegate:g_delegate];
                }
            }
            // If TapSDK reports nothing, initWithOptions returning without an exception is the answer
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, kInitFallbackSeconds * (int64_t)NSEC_PER_SEC), dispatch_get_main_queue(), ^{
                finish(YES, 0, @"");
            });
        } @catch (NSException* e) {
            finish(NO, 0, e.reason ? e.reason : e.name);
        }
    });
    return ok();
}

- (void)taptap_shutdown
{
    // TapSDK has no shutdown: drop what calls back into GML
    g_listeners.clear();
    std::lock_guard<std::mutex> lock(g_lock);
    g_login.reset();
}

// ------------------------------------------------------------------------------------------------ listeners

- (TapTapStatus)taptap_set_system_listener:(GMFunction)callback { g_listeners.set(L_SYSTEM, callback); return ok(); }
- (TapTapStatus)taptap_compliance_set_listener:(GMFunction)callback { g_listeners.set(L_COMPLIANCE, callback); return ok(); }
- (TapTapStatus)taptap_achievement_set_listener:(GMFunction)callback { g_listeners.set(L_ACHIEVEMENT, callback); return ok(); }
- (TapTapStatus)taptap_leaderboard_set_listener:(GMFunction)callback { g_listeners.set(L_LEADERBOARD, callback); return ok(); }
- (TapTapStatus)taptap_cloudsave_set_listener:(GMFunction)callback { g_listeners.set(L_CLOUDSAVE, callback); return ok(); }
- (TapTapStatus)taptap_license_set_listener:(GMFunction)callback { g_listeners.set(L_OWNERSHIP, callback); return ok(); }
- (TapTapStatus)taptap_moment_set_listener:(GMFunction)callback { g_listeners.set(L_MOMENT, callback); return ok(); }

- (TapTapStatus)taptap_remove_listener:(TapTapListener)listener
{
    if ((int)listener < 0 || (int)listener >= gmtt::kListenerCount)
        return fail(TapTapStatus::InvalidArgument, "taptap_remove_listener", "unknown TapTapListener");
    g_listeners.remove((int)listener);
    return ok();
}

// ------------------------------------------------------------------------------------------------ login

- (TapTapStatus)taptap_login:(std::string_view)scopes callback:(GMFunction)callback
{
    const char* fn = "taptap_login";
    if (!initialized()) return fail_cb(TapTapStatus::NotInitialized, fn, "call taptap_init first", callback, x_login);
    NSMutableArray<NSString*>* list = [NSMutableArray array];
    for (NSString* s in [ns(scopes) componentsSeparatedByString:@","]) {
        NSString* t = [s stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceCharacterSet];
        if (t.length && list.count < 16) [list addObject:t];
    }
    if (!list.count) [list addObject:@"public_profile"];
    {
        std::lock_guard<std::mutex> lock(g_lock);
        if (g_login) return fail_cb(TapTapStatus::Busy, fn, "a login is already running", callback, x_login);
        g_login = std::make_shared<GMFunction>(callback);
    }
    std::shared_ptr<GMFunction> (^take)(void) = ^{
        std::lock_guard<std::mutex> lock(g_lock);
        std::shared_ptr<GMFunction> cb = g_login;
        g_login.reset();
        return cb;
    };
    on_main(^{
        @try {
            [TapTapLogin LoginWithScopes:list handler:^(BOOL cancelled, NSError* error, TapTapAccount* account) {
                std::shared_ptr<GMFunction> cb = take();
                if (!cb) return;
                if (cancelled) {
                    fail_cb(TapTapStatus::Cancelled, "taptap_login", "the player cancelled the login", *cb, x_login);
                } else if (error || !account) {
                    fail_cb(TapTapStatus::SdkError, "taptap_login", error ? str(error.localizedDescription) : "TapTap returned no account",
                            *cb, x_login, error ? (double)error.code : 0);
                } else {
                    StructStream r = gmtt::ok_result();
                    r.add("account", account_struct(account));
                    r.add("code", std::string());
                    cb->call(r);
                }
            }];
        } @catch (NSException* e) {
            std::shared_ptr<GMFunction> cb = take();
            if (cb) fail_cb(TapTapStatus::SdkError, "taptap_login", str(e.reason), *cb, x_login);
        }
    });
    return ok();
}

- (TapTapStatus)taptap_get_current_account:(GMFunction)callback
{
    if (!initialized()) return fail_cb(TapTapStatus::NotInitialized, "taptap_get_current_account", "call taptap_init first", callback, x_account);
    TapTapAccount* a = [TapTapLogin getCurrentTapAccount];
    StructStream r = gmtt::ok_result();
    r.add("logged_in", a != nil);
    if (a) r.add("account", account_struct(a)); else r.addUndefined("account");
    callback.call(r);
    return TapTapStatus::Ok;
}

- (TapTapStatus)taptap_logout
{
    if (!initialized()) return not_init("taptap_logout");
    on_main(^{ [TapTapLogin logout]; });
    return ok();
}

// ------------------------------------------------------------------------------------------------ compliance

- (TapTapStatus)taptap_compliance_startup:(std::string_view)user_identifier
{
    const char* fn = "taptap_compliance_startup";
    if (!initialized()) return not_init(fn);
    if (!g_is_cn) return need_cn(fn);
    if (user_identifier.empty()) return fail(TapTapStatus::InvalidArgument, fn, "user_identifier is empty (use the account's open_id)");
    NSString* user = ns(user_identifier);
    on_main(^{ [TapTapCompliance startup:user]; });
    return ok();
}

- (TapTapStatus)taptap_compliance_exit
{
    if (!initialized()) return not_init("taptap_compliance_exit");
    if (!g_is_cn) return need_cn("taptap_compliance_exit");
    on_main(^{ [TapTapCompliance exit]; });
    return ok();
}

- (std::int32_t)taptap_compliance_get_age_range
{
    if (!initialized() || !g_is_cn) return -1;
    return (std::int32_t)[TapTapCompliance getAgeRange];
}

- (std::int32_t)taptap_compliance_get_remaining_time
{
    if (!initialized() || !g_is_cn) return -1;
    return (std::int32_t)[TapTapCompliance getRemainingTime];
}

- (TapTapStatus)taptap_compliance_check_payment_limit:(std::int32_t)amount_fen callback:(GMFunction)callback
{
    const char* fn = "taptap_compliance_check_payment_limit";
    if (!ready_cb(fn, callback, x_payment)) return initialized() ? TapTapStatus::NotSupported : TapTapStatus::NotInitialized;
    if (amount_fen <= 0) return fail_cb(TapTapStatus::InvalidArgument, fn, "amount_fen must be > 0", callback, x_payment);
    OncePtr once = std::make_shared<Once>(callback);
    on_main(^{
        [TapTapCompliance checkPaymentLimit:amount_fen
            callBack:^(BOOL status, NSString* title, NSString* description) {
                StructStream r = gmtt::ok_result();
                r.add("allow", (bool)status);
                r.add("title", str(title));
                r.add("description", str(description));
                once->send(r);
            }
            failureHandler:^(NSString* error) {
                once->fail(TapTapStatus::SdkError, "taptap_compliance_check_payment_limit", str(error), x_payment);
            }];
    });
    return ok();
}

- (TapTapStatus)taptap_compliance_submit_payment:(std::int32_t)amount_fen callback:(GMFunction)callback
{
    const char* fn = "taptap_compliance_submit_payment";
    if (!ready_cb(fn, callback, x_none)) return initialized() ? TapTapStatus::NotSupported : TapTapStatus::NotInitialized;
    if (amount_fen <= 0) return fail_cb(TapTapStatus::InvalidArgument, fn, "amount_fen must be > 0", callback, x_none);
    OncePtr once = std::make_shared<Once>(callback);
    on_main(^{
        [TapTapCompliance submitPayment:amount_fen
            callBack:^(BOOL success) {
                if (success) once->send(gmtt::ok_result());
                else once->fail(TapTapStatus::SdkError, "taptap_compliance_submit_payment", "TapTap did not record the payment", x_none);
            }
            failureHandler:^(NSString* error) {
                once->fail(TapTapStatus::SdkError, "taptap_compliance_submit_payment", str(error), x_none);
            }];
    });
    return ok();
}

// ------------------------------------------------------------------------------------------------ achievements

- (TapTapStatus)taptap_achievement_unlock:(std::string_view)achievement_id
{
    const char* fn = "taptap_achievement_unlock";
    if (!initialized()) return not_init(fn);
    if (!g_is_cn) return need_cn(fn);
    if (achievement_id.empty()) return fail(TapTapStatus::InvalidArgument, fn, "achievement_id is empty");
    NSString* a = ns(achievement_id);
    on_main(^{ gmtt_ios_achievement::unlock(a); });
    return ok();
}

- (TapTapStatus)taptap_achievement_increment:(std::string_view)achievement_id steps:(std::int32_t)steps
{
    const char* fn = "taptap_achievement_increment";
    if (!initialized()) return not_init(fn);
    if (!g_is_cn) return need_cn(fn);
    if (achievement_id.empty() || steps <= 0) return fail(TapTapStatus::InvalidArgument, fn, "needs an achievement_id and steps > 0");
    NSString* a = ns(achievement_id);
    on_main(^{ gmtt_ios_achievement::increment(a, steps); });
    return ok();
}

- (TapTapStatus)taptap_achievement_show
{
    if (!initialized()) return not_init("taptap_achievement_show");
    if (!g_is_cn) return need_cn("taptap_achievement_show");
    on_main(^{ gmtt_ios_achievement::show(); });
    return ok();
}

- (TapTapStatus)taptap_achievement_set_toast_enabled:(bool)enabled
{
    if (!initialized()) return not_init("taptap_achievement_set_toast_enabled");
    if (!g_is_cn) return need_cn("taptap_achievement_set_toast_enabled");
    BOOL on = enabled;
    on_main(^{ gmtt_ios_achievement::set_toast(on); });
    return ok();
}

// ------------------------------------------------------------------------------------------------ leaderboards

- (TapTapStatus)taptap_leaderboard_open:(std::string_view)leaderboard_id collection:(TapTapCollection)coll
{
    const char* fn = "taptap_leaderboard_open";
    if (!initialized()) return not_init(fn);
    if (!g_is_cn) return need_cn(fn);
    if (leaderboard_id.empty()) return fail(TapTapStatus::InvalidArgument, fn, "leaderboard_id is empty");
    NSString* b = ns(leaderboard_id);
    TapTapLeaderboardCollection* c = collection(coll);
    on_main(^{ [TapTapLeaderboard openLeaderboardWithLeaderboardId:b collection:c]; });
    return ok();
}

static bool build_submit(id data, StructStream& r)
{
    if (![data isKindOfClass:[TapTapSubmitScoresResponse class]]) return false;
    TapTapSubmitScoreResponseItem* it = ((TapTapSubmitScoresResponse*)data).items.firstObject;
    TapTapSubmitScoreResult* sc = it.scoreResult;
    r.add("leaderboard_id", str(it.leaderboardId));
    r.add("period_token", str(it.periodToken));
    r.add("new_best", sc != nil && sc.newBest);
    r.add("raw_score", sc ? (double)sc.rawScore : 0.0);
    r.add("score_display", str(sc.scoreDisplay));
    return true;
}

static bool build_scores(id data, StructStream& r)
{
    if ([data isKindOfClass:[TapTapLeaderboardDataResponse class]]) {
        TapTapLeaderboardDataResponse* d = data;
        add_board(r, d.leaderboard);
        r.add("scores", scores_array(d.scores));
        r.add("next_page", str(d.nextPage));
        return true;
    }
    if ([data isKindOfClass:[TapTapLeaderboardScoresResponse class]]) {
        TapTapLeaderboardScoresResponse* d = data;
        add_board(r, d.leaderboard);
        r.add("scores", scores_array(d.scores));
        r.add("next_page", d.isTruncated ? str(d.nextContinuationToken) : std::string());
        return true;
    }
    return false;
}

static bool build_centered(id data, StructStream& r)
{
    StructStream tmp;
    if (!build_scores(data, tmp)) return false;
    if ([data isKindOfClass:[TapTapLeaderboardDataResponse class]]) {
        add_board(r, ((TapTapLeaderboardDataResponse*)data).leaderboard);
        r.add("scores", scores_array(((TapTapLeaderboardDataResponse*)data).scores));
    } else {
        add_board(r, ((TapTapLeaderboardScoresResponse*)data).leaderboard);
        r.add("scores", scores_array(((TapTapLeaderboardScoresResponse*)data).scores));
    }
    return true;
}

static bool build_player(id data, StructStream& r)
{
    if (![data isKindOfClass:[TapTapUserScoreResponse class]]) return false;
    TapTapUserScoreResponse* d = data;
    add_board(r, d.leaderboard);
    if (d.currentUserScore) r.add("score", score_struct(d.currentUserScore)); else r.addUndefined("score");
    return true;
}

- (TapTapStatus)taptap_leaderboard_submit_score:(std::string_view)leaderboard_id score:(double)score callback:(GMFunction)callback
{
    const char* fn = "taptap_leaderboard_submit_score";
    if (!ready_cb(fn, callback, x_submit)) return initialized() ? TapTapStatus::NotSupported : TapTapStatus::NotInitialized;
    if (leaderboard_id.empty()) return fail_cb(TapTapStatus::InvalidArgument, fn, "leaderboard_id is empty", callback, x_submit);
    GMTTLeaderboardRequest* req = lb_request(fn, callback, x_submit, build_submit);
    TapTapLeaderboardScoreItem* item = [[TapTapLeaderboardScoreItem alloc] initWithLeaderboardId:ns(leaderboard_id) score:(int64_t)score];
    on_main(^{ [TapTapLeaderboard submitScoresWithScores:@[ item ] callback:req]; });
    return ok();
}

- (TapTapStatus)taptap_leaderboard_load_scores:(std::string_view)leaderboard_id collection:(TapTapCollection)coll page:(std::string_view)page period_token:(std::string_view)period_token callback:(GMFunction)callback
{
    const char* fn = "taptap_leaderboard_load_scores";
    if (!ready_cb(fn, callback, x_scores)) return initialized() ? TapTapStatus::NotSupported : TapTapStatus::NotInitialized;
    if (leaderboard_id.empty()) return fail_cb(TapTapStatus::InvalidArgument, fn, "leaderboard_id is empty", callback, x_scores);
    GMTTLeaderboardRequest* req = lb_request(fn, callback, x_scores, build_scores);
    NSString* b = ns(leaderboard_id);
    NSString* p = page.empty() ? nil : ns(page);
    NSString* t = period_token.empty() ? nil : ns(period_token);
    TapTapLeaderboardCollection* c = collection(coll);
    on_main(^{ [TapTapLeaderboard loadLeaderboardScoresWithLeaderboardId:b collection:c nextPage:p periodToken:t callback:req]; });
    return ok();
}

- (TapTapStatus)taptap_leaderboard_load_player_score:(std::string_view)leaderboard_id collection:(TapTapCollection)coll period_token:(std::string_view)period_token callback:(GMFunction)callback
{
    const char* fn = "taptap_leaderboard_load_player_score";
    if (!ready_cb(fn, callback, x_player_score)) return initialized() ? TapTapStatus::NotSupported : TapTapStatus::NotInitialized;
    if (leaderboard_id.empty()) return fail_cb(TapTapStatus::InvalidArgument, fn, "leaderboard_id is empty", callback, x_player_score);
    GMTTLeaderboardRequest* req = lb_request(fn, callback, x_player_score, build_player);
    NSString* b = ns(leaderboard_id);
    NSString* t = period_token.empty() ? nil : ns(period_token);
    TapTapLeaderboardCollection* c = collection(coll);
    on_main(^{ [TapTapLeaderboard loadCurrentPlayerLeaderboardScoreWithLeaderboardId:b collection:c periodToken:t callback:req]; });
    return ok();
}

- (TapTapStatus)taptap_leaderboard_load_centered_scores:(std::string_view)leaderboard_id collection:(TapTapCollection)coll period_token:(std::string_view)period_token max_count:(std::int32_t)max_count callback:(GMFunction)callback
{
    const char* fn = "taptap_leaderboard_load_centered_scores";
    if (!ready_cb(fn, callback, x_centered)) return initialized() ? TapTapStatus::NotSupported : TapTapStatus::NotInitialized;
    if (leaderboard_id.empty() || max_count < 1 || max_count > 25)
        return fail_cb(TapTapStatus::InvalidArgument, fn, "needs a leaderboard_id and max_count 1-25", callback, x_centered);
    GMTTLeaderboardRequest* req = lb_request(fn, callback, x_centered, build_centered);
    NSString* b = ns(leaderboard_id);
    NSString* t = period_token.empty() ? nil : ns(period_token);
    TapTapLeaderboardCollection* c = collection(coll);
    NSNumber* n = @(max_count);
    on_main(^{ [TapTapLeaderboard loadPlayerCenteredScoresObjCWithLeaderboardId:b collection:c periodToken:t maxCount:n callback:req]; });
    return ok();
}

- (TapTapStatus)taptap_leaderboard_show_user_profile:(std::string_view)open_id union_id:(std::string_view)union_id
{
    const char* fn = "taptap_leaderboard_show_user_profile";
    if (!initialized()) return not_init(fn);
    if (!g_is_cn) return need_cn(fn);
    if (open_id.empty() && union_id.empty()) return fail(TapTapStatus::InvalidArgument, fn, "needs an open_id or a union_id");
    NSString* o = ns(open_id);
    NSString* u = ns(union_id);
    on_main(^{ [TapTapLeaderboard openUserProfileWithOpenId:o unionId:u]; });
    return ok();
}

// ------------------------------------------------------------------------------------------------ cloud save

- (TapTapStatus)taptap_cloudsave_list:(GMFunction)callback
{
    const char* fn = "taptap_cloudsave_list";
    if (!ready_cb(fn, callback, x_saves)) return initialized() ? TapTapStatus::NotSupported : TapTapStatus::NotInitialized;
    [TapTapCloudSave getArchiveListWithCallback:save_request(fn, callback, x_saves)];
    return ok();
}

- (TapTapStatus)taptap_cloudsave_create:(const TapTapArchiveMeta&)meta data_path:(std::string_view)data_path cover_path:(std::string_view)cover_path callback:(GMFunction)callback
{
    const char* fn = "taptap_cloudsave_create";
    if (!ready_cb(fn, callback, x_archive)) return initialized() ? TapTapStatus::NotSupported : TapTapStatus::NotInitialized;
    if (meta.name.empty() || data_path.empty())
        return fail_cb(TapTapStatus::InvalidArgument, fn, "needs meta.name and data_path", callback, x_archive);
    if (!file_exists(data_path))
        return fail_cb(TapTapStatus::InvalidArgument, fn, "data_path is not a file: " + std::string(data_path), callback, x_archive);
    [TapTapCloudSave createArchiveWithArchiveMetadata:metadata(meta) archiveFilePath:ns(data_path)
                                     archiveCoverPath:cover_path.empty() ? nil : ns(cover_path)
                                             callback:save_request(fn, callback, x_archive)];
    return ok();
}

- (TapTapStatus)taptap_cloudsave_update:(std::string_view)uuid meta:(const TapTapArchiveMeta&)meta data_path:(std::string_view)data_path cover_path:(std::string_view)cover_path callback:(GMFunction)callback
{
    const char* fn = "taptap_cloudsave_update";
    if (!ready_cb(fn, callback, x_archive)) return initialized() ? TapTapStatus::NotSupported : TapTapStatus::NotInitialized;
    if (uuid.empty() || meta.name.empty() || data_path.empty())
        return fail_cb(TapTapStatus::InvalidArgument, fn, "needs uuid, meta.name and data_path", callback, x_archive);
    if (!file_exists(data_path))
        return fail_cb(TapTapStatus::InvalidArgument, fn, "data_path is not a file: " + std::string(data_path), callback, x_archive);
    [TapTapCloudSave updateArchiveWithArchiveUUID:ns(uuid) archiveMetadata:metadata(meta) archiveFilePath:ns(data_path)
                                 archiveCoverPath:cover_path.empty() ? nil : ns(cover_path)
                                         callback:save_request(fn, callback, x_archive)];
    return ok();
}

- (TapTapStatus)taptap_cloudsave_delete:(std::string_view)uuid callback:(GMFunction)callback
{
    const char* fn = "taptap_cloudsave_delete";
    if (!ready_cb(fn, callback, x_uuid)) return initialized() ? TapTapStatus::NotSupported : TapTapStatus::NotInitialized;
    if (uuid.empty()) return fail_cb(TapTapStatus::InvalidArgument, fn, "uuid is empty", callback, x_uuid);
    [TapTapCloudSave deleteArchiveWithArchiveUUID:ns(uuid) callback:save_request(fn, callback, x_uuid)];
    return ok();
}

- (TapTapStatus)getFile:(bool)cover uuid:(std::string_view)uuid fileId:(std::string_view)file_id target:(std::string_view)target callback:(const GMFunction&)callback
{
    const char* fn = cover ? "taptap_cloudsave_get_cover" : "taptap_cloudsave_get_data";
    if (!ready_cb(fn, callback, x_file)) return initialized() ? TapTapStatus::NotSupported : TapTapStatus::NotInitialized;
    if (uuid.empty() || file_id.empty() || target.empty())
        return fail_cb(TapTapStatus::InvalidArgument, fn, "needs uuid, file_id and target_path", callback, x_file);
    GMTTSaveRequest* r = save_request(fn, callback, x_file, std::string(target));
    if (cover) [TapTapCloudSave getArchiveCoverWithArchiveUUID:ns(uuid) archiveFileID:ns(file_id) callback:r];
    else [TapTapCloudSave getArchiveDataWithArchiveUUID:ns(uuid) archiveFileID:ns(file_id) callback:r];
    return ok();
}

- (TapTapStatus)taptap_cloudsave_get_data:(std::string_view)uuid file_id:(std::string_view)file_id target_path:(std::string_view)target_path callback:(GMFunction)callback
{
    return [self getFile:false uuid:uuid fileId:file_id target:target_path callback:callback];
}

- (TapTapStatus)taptap_cloudsave_get_cover:(std::string_view)uuid file_id:(std::string_view)file_id target_path:(std::string_view)target_path callback:(GMFunction)callback
{
    return [self getFile:true uuid:uuid fileId:file_id target:target_path callback:callback];
}

// ------------------------------------------------------------------------------------------------ license and DLC (no iOS module)

- (TapTapStatus)taptap_license_check:(bool)force
{
    return initialized() ? no_module("taptap_license_check") : not_init("taptap_license_check");
}

- (TapTapStatus)taptap_dlc_query:(std::string_view)dlc_ids callback:(GMFunction)callback
{
    const char* fn = "taptap_dlc_query";
    if (!initialized()) return fail_cb(TapTapStatus::NotInitialized, fn, "call taptap_init first", callback, x_dlcs);
    if (dlc_ids.empty()) return fail_cb(TapTapStatus::InvalidArgument, fn, "dlc_ids is empty", callback, x_dlcs);
    return fail_cb(TapTapStatus::NotSupported, fn, "TapSDK iOS has no DLC module", callback, x_dlcs);
}

- (TapTapStatus)taptap_dlc_purchase:(std::string_view)dlc_id callback:(GMFunction)callback
{
    const char* fn = "taptap_dlc_purchase";
    if (!initialized()) return fail_cb(TapTapStatus::NotInitialized, fn, "call taptap_init first", callback, x_purchase);
    return fail_cb(TapTapStatus::NotSupported, fn, "TapSDK iOS has no DLC module", callback, x_purchase);
}

// ------------------------------------------------------------------------------------------------ moments

- (TapTapStatus)taptap_moment_open:(std::string_view)scene_id
{
    if (!initialized()) return not_init("taptap_moment_open");
    if (!g_is_cn) return need_cn("taptap_moment_open");
    NSString* scene = scene_id.empty() ? nil : ns(scene_id);
    on_main(^{
        if (scene) [TapTapMoment openScene:scene];
        else [TapTapMoment open];
    });
    return ok();
}

- (TapTapStatus)taptap_moment_close
{
    if (!initialized()) return not_init("taptap_moment_close");
    if (!g_is_cn) return need_cn("taptap_moment_close");
    on_main(^{ [TapTapMoment close]; });
    return ok();
}

- (TapTapStatus)taptap_moment_fetch_notification
{
    if (!initialized()) return not_init("taptap_moment_fetch_notification");
    if (!g_is_cn) return need_cn("taptap_moment_fetch_notification");
    on_main(^{ [TapTapMoment fetchNotification]; });
    return ok();
}

- (TapTapStatus)taptap_moment_publish:(std::string_view)content image_path:(std::string_view)image_path
{
    const char* fn = "taptap_moment_publish";
    if (!initialized()) return not_init(fn);
    if (!g_is_cn) return need_cn(fn);
    if (!image_path.empty() && !file_exists(image_path))
        return fail(TapTapStatus::InvalidArgument, fn, "image_path is not a file: " + std::string(image_path));
    TapTapMomentImageData* d = [TapTapMomentImageData new];
    d.content = ns(content);
    if (!image_path.empty()) d.images = @[ ns(image_path) ];
    on_main(^{ [TapTapMoment publish:d]; });
    return ok();
}

// ------------------------------------------------------------------------------------------------ events

- (TapTapStatus)taptap_event_log:(std::string_view)name properties_json:(std::string_view)properties_json
{
    const char* fn = "taptap_event_log";
    if (!initialized()) return not_init(fn);
    if (name.empty()) return fail(TapTapStatus::InvalidArgument, fn, "name is empty");
    bool good = true;
    NSDictionary* p = json_object(properties_json, good);
    if (!good) return fail(TapTapStatus::InvalidArgument, fn, "properties_json is not a JSON object");
    [TapTapEvent logEvent:ns(name) properties:p];
    return ok();
}

- (TapTapStatus)taptap_event_set_user:(std::string_view)user_id properties_json:(std::string_view)properties_json
{
    const char* fn = "taptap_event_set_user";
    if (!initialized()) return not_init(fn);
    if (user_id.empty()) return fail(TapTapStatus::InvalidArgument, fn, "user_id is empty");
    bool good = true;
    NSDictionary* p = json_object(properties_json, good);
    if (!good) return fail(TapTapStatus::InvalidArgument, fn, "properties_json is not a JSON object");
    [TapTapEvent setUserID:ns(user_id) properties:p.count ? p : nil];
    return ok();
}

- (TapTapStatus)taptap_event_clear_user
{
    if (!initialized()) return not_init("taptap_event_clear_user");
    [TapTapEvent clearUser];
    return ok();
}

- (TapTapStatus)taptap_event_add_common:(std::string_view)properties_json
{
    const char* fn = "taptap_event_add_common";
    if (!initialized()) return not_init(fn);
    bool good = true;
    NSDictionary* p = json_object(properties_json, good);
    if (!good) return fail(TapTapStatus::InvalidArgument, fn, "properties_json is not a JSON object");
    if (!p.count) return fail(TapTapStatus::InvalidArgument, fn, "properties_json is empty");
    [TapTapEvent addCommon:p];
    return ok();
}

// ------------------------------------------------------------------------------------------------ update and review (no iOS module)

- (TapTapStatus)taptap_update_check_force { return initialized() ? no_module("taptap_update_check_force") : not_init("taptap_update_check_force"); }
- (TapTapStatus)taptap_update_open { return initialized() ? no_module("taptap_update_open") : not_init("taptap_update_open"); }
- (TapTapStatus)taptap_review_open { return initialized() ? no_module("taptap_review_open") : not_init("taptap_review_open"); }

@end
