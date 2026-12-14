// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class TapTapStatus : std::int32_t
    {
        Ok = 0,
        NotInitialized = -1,
        NotSupported = -2,
        InvalidArgument = -3,
        AlreadyInitialized = -4,
        NoActivity = -5,
        Busy = -6,
        NotLoggedIn = -7,
        Cancelled = -8,
        RestartRequired = -9,
        PlatformNotFound = -10,
        SdkError = -100
    };

    enum class TapTapRegion : std::int32_t
    {
        CN = 0,
        Global = 1
    };

    enum class TapTapLanguage : std::int32_t
    {
        Auto = 0,
        ZhHans = 1,
        En = 2,
        ZhHant = 3,
        Ja = 4,
        Ko = 5,
        Th = 6,
        Id = 7,
        De = 8,
        Es = 9,
        Fr = 10,
        Pt = 11,
        Ru = 12,
        Tr = 13,
        Vi = 14
    };

    enum class TapTapCollection : std::int32_t
    {
        Public = 0,
        Friends = 1
    };

    enum class TapTapListener : std::int32_t
    {
        System = 0,
        Compliance = 1,
        Achievement = 2,
        Leaderboard = 3,
        CloudSave = 4,
        Ownership = 5,
        Moment = 6
    };

    enum class TapTapComplianceCode : std::int32_t
    {
        LoginSuccess = 500,
        Exited = 1000,
        SwitchAccount = 1001,
        PeriodRestrict = 1030,
        DurationLimit = 1050,
        AgeLimit = 1100,
        InvalidClientOrNetworkError = 1200,
        RealNameStop = 9002,
        Action = 8002
    };

    enum class TapTapComplianceAction : std::int32_t
    {
        None = 0,
        Toast = 1,
        Alert = 2,
        Exit = 3
    };

    enum class TapTapSystemState : std::int32_t
    {
        Unknown = 0,
        PlatformOnline = 1,
        PlatformOffline = 2,
        PlatformShutdown = 3,
        DuplicateSession = 4
    };

}


namespace gm_structs
{
    struct TapTapConfig;
    struct TapTapArchiveMeta;

    struct TapTapConfig
    {
        std::string client_id;
        std::string client_token;
        std::int32_t region;
        std::optional<bool> enable_log;
        std::optional<bool> portrait;
        std::optional<std::int32_t> preferred_language;
        std::optional<std::string> game_version;
        std::optional<std::string> channel;
        std::optional<bool> enable_event;
        std::optional<bool> compliance_show_switch_account;
        std::optional<bool> compliance_use_age_range;
        std::optional<bool> achievement_toast;
        std::optional<std::string> pc_public_key;
        std::optional<bool> pc_restart_if_necessary;
    };

    struct TapTapArchiveMeta
    {
        std::string name;
        std::string summary;
        std::optional<std::string> extra;
        std::optional<std::int32_t> playtime;
    };

}

namespace gm::wire::codec
{
    template<>
    inline void writeValue<gm_structs::TapTapConfig>(gm::byteio::IByteWriter& _buf, const gm_structs::TapTapConfig& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.client_id);
        gm::wire::codec::writeValue(_buf, obj.client_token);
        gm::wire::codec::writeValue(_buf, obj.region);
        gm::wire::codec::writeValue(_buf, obj.enable_log);
        gm::wire::codec::writeValue(_buf, obj.portrait);
        gm::wire::codec::writeValue(_buf, obj.preferred_language);
        gm::wire::codec::writeValue(_buf, obj.game_version);
        gm::wire::codec::writeValue(_buf, obj.channel);
        gm::wire::codec::writeValue(_buf, obj.enable_event);
        gm::wire::codec::writeValue(_buf, obj.compliance_show_switch_account);
        gm::wire::codec::writeValue(_buf, obj.compliance_use_age_range);
        gm::wire::codec::writeValue(_buf, obj.achievement_toast);
        gm::wire::codec::writeValue(_buf, obj.pc_public_key);
        gm::wire::codec::writeValue(_buf, obj.pc_restart_if_necessary);
    }

    template<>
    inline gm_structs::TapTapConfig readValue<gm_structs::TapTapConfig>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::TapTapConfig obj;
        obj.client_id = gm::wire::codec::readValue<std::string>(_buf);
        obj.client_token = gm::wire::codec::readValue<std::string>(_buf);
        obj.region = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.enable_log = gm::wire::codec::readOptional<bool>(_buf);
        obj.portrait = gm::wire::codec::readOptional<bool>(_buf);
        obj.preferred_language = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.game_version = gm::wire::codec::readOptional<std::string>(_buf);
        obj.channel = gm::wire::codec::readOptional<std::string>(_buf);
        obj.enable_event = gm::wire::codec::readOptional<bool>(_buf);
        obj.compliance_show_switch_account = gm::wire::codec::readOptional<bool>(_buf);
        obj.compliance_use_age_range = gm::wire::codec::readOptional<bool>(_buf);
        obj.achievement_toast = gm::wire::codec::readOptional<bool>(_buf);
        obj.pc_public_key = gm::wire::codec::readOptional<std::string>(_buf);
        obj.pc_restart_if_necessary = gm::wire::codec::readOptional<bool>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::TapTapArchiveMeta>(gm::byteio::IByteWriter& _buf, const gm_structs::TapTapArchiveMeta& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.name);
        gm::wire::codec::writeValue(_buf, obj.summary);
        gm::wire::codec::writeValue(_buf, obj.extra);
        gm::wire::codec::writeValue(_buf, obj.playtime);
    }

    template<>
    inline gm_structs::TapTapArchiveMeta readValue<gm_structs::TapTapArchiveMeta>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::TapTapArchiveMeta obj;
        obj.name = gm::wire::codec::readValue<std::string>(_buf);
        obj.summary = gm::wire::codec::readValue<std::string>(_buf);
        obj.extra = gm::wire::codec::readOptional<std::string>(_buf);
        obj.playtime = gm::wire::codec::readOptional<std::int32_t>(_buf);
        return obj;
    }

}

namespace gm::wire::details
{
    template<>
    struct gm_struct_traits<gm_structs::TapTapConfig>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 0;
    };

    template<>
    struct gm_struct_traits<gm_structs::TapTapArchiveMeta>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 1;
    };

}

bool taptap_is_supported();
std::string taptap_get_version();
std::string taptap_get_backend();
std::string taptap_get_last_error();
gm_enums::TapTapStatus taptap_init(const gm_structs::TapTapConfig& config, const gm::wire::GMFunction& callback);
bool taptap_is_initialized();
void taptap_shutdown();
gm_enums::TapTapStatus taptap_set_system_listener(const gm::wire::GMFunction& callback);
gm_enums::TapTapStatus taptap_remove_listener(gm_enums::TapTapListener listener);
gm_enums::TapTapStatus taptap_login(std::string_view scopes, const gm::wire::GMFunction& callback);
gm_enums::TapTapStatus taptap_get_current_account(const gm::wire::GMFunction& callback);
gm_enums::TapTapStatus taptap_logout();
gm_enums::TapTapStatus taptap_compliance_set_listener(const gm::wire::GMFunction& callback);
gm_enums::TapTapStatus taptap_compliance_startup(std::string_view user_identifier);
gm_enums::TapTapStatus taptap_compliance_exit();
std::int32_t taptap_compliance_get_age_range();
std::int32_t taptap_compliance_get_remaining_time();
gm_enums::TapTapStatus taptap_compliance_check_payment_limit(std::int32_t amount_fen, const gm::wire::GMFunction& callback);
gm_enums::TapTapStatus taptap_compliance_submit_payment(std::int32_t amount_fen, const gm::wire::GMFunction& callback);
gm_enums::TapTapStatus taptap_achievement_set_listener(const gm::wire::GMFunction& callback);
gm_enums::TapTapStatus taptap_achievement_unlock(std::string_view achievement_id);
gm_enums::TapTapStatus taptap_achievement_increment(std::string_view achievement_id, std::int32_t steps);
gm_enums::TapTapStatus taptap_achievement_show();
gm_enums::TapTapStatus taptap_achievement_set_toast_enabled(bool enabled);
gm_enums::TapTapStatus taptap_leaderboard_set_listener(const gm::wire::GMFunction& callback);
gm_enums::TapTapStatus taptap_leaderboard_open(std::string_view leaderboard_id, gm_enums::TapTapCollection collection);
gm_enums::TapTapStatus taptap_leaderboard_submit_score(std::string_view leaderboard_id, double score, const gm::wire::GMFunction& callback);
gm_enums::TapTapStatus taptap_leaderboard_load_scores(std::string_view leaderboard_id, gm_enums::TapTapCollection collection, std::string_view page, std::string_view period_token, const gm::wire::GMFunction& callback);
gm_enums::TapTapStatus taptap_leaderboard_load_player_score(std::string_view leaderboard_id, gm_enums::TapTapCollection collection, std::string_view period_token, const gm::wire::GMFunction& callback);
gm_enums::TapTapStatus taptap_leaderboard_load_centered_scores(std::string_view leaderboard_id, gm_enums::TapTapCollection collection, std::string_view period_token, std::int32_t max_count, const gm::wire::GMFunction& callback);
gm_enums::TapTapStatus taptap_leaderboard_show_user_profile(std::string_view open_id, std::string_view union_id);
gm_enums::TapTapStatus taptap_cloudsave_set_listener(const gm::wire::GMFunction& callback);
gm_enums::TapTapStatus taptap_cloudsave_list(const gm::wire::GMFunction& callback);
gm_enums::TapTapStatus taptap_cloudsave_create(const gm_structs::TapTapArchiveMeta& meta, std::string_view data_path, std::string_view cover_path, const gm::wire::GMFunction& callback);
gm_enums::TapTapStatus taptap_cloudsave_update(std::string_view uuid, const gm_structs::TapTapArchiveMeta& meta, std::string_view data_path, std::string_view cover_path, const gm::wire::GMFunction& callback);
gm_enums::TapTapStatus taptap_cloudsave_delete(std::string_view uuid, const gm::wire::GMFunction& callback);
gm_enums::TapTapStatus taptap_cloudsave_get_data(std::string_view uuid, std::string_view file_id, std::string_view target_path, const gm::wire::GMFunction& callback);
gm_enums::TapTapStatus taptap_cloudsave_get_cover(std::string_view uuid, std::string_view file_id, std::string_view target_path, const gm::wire::GMFunction& callback);
gm_enums::TapTapStatus taptap_license_set_listener(const gm::wire::GMFunction& callback);
gm_enums::TapTapStatus taptap_license_check(bool force);
gm_enums::TapTapStatus taptap_dlc_query(std::string_view dlc_ids, const gm::wire::GMFunction& callback);
gm_enums::TapTapStatus taptap_dlc_purchase(std::string_view dlc_id, const gm::wire::GMFunction& callback);
gm_enums::TapTapStatus taptap_moment_set_listener(const gm::wire::GMFunction& callback);
gm_enums::TapTapStatus taptap_moment_open(std::string_view scene_id);
gm_enums::TapTapStatus taptap_moment_close();
gm_enums::TapTapStatus taptap_moment_fetch_notification();
gm_enums::TapTapStatus taptap_moment_publish(std::string_view content, std::string_view image_path);
gm_enums::TapTapStatus taptap_event_log(std::string_view name, std::string_view properties_json);
gm_enums::TapTapStatus taptap_event_set_user(std::string_view user_id, std::string_view properties_json);
gm_enums::TapTapStatus taptap_event_clear_user();
gm_enums::TapTapStatus taptap_event_add_common(std::string_view properties_json);
gm_enums::TapTapStatus taptap_update_check_force();
gm_enums::TapTapStatus taptap_update_open();
gm_enums::TapTapStatus taptap_review_open();
