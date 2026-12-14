// The TapSDK PC 4.6.x C ABI (taptap_api.dll), as GMTapTap uses it.
//
// GMTapTap loads taptap_api.dll at run time (LoadLibrary + GetProcAddress) instead of linking taptap_api.lib, so:
//  - the extension builds without TapTap's SDK (its headers have no licence grant to redistribute them here),
//  - a game without taptap_api.dll still starts (every call answers TapTapStatus.PlatformNotFound).
// The declarations below follow TapTap's public C API reference (https://developer.taptap.cn/docs/pc/cpp-sdk/api-reference/)
// for SDK 4.6.1: __cdecl, UTF-8 strings, structs packed to 8, enums as uint32_t. Only what GMTapTap calls is declared.
#pragma once

#include <cstdint>

namespace tappc
{
    // ---- results
    enum : std::uint32_t
    {
        InitOk = 0,
        InitFailedGeneric = 1,
        InitNoPlatform = 2,
        InitNotLaunchedByPlatform = 3,
        InitPlatformVersionMismatch = 4,
    };
    enum : std::uint32_t
    {
        AuthUnknown = 0,
        AuthOk = 1,
        AuthFailed = 2,
        AuthInFlight = 3,
    };
    // TapSDK_Result (and TapCloudSave_Result shares 0..5, adds 6..9)
    enum : std::uint32_t
    {
        ResultOk = 0,
        ResultUninitialized = 1,
        ResultNoTapTapClient = 2,
        ResultClientOutdated = 3,
        ResultInvalidArgument = 4,
        ResultSdkFailed = 5,
        ResultNotLoggedIn = 6,   // cloud save: FailedToReadSaveFile
        ResultUnknownError = 7,  // cloud save: SaveFileTooLarge
        ResultNetworkError = 8,  // cloud save: FailedToReadCoverFile
        ResultForbidden = 9,     // cloud save: CoverFileTooLarge
    };

    // ---- event ids
    enum : std::uint32_t
    {
        EvSystemStateChanged = 1,
        EvAuthorizeFinished = 2002,
        EvGamePlayableStatusChanged = 4001,
        EvDLCPlayableStatusChanged = 4002,
        EvCloudSaveList = 6001,
        EvCloudSaveCreate = 6002,
        EvCloudSaveUpdate = 6003,
        EvCloudSaveDelete = 6004,
        EvCloudSaveGetData = 6005,
        EvCloudSaveGetCover = 6006,
        EvAchievementUnlock = 7001,
        EvAchievementIncrement = 7002,
        EvComplianceEnsureRealName = 8001,
        EvComplianceActions = 8002,
        EvLeaderboardSubmitScores = 9001,
        EvLeaderboardLoadScores = 9002,
        EvLeaderboardLoadMyScores = 9003,
        EvLeaderboardLoadMyCenteredScores = 9004,
    };

    enum : int
    {
        DlcIdMax = 32,
        DlcNameMax = 64,
        DlcMaxIds = 50,
    };

    using callback_t = void(__cdecl*)(std::uint32_t eventId, void* data);

#pragma pack(push, 8)
    struct Error
    {
        std::int64_t code;
        const char* message;
    };

    struct SystemStateNotification
    {
        std::uint32_t state;
        const void* detail;
    };
    struct GameSessionInfo
    {
        const char* device_name;
    };

    struct AuthorizeFinishedResponse
    {
        bool is_cancel;
        char error[1024];
        char token_type[32];
        char kid[8 * 1024];
        char mac_key[8 * 1024];
        char mac_algorithm[32];
        char scope[1024];
    };

    struct GamePlayableStatusChangedResponse
    {
        bool is_playable;
    };
    struct DLCPlayableStatusChangedResponse
    {
        char dlc_id[DlcIdMax];
        bool is_playable;
    };
    struct DLCQueryDetailsRequest
    {
        std::int32_t id_count;
        char ids[DlcMaxIds][DlcIdMax];
    };
    struct DLCDetails
    {
        char id[DlcIdMax];
        char name[DlcNameMax];
        std::int32_t type;
        bool owned;
        std::int32_t original_price;
        std::int32_t discounted_price;
        std::int64_t discount_start_time;
        std::int64_t discount_end_time;
    };
    struct DLCQueryDetailsResponse
    {
        std::int32_t detail_count;
        DLCDetails details[DlcMaxIds];
    };

    // compliance
    struct ComplianceAction
    {
        std::uint32_t action_type;
        const char* title;
        const char* description;
        std::uint32_t display_duration_seconds;
    };
    struct ComplianceActionsEvent
    {
        std::uint32_t count;
        const ComplianceAction* actions;
    };
    struct ComplianceEnsureRealNameResponse
    {
        std::int64_t request_id;
        const Error* error;
        std::uint32_t status;  // 0 None, 1 Success, 2 Canceled, 3 Failed
    };
    struct CompliancePaymentRequest
    {
        std::uint32_t amount;
    };
    struct ComplianceCheckPaymentLimitResponse
    {
        bool allow;
        char title[256];
        char description[4096];
    };

    // achievements
    struct AchievementInfo
    {
        const char* id;
        const char* name;
        std::int64_t current_steps;
        bool newly_unlocked;
    };
    struct AchievementUnlockRequest
    {
        const char* achievement_id;
    };
    struct AchievementIncrementRequest
    {
        const char* achievement_id;
        std::int64_t steps;
    };
    struct AchievementResponse  // unlock and increment responses have the same layout
    {
        std::int64_t request_id;
        const Error* error;
        const AchievementInfo* achievement;
        const AchievementInfo* platinum_achievement;
    };

    // leaderboards
    struct LeaderboardPeriod
    {
        const char* period_token;
        const char* display;
    };
    struct LeaderboardUserInfo
    {
        const char* open_id;
        const char* union_id;
        const char* name;
        const char* avatar;
    };
    struct LeaderboardScore
    {
        std::uint32_t rank;
        std::int64_t score;
        LeaderboardUserInfo user;
        std::uint64_t score_submitted_time;
    };
    struct LeaderboardInfo
    {
        const char* id;
        const char* name;
        const LeaderboardPeriod* period;
        std::uint32_t available_period_count;
        const LeaderboardPeriod* available_periods;
    };
    struct LeaderboardScoreItem
    {
        const char* leaderboard_id;
        std::int64_t score;
    };
    struct LeaderboardSubmitScoresRequest
    {
        std::uint32_t item_count;
        const LeaderboardScoreItem* items;
    };
    struct LeaderboardSubmitScoreResultData
    {
        bool new_best;
        std::int64_t raw_score;
    };
    struct LeaderboardSubmitScoreResult
    {
        const char* leaderboard_id;
        const char* period_token;
        const LeaderboardSubmitScoreResultData* score_result;
        const char* open_id;
        const char* union_id;
    };
    struct LeaderboardSubmitScoresResponse
    {
        std::int64_t request_id;
        const Error* error;
        std::uint32_t result_count;
        const LeaderboardSubmitScoreResult* results;
    };
    struct LeaderboardLoadScoresRequest
    {
        const char* leaderboard_id;
        std::uint32_t collection;
        const char* continuation_token;
        const char* period_token;
    };
    struct LeaderboardLoadScoresResponse
    {
        std::int64_t request_id;
        const Error* error;
        const LeaderboardInfo* leaderboard;
        std::uint32_t score_count;
        const LeaderboardScore* scores;
        const char* continuation_token;
        bool is_truncated;
    };
    struct LeaderboardLoadMyScoresRequest
    {
        const char* leaderboard_id;
        std::uint32_t collection;
        const char* period_token;
    };
    struct LeaderboardLoadMyScoresResponse
    {
        std::int64_t request_id;
        const Error* error;
        const LeaderboardInfo* leaderboard;
        const LeaderboardScore* score;
    };
    struct LeaderboardLoadMyCenteredScoresRequest
    {
        const char* leaderboard_id;
        std::uint32_t collection;
        std::uint32_t max_results;
    };
    struct LeaderboardLoadMyCenteredScoresResponse
    {
        std::int64_t request_id;
        const Error* error;
        const LeaderboardInfo* leaderboard;
        std::uint32_t score_count;
        const LeaderboardScore* scores;
    };
    struct LeaderboardShowRequest
    {
        const char* leaderboard_id;
        std::uint32_t collection;
    };

    // cloud save
    struct CloudSaveInfo
    {
        const char* uuid;
        const char* file_id;
        const char* name;
        std::int32_t save_size;
        std::int32_t cover_size;
        const char* summary;
        const char* extra;
        std::int32_t playtime;
        std::uint32_t created_time;
        std::uint32_t modified_time;
    };
    struct CloudSaveListResponse
    {
        std::int64_t request_id;
        const Error* error;
        std::int32_t save_count;
        const CloudSaveInfo* saves;
    };
    struct CloudSaveCreateRequest
    {
        const char* name;
        const char* summary;
        const char* extra;
        std::int32_t playtime;
        const char* data_file_path;
        const char* cover_file_path;
    };
    struct CloudSaveUpdateRequest
    {
        const char* uuid;
        const char* name;
        const char* summary;
        const char* extra;
        std::int32_t playtime;
        const char* data_file_path;
        const char* cover_file_path;
    };
    struct CloudSaveCreateResponse  // update has the same layout
    {
        std::int64_t request_id;
        const Error* error;
        const CloudSaveInfo* save;
    };
    struct CloudSaveDeleteResponse
    {
        std::int64_t request_id;
        const Error* error;
        const char* uuid;
    };
    struct CloudSaveGetFileRequest
    {
        const char* uuid;
        const char* file_id;
    };
    struct CloudSaveGetFileResponse
    {
        std::int64_t request_id;
        const Error* error;
        std::int32_t size;
        const void* data;
    };
#pragma pack(pop)

    // ---- function pointer types (opaque singletons are void*)
    using RestartAppIfNecessary_t = bool(__cdecl*)(const char*);
    using Init_t = std::uint32_t(__cdecl*)(char (*errMsg)[1024], const char*);
    using Shutdown_t = bool(__cdecl*)();
    using RegisterCallback_t = void(__cdecl*)(std::uint32_t, callback_t);
    using RunCallbacks_t = void(__cdecl*)();
    using IsOwned_t = bool(__cdecl*)();
    using AsyncAuthorize_t = std::uint32_t(__cdecl*)(const char*);
    using GetOpenID_t = bool(__cdecl*)(char*);
    using DLCShowStore_t = bool(__cdecl*)(const char*);
    using DLCQueryDetails_t = std::uint32_t(__cdecl*)(const DLCQueryDetailsRequest*, DLCQueryDetailsResponse*);
    using Singleton_t = void*(__cdecl*)();
    using SelfReq_t = std::uint32_t(__cdecl*)(void*, std::int64_t);
    using Self_t = std::uint32_t(__cdecl*)(void*);
    using SelfReqPtr_t = std::uint32_t(__cdecl*)(void*, std::int64_t, const void*);
    using SelfPtr_t = std::uint32_t(__cdecl*)(void*, const void*);
    using SelfPtrPtr_t = std::uint32_t(__cdecl*)(void*, const void*, void*);
    using SelfReqStr_t = std::uint32_t(__cdecl*)(void*, std::int64_t, const char*);
}
