// ##### extgen :: Auto-generated file do not edit!! #####

#import <objc/runtime.h>
#import "core/GMExtUtils.h"
#import "GMTapTapInternal_ios.h"


extern "C" const char* extOptGetString(char* _ext, char* _opt);

// Adapter: matches const signature expected by the C++ API
static const char* ExtOptGetString(const char* ext, const char* opt)
{
    return extOptGetString(const_cast<char*>(ext), const_cast<char*>(opt));
}

extern "C" const char* extGetVersion(char* _ext);

// Adapter: matches const signature expected by the C++ API
static const char* ExtGetVersion(const char* ext)
{
    return extGetVersion(const_cast<char*>(ext));
}

static BOOL GMIsSubclassOf(Class cls, Class base)
{
    for (Class c = cls; c != Nil; c = class_getSuperclass(c)) {
        if (c == base) return YES;
    }
    return NO;
}

static void GMInjectSelectorsIntoSubclass(Class subclass, Class base)
{
    // Build set of methods already defined on subclass
    unsigned subCount = 0;
    Method *subList = class_copyMethodList(subclass, &subCount);

    CFMutableSetRef owned = CFSetCreateMutable(kCFAllocatorDefault, 0, NULL);
    for (unsigned i = 0; i < subCount; ++i) {
        CFSetAddValue(owned, method_getName(subList[i]));
    }

    // Walk base class methods
    unsigned baseCount = 0;
    Method *baseList = class_copyMethodList(base, &baseCount);

    for (unsigned i = 0; i < baseCount; ++i) {
        SEL sel = method_getName(baseList[i]);
        const char *name = sel_getName(sel);

        // Only inject extension selectors (methods prefixed with __EXT_NATIVE__)
        if (!name || strncmp(name, "__EXT_NATIVE__", 13) != 0) continue;

        // Add only if subclass doesn't already have it
        if (!CFSetContainsValue(owned, sel)) {
            IMP imp = method_getImplementation(baseList[i]);
            const char *types = method_getTypeEncoding(baseList[i]);
            if (class_addMethod(subclass, sel, imp, types)) {
                CFSetAddValue(owned, sel);
            }
        }
    }

    if (subList) free(subList);
    if (baseList) free(baseList);
    if (owned) CFRelease(owned);
}

@interface GMTapTapInternal ()
{
    gm::runtime::DispatchQueue __dispatch_queue;
    id<GMTapTapInterface> __impl;
}@end


@implementation GMTapTapInternal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMTapTapInternal class];

    for (int i = 0; i < num; ++i) {
        Class cls = classes[i];
        if (cls == base) continue;

        // We only care about direct or indirect subclasses
        if (GMIsSubclassOf(cls, base)) {
            GMInjectSelectorsIntoSubclass(cls, base);
        }
    }

    free(classes);

    gm::details::GMRTRunnerInterface ri{};
    ri.ExtOptGetString = &ExtOptGetString;
    ri.ExtGetVersion = &ExtGetVersion;
    GMExtensionInitialise(&ri, sizeof(ri));
}

- (instancetype)init
{
    self = [super init];
    if (self)
    {
        __impl = (id<GMTapTapInterface>)self;
    }
    return self;
}
- (double)__EXT_NATIVE__taptap_is_supported
{
    bool __result = [__impl taptap_is_supported];

    return static_cast<double>(__result);
}

- (char*)__EXT_NATIVE__taptap_get_version
{
    static std::string __result;
    __result = [__impl taptap_get_version];

    return (char*)__result.c_str();
}

- (char*)__EXT_NATIVE__taptap_get_backend
{
    static std::string __result;
    __result = [__impl taptap_get_backend];

    return (char*)__result.c_str();
}

- (char*)__EXT_NATIVE__taptap_get_last_error
{
    static std::string __result;
    __result = [__impl taptap_get_last_error];

    return (char*)__result.c_str();
}

- (double)__EXT_NATIVE__taptap_init:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: config, type: struct TapTapConfig
    gm_structs::TapTapConfig config = gm::wire::codec::readValue<gm_structs::TapTapConfig>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    gm_enums::TapTapStatus __result = [__impl taptap_init:config callback:callback];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum TapTapStatus
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__taptap_is_initialized
{
    bool __result = [__impl taptap_is_initialized];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__taptap_shutdown
{
    [__impl taptap_shutdown];

    return 0;
}

- (double)__EXT_NATIVE__taptap_set_system_listener:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    gm_enums::TapTapStatus __result = [__impl taptap_set_system_listener:callback];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum TapTapStatus
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__taptap_remove_listener:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: listener, type: enum TapTapListener
    gm_enums::TapTapListener listener = gm::wire::codec::readValue<gm_enums::TapTapListener>(__br);

    gm_enums::TapTapStatus __result = [__impl taptap_remove_listener:listener];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum TapTapStatus
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__taptap_login:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: scopes, type: String
    std::string_view scopes = gm::wire::codec::readValue<std::string_view>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    gm_enums::TapTapStatus __result = [__impl taptap_login:scopes callback:callback];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum TapTapStatus
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__taptap_get_current_account:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    gm_enums::TapTapStatus __result = [__impl taptap_get_current_account:callback];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum TapTapStatus
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__taptap_logout:(char*)__ret_buffer arg1:(double)__ret_buffer_length
{
    gm_enums::TapTapStatus __result = [__impl taptap_logout];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum TapTapStatus
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__taptap_compliance_set_listener:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    gm_enums::TapTapStatus __result = [__impl taptap_compliance_set_listener:callback];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum TapTapStatus
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__taptap_compliance_startup:(char*)user_identifier arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    gm_enums::TapTapStatus __result = [__impl taptap_compliance_startup:user_identifier];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum TapTapStatus
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__taptap_compliance_exit:(char*)__ret_buffer arg1:(double)__ret_buffer_length
{
    gm_enums::TapTapStatus __result = [__impl taptap_compliance_exit];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum TapTapStatus
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__taptap_compliance_get_age_range
{
    std::int32_t __result = [__impl taptap_compliance_get_age_range];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__taptap_compliance_get_remaining_time
{
    std::int32_t __result = [__impl taptap_compliance_get_remaining_time];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__taptap_compliance_check_payment_limit:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: amount_fen, type: Int32
    std::int32_t amount_fen = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    gm_enums::TapTapStatus __result = [__impl taptap_compliance_check_payment_limit:amount_fen callback:callback];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum TapTapStatus
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__taptap_compliance_submit_payment:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: amount_fen, type: Int32
    std::int32_t amount_fen = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    gm_enums::TapTapStatus __result = [__impl taptap_compliance_submit_payment:amount_fen callback:callback];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum TapTapStatus
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__taptap_achievement_set_listener:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    gm_enums::TapTapStatus __result = [__impl taptap_achievement_set_listener:callback];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum TapTapStatus
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__taptap_achievement_unlock:(char*)achievement_id arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    gm_enums::TapTapStatus __result = [__impl taptap_achievement_unlock:achievement_id];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum TapTapStatus
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__taptap_achievement_increment:(char*)achievement_id arg1:(double)steps arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    gm_enums::TapTapStatus __result = [__impl taptap_achievement_increment:achievement_id steps:static_cast<std::int32_t>(steps)];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum TapTapStatus
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__taptap_achievement_show:(char*)__ret_buffer arg1:(double)__ret_buffer_length
{
    gm_enums::TapTapStatus __result = [__impl taptap_achievement_show];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum TapTapStatus
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__taptap_achievement_set_toast_enabled:(double)enabled arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    gm_enums::TapTapStatus __result = [__impl taptap_achievement_set_toast_enabled:enabled];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum TapTapStatus
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__taptap_leaderboard_set_listener:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    gm_enums::TapTapStatus __result = [__impl taptap_leaderboard_set_listener:callback];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum TapTapStatus
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__taptap_leaderboard_open:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: leaderboard_id, type: String
    std::string_view leaderboard_id = gm::wire::codec::readValue<std::string_view>(__br);

    // field: collection, type: enum TapTapCollection
    gm_enums::TapTapCollection collection = gm::wire::codec::readValue<gm_enums::TapTapCollection>(__br);

    gm_enums::TapTapStatus __result = [__impl taptap_leaderboard_open:leaderboard_id collection:collection];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum TapTapStatus
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__taptap_leaderboard_submit_score:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: leaderboard_id, type: String
    std::string_view leaderboard_id = gm::wire::codec::readValue<std::string_view>(__br);

    // field: score, type: Float64
    double score = gm::wire::codec::readValue<double>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    gm_enums::TapTapStatus __result = [__impl taptap_leaderboard_submit_score:leaderboard_id score:score callback:callback];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum TapTapStatus
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__taptap_leaderboard_load_scores:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: leaderboard_id, type: String
    std::string_view leaderboard_id = gm::wire::codec::readValue<std::string_view>(__br);

    // field: collection, type: enum TapTapCollection
    gm_enums::TapTapCollection collection = gm::wire::codec::readValue<gm_enums::TapTapCollection>(__br);

    // field: page, type: String
    std::string_view page = gm::wire::codec::readValue<std::string_view>(__br);

    // field: period_token, type: String
    std::string_view period_token = gm::wire::codec::readValue<std::string_view>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    gm_enums::TapTapStatus __result = [__impl taptap_leaderboard_load_scores:leaderboard_id collection:collection page:page period_token:period_token callback:callback];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum TapTapStatus
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__taptap_leaderboard_load_player_score:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: leaderboard_id, type: String
    std::string_view leaderboard_id = gm::wire::codec::readValue<std::string_view>(__br);

    // field: collection, type: enum TapTapCollection
    gm_enums::TapTapCollection collection = gm::wire::codec::readValue<gm_enums::TapTapCollection>(__br);

    // field: period_token, type: String
    std::string_view period_token = gm::wire::codec::readValue<std::string_view>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    gm_enums::TapTapStatus __result = [__impl taptap_leaderboard_load_player_score:leaderboard_id collection:collection period_token:period_token callback:callback];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum TapTapStatus
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__taptap_leaderboard_load_centered_scores:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: leaderboard_id, type: String
    std::string_view leaderboard_id = gm::wire::codec::readValue<std::string_view>(__br);

    // field: collection, type: enum TapTapCollection
    gm_enums::TapTapCollection collection = gm::wire::codec::readValue<gm_enums::TapTapCollection>(__br);

    // field: period_token, type: String
    std::string_view period_token = gm::wire::codec::readValue<std::string_view>(__br);

    // field: max_count, type: Int32
    std::int32_t max_count = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    gm_enums::TapTapStatus __result = [__impl taptap_leaderboard_load_centered_scores:leaderboard_id collection:collection period_token:period_token max_count:max_count callback:callback];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum TapTapStatus
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__taptap_leaderboard_show_user_profile:(char*)open_id arg1:(char*)union_id arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    gm_enums::TapTapStatus __result = [__impl taptap_leaderboard_show_user_profile:open_id union_id:union_id];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum TapTapStatus
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__taptap_cloudsave_set_listener:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    gm_enums::TapTapStatus __result = [__impl taptap_cloudsave_set_listener:callback];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum TapTapStatus
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__taptap_cloudsave_list:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    gm_enums::TapTapStatus __result = [__impl taptap_cloudsave_list:callback];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum TapTapStatus
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__taptap_cloudsave_create:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: meta, type: struct TapTapArchiveMeta
    gm_structs::TapTapArchiveMeta meta = gm::wire::codec::readValue<gm_structs::TapTapArchiveMeta>(__br);

    // field: data_path, type: String
    std::string_view data_path = gm::wire::codec::readValue<std::string_view>(__br);

    // field: cover_path, type: String
    std::string_view cover_path = gm::wire::codec::readValue<std::string_view>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    gm_enums::TapTapStatus __result = [__impl taptap_cloudsave_create:meta data_path:data_path cover_path:cover_path callback:callback];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum TapTapStatus
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__taptap_cloudsave_update:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: uuid, type: String
    std::string_view uuid = gm::wire::codec::readValue<std::string_view>(__br);

    // field: meta, type: struct TapTapArchiveMeta
    gm_structs::TapTapArchiveMeta meta = gm::wire::codec::readValue<gm_structs::TapTapArchiveMeta>(__br);

    // field: data_path, type: String
    std::string_view data_path = gm::wire::codec::readValue<std::string_view>(__br);

    // field: cover_path, type: String
    std::string_view cover_path = gm::wire::codec::readValue<std::string_view>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    gm_enums::TapTapStatus __result = [__impl taptap_cloudsave_update:uuid meta:meta data_path:data_path cover_path:cover_path callback:callback];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum TapTapStatus
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__taptap_cloudsave_delete:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: uuid, type: String
    std::string_view uuid = gm::wire::codec::readValue<std::string_view>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    gm_enums::TapTapStatus __result = [__impl taptap_cloudsave_delete:uuid callback:callback];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum TapTapStatus
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__taptap_cloudsave_get_data:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: uuid, type: String
    std::string_view uuid = gm::wire::codec::readValue<std::string_view>(__br);

    // field: file_id, type: String
    std::string_view file_id = gm::wire::codec::readValue<std::string_view>(__br);

    // field: target_path, type: String
    std::string_view target_path = gm::wire::codec::readValue<std::string_view>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    gm_enums::TapTapStatus __result = [__impl taptap_cloudsave_get_data:uuid file_id:file_id target_path:target_path callback:callback];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum TapTapStatus
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__taptap_cloudsave_get_cover:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: uuid, type: String
    std::string_view uuid = gm::wire::codec::readValue<std::string_view>(__br);

    // field: file_id, type: String
    std::string_view file_id = gm::wire::codec::readValue<std::string_view>(__br);

    // field: target_path, type: String
    std::string_view target_path = gm::wire::codec::readValue<std::string_view>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    gm_enums::TapTapStatus __result = [__impl taptap_cloudsave_get_cover:uuid file_id:file_id target_path:target_path callback:callback];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum TapTapStatus
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__taptap_license_set_listener:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    gm_enums::TapTapStatus __result = [__impl taptap_license_set_listener:callback];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum TapTapStatus
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__taptap_license_check:(double)force arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    gm_enums::TapTapStatus __result = [__impl taptap_license_check:force];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum TapTapStatus
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__taptap_dlc_query:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: dlc_ids, type: String
    std::string_view dlc_ids = gm::wire::codec::readValue<std::string_view>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    gm_enums::TapTapStatus __result = [__impl taptap_dlc_query:dlc_ids callback:callback];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum TapTapStatus
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__taptap_dlc_purchase:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: dlc_id, type: String
    std::string_view dlc_id = gm::wire::codec::readValue<std::string_view>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    gm_enums::TapTapStatus __result = [__impl taptap_dlc_purchase:dlc_id callback:callback];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum TapTapStatus
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__taptap_moment_set_listener:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    gm_enums::TapTapStatus __result = [__impl taptap_moment_set_listener:callback];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum TapTapStatus
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__taptap_moment_open:(char*)scene_id arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    gm_enums::TapTapStatus __result = [__impl taptap_moment_open:scene_id];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum TapTapStatus
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__taptap_moment_close:(char*)__ret_buffer arg1:(double)__ret_buffer_length
{
    gm_enums::TapTapStatus __result = [__impl taptap_moment_close];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum TapTapStatus
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__taptap_moment_fetch_notification:(char*)__ret_buffer arg1:(double)__ret_buffer_length
{
    gm_enums::TapTapStatus __result = [__impl taptap_moment_fetch_notification];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum TapTapStatus
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__taptap_moment_publish:(char*)content arg1:(char*)image_path arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    gm_enums::TapTapStatus __result = [__impl taptap_moment_publish:content image_path:image_path];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum TapTapStatus
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__taptap_event_log:(char*)name arg1:(char*)properties_json arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    gm_enums::TapTapStatus __result = [__impl taptap_event_log:name properties_json:properties_json];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum TapTapStatus
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__taptap_event_set_user:(char*)user_id arg1:(char*)properties_json arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    gm_enums::TapTapStatus __result = [__impl taptap_event_set_user:user_id properties_json:properties_json];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum TapTapStatus
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__taptap_event_clear_user:(char*)__ret_buffer arg1:(double)__ret_buffer_length
{
    gm_enums::TapTapStatus __result = [__impl taptap_event_clear_user];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum TapTapStatus
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__taptap_event_add_common:(char*)properties_json arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    gm_enums::TapTapStatus __result = [__impl taptap_event_add_common:properties_json];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum TapTapStatus
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__taptap_update_check_force:(char*)__ret_buffer arg1:(double)__ret_buffer_length
{
    gm_enums::TapTapStatus __result = [__impl taptap_update_check_force];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum TapTapStatus
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__taptap_update_open:(char*)__ret_buffer arg1:(double)__ret_buffer_length
{
    gm_enums::TapTapStatus __result = [__impl taptap_update_open];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum TapTapStatus
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__taptap_review_open:(char*)__ret_buffer arg1:(double)__ret_buffer_length
{
    gm_enums::TapTapStatus __result = [__impl taptap_review_open];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum TapTapStatus
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

// Internal function used for fetching dispatched function calls to GML
- (double)__EXT_NATIVE__GMTapTap_invocation_handler:(char*)__ret_buffer arg1:(double)__ret_buffer_length
{
    gm::byteio::BufferWriter __bw{ __ret_buffer, static_cast<size_t>(__ret_buffer_length) };
    return __dispatch_queue.fetch(__bw);
}

@end

