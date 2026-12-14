/**
 * @function_partial taptap_is_supported
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial taptap_get_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial taptap_get_backend
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial taptap_get_last_error
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial taptap_init
 * @param {Struct.TapTapConfig} config
 * @param {Function} callback
 * @returns {Enum.TapTapStatus}
 * @function_end
 */

/**
 * @function_partial taptap_is_initialized
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial taptap_shutdown
 * @function_end
 */

/**
 * @function_partial taptap_set_system_listener
 * @param {Function} callback
 * @returns {Enum.TapTapStatus}
 * @function_end
 */

/**
 * @function_partial taptap_remove_listener
 * @param {Enum.TapTapListener} listener
 * @returns {Enum.TapTapStatus}
 * @function_end
 */

/**
 * @function_partial taptap_login
 * @param {String} scopes
 * @param {Function} callback
 * @returns {Enum.TapTapStatus}
 * @function_end
 */

/**
 * @function_partial taptap_get_current_account
 * @param {Function} callback
 * @returns {Enum.TapTapStatus}
 * @function_end
 */

/**
 * @function_partial taptap_logout
 * @returns {Enum.TapTapStatus}
 * @function_end
 */

/**
 * @function_partial taptap_compliance_set_listener
 * @param {Function} callback
 * @returns {Enum.TapTapStatus}
 * @function_end
 */

/**
 * @function_partial taptap_compliance_startup
 * @param {String} user_identifier
 * @returns {Enum.TapTapStatus}
 * @function_end
 */

/**
 * @function_partial taptap_compliance_exit
 * @returns {Enum.TapTapStatus}
 * @function_end
 */

/**
 * @function_partial taptap_compliance_get_age_range
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial taptap_compliance_get_remaining_time
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial taptap_compliance_check_payment_limit
 * @param {Real} amount_fen
 * @param {Function} callback
 * @returns {Enum.TapTapStatus}
 * @function_end
 */

/**
 * @function_partial taptap_compliance_submit_payment
 * @param {Real} amount_fen
 * @param {Function} callback
 * @returns {Enum.TapTapStatus}
 * @function_end
 */

/**
 * @function_partial taptap_achievement_set_listener
 * @param {Function} callback
 * @returns {Enum.TapTapStatus}
 * @function_end
 */

/**
 * @function_partial taptap_achievement_unlock
 * @param {String} achievement_id
 * @returns {Enum.TapTapStatus}
 * @function_end
 */

/**
 * @function_partial taptap_achievement_increment
 * @param {String} achievement_id
 * @param {Real} steps
 * @returns {Enum.TapTapStatus}
 * @function_end
 */

/**
 * @function_partial taptap_achievement_show
 * @returns {Enum.TapTapStatus}
 * @function_end
 */

/**
 * @function_partial taptap_achievement_set_toast_enabled
 * @param {Bool} enabled
 * @returns {Enum.TapTapStatus}
 * @function_end
 */

/**
 * @function_partial taptap_leaderboard_set_listener
 * @param {Function} callback
 * @returns {Enum.TapTapStatus}
 * @function_end
 */

/**
 * @function_partial taptap_leaderboard_open
 * @param {String} leaderboard_id
 * @param {Enum.TapTapCollection} collection
 * @returns {Enum.TapTapStatus}
 * @function_end
 */

/**
 * @function_partial taptap_leaderboard_submit_score
 * @param {String} leaderboard_id
 * @param {Real} score
 * @param {Function} callback
 * @returns {Enum.TapTapStatus}
 * @function_end
 */

/**
 * @function_partial taptap_leaderboard_load_scores
 * @param {String} leaderboard_id
 * @param {Enum.TapTapCollection} collection
 * @param {String} page
 * @param {String} period_token
 * @param {Function} callback
 * @returns {Enum.TapTapStatus}
 * @function_end
 */

/**
 * @function_partial taptap_leaderboard_load_player_score
 * @param {String} leaderboard_id
 * @param {Enum.TapTapCollection} collection
 * @param {String} period_token
 * @param {Function} callback
 * @returns {Enum.TapTapStatus}
 * @function_end
 */

/**
 * @function_partial taptap_leaderboard_load_centered_scores
 * @param {String} leaderboard_id
 * @param {Enum.TapTapCollection} collection
 * @param {String} period_token
 * @param {Real} max_count
 * @param {Function} callback
 * @returns {Enum.TapTapStatus}
 * @function_end
 */

/**
 * @function_partial taptap_leaderboard_show_user_profile
 * @param {String} open_id
 * @param {String} union_id
 * @returns {Enum.TapTapStatus}
 * @function_end
 */

/**
 * @function_partial taptap_cloudsave_set_listener
 * @param {Function} callback
 * @returns {Enum.TapTapStatus}
 * @function_end
 */

/**
 * @function_partial taptap_cloudsave_list
 * @param {Function} callback
 * @returns {Enum.TapTapStatus}
 * @function_end
 */

/**
 * @function_partial taptap_cloudsave_create
 * @param {Struct.TapTapArchiveMeta} meta
 * @param {String} data_path
 * @param {String} cover_path
 * @param {Function} callback
 * @returns {Enum.TapTapStatus}
 * @function_end
 */

/**
 * @function_partial taptap_cloudsave_update
 * @param {String} uuid
 * @param {Struct.TapTapArchiveMeta} meta
 * @param {String} data_path
 * @param {String} cover_path
 * @param {Function} callback
 * @returns {Enum.TapTapStatus}
 * @function_end
 */

/**
 * @function_partial taptap_cloudsave_delete
 * @param {String} uuid
 * @param {Function} callback
 * @returns {Enum.TapTapStatus}
 * @function_end
 */

/**
 * @function_partial taptap_cloudsave_get_data
 * @param {String} uuid
 * @param {String} file_id
 * @param {String} target_path
 * @param {Function} callback
 * @returns {Enum.TapTapStatus}
 * @function_end
 */

/**
 * @function_partial taptap_cloudsave_get_cover
 * @param {String} uuid
 * @param {String} file_id
 * @param {String} target_path
 * @param {Function} callback
 * @returns {Enum.TapTapStatus}
 * @function_end
 */

/**
 * @function_partial taptap_license_set_listener
 * @param {Function} callback
 * @returns {Enum.TapTapStatus}
 * @function_end
 */

/**
 * @function_partial taptap_license_check
 * @param {Bool} force
 * @returns {Enum.TapTapStatus}
 * @function_end
 */

/**
 * @function_partial taptap_dlc_query
 * @param {String} dlc_ids
 * @param {Function} callback
 * @returns {Enum.TapTapStatus}
 * @function_end
 */

/**
 * @function_partial taptap_dlc_purchase
 * @param {String} dlc_id
 * @param {Function} callback
 * @returns {Enum.TapTapStatus}
 * @function_end
 */

/**
 * @function_partial taptap_moment_set_listener
 * @param {Function} callback
 * @returns {Enum.TapTapStatus}
 * @function_end
 */

/**
 * @function_partial taptap_moment_open
 * @param {String} scene_id
 * @returns {Enum.TapTapStatus}
 * @function_end
 */

/**
 * @function_partial taptap_moment_close
 * @returns {Enum.TapTapStatus}
 * @function_end
 */

/**
 * @function_partial taptap_moment_fetch_notification
 * @returns {Enum.TapTapStatus}
 * @function_end
 */

/**
 * @function_partial taptap_moment_publish
 * @param {String} content
 * @param {String} image_path
 * @returns {Enum.TapTapStatus}
 * @function_end
 */

/**
 * @function_partial taptap_event_log
 * @param {String} name
 * @param {String} properties_json
 * @returns {Enum.TapTapStatus}
 * @function_end
 */

/**
 * @function_partial taptap_event_set_user
 * @param {String} user_id
 * @param {String} properties_json
 * @returns {Enum.TapTapStatus}
 * @function_end
 */

/**
 * @function_partial taptap_event_clear_user
 * @returns {Enum.TapTapStatus}
 * @function_end
 */

/**
 * @function_partial taptap_event_add_common
 * @param {String} properties_json
 * @returns {Enum.TapTapStatus}
 * @function_end
 */

/**
 * @function_partial taptap_update_check_force
 * @returns {Enum.TapTapStatus}
 * @function_end
 */

/**
 * @function_partial taptap_update_open
 * @returns {Enum.TapTapStatus}
 * @function_end
 */

/**
 * @function_partial taptap_review_open
 * @returns {Enum.TapTapStatus}
 * @function_end
 */

/**
 * @struct_partial TapTapConfig
 * @member {String} client_id
 * @member {String} client_token
 * @member {Real} region
 * @member {Bool} [enable_log]
 * @member {Bool} [portrait]
 * @member {Real} [preferred_language]
 * @member {String} [game_version]
 * @member {String} [channel]
 * @member {Bool} [enable_event]
 * @member {Bool} [compliance_show_switch_account]
 * @member {Bool} [compliance_use_age_range]
 * @member {Bool} [achievement_toast]
 * @member {String} [pc_public_key]
 * @member {Bool} [pc_restart_if_necessary]
 * @struct_end
 */

/**
 * @struct_partial TapTapArchiveMeta
 * @member {String} name
 * @member {String} summary
 * @member {String} [extra]
 * @member {Real} [playtime]
 * @struct_end
 */

/**
 * @enum_partial TapTapStatus
 * @member Ok
 * @member NotInitialized
 * @member NotSupported
 * @member InvalidArgument
 * @member AlreadyInitialized
 * @member NoActivity
 * @member Busy
 * @member NotLoggedIn
 * @member Cancelled
 * @member RestartRequired
 * @member PlatformNotFound
 * @member SdkError
 * @enum_end
 */

/**
 * @enum_partial TapTapRegion
 * @member CN
 * @member Global
 * @enum_end
 */

/**
 * @enum_partial TapTapLanguage
 * @member Auto
 * @member ZhHans
 * @member En
 * @member ZhHant
 * @member Ja
 * @member Ko
 * @member Th
 * @member Id
 * @member De
 * @member Es
 * @member Fr
 * @member Pt
 * @member Ru
 * @member Tr
 * @member Vi
 * @enum_end
 */

/**
 * @enum_partial TapTapCollection
 * @member Public
 * @member Friends
 * @enum_end
 */

/**
 * @enum_partial TapTapListener
 * @member System
 * @member Compliance
 * @member Achievement
 * @member Leaderboard
 * @member CloudSave
 * @member Ownership
 * @member Moment
 * @enum_end
 */

/**
 * @enum_partial TapTapComplianceCode
 * @member LoginSuccess
 * @member Exited
 * @member SwitchAccount
 * @member PeriodRestrict
 * @member DurationLimit
 * @member AgeLimit
 * @member InvalidClientOrNetworkError
 * @member RealNameStop
 * @member Action
 * @enum_end
 */

/**
 * @enum_partial TapTapComplianceAction
 * @member None
 * @member Toast
 * @member Alert
 * @member Exit
 * @enum_end
 */

/**
 * @enum_partial TapTapSystemState
 * @member Unknown
 * @member PlatformOnline
 * @member PlatformOffline
 * @member PlatformShutdown
 * @member DuplicateSession
 * @enum_end
 */

