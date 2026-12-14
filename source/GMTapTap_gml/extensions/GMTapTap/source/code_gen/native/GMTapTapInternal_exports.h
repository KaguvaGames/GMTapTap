// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include "core/GMExtUtils.h"

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMTapTap_invocation_handler(char* __ret_buffer, double __ret_buffer_length);

GMEXPORT double __EXT_NATIVE__taptap_is_supported();
GMEXPORT char* __EXT_NATIVE__taptap_get_version();
GMEXPORT char* __EXT_NATIVE__taptap_get_backend();
GMEXPORT char* __EXT_NATIVE__taptap_get_last_error();
GMEXPORT double __EXT_NATIVE__taptap_init(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__taptap_is_initialized();
GMEXPORT double __EXT_NATIVE__taptap_shutdown();
GMEXPORT double __EXT_NATIVE__taptap_set_system_listener(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__taptap_remove_listener(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__taptap_login(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__taptap_get_current_account(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__taptap_logout(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__taptap_compliance_set_listener(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__taptap_compliance_startup(char* user_identifier, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__taptap_compliance_exit(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__taptap_compliance_get_age_range();
GMEXPORT double __EXT_NATIVE__taptap_compliance_get_remaining_time();
GMEXPORT double __EXT_NATIVE__taptap_compliance_check_payment_limit(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__taptap_compliance_submit_payment(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__taptap_achievement_set_listener(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__taptap_achievement_unlock(char* achievement_id, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__taptap_achievement_increment(char* achievement_id, double steps, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__taptap_achievement_show(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__taptap_achievement_set_toast_enabled(double enabled, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__taptap_leaderboard_set_listener(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__taptap_leaderboard_open(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__taptap_leaderboard_submit_score(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__taptap_leaderboard_load_scores(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__taptap_leaderboard_load_player_score(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__taptap_leaderboard_load_centered_scores(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__taptap_leaderboard_show_user_profile(char* open_id, char* union_id, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__taptap_cloudsave_set_listener(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__taptap_cloudsave_list(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__taptap_cloudsave_create(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__taptap_cloudsave_update(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__taptap_cloudsave_delete(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__taptap_cloudsave_get_data(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__taptap_cloudsave_get_cover(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__taptap_license_set_listener(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__taptap_license_check(double force, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__taptap_dlc_query(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__taptap_dlc_purchase(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__taptap_moment_set_listener(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__taptap_moment_open(char* scene_id, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__taptap_moment_close(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__taptap_moment_fetch_notification(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__taptap_moment_publish(char* content, char* image_path, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__taptap_event_log(char* name, char* properties_json, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__taptap_event_set_user(char* user_id, char* properties_json, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__taptap_event_clear_user(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__taptap_event_add_common(char* properties_json, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__taptap_update_check_force(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__taptap_update_open(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__taptap_review_open(char* __ret_buffer, double __ret_buffer_length);

