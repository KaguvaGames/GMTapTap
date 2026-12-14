// TapSDK iOS achievements, kept apart from GMTapTap_ios.mm: TapTapAchievementSDK-Swift.h and TapTapLeaderboardSDK-Swift.h
// both declare the Objective-C class TapWebViewJavascriptBridge (4.11.3), so no single file can import the two.
#pragma once
#import <Foundation/Foundation.h>

#include "common/GMTapTap_common.h"

#include <functional>

namespace gmtt_ios_achievement
{
    using Deliver = std::function<void(gm::wire::StructStream&)>;

    id options(bool enable_toast);      // the TapTapAchievementOptions for initWithOptions:otherOptions:
    void register_callback(Deliver f);  // call once; f gets the payload of taptap_achievement_set_listener
    void unlock(NSString* achievement_id);
    void increment(NSString* achievement_id, int steps);
    void show();
    void set_toast(bool enabled);
}
