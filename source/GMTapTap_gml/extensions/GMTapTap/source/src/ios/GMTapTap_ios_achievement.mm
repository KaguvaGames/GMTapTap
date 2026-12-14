// See GMTapTap_ios_achievement.h for why this is a file of its own.
#import "GMTapTap_ios_achievement.h"

#import <UIKit/UIKit.h>
#import <WebKit/WebKit.h>
#import <TapTapCoreSDK/TapTapCoreSDK.h>
#import <TapTapAchievementSDK/TapTapAchievementSDK-Swift.h>

#include <string>
#include <utility>

using gm::wire::StructStream;

namespace
{
    gmtt_ios_achievement::Deliver g_deliver;

    std::string str(NSString* s) { return s && s.UTF8String ? std::string(s.UTF8String) : std::string(); }
}

@interface GMTTAchievementDelegate : NSObject <TapTapAchievementCallback>
@end
@implementation GMTTAchievementDelegate
- (void)onAchievementSuccessWithCode:(NSInteger)code result:(TapTapAchievementResult*)r
{
    StructStream p = gmtt::make_result(gmtt::kOk, std::string());
    p.add("code", (std::int32_t)code);
    p.add("achievement_id", str(r.achievementId));
    p.add("name", str(r.achievementName));
    p.add("platinum", r.achievementType == TapTapAchievementTypePLATINUM);
    p.add("current_steps", (double)r.currentSteps);
    p.add("newly_unlocked", code == TapAchievementCallbackCode.UNLOCK_SUCCESS);
    if (g_deliver) g_deliver(p);
}
- (void)onAchievementFailureWithAchievementId:(NSString*)achievementId errorCode:(NSInteger)errorCode errorMsg:(NSString*)errorMsg
{
    StructStream p = gmtt::make_result(gmtt::kSdkError, str(errorMsg), (double)errorCode);
    p.add("code", (std::int32_t)errorCode);
    p.add("achievement_id", str(achievementId));
    p.add("name", std::string());
    p.add("platinum", false);
    p.add("current_steps", 0.0);
    p.add("newly_unlocked", false);
    if (g_deliver) g_deliver(p);
}
@end

namespace gmtt_ios_achievement
{
    id options(bool enable_toast)
    {
        TapTapAchievementOptions* o = [TapTapAchievementOptions new];
        o.enableToast = enable_toast;
        return o;
    }

    void register_callback(Deliver f)
    {
        static GMTTAchievementDelegate* delegate = nil;
        g_deliver = std::move(f);
        if (delegate) return;
        delegate = [GMTTAchievementDelegate new];
        [TapTapAchievement registerCallbackWithCallback:delegate];
    }

    void unlock(NSString* achievement_id) { [TapTapAchievement unlockWithAchievementId:achievement_id]; }
    void increment(NSString* achievement_id, int steps) { [TapTapAchievement incrementWithAchievementId:achievement_id steps:steps]; }
    void show() { [TapTapAchievement showAchievements]; }
    void set_toast(bool enabled) { [TapTapAchievement setToastEnableWithEnable:enabled]; }
}
