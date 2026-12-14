// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName};
import ${YYAndroidPackageName}.GMExtWire.GMFunction;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.enums.*;
import ${YYAndroidPackageName}.records.*;

import java.util.Optional;

public interface GMTapTapInterface {
    public boolean taptap_is_supported();
    public String taptap_get_version();
    public String taptap_get_backend();
    public String taptap_get_last_error();
    public TapTapStatus taptap_init(TapTapConfig config, GMFunction callback);
    public boolean taptap_is_initialized();
    public void taptap_shutdown();
    public TapTapStatus taptap_set_system_listener(GMFunction callback);
    public TapTapStatus taptap_remove_listener(TapTapListener listener);
    public TapTapStatus taptap_login(String scopes, GMFunction callback);
    public TapTapStatus taptap_get_current_account(GMFunction callback);
    public TapTapStatus taptap_logout();
    public TapTapStatus taptap_compliance_set_listener(GMFunction callback);
    public TapTapStatus taptap_compliance_startup(String user_identifier);
    public TapTapStatus taptap_compliance_exit();
    public int taptap_compliance_get_age_range();
    public int taptap_compliance_get_remaining_time();
    public TapTapStatus taptap_compliance_check_payment_limit(int amount_fen, GMFunction callback);
    public TapTapStatus taptap_compliance_submit_payment(int amount_fen, GMFunction callback);
    public TapTapStatus taptap_achievement_set_listener(GMFunction callback);
    public TapTapStatus taptap_achievement_unlock(String achievement_id);
    public TapTapStatus taptap_achievement_increment(String achievement_id, int steps);
    public TapTapStatus taptap_achievement_show();
    public TapTapStatus taptap_achievement_set_toast_enabled(boolean enabled);
    public TapTapStatus taptap_leaderboard_set_listener(GMFunction callback);
    public TapTapStatus taptap_leaderboard_open(String leaderboard_id, TapTapCollection collection);
    public TapTapStatus taptap_leaderboard_submit_score(String leaderboard_id, double score, GMFunction callback);
    public TapTapStatus taptap_leaderboard_load_scores(String leaderboard_id, TapTapCollection collection, String page, String period_token, GMFunction callback);
    public TapTapStatus taptap_leaderboard_load_player_score(String leaderboard_id, TapTapCollection collection, String period_token, GMFunction callback);
    public TapTapStatus taptap_leaderboard_load_centered_scores(String leaderboard_id, TapTapCollection collection, String period_token, int max_count, GMFunction callback);
    public TapTapStatus taptap_leaderboard_show_user_profile(String open_id, String union_id);
    public TapTapStatus taptap_cloudsave_set_listener(GMFunction callback);
    public TapTapStatus taptap_cloudsave_list(GMFunction callback);
    public TapTapStatus taptap_cloudsave_create(TapTapArchiveMeta meta, String data_path, String cover_path, GMFunction callback);
    public TapTapStatus taptap_cloudsave_update(String uuid, TapTapArchiveMeta meta, String data_path, String cover_path, GMFunction callback);
    public TapTapStatus taptap_cloudsave_delete(String uuid, GMFunction callback);
    public TapTapStatus taptap_cloudsave_get_data(String uuid, String file_id, String target_path, GMFunction callback);
    public TapTapStatus taptap_cloudsave_get_cover(String uuid, String file_id, String target_path, GMFunction callback);
    public TapTapStatus taptap_license_set_listener(GMFunction callback);
    public TapTapStatus taptap_license_check(boolean force);
    public TapTapStatus taptap_dlc_query(String dlc_ids, GMFunction callback);
    public TapTapStatus taptap_dlc_purchase(String dlc_id, GMFunction callback);
    public TapTapStatus taptap_moment_set_listener(GMFunction callback);
    public TapTapStatus taptap_moment_open(String scene_id);
    public TapTapStatus taptap_moment_close();
    public TapTapStatus taptap_moment_fetch_notification();
    public TapTapStatus taptap_moment_publish(String content, String image_path);
    public TapTapStatus taptap_event_log(String name, String properties_json);
    public TapTapStatus taptap_event_set_user(String user_id, String properties_json);
    public TapTapStatus taptap_event_clear_user();
    public TapTapStatus taptap_event_add_common(String properties_json);
    public TapTapStatus taptap_update_check_force();
    public TapTapStatus taptap_update_open();
    public TapTapStatus taptap_review_open();
}