// GMTapTap desktop build.
//   Windows: TapSDK PC 4.6.x. taptap_api.dll is loaded at run time from the game's folder (the developer copies it
//            there from TapTap's SDK release); without it every call answers PlatformNotFound. The SDK reports results
//            inside TapSDK_RunCallbacks(): a background thread calls it every 16 ms, holding the one lock every SDK
//            call takes, and every result is copied out and handed to its GML callback (delivered next frame by
//            ExtensionCore). Services the PC SDK lacks (moments, events, update, review, toasts, profiles) answer
//            NotSupported.
//   macOS / Linux: TapTap has no SDK there. Every call answers NotSupported, and every one-shot callback is still
//            called exactly once with every field its other platforms send.

#include "GMTapTap_native.h"
#include "common/GMTapTap_common.h"

#include <cstdio>
#include <memory>
#include <string>
#include <utility>
#include <vector>

using namespace gm::wire;
using namespace gm_structs;
using namespace gm_enums;

namespace
{
#if defined(_WIN32)
    constexpr const char* kPlatform = "Windows";
#elif defined(__APPLE__)
    constexpr const char* kPlatform = "macOS";
#else
    constexpr const char* kPlatform = "Linux";
#endif

    std::string unsupported_text(const char* fn)
    {
#if defined(_WIN32)
        return std::string(fn) + ": not available in TapSDK PC (Android / iOS only)";
#else
        return std::string(fn) + ": TapTap has no SDK for " + kPlatform + " (Android, iOS, Windows and HTML5 mini-games)";
#endif
    }

    TapTapStatus fail(TapTapStatus status, const std::string& message)
    {
        gmtt::set_last_error(message);
        return status;
    }

    TapTapStatus unsupported(const char* fn) { return fail(TapTapStatus::NotSupported, unsupported_text(fn)); }

    TapTapStatus ok()
    {
        gmtt::set_last_error(std::string());
        return TapTapStatus::Ok;
    }

    // Calls the callback with a failure `status` plus `extra` fields, and returns status
    template <typename Extra>
    TapTapStatus answer(TapTapStatus status, const std::string& message, const GMFunction& callback, Extra&& extra)
    {
        StructStream r = gmtt::fail_result((std::int32_t)status, message);
        extra(r);
        callback.call(r);
        return status;
    }

    template <typename Extra>
    TapTapStatus unsupported_cb(const char* fn, const GMFunction& callback, Extra&& extra)
    {
        return answer(TapTapStatus::NotSupported, unsupported_text(fn), callback, std::forward<Extra>(extra));
    }

    // ---- the fields each result carries when it failed
    void x_none(StructStream&) {}
    void x_init(StructStream& r) { r.add("restart_required", false); }
    void x_login(StructStream& r)
    {
        r.addUndefined("account");
        r.add("code", std::string());
    }
    void x_account(StructStream& r)
    {
        r.add("logged_in", false);
        r.addUndefined("account");
    }
    void x_payment(StructStream& r)
    {
        r.add("allow", false);
        r.add("title", std::string());
        r.add("description", std::string());
    }
    void x_submit(StructStream& r)
    {
        r.add("leaderboard_id", std::string());
        r.add("period_token", std::string());
        r.add("new_best", false);
        r.add("raw_score", 0.0);
        r.add("score_display", std::string());
    }
    void x_scores(StructStream& r)
    {
        r.addUndefined("board");
        r.add("scores", ArrayStream());
        r.add("next_page", std::string());
    }
    void x_player_score(StructStream& r)
    {
        r.addUndefined("board");
        r.addUndefined("score");
    }
    void x_centered(StructStream& r)
    {
        r.addUndefined("board");
        r.add("scores", ArrayStream());
    }
    void x_saves(StructStream& r) { r.add("saves", ArrayStream()); }
    void x_archive(StructStream& r) { r.addUndefined("archive"); }
    void x_uuid(StructStream& r) { r.add("uuid", std::string()); }
    void x_file(StructStream& r)
    {
        r.add("path", std::string());
        r.add("size", 0.0);
    }
    void x_dlcs(StructStream& r) { r.add("dlcs", ArrayStream()); }
    void x_purchase(StructStream& r)
    {
        r.add("dlc_id", std::string());
        r.add("purchased", false);
    }

    bool valid_listener(TapTapListener l) { return (int)l >= 0 && (int)l < gmtt::kListenerCount; }

#if defined(_WIN32)
    // Splits "a, b,c" into trimmed non-empty items (at most `limit`)
    std::vector<std::string> split_csv(std::string_view text, size_t limit)
    {
        std::vector<std::string> out;
        size_t start = 0;
        for (size_t guard = 0; guard <= text.size() && out.size() < limit; ++guard) {
            size_t comma = text.find(',', start);
            std::string_view item = text.substr(start, comma == std::string_view::npos ? std::string_view::npos : comma - start);
            size_t b = item.find_first_not_of(" \t\r\n");
            size_t e = item.find_last_not_of(" \t\r\n");
            if (b != std::string_view::npos)
                out.emplace_back(item.substr(b, e - b + 1));
            if (comma == std::string_view::npos)
                break;
            start = comma + 1;
        }
        return out;
    }
#endif
}

#if defined(_WIN32)
// =====================================================================================================================
// Windows: TapSDK PC
// =====================================================================================================================
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>

#include <atomic>
#include <chrono>
#include <cstring>
#include <map>
#include <thread>

#include "tapsdk_pc_abi.h"

namespace
{
    using namespace tappc;

    // ---- the DLL
    struct Api
    {
        HMODULE dll = nullptr;
        RestartAppIfNecessary_t RestartAppIfNecessary = nullptr;
        Init_t Init = nullptr;
        Shutdown_t Shutdown = nullptr;
        RegisterCallback_t RegisterCallback = nullptr;
        RegisterCallback_t UnregisterCallback = nullptr;
        RunCallbacks_t RunCallbacks = nullptr;
        IsOwned_t AppsIsOwned = nullptr;
        AsyncAuthorize_t AsyncAuthorize = nullptr;
        GetOpenID_t GetOpenID = nullptr;
        DLCShowStore_t DLCShowStore = nullptr;
        DLCQueryDetails_t DLCQueryDetails = nullptr;
        Singleton_t Achievement = nullptr;
        SelfReqPtr_t AchievementUnlock = nullptr;
        SelfReqPtr_t AchievementIncrement = nullptr;
        Self_t AchievementShow = nullptr;
        Singleton_t Compliance = nullptr;
        SelfReq_t ComplianceEnsureRealName = nullptr;
        Self_t ComplianceEnableAntiAddiction = nullptr;
        SelfPtrPtr_t ComplianceCheckPaymentLimit = nullptr;
        SelfPtr_t ComplianceSubmitPayment = nullptr;
        Singleton_t Leaderboard = nullptr;
        SelfReqPtr_t LeaderboardSubmit = nullptr;
        SelfReqPtr_t LeaderboardLoadScores = nullptr;
        SelfReqPtr_t LeaderboardLoadMy = nullptr;
        SelfReqPtr_t LeaderboardLoadCentered = nullptr;
        SelfPtr_t LeaderboardShow = nullptr;
        Singleton_t CloudSave = nullptr;
        SelfReq_t CloudSaveList = nullptr;
        SelfReqPtr_t CloudSaveCreate = nullptr;
        SelfReqPtr_t CloudSaveUpdate = nullptr;
        SelfReqStr_t CloudSaveDelete = nullptr;
        SelfReqPtr_t CloudSaveGetData = nullptr;
        SelfReqPtr_t CloudSaveGetCover = nullptr;
    };

    Api g_api;
    std::recursive_mutex g_sdk;  // every SDK call, and RunCallbacks (which calls our handlers)
    bool g_initialized = false;
    std::thread g_pump;
    std::atomic<bool> g_pump_stop{ false };
    std::atomic<std::int64_t> g_next_request{ 1 };
    gmtt::Listeners g_listeners;

    // Requests waiting for the SDK's answer, by request_id
    enum class Req
    {
        Achievement,
        Compliance,
        Submit,
        LoadScores,
        LoadMy,
        LoadCentered,
        SaveList,
        SaveCreate,
        SaveUpdate,
        SaveDelete,
        SaveData,
        SaveCover
    };
    struct Pending
    {
        Req kind = Req::Achievement;
        GMFunction cb;
        std::string text;  // achievement id, leaderboard id or target path
    };
    std::map<std::int64_t, Pending> g_pending;
    GMFunction g_login_cb;
    bool g_compliance_running = false;

    // The account of this session's last login (TapSDK PC keeps only the open_id)
    struct Account
    {
        bool valid = false;
        std::string open_id, kid, mac_key, token_type, mac_algorithm, scopes;
    };
    Account g_account;

    std::wstring exe_dir()
    {
        wchar_t path[MAX_PATH * 4] = {};
        DWORD n = GetModuleFileNameW(nullptr, path, (DWORD)(sizeof(path) / sizeof(path[0])));
        std::wstring s(path, n);
        size_t slash = s.find_last_of(L"\\/");
        return slash == std::wstring::npos ? std::wstring() : s.substr(0, slash + 1);
    }

    template <typename T>
    bool sym(T& out, const char* name)
    {
        out = reinterpret_cast<T>(GetProcAddress(g_api.dll, name));
        return out != nullptr;
    }

    // Loads taptap_api.dll and its functions. Returns "" or what failed
    std::string load_api()
    {
        if (g_api.dll)
            return std::string();
        std::wstring local = exe_dir() + L"taptap_api.dll";
        HMODULE dll = LoadLibraryExW(local.c_str(), nullptr, LOAD_WITH_ALTERED_SEARCH_PATH);
        if (!dll)
            dll = LoadLibraryW(L"taptap_api.dll");
        if (!dll)
            return "taptap_api.dll was not found: copy it from TapTap's TapSDK PC release next to the game's exe "
                   "(see the GMTapTap README)";
        g_api.dll = dll;
        bool okAll = true;
        okAll &= sym(g_api.RestartAppIfNecessary, "TapSDK_RestartAppIfNecessary");
        okAll &= sym(g_api.Init, "TapSDK_Init");
        okAll &= sym(g_api.Shutdown, "TapSDK_Shutdown");
        okAll &= sym(g_api.RegisterCallback, "TapSDK_RegisterCallback");
        okAll &= sym(g_api.UnregisterCallback, "TapSDK_UnregisterCallback");
        okAll &= sym(g_api.RunCallbacks, "TapSDK_RunCallbacks");
        okAll &= sym(g_api.AppsIsOwned, "TapApps_IsOwned");
        okAll &= sym(g_api.AsyncAuthorize, "TapUser_AsyncAuthorize");
        okAll &= sym(g_api.GetOpenID, "TapUser_GetOpenID");
        okAll &= sym(g_api.DLCShowStore, "TapDLC_ShowStore");
        okAll &= sym(g_api.DLCQueryDetails, "TapDLC_QueryDetails");
        if (!okAll) {
            FreeLibrary(dll);
            g_api = Api();
            return "taptap_api.dll is not TapSDK PC 4.6 or newer (a core function is missing)";
        }
        // Service functions: optional (an older DLL answers NotSupported for that service)
        sym(g_api.Achievement, "TapAchievement");
        sym(g_api.AchievementUnlock, "TapAchievement_AsyncUnlock");
        sym(g_api.AchievementIncrement, "TapAchievement_AsyncIncrement");
        sym(g_api.AchievementShow, "TapAchievement_ShowAchievements");
        sym(g_api.Compliance, "TapCompliance");
        sym(g_api.ComplianceEnsureRealName, "TapCompliance_AsyncEnsureRealName");
        sym(g_api.ComplianceEnableAntiAddiction, "TapCompliance_EnableAntiAddiction");
        sym(g_api.ComplianceCheckPaymentLimit, "TapCompliance_CheckPaymentLimit");
        sym(g_api.ComplianceSubmitPayment, "TapCompliance_SubmitPayment");
        sym(g_api.Leaderboard, "TapLeaderboard");
        sym(g_api.LeaderboardSubmit, "TapLeaderboard_AsyncSubmitScores");
        sym(g_api.LeaderboardLoadScores, "TapLeaderboard_AsyncLoadScores");
        sym(g_api.LeaderboardLoadMy, "TapLeaderboard_AsyncLoadMyScores");
        sym(g_api.LeaderboardLoadCentered, "TapLeaderboard_AsyncLoadMyCenteredScores");
        sym(g_api.LeaderboardShow, "TapLeaderboard_ShowLeaderboards");
        sym(g_api.CloudSave, "TapCloudSave");
        sym(g_api.CloudSaveList, "TapCloudSave_AsyncList");
        sym(g_api.CloudSaveCreate, "TapCloudSave_AsyncCreate");
        sym(g_api.CloudSaveUpdate, "TapCloudSave_AsyncUpdate");
        sym(g_api.CloudSaveDelete, "TapCloudSave_AsyncDelete");
        sym(g_api.CloudSaveGetData, "TapCloudSave_AsyncGetData");
        sym(g_api.CloudSaveGetCover, "TapCloudSave_AsyncGetCover");
        return std::string();
    }

    std::string str(const char* s) { return s ? std::string(s) : std::string(); }

    template <size_t N>
    std::string fixed(const char (&s)[N])
    {
        size_t n = 0;
        while (n < N && s[n])
            ++n;
        return std::string(s, n);
    }

    // A TapSDK_Result / TapCloudSave_Result returned at once -> our status
    TapTapStatus map_result(std::uint32_t r, bool cloud, std::string& message)
    {
        switch (r) {
        case ResultOk: return TapTapStatus::Ok;
        case ResultUninitialized: message = "TapSDK PC is not initialized"; return TapTapStatus::NotInitialized;
        case ResultNoTapTapClient: message = "TapTap PC is not running"; return TapTapStatus::PlatformNotFound;
        case ResultClientOutdated: message = "TapTap PC is too old: ask the player to update it"; return TapTapStatus::SdkError;
        case ResultInvalidArgument: message = "TapSDK PC refused an argument"; return TapTapStatus::InvalidArgument;
        case ResultSdkFailed: message = "TapSDK PC internal error"; return TapTapStatus::SdkError;
        default: break;
        }
        if (cloud) {
            switch (r) {
            case 6: message = "the save file could not be read"; return TapTapStatus::InvalidArgument;
            case 7: message = "the save file is larger than 10 MB"; return TapTapStatus::InvalidArgument;
            case 8: message = "the cover file could not be read"; return TapTapStatus::InvalidArgument;
            case 9: message = "the cover file is larger than 512 KB"; return TapTapStatus::InvalidArgument;
            default: break;
            }
        } else {
            switch (r) {
            case ResultNotLoggedIn: message = "the TapTap PC client is not logged in"; return TapTapStatus::NotLoggedIn;
            case ResultNetworkError: message = "network error"; return TapTapStatus::SdkError;
            case ResultForbidden: message = "forbidden: is this service enabled for the game in TapTap's developer centre?"; return TapTapStatus::SdkError;
            default: break;
            }
        }
        message = "TapSDK PC error " + std::to_string(r);
        return TapTapStatus::SdkError;
    }

    // A response's error -> a failure result (or an Ok result when error is null)
    StructStream response_result(const Error* error)
    {
        if (!error)
            return gmtt::ok_result();
        std::int32_t status = error->code == 2 ? gmtt::kNotLoggedIn : gmtt::kSdkError;
        std::string msg = str(error->message);
        if (msg.empty())
            msg = "TapSDK PC error " + std::to_string((long long)error->code);
        return gmtt::fail_result(status, msg, (double)error->code);
    }

    StructStream board_struct(const LeaderboardInfo* b)
    {
        StructStream s;
        s.add("leaderboard_id", str(b ? b->id : nullptr));
        s.add("name", str(b ? b->name : nullptr));
        s.add("period_token", str(b && b->period ? b->period->period_token : nullptr));
        s.add("period_display", str(b && b->period ? b->period->display : nullptr));
        return s;
    }

    void add_board(StructStream& r, const LeaderboardInfo* b)
    {
        if (b)
            r.add("board", board_struct(b));
        else
            r.addUndefined("board");
    }

    StructStream score_struct(const LeaderboardScore& sc)
    {
        StructStream s;
        s.add("rank", (double)sc.rank);
        s.add("rank_display", std::to_string(sc.rank));
        s.add("score", (double)sc.score);
        s.add("score_display", std::to_string((long long)sc.score));
        s.add("submitted_time", (double)sc.score_submitted_time);
        s.add("name", str(sc.user.name));
        s.add("avatar", str(sc.user.avatar));
        s.add("open_id", str(sc.user.open_id));
        s.add("union_id", str(sc.user.union_id));
        return s;
    }

    ArrayStream scores_array(const LeaderboardScore* scores, std::uint32_t count)
    {
        ArrayStream a;
        for (std::uint32_t i = 0; scores && i < count && i < 1000; ++i)
            a.push(score_struct(scores[i]));
        return a;
    }

    StructStream archive_struct(const CloudSaveInfo& c)
    {
        StructStream s;
        s.add("uuid", str(c.uuid));
        s.add("file_id", str(c.file_id));
        s.add("name", str(c.name));
        s.add("summary", str(c.summary));
        s.add("extra", str(c.extra));
        s.add("playtime", (double)c.playtime);
        s.add("save_size", (double)c.save_size);
        s.add("cover_size", (double)c.cover_size);
        s.add("created_time", (double)c.created_time);
        s.add("modified_time", (double)c.modified_time);
        return s;
    }

    StructStream account_struct(const Account& a)
    {
        StructStream s;
        s.add("open_id", a.open_id);
        s.add("union_id", std::string());
        s.add("name", std::string());
        s.add("avatar", std::string());
        s.add("email", std::string());
        s.add("kid", a.kid);
        s.add("mac_key", a.mac_key);
        s.add("token_type", a.token_type);
        s.add("mac_algorithm", a.mac_algorithm);
        s.add("scopes", a.scopes);
        return s;
    }

    // Takes the pending request (if it is still there)
    bool take(std::int64_t id, Pending& out)
    {
        auto it = g_pending.find(id);
        if (it == g_pending.end())
            return false;
        out = std::move(it->second);
        g_pending.erase(it);
        return true;
    }

    void compliance_payload(std::int32_t code, const std::string& extra, std::int32_t action, const std::string& title,
                            const std::string& description, double duration)
    {
        StructStream p;
        p.add("code", code);
        p.add("extra", extra);
        p.add("action", action);
        p.add("title", title);
        p.add("description", description);
        p.add("duration_seconds", duration);
        g_listeners.deliver((int)TapTapListener::Compliance, p);
    }

    void ownership_payload(const char* kind, const std::string& dlc_id, bool owned)
    {
        StructStream p;
        p.add("kind", std::string(kind));
        p.add("dlc_id", dlc_id);
        p.add("owned", owned);
        g_listeners.deliver((int)TapTapListener::Ownership, p);
    }

    bool write_file(const std::string& path, const void* data, std::int32_t size, std::string& error)
    {
        int wlen = MultiByteToWideChar(CP_UTF8, 0, path.c_str(), -1, nullptr, 0);
        std::wstring wpath(wlen > 0 ? wlen : 1, L'\0');
        if (wlen > 0)
            MultiByteToWideChar(CP_UTF8, 0, path.c_str(), -1, &wpath[0], wlen);
        FILE* f = _wfopen(wpath.c_str(), L"wb");
        if (!f) {
            error = "could not write " + path;
            return false;
        }
        size_t n = size > 0 && data ? fwrite(data, 1, (size_t)size, f) : 0;
        fclose(f);
        if (size > 0 && n != (size_t)size) {
            error = "could not write all of " + path;
            return false;
        }
        return true;
    }

    // ---- the SDK's event handler (called inside RunCallbacks, on the pump thread, with g_sdk held)
    void __cdecl on_event(std::uint32_t id, void* data)
    {
        switch (id) {
        case EvSystemStateChanged: {
            auto* n = static_cast<const SystemStateNotification*>(data);
            if (!n)
                return;
            StructStream p;
            p.add("state", (std::int32_t)n->state);
            std::string device;
            if (n->state == 4 && n->detail)
                device = str(static_cast<const GameSessionInfo*>(n->detail)->device_name);
            p.add("device_name", device);
            g_listeners.deliver((int)TapTapListener::System, p);
            return;
        }
        case EvAuthorizeFinished: {
            auto* a = static_cast<const AuthorizeFinishedResponse*>(data);
            GMFunction cb = std::move(g_login_cb);
            g_login_cb = nullptr;
            if (!cb || !a)
                return;
            StructStream r;
            std::string err = fixed(a->error);
            if (a->is_cancel) {
                r = gmtt::fail_result(gmtt::kCancelled, "the player cancelled the login");
                x_login(r);
            } else if (!err.empty()) {
                r = gmtt::fail_result(gmtt::kSdkError, err);
                x_login(r);
            } else {
                Account acc;
                acc.valid = true;
                acc.kid = fixed(a->kid);
                acc.mac_key = fixed(a->mac_key);
                acc.token_type = fixed(a->token_type);
                acc.mac_algorithm = fixed(a->mac_algorithm);
                acc.scopes = fixed(a->scope);
                char open_id[256] = {};
                if (g_api.GetOpenID && g_api.GetOpenID(open_id))
                    acc.open_id = fixed(open_id);
                g_account = acc;
                r = gmtt::ok_result();
                r.add("account", account_struct(acc));
                r.add("code", std::string());
            }
            cb.call(r);
            return;
        }
        case EvGamePlayableStatusChanged: {
            auto* g = static_cast<const GamePlayableStatusChangedResponse*>(data);
            if (g)
                ownership_payload("game", std::string(), g->is_playable);
            return;
        }
        case EvDLCPlayableStatusChanged: {
            auto* d = static_cast<const DLCPlayableStatusChangedResponse*>(data);
            if (d)
                ownership_payload("dlc", fixed(d->dlc_id), d->is_playable);
            return;
        }
        case EvComplianceEnsureRealName: {
            auto* c = static_cast<const ComplianceEnsureRealNameResponse*>(data);
            if (!c)
                return;
            Pending p;
            take(c->request_id, p);
            g_compliance_running = false;
            if (c->error) {
                compliance_payload(1200, str(c->error->message), 0, std::string(), std::string(), 0);
                return;
            }
            if (c->status == 1) {
                std::uint32_t r = g_api.ComplianceEnableAntiAddiction && g_api.Compliance
                                      ? g_api.ComplianceEnableAntiAddiction(g_api.Compliance())
                                      : (std::uint32_t)ResultSdkFailed;
                if (r == ResultOk)
                    compliance_payload(500, std::string(), 0, std::string(), std::string(), 0);
                else
                    compliance_payload(1200, "EnableAntiAddiction failed: " + std::to_string(r), 0, std::string(), std::string(), 0);
            } else if (c->status == 2) {
                compliance_payload(9002, std::string(), 0, std::string(), std::string(), 0);
            } else {
                compliance_payload(1200, "real-name verification failed", 0, std::string(), std::string(), 0);
            }
            return;
        }
        case EvComplianceActions: {
            auto* e = static_cast<const ComplianceActionsEvent*>(data);
            for (std::uint32_t i = 0; e && e->actions && i < e->count && i < 64; ++i) {
                const ComplianceAction& a = e->actions[i];
                compliance_payload(8002, std::string(), (std::int32_t)a.action_type, str(a.title), str(a.description),
                                   (double)a.display_duration_seconds);
            }
            return;
        }
        case EvAchievementUnlock:
        case EvAchievementIncrement: {
            auto* a = static_cast<const AchievementResponse*>(data);
            if (!a)
                return;
            Pending req;
            take(a->request_id, req);
            StructStream p = response_result(a->error);
            p.add("code", (std::int32_t)(a->error ? 1 : 0));
            const AchievementInfo* info = a->achievement;
            p.add("achievement_id", info ? str(info->id) : req.text);
            p.add("name", str(info ? info->name : nullptr));
            p.add("platinum", a->platinum_achievement != nullptr && a->platinum_achievement->newly_unlocked);
            p.add("current_steps", (double)(info ? info->current_steps : 0));
            p.add("newly_unlocked", info ? info->newly_unlocked : false);
            g_listeners.deliver((int)TapTapListener::Achievement, p);
            return;
        }
        case EvLeaderboardSubmitScores: {
            auto* s = static_cast<const LeaderboardSubmitScoresResponse*>(data);
            Pending req;
            if (!s || !take(s->request_id, req))
                return;
            StructStream r = response_result(s->error);
            const LeaderboardSubmitScoreResult* first = s->results && s->result_count > 0 ? &s->results[0] : nullptr;
            r.add("leaderboard_id", first ? str(first->leaderboard_id) : req.text);
            r.add("period_token", str(first ? first->period_token : nullptr));
            bool best = first && first->score_result ? first->score_result->new_best : false;
            double raw = first && first->score_result ? (double)first->score_result->raw_score : 0.0;
            r.add("new_best", best);
            r.add("raw_score", raw);
            r.add("score_display", first && first->score_result ? std::to_string((long long)raw) : std::string());
            req.cb.call(r);
            return;
        }
        case EvLeaderboardLoadScores: {
            auto* s = static_cast<const LeaderboardLoadScoresResponse*>(data);
            Pending req;
            if (!s || !take(s->request_id, req))
                return;
            StructStream r = response_result(s->error);
            add_board(r, s->error ? nullptr : s->leaderboard);
            r.add("scores", s->error ? ArrayStream() : scores_array(s->scores, s->score_count));
            r.add("next_page", s->error || !s->is_truncated ? std::string() : str(s->continuation_token));
            req.cb.call(r);
            return;
        }
        case EvLeaderboardLoadMyScores: {
            auto* s = static_cast<const LeaderboardLoadMyScoresResponse*>(data);
            Pending req;
            if (!s || !take(s->request_id, req))
                return;
            StructStream r = response_result(s->error);
            add_board(r, s->error ? nullptr : s->leaderboard);
            if (!s->error && s->score)
                r.add("score", score_struct(*s->score));
            else
                r.addUndefined("score");
            req.cb.call(r);
            return;
        }
        case EvLeaderboardLoadMyCenteredScores: {
            auto* s = static_cast<const LeaderboardLoadMyCenteredScoresResponse*>(data);
            Pending req;
            if (!s || !take(s->request_id, req))
                return;
            StructStream r = response_result(s->error);
            add_board(r, s->error ? nullptr : s->leaderboard);
            r.add("scores", s->error ? ArrayStream() : scores_array(s->scores, s->score_count));
            req.cb.call(r);
            return;
        }
        case EvCloudSaveList: {
            auto* s = static_cast<const CloudSaveListResponse*>(data);
            Pending req;
            if (!s || !take(s->request_id, req))
                return;
            StructStream r = response_result(s->error);
            ArrayStream a;
            for (std::int32_t i = 0; !s->error && s->saves && i < s->save_count && i < 1000; ++i)
                a.push(archive_struct(s->saves[i]));
            r.add("saves", a);
            req.cb.call(r);
            return;
        }
        case EvCloudSaveCreate:
        case EvCloudSaveUpdate: {
            auto* s = static_cast<const CloudSaveCreateResponse*>(data);
            Pending req;
            if (!s || !take(s->request_id, req))
                return;
            StructStream r = response_result(s->error);
            if (!s->error && s->save)
                r.add("archive", archive_struct(*s->save));
            else
                r.addUndefined("archive");
            req.cb.call(r);
            return;
        }
        case EvCloudSaveDelete: {
            auto* s = static_cast<const CloudSaveDeleteResponse*>(data);
            Pending req;
            if (!s || !take(s->request_id, req))
                return;
            StructStream r = response_result(s->error);
            r.add("uuid", s->error ? std::string() : str(s->uuid));
            req.cb.call(r);
            return;
        }
        case EvCloudSaveGetData:
        case EvCloudSaveGetCover: {
            auto* s = static_cast<const CloudSaveGetFileResponse*>(data);
            Pending req;
            if (!s || !take(s->request_id, req))
                return;
            StructStream r;
            std::string werr;
            if (s->error) {
                r = response_result(s->error);
                x_file(r);
            } else if (!write_file(req.text, s->data, s->size, werr)) {
                r = gmtt::fail_result(gmtt::kInvalidArgument, werr);
                x_file(r);
            } else {
                r = gmtt::ok_result();
                r.add("path", req.text);
                r.add("size", (double)s->size);
            }
            req.cb.call(r);
            return;
        }
        default: return;
        }
    }

    const std::uint32_t kEvents[] = { EvSystemStateChanged, EvAuthorizeFinished, EvGamePlayableStatusChanged,
                                      EvDLCPlayableStatusChanged, EvCloudSaveList, EvCloudSaveCreate, EvCloudSaveUpdate,
                                      EvCloudSaveDelete, EvCloudSaveGetData, EvCloudSaveGetCover, EvAchievementUnlock,
                                      EvAchievementIncrement, EvComplianceEnsureRealName, EvComplianceActions,
                                      EvLeaderboardSubmitScores, EvLeaderboardLoadScores, EvLeaderboardLoadMyScores,
                                      EvLeaderboardLoadMyCenteredScores };

    void pump_loop()
    {
        while (!g_pump_stop.load()) {
            {
                std::lock_guard<std::recursive_mutex> lock(g_sdk);
                if (g_initialized && g_api.RunCallbacks)
                    g_api.RunCallbacks();
            }
            std::this_thread::sleep_for(std::chrono::milliseconds(16));
        }
    }

    // Guard for the calls that need a running SDK
    bool not_init(const char* fn)
    {
        if (g_initialized)
            return false;
        gmtt::set_last_error(std::string(fn) + ": call taptap_init first");
        return true;
    }

    std::int64_t new_request(Req kind, const GMFunction& cb, std::string text = std::string())
    {
        std::int64_t id = g_next_request++;
        Pending p;
        p.kind = kind;
        p.cb = cb;
        p.text = std::move(text);
        g_pending[id] = std::move(p);
        return id;
    }

    TapTapStatus refused_status(std::uint32_t r, bool cloud, const char* fn)
    {
        std::string msg;
        TapTapStatus st = map_result(r, cloud, msg);
        return fail(st, std::string(fn) + ": " + msg);
    }

    // An async call refused at once: forget the request and answer its callback
    template <typename Extra>
    TapTapStatus refused(std::int64_t id, std::uint32_t r, bool cloud, const char* fn, const GMFunction& cb, Extra&& extra)
    {
        g_pending.erase(id);
        std::string msg;
        TapTapStatus st = map_result(r, cloud, msg);
        return answer(st, std::string(fn) + ": " + msg, cb, std::forward<Extra>(extra));
    }

    std::uint32_t collection_of(TapTapCollection c) { return c == TapTapCollection::Friends ? 1u : 0u; }

    using Lock = std::lock_guard<std::recursive_mutex>;
}

bool taptap_is_supported() { return true; }
std::string taptap_get_backend() { return "pc"; }

TapTapStatus taptap_init(const TapTapConfig& config, const GMFunction& callback)
{
    Lock lock(g_sdk);
    if (g_initialized)
        return answer(TapTapStatus::AlreadyInitialized, "taptap_init: already initialized", callback, x_init);
    if (config.client_id.empty())
        return answer(TapTapStatus::InvalidArgument, "taptap_init: client_id is empty", callback, x_init);
    if (config.region != (std::int32_t)TapTapRegion::CN && config.region != (std::int32_t)TapTapRegion::Global)
        return answer(TapTapStatus::InvalidArgument, "taptap_init: region must be TapTapRegion.CN or TapTapRegion.Global", callback, x_init);
    std::string key = config.pc_public_key.value_or(std::string());
    if (key.empty())
        return answer(TapTapStatus::InvalidArgument,
                      "taptap_init: pc_public_key is empty (TapTap developer centre > your game > TapTap PC > SDK public key)",
                      callback, x_init);
    std::string err = load_api();
    if (!err.empty())
        return answer(TapTapStatus::PlatformNotFound, "taptap_init: " + err, callback, x_init);

    if (config.pc_restart_if_necessary.value_or(true) && g_api.RestartAppIfNecessary(config.client_id.c_str())) {
        StructStream r = gmtt::fail_result(gmtt::kRestartRequired,
                                           "taptap_init: the game was not started by TapTap PC; TapTap starts it again: end the game now");
        r.add("restart_required", true);
        callback.call(r);
        return TapTapStatus::RestartRequired;
    }

    char msg[1024] = {};
    std::uint32_t res = g_api.Init(&msg, key.c_str());
    if (res != InitOk) {
        std::string text = fixed(msg);
        TapTapStatus st = TapTapStatus::SdkError;
        if (res == InitNoPlatform)
            st = TapTapStatus::PlatformNotFound;
        else if (res == InitNotLaunchedByPlatform)
            st = TapTapStatus::RestartRequired;
        std::string what = res == InitNoPlatform                ? "TapTap PC is not installed or not running"
                           : res == InitNotLaunchedByPlatform   ? "the game was not started by TapTap PC"
                           : res == InitPlatformVersionMismatch ? "TapTap PC and the SDK versions do not match: update TapTap PC"
                                                                : "TapSDK_Init failed";
        StructStream r = gmtt::fail_result((std::int32_t)st, "taptap_init: " + what + (text.empty() ? "" : " (" + text + ")"),
                                           (double)res);
        r.add("restart_required", st == TapTapStatus::RestartRequired);
        callback.call(r);
        return st;
    }

    for (std::uint32_t ev : kEvents)
        g_api.RegisterCallback(ev, &on_event);
    g_initialized = true;
    g_pump_stop = false;
    g_pump = std::thread(pump_loop);

    StructStream r = gmtt::ok_result();
    r.add("restart_required", false);
    callback.call(r);
    return TapTapStatus::Ok;
}

bool taptap_is_initialized()
{
    Lock lock(g_sdk);
    return g_initialized;
}

void taptap_shutdown()
{
    bool was;
    {
        Lock lock(g_sdk);
        was = g_initialized;
        g_pump_stop = true;
    }
    if (g_pump.joinable())
        g_pump.join();
    Lock lock(g_sdk);
    if (was) {
        for (std::uint32_t ev : kEvents)
            g_api.UnregisterCallback(ev, &on_event);
        g_api.Shutdown();
    }
    g_initialized = false;
    g_pending.clear();
    g_login_cb = nullptr;
    g_compliance_running = false;
    g_account = Account();
    g_listeners.clear();
}

// ---- login
TapTapStatus taptap_login(std::string_view scopes, const GMFunction& callback)
{
    Lock lock(g_sdk);
    if (not_init("taptap_login"))
        return answer(TapTapStatus::NotInitialized, gmtt::last_error(), callback, x_login);
    if (g_login_cb)
        return answer(TapTapStatus::Busy, "taptap_login: a login is already running", callback, x_login);
    std::vector<std::string> list = split_csv(scopes, 16);
    std::string joined;
    for (auto& s : list)
        joined += (joined.empty() ? "" : ",") + s;
    if (joined.empty())
        joined = "public_profile";
    std::uint32_t r = g_api.AsyncAuthorize(joined.c_str());
    if (r == AuthInFlight)
        return answer(TapTapStatus::Busy, "taptap_login: TapTap PC is already showing a login", callback, x_login);
    if (r != AuthOk)
        return answer(TapTapStatus::SdkError,
                      r == AuthFailed ? "taptap_login: TapTap PC could not start the login (network?)"
                                      : "taptap_login: TapTap PC refused the login (is the SDK initialized?)",
                      callback, x_login);
    g_login_cb = callback;
    return ok();
}

TapTapStatus taptap_get_current_account(const GMFunction& callback)
{
    Lock lock(g_sdk);
    if (not_init("taptap_get_current_account"))
        return answer(TapTapStatus::NotInitialized, gmtt::last_error(), callback, x_account);
    StructStream r = gmtt::ok_result();
    r.add("logged_in", g_account.valid);
    if (g_account.valid)
        r.add("account", account_struct(g_account));
    else
        r.addUndefined("account");
    callback.call(r);
    return TapTapStatus::Ok;
}

TapTapStatus taptap_logout()
{
    Lock lock(g_sdk);
    if (not_init("taptap_logout"))
        return TapTapStatus::NotInitialized;
    g_account = Account();
    return ok();
}

// ---- compliance
TapTapStatus taptap_compliance_startup(std::string_view)
{
    Lock lock(g_sdk);
    if (not_init("taptap_compliance_startup"))
        return TapTapStatus::NotInitialized;
    if (!g_api.Compliance || !g_api.ComplianceEnsureRealName)
        return unsupported("taptap_compliance_startup");
    if (g_compliance_running)
        return fail(TapTapStatus::Busy, "taptap_compliance_startup: verification is already running");
    std::int64_t id = new_request(Req::Compliance, GMFunction());
    std::uint32_t r = g_api.ComplianceEnsureRealName(g_api.Compliance(), id);
    if (r != ResultOk) {
        g_pending.erase(id);
        return refused_status(r, false, "taptap_compliance_startup");
    }
    g_compliance_running = true;
    return ok();
}

TapTapStatus taptap_compliance_exit()
{
    Lock lock(g_sdk);
    if (not_init("taptap_compliance_exit"))
        return TapTapStatus::NotInitialized;
    // TapSDK PC has no exit call (anti-addiction ends with the game); report Exited like the phones do
    compliance_payload(1000, std::string(), 0, std::string(), std::string(), 0);
    return ok();
}

std::int32_t taptap_compliance_get_age_range() { return -1; }
std::int32_t taptap_compliance_get_remaining_time() { return -1; }

TapTapStatus taptap_compliance_check_payment_limit(std::int32_t amount_fen, const GMFunction& callback)
{
    Lock lock(g_sdk);
    const char* fn = "taptap_compliance_check_payment_limit";
    if (not_init(fn))
        return answer(TapTapStatus::NotInitialized, gmtt::last_error(), callback, x_payment);
    if (amount_fen <= 0)
        return answer(TapTapStatus::InvalidArgument, std::string(fn) + ": amount_fen must be > 0", callback, x_payment);
    if (!g_api.Compliance || !g_api.ComplianceCheckPaymentLimit)
        return unsupported_cb(fn, callback, x_payment);
    CompliancePaymentRequest req{ (std::uint32_t)amount_fen };
    auto res = std::make_unique<ComplianceCheckPaymentLimitResponse>();
    std::memset(res.get(), 0, sizeof(ComplianceCheckPaymentLimitResponse));
    std::uint32_t r = g_api.ComplianceCheckPaymentLimit(g_api.Compliance(), &req, res.get());
    if (r != ResultOk) {
        std::string msg;
        TapTapStatus st = map_result(r, false, msg);
        return answer(st, std::string(fn) + ": " + msg, callback, x_payment);
    }
    StructStream out = gmtt::ok_result();
    out.add("allow", res->allow);
    out.add("title", fixed(res->title));
    out.add("description", fixed(res->description));
    callback.call(out);
    return TapTapStatus::Ok;
}

TapTapStatus taptap_compliance_submit_payment(std::int32_t amount_fen, const GMFunction& callback)
{
    Lock lock(g_sdk);
    const char* fn = "taptap_compliance_submit_payment";
    if (not_init(fn))
        return answer(TapTapStatus::NotInitialized, gmtt::last_error(), callback, x_none);
    if (amount_fen <= 0)
        return answer(TapTapStatus::InvalidArgument, std::string(fn) + ": amount_fen must be > 0", callback, x_none);
    if (!g_api.Compliance || !g_api.ComplianceSubmitPayment)
        return unsupported_cb(fn, callback, x_none);
    CompliancePaymentRequest req{ (std::uint32_t)amount_fen };
    std::uint32_t r = g_api.ComplianceSubmitPayment(g_api.Compliance(), &req);
    if (r != ResultOk) {
        std::string msg;
        TapTapStatus st = map_result(r, false, msg);
        return answer(st, std::string(fn) + ": " + msg, callback, x_none);
    }
    callback.call(gmtt::ok_result());
    return TapTapStatus::Ok;
}

// ---- achievements
TapTapStatus taptap_achievement_unlock(std::string_view achievement_id)
{
    Lock lock(g_sdk);
    const char* fn = "taptap_achievement_unlock";
    if (not_init(fn))
        return TapTapStatus::NotInitialized;
    if (achievement_id.empty())
        return fail(TapTapStatus::InvalidArgument, std::string(fn) + ": achievement_id is empty");
    if (!g_api.Achievement || !g_api.AchievementUnlock)
        return unsupported(fn);
    std::string aid(achievement_id);
    std::int64_t id = new_request(Req::Achievement, GMFunction(), aid);
    AchievementUnlockRequest req{ aid.c_str() };
    std::uint32_t r = g_api.AchievementUnlock(g_api.Achievement(), id, &req);
    if (r != ResultOk) {
        g_pending.erase(id);
        return refused_status(r, false, fn);
    }
    return ok();
}

TapTapStatus taptap_achievement_increment(std::string_view achievement_id, std::int32_t steps)
{
    Lock lock(g_sdk);
    const char* fn = "taptap_achievement_increment";
    if (not_init(fn))
        return TapTapStatus::NotInitialized;
    if (achievement_id.empty() || steps <= 0)
        return fail(TapTapStatus::InvalidArgument, std::string(fn) + ": needs an achievement_id and steps > 0");
    if (!g_api.Achievement || !g_api.AchievementIncrement)
        return unsupported(fn);
    std::string aid(achievement_id);
    std::int64_t id = new_request(Req::Achievement, GMFunction(), aid);
    AchievementIncrementRequest req{ aid.c_str(), steps };
    std::uint32_t r = g_api.AchievementIncrement(g_api.Achievement(), id, &req);
    if (r != ResultOk) {
        g_pending.erase(id);
        return refused_status(r, false, fn);
    }
    return ok();
}

TapTapStatus taptap_achievement_show()
{
    Lock lock(g_sdk);
    const char* fn = "taptap_achievement_show";
    if (not_init(fn))
        return TapTapStatus::NotInitialized;
    if (!g_api.Achievement || !g_api.AchievementShow)
        return unsupported(fn);
    std::uint32_t r = g_api.AchievementShow(g_api.Achievement());
    if (r != ResultOk)
        return refused_status(r, false, fn);
    return ok();
}

TapTapStatus taptap_achievement_set_toast_enabled(bool) { return unsupported("taptap_achievement_set_toast_enabled"); }

// ---- leaderboards
TapTapStatus taptap_leaderboard_open(std::string_view leaderboard_id, TapTapCollection collection)
{
    Lock lock(g_sdk);
    const char* fn = "taptap_leaderboard_open";
    if (not_init(fn))
        return TapTapStatus::NotInitialized;
    if (!g_api.Leaderboard || !g_api.LeaderboardShow)
        return unsupported(fn);
    std::string lid(leaderboard_id);
    LeaderboardShowRequest req{ lid.empty() ? nullptr : lid.c_str(), collection_of(collection) };
    std::uint32_t r = g_api.LeaderboardShow(g_api.Leaderboard(), &req);
    if (r != ResultOk)
        return refused_status(r, false, fn);
    return ok();
}

TapTapStatus taptap_leaderboard_submit_score(std::string_view leaderboard_id, double score, const GMFunction& callback)
{
    Lock lock(g_sdk);
    const char* fn = "taptap_leaderboard_submit_score";
    if (not_init(fn))
        return answer(TapTapStatus::NotInitialized, gmtt::last_error(), callback, x_submit);
    if (leaderboard_id.empty())
        return answer(TapTapStatus::InvalidArgument, std::string(fn) + ": leaderboard_id is empty", callback, x_submit);
    if (!g_api.Leaderboard || !g_api.LeaderboardSubmit)
        return unsupported_cb(fn, callback, x_submit);
    std::string lid(leaderboard_id);
    std::int64_t id = new_request(Req::Submit, callback, lid);
    LeaderboardScoreItem item{ lid.c_str(), (std::int64_t)score };
    LeaderboardSubmitScoresRequest req{ 1, &item };
    std::uint32_t r = g_api.LeaderboardSubmit(g_api.Leaderboard(), id, &req);
    if (r != ResultOk)
        return refused(id, r, false, fn, callback, x_submit);
    return ok();
}

TapTapStatus taptap_leaderboard_load_scores(std::string_view leaderboard_id, TapTapCollection collection, std::string_view page,
                                            std::string_view period_token, const GMFunction& callback)
{
    Lock lock(g_sdk);
    const char* fn = "taptap_leaderboard_load_scores";
    if (not_init(fn))
        return answer(TapTapStatus::NotInitialized, gmtt::last_error(), callback, x_scores);
    if (leaderboard_id.empty())
        return answer(TapTapStatus::InvalidArgument, std::string(fn) + ": leaderboard_id is empty", callback, x_scores);
    if (!g_api.Leaderboard || !g_api.LeaderboardLoadScores)
        return unsupported_cb(fn, callback, x_scores);
    std::string lid(leaderboard_id), pg(page), pt(period_token);
    std::int64_t id = new_request(Req::LoadScores, callback, lid);
    LeaderboardLoadScoresRequest req{ lid.c_str(), collection_of(collection), pg.empty() ? nullptr : pg.c_str(),
                                      pt.empty() ? nullptr : pt.c_str() };
    std::uint32_t r = g_api.LeaderboardLoadScores(g_api.Leaderboard(), id, &req);
    if (r != ResultOk)
        return refused(id, r, false, fn, callback, x_scores);
    return ok();
}

TapTapStatus taptap_leaderboard_load_player_score(std::string_view leaderboard_id, TapTapCollection collection,
                                                  std::string_view period_token, const GMFunction& callback)
{
    Lock lock(g_sdk);
    const char* fn = "taptap_leaderboard_load_player_score";
    if (not_init(fn))
        return answer(TapTapStatus::NotInitialized, gmtt::last_error(), callback, x_player_score);
    if (leaderboard_id.empty())
        return answer(TapTapStatus::InvalidArgument, std::string(fn) + ": leaderboard_id is empty", callback, x_player_score);
    if (!g_api.Leaderboard || !g_api.LeaderboardLoadMy)
        return unsupported_cb(fn, callback, x_player_score);
    std::string lid(leaderboard_id), pt(period_token);
    std::int64_t id = new_request(Req::LoadMy, callback, lid);
    LeaderboardLoadMyScoresRequest req{ lid.c_str(), collection_of(collection), pt.empty() ? nullptr : pt.c_str() };
    std::uint32_t r = g_api.LeaderboardLoadMy(g_api.Leaderboard(), id, &req);
    if (r != ResultOk)
        return refused(id, r, false, fn, callback, x_player_score);
    return ok();
}

TapTapStatus taptap_leaderboard_load_centered_scores(std::string_view leaderboard_id, TapTapCollection collection, std::string_view,
                                                     std::int32_t max_count, const GMFunction& callback)
{
    Lock lock(g_sdk);
    const char* fn = "taptap_leaderboard_load_centered_scores";
    if (not_init(fn))
        return answer(TapTapStatus::NotInitialized, gmtt::last_error(), callback, x_centered);
    if (leaderboard_id.empty() || max_count < 1 || max_count > 25)
        return answer(TapTapStatus::InvalidArgument, std::string(fn) + ": needs a leaderboard_id and max_count 1-25", callback,
                      x_centered);
    if (!g_api.Leaderboard || !g_api.LeaderboardLoadCentered)
        return unsupported_cb(fn, callback, x_centered);
    std::string lid(leaderboard_id);
    std::int64_t id = new_request(Req::LoadCentered, callback, lid);
    LeaderboardLoadMyCenteredScoresRequest req{ lid.c_str(), collection_of(collection), (std::uint32_t)max_count };
    std::uint32_t r = g_api.LeaderboardLoadCentered(g_api.Leaderboard(), id, &req);
    if (r != ResultOk)
        return refused(id, r, false, fn, callback, x_centered);
    return ok();
}

TapTapStatus taptap_leaderboard_show_user_profile(std::string_view, std::string_view)
{
    return unsupported("taptap_leaderboard_show_user_profile");
}

// ---- cloud save
TapTapStatus taptap_cloudsave_list(const GMFunction& callback)
{
    Lock lock(g_sdk);
    const char* fn = "taptap_cloudsave_list";
    if (not_init(fn))
        return answer(TapTapStatus::NotInitialized, gmtt::last_error(), callback, x_saves);
    if (!g_api.CloudSave || !g_api.CloudSaveList)
        return unsupported_cb(fn, callback, x_saves);
    std::int64_t id = new_request(Req::SaveList, callback);
    std::uint32_t r = g_api.CloudSaveList(g_api.CloudSave(), id);
    if (r != ResultOk)
        return refused(id, r, true, fn, callback, x_saves);
    return ok();
}

TapTapStatus taptap_cloudsave_create(const TapTapArchiveMeta& meta, std::string_view data_path, std::string_view cover_path,
                                     const GMFunction& callback)
{
    Lock lock(g_sdk);
    const char* fn = "taptap_cloudsave_create";
    if (not_init(fn))
        return answer(TapTapStatus::NotInitialized, gmtt::last_error(), callback, x_archive);
    if (meta.name.empty() || data_path.empty())
        return answer(TapTapStatus::InvalidArgument, std::string(fn) + ": needs meta.name and data_path", callback, x_archive);
    if (!g_api.CloudSave || !g_api.CloudSaveCreate)
        return unsupported_cb(fn, callback, x_archive);
    std::string extra = meta.extra.value_or(std::string()), dp(data_path), cp(cover_path);
    std::int64_t id = new_request(Req::SaveCreate, callback);
    CloudSaveCreateRequest req{ meta.name.c_str(), meta.summary.c_str(), extra.c_str(), meta.playtime.value_or(0),
                                dp.c_str(), cp.empty() ? nullptr : cp.c_str() };
    std::uint32_t r = g_api.CloudSaveCreate(g_api.CloudSave(), id, &req);
    if (r != ResultOk)
        return refused(id, r, true, fn, callback, x_archive);
    return ok();
}

TapTapStatus taptap_cloudsave_update(std::string_view uuid, const TapTapArchiveMeta& meta, std::string_view data_path,
                                     std::string_view cover_path, const GMFunction& callback)
{
    Lock lock(g_sdk);
    const char* fn = "taptap_cloudsave_update";
    if (not_init(fn))
        return answer(TapTapStatus::NotInitialized, gmtt::last_error(), callback, x_archive);
    if (uuid.empty() || meta.name.empty() || data_path.empty())
        return answer(TapTapStatus::InvalidArgument, std::string(fn) + ": needs uuid, meta.name and data_path", callback, x_archive);
    if (!g_api.CloudSave || !g_api.CloudSaveUpdate)
        return unsupported_cb(fn, callback, x_archive);
    std::string u(uuid), extra = meta.extra.value_or(std::string()), dp(data_path), cp(cover_path);
    std::int64_t id = new_request(Req::SaveUpdate, callback);
    CloudSaveUpdateRequest req{ u.c_str(), meta.name.c_str(), meta.summary.c_str(), extra.c_str(), meta.playtime.value_or(0),
                                dp.c_str(), cp.empty() ? nullptr : cp.c_str() };
    std::uint32_t r = g_api.CloudSaveUpdate(g_api.CloudSave(), id, &req);
    if (r != ResultOk)
        return refused(id, r, true, fn, callback, x_archive);
    return ok();
}

TapTapStatus taptap_cloudsave_delete(std::string_view uuid, const GMFunction& callback)
{
    Lock lock(g_sdk);
    const char* fn = "taptap_cloudsave_delete";
    if (not_init(fn))
        return answer(TapTapStatus::NotInitialized, gmtt::last_error(), callback, x_uuid);
    if (uuid.empty())
        return answer(TapTapStatus::InvalidArgument, std::string(fn) + ": uuid is empty", callback, x_uuid);
    if (!g_api.CloudSave || !g_api.CloudSaveDelete)
        return unsupported_cb(fn, callback, x_uuid);
    std::string u(uuid);
    std::int64_t id = new_request(Req::SaveDelete, callback);
    std::uint32_t r = g_api.CloudSaveDelete(g_api.CloudSave(), id, u.c_str());
    if (r != ResultOk)
        return refused(id, r, true, fn, callback, x_uuid);
    return ok();
}

namespace
{
    TapTapStatus get_file(bool cover, const char* fn, std::string_view uuid, std::string_view file_id, std::string_view target_path,
                          const GMFunction& callback)
    {
        Lock lock(g_sdk);
        if (not_init(fn))
            return answer(TapTapStatus::NotInitialized, gmtt::last_error(), callback, x_file);
        if (uuid.empty() || file_id.empty() || target_path.empty())
            return answer(TapTapStatus::InvalidArgument, std::string(fn) + ": needs uuid, file_id and target_path", callback, x_file);
        SelfReqPtr_t call = cover ? g_api.CloudSaveGetCover : g_api.CloudSaveGetData;
        if (!g_api.CloudSave || !call)
            return unsupported_cb(fn, callback, x_file);
        std::string u(uuid), f(file_id);
        std::int64_t id = new_request(cover ? Req::SaveCover : Req::SaveData, callback, std::string(target_path));
        CloudSaveGetFileRequest req{ u.c_str(), f.c_str() };
        std::uint32_t r = call(g_api.CloudSave(), id, &req);
        if (r != ResultOk)
            return refused(id, r, true, fn, callback, x_file);
        return ok();
    }
}

TapTapStatus taptap_cloudsave_get_data(std::string_view uuid, std::string_view file_id, std::string_view target_path,
                                       const GMFunction& callback)
{
    return get_file(false, "taptap_cloudsave_get_data", uuid, file_id, target_path, callback);
}

TapTapStatus taptap_cloudsave_get_cover(std::string_view uuid, std::string_view file_id, std::string_view target_path,
                                        const GMFunction& callback)
{
    return get_file(true, "taptap_cloudsave_get_cover", uuid, file_id, target_path, callback);
}

// ---- license and DLC
TapTapStatus taptap_license_check(bool)
{
    Lock lock(g_sdk);
    if (not_init("taptap_license_check"))
        return TapTapStatus::NotInitialized;
    ownership_payload("game", std::string(), g_api.AppsIsOwned());
    return ok();
}

TapTapStatus taptap_dlc_query(std::string_view dlc_ids, const GMFunction& callback)
{
    Lock lock(g_sdk);
    const char* fn = "taptap_dlc_query";
    if (not_init(fn))
        return answer(TapTapStatus::NotInitialized, gmtt::last_error(), callback, x_dlcs);
    std::vector<std::string> ids = split_csv(dlc_ids, 21);
    if (ids.empty() || ids.size() > 20)
        return answer(TapTapStatus::InvalidArgument, std::string(fn) + ": give 1-20 comma-separated DLC ids", callback, x_dlcs);
    auto req = std::make_unique<DLCQueryDetailsRequest>();
    std::memset(req.get(), 0, sizeof(DLCQueryDetailsRequest));
    for (auto& s : ids) {
        if (s.size() >= (size_t)DlcIdMax)
            return answer(TapTapStatus::InvalidArgument, std::string(fn) + ": a DLC id is longer than 31 characters", callback, x_dlcs);
        std::memcpy(req->ids[req->id_count], s.c_str(), s.size() + 1);
        req->id_count++;
    }
    auto res = std::make_unique<DLCQueryDetailsResponse>();
    std::memset(res.get(), 0, sizeof(DLCQueryDetailsResponse));
    std::uint32_t r = g_api.DLCQueryDetails(req.get(), res.get());
    if (r != ResultOk) {
        std::string msg;
        TapTapStatus st = map_result(r, false, msg);
        return answer(st, std::string(fn) + ": " + msg, callback, x_dlcs);
    }
    ArrayStream a;
    for (std::int32_t i = 0; i < res->detail_count && i < DlcMaxIds; ++i) {
        const DLCDetails& d = res->details[i];
        StructStream s;
        s.add("dlc_id", fixed(d.id));
        s.add("owned", d.owned);
        s.add("name", fixed(d.name));
        s.add("original_price", (double)d.original_price);
        s.add("discounted_price", (double)d.discounted_price);
        a.push(s);
    }
    StructStream out = gmtt::ok_result();
    out.add("dlcs", a);
    callback.call(out);
    return TapTapStatus::Ok;
}

TapTapStatus taptap_dlc_purchase(std::string_view dlc_id, const GMFunction& callback)
{
    Lock lock(g_sdk);
    const char* fn = "taptap_dlc_purchase";
    if (not_init(fn))
        return answer(TapTapStatus::NotInitialized, gmtt::last_error(), callback, x_purchase);
    if (dlc_id.empty())
        return answer(TapTapStatus::InvalidArgument, std::string(fn) + ": dlc_id is empty", callback, x_purchase);
    std::string id(dlc_id);
    if (!g_api.DLCShowStore(id.c_str()))
        return answer(TapTapStatus::SdkError, std::string(fn) + ": TapTap PC could not open the DLC's store page", callback, x_purchase);
    // The purchase itself arrives later in the license listener (DLCPlayableStatusChanged)
    StructStream out = gmtt::ok_result();
    out.add("dlc_id", id);
    out.add("purchased", false);
    callback.call(out);
    return TapTapStatus::Ok;
}

// ---- not in TapSDK PC
TapTapStatus taptap_moment_open(std::string_view) { return unsupported("taptap_moment_open"); }
TapTapStatus taptap_moment_close() { return unsupported("taptap_moment_close"); }
TapTapStatus taptap_moment_fetch_notification() { return unsupported("taptap_moment_fetch_notification"); }
TapTapStatus taptap_moment_publish(std::string_view, std::string_view) { return unsupported("taptap_moment_publish"); }
TapTapStatus taptap_event_log(std::string_view, std::string_view) { return unsupported("taptap_event_log"); }
TapTapStatus taptap_event_set_user(std::string_view, std::string_view) { return unsupported("taptap_event_set_user"); }
TapTapStatus taptap_event_clear_user() { return unsupported("taptap_event_clear_user"); }
TapTapStatus taptap_event_add_common(std::string_view) { return unsupported("taptap_event_add_common"); }
TapTapStatus taptap_update_check_force() { return unsupported("taptap_update_check_force"); }
TapTapStatus taptap_update_open() { return unsupported("taptap_update_open"); }
TapTapStatus taptap_review_open() { return unsupported("taptap_review_open"); }

#else
// =====================================================================================================================
// macOS / Linux: no TapTap SDK
// =====================================================================================================================
namespace
{
    gmtt::Listeners g_listeners;
}

bool taptap_is_supported() { return false; }
std::string taptap_get_backend() { return "none"; }

TapTapStatus taptap_init(const TapTapConfig&, const GMFunction& callback) { return unsupported_cb("taptap_init", callback, x_init); }
bool taptap_is_initialized() { return false; }
void taptap_shutdown() { g_listeners.clear(); }

TapTapStatus taptap_login(std::string_view, const GMFunction& callback) { return unsupported_cb("taptap_login", callback, x_login); }
TapTapStatus taptap_get_current_account(const GMFunction& callback)
{
    return unsupported_cb("taptap_get_current_account", callback, x_account);
}
TapTapStatus taptap_logout() { return unsupported("taptap_logout"); }

TapTapStatus taptap_compliance_startup(std::string_view) { return unsupported("taptap_compliance_startup"); }
TapTapStatus taptap_compliance_exit() { return unsupported("taptap_compliance_exit"); }
std::int32_t taptap_compliance_get_age_range() { return -1; }
std::int32_t taptap_compliance_get_remaining_time() { return -1; }
TapTapStatus taptap_compliance_check_payment_limit(std::int32_t, const GMFunction& callback)
{
    return unsupported_cb("taptap_compliance_check_payment_limit", callback, x_payment);
}
TapTapStatus taptap_compliance_submit_payment(std::int32_t, const GMFunction& callback)
{
    return unsupported_cb("taptap_compliance_submit_payment", callback, x_none);
}

TapTapStatus taptap_achievement_unlock(std::string_view) { return unsupported("taptap_achievement_unlock"); }
TapTapStatus taptap_achievement_increment(std::string_view, std::int32_t) { return unsupported("taptap_achievement_increment"); }
TapTapStatus taptap_achievement_show() { return unsupported("taptap_achievement_show"); }
TapTapStatus taptap_achievement_set_toast_enabled(bool) { return unsupported("taptap_achievement_set_toast_enabled"); }

TapTapStatus taptap_leaderboard_open(std::string_view, TapTapCollection) { return unsupported("taptap_leaderboard_open"); }
TapTapStatus taptap_leaderboard_submit_score(std::string_view, double, const GMFunction& callback)
{
    return unsupported_cb("taptap_leaderboard_submit_score", callback, x_submit);
}
TapTapStatus taptap_leaderboard_load_scores(std::string_view, TapTapCollection, std::string_view, std::string_view,
                                            const GMFunction& callback)
{
    return unsupported_cb("taptap_leaderboard_load_scores", callback, x_scores);
}
TapTapStatus taptap_leaderboard_load_player_score(std::string_view, TapTapCollection, std::string_view, const GMFunction& callback)
{
    return unsupported_cb("taptap_leaderboard_load_player_score", callback, x_player_score);
}
TapTapStatus taptap_leaderboard_load_centered_scores(std::string_view, TapTapCollection, std::string_view, std::int32_t,
                                                     const GMFunction& callback)
{
    return unsupported_cb("taptap_leaderboard_load_centered_scores", callback, x_centered);
}
TapTapStatus taptap_leaderboard_show_user_profile(std::string_view, std::string_view)
{
    return unsupported("taptap_leaderboard_show_user_profile");
}

TapTapStatus taptap_cloudsave_list(const GMFunction& callback) { return unsupported_cb("taptap_cloudsave_list", callback, x_saves); }
TapTapStatus taptap_cloudsave_create(const TapTapArchiveMeta&, std::string_view, std::string_view, const GMFunction& callback)
{
    return unsupported_cb("taptap_cloudsave_create", callback, x_archive);
}
TapTapStatus taptap_cloudsave_update(std::string_view, const TapTapArchiveMeta&, std::string_view, std::string_view,
                                     const GMFunction& callback)
{
    return unsupported_cb("taptap_cloudsave_update", callback, x_archive);
}
TapTapStatus taptap_cloudsave_delete(std::string_view, const GMFunction& callback)
{
    return unsupported_cb("taptap_cloudsave_delete", callback, x_uuid);
}
TapTapStatus taptap_cloudsave_get_data(std::string_view, std::string_view, std::string_view, const GMFunction& callback)
{
    return unsupported_cb("taptap_cloudsave_get_data", callback, x_file);
}
TapTapStatus taptap_cloudsave_get_cover(std::string_view, std::string_view, std::string_view, const GMFunction& callback)
{
    return unsupported_cb("taptap_cloudsave_get_cover", callback, x_file);
}

TapTapStatus taptap_license_check(bool) { return unsupported("taptap_license_check"); }
TapTapStatus taptap_dlc_query(std::string_view, const GMFunction& callback) { return unsupported_cb("taptap_dlc_query", callback, x_dlcs); }
TapTapStatus taptap_dlc_purchase(std::string_view, const GMFunction& callback)
{
    return unsupported_cb("taptap_dlc_purchase", callback, x_purchase);
}

TapTapStatus taptap_moment_open(std::string_view) { return unsupported("taptap_moment_open"); }
TapTapStatus taptap_moment_close() { return unsupported("taptap_moment_close"); }
TapTapStatus taptap_moment_fetch_notification() { return unsupported("taptap_moment_fetch_notification"); }
TapTapStatus taptap_moment_publish(std::string_view, std::string_view) { return unsupported("taptap_moment_publish"); }
TapTapStatus taptap_event_log(std::string_view, std::string_view) { return unsupported("taptap_event_log"); }
TapTapStatus taptap_event_set_user(std::string_view, std::string_view) { return unsupported("taptap_event_set_user"); }
TapTapStatus taptap_event_clear_user() { return unsupported("taptap_event_clear_user"); }
TapTapStatus taptap_event_add_common(std::string_view) { return unsupported("taptap_event_add_common"); }
TapTapStatus taptap_update_check_force() { return unsupported("taptap_update_check_force"); }
TapTapStatus taptap_update_open() { return unsupported("taptap_update_open"); }
TapTapStatus taptap_review_open() { return unsupported("taptap_review_open"); }
#endif

// =====================================================================================================================
// Shared by every desktop platform
// =====================================================================================================================
std::string taptap_get_version() { return std::string("GMTapTap " GMTAPTAP_VERSION " (") + kPlatform + ")"; }
std::string taptap_get_last_error() { return gmtt::last_error(); }

TapTapStatus taptap_set_system_listener(const GMFunction& callback)
{
    g_listeners.set((int)TapTapListener::System, callback);
    return ok();
}

TapTapStatus taptap_remove_listener(TapTapListener listener)
{
    if (!valid_listener(listener))
        return fail(TapTapStatus::InvalidArgument, "taptap_remove_listener: unknown TapTapListener");
    g_listeners.remove((int)listener);
    return ok();
}

TapTapStatus taptap_compliance_set_listener(const GMFunction& callback)
{
    g_listeners.set((int)TapTapListener::Compliance, callback);
    return ok();
}
TapTapStatus taptap_achievement_set_listener(const GMFunction& callback)
{
    g_listeners.set((int)TapTapListener::Achievement, callback);
    return ok();
}
TapTapStatus taptap_leaderboard_set_listener(const GMFunction& callback)
{
    g_listeners.set((int)TapTapListener::Leaderboard, callback);
    return ok();
}
TapTapStatus taptap_cloudsave_set_listener(const GMFunction& callback)
{
    g_listeners.set((int)TapTapListener::CloudSave, callback);
    return ok();
}
TapTapStatus taptap_license_set_listener(const GMFunction& callback)
{
    g_listeners.set((int)TapTapListener::Ownership, callback);
    return ok();
}
TapTapStatus taptap_moment_set_listener(const GMFunction& callback)
{
    g_listeners.set((int)TapTapListener::Moment, callback);
    return ok();
}
