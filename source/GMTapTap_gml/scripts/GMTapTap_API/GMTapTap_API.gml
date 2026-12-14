// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum TapTapStatus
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
}

enum TapTapRegion
{
    CN = 0,
    Global = 1
}

enum TapTapLanguage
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
}

enum TapTapCollection
{
    Public = 0,
    Friends = 1
}

enum TapTapListener
{
    System = 0,
    Compliance = 1,
    Achievement = 2,
    Leaderboard = 3,
    CloudSave = 4,
    Ownership = 5,
    Moment = 6
}

enum TapTapComplianceCode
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
}

enum TapTapComplianceAction
{
    None = 0,
    Toast = 1,
    Alert = 2,
    Exit = 3
}

enum TapTapSystemState
{
    Unknown = 0,
    PlatformOnline = 1,
    PlatformOffline = 2,
    PlatformShutdown = 3,
    DuplicateSession = 4
}

// #####################################################################
// # Constructors
// #####################################################################

/**
 * @returns {Struct.TapTapConfig}
 */
function TapTapConfig() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3430488825;

    self.client_id = undefined;
    self.client_token = undefined;
    self.region = undefined;
    self.enable_log = undefined;
    self.portrait = undefined;
    self.preferred_language = undefined;
    self.game_version = undefined;
    self.channel = undefined;
    self.enable_event = undefined;
    self.compliance_show_switch_account = undefined;
    self.compliance_use_age_range = undefined;
    self.achievement_toast = undefined;
    self.pc_public_key = undefined;
    self.pc_restart_if_necessary = undefined;

}

/**
 * @returns {Struct.TapTapArchiveMeta}
 */
function TapTapArchiveMeta() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2613741294;

    self.name = undefined;
    self.summary = undefined;
    self.extra = undefined;
    self.playtime = undefined;

}

// #####################################################################
// # Codecs
// #####################################################################

/**
 * @func __TapTapConfig_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.TapTapConfig} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __TapTapConfig_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: client_id, type: String
        if (!is_string(self.client_id)) show_error($"{_where} :: self.client_id expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.client_id));
        buffer_write(_buffer, buffer_string, self.client_id);

        // field: client_token, type: String
        if (!is_string(self.client_token)) show_error($"{_where} :: self.client_token expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.client_token));
        buffer_write(_buffer, buffer_string, self.client_token);

        // field: region, type: Int32
        if (!is_numeric(self.region)) show_error($"{_where} :: self.region expected number", true);
        buffer_write(_buffer, buffer_s32, self.region);

        // field: enable_log, type: optional<Bool>
        if (is_undefined(self.enable_log))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.enable_log)) show_error($"{_where} :: self.enable_log expected bool", true);
            buffer_write(_buffer, buffer_bool, self.enable_log);
        }

        // field: portrait, type: optional<Bool>
        if (is_undefined(self.portrait))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.portrait)) show_error($"{_where} :: self.portrait expected bool", true);
            buffer_write(_buffer, buffer_bool, self.portrait);
        }

        // field: preferred_language, type: optional<Int32>
        if (is_undefined(self.preferred_language))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.preferred_language)) show_error($"{_where} :: self.preferred_language expected number", true);
            buffer_write(_buffer, buffer_s32, self.preferred_language);
        }

        // field: game_version, type: optional<String>
        if (is_undefined(self.game_version))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.game_version)) show_error($"{_where} :: self.game_version expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.game_version));
            buffer_write(_buffer, buffer_string, self.game_version);
        }

        // field: channel, type: optional<String>
        if (is_undefined(self.channel))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.channel)) show_error($"{_where} :: self.channel expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.channel));
            buffer_write(_buffer, buffer_string, self.channel);
        }

        // field: enable_event, type: optional<Bool>
        if (is_undefined(self.enable_event))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.enable_event)) show_error($"{_where} :: self.enable_event expected bool", true);
            buffer_write(_buffer, buffer_bool, self.enable_event);
        }

        // field: compliance_show_switch_account, type: optional<Bool>
        if (is_undefined(self.compliance_show_switch_account))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.compliance_show_switch_account)) show_error($"{_where} :: self.compliance_show_switch_account expected bool", true);
            buffer_write(_buffer, buffer_bool, self.compliance_show_switch_account);
        }

        // field: compliance_use_age_range, type: optional<Bool>
        if (is_undefined(self.compliance_use_age_range))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.compliance_use_age_range)) show_error($"{_where} :: self.compliance_use_age_range expected bool", true);
            buffer_write(_buffer, buffer_bool, self.compliance_use_age_range);
        }

        // field: achievement_toast, type: optional<Bool>
        if (is_undefined(self.achievement_toast))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.achievement_toast)) show_error($"{_where} :: self.achievement_toast expected bool", true);
            buffer_write(_buffer, buffer_bool, self.achievement_toast);
        }

        // field: pc_public_key, type: optional<String>
        if (is_undefined(self.pc_public_key))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.pc_public_key)) show_error($"{_where} :: self.pc_public_key expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.pc_public_key));
            buffer_write(_buffer, buffer_string, self.pc_public_key);
        }

        // field: pc_restart_if_necessary, type: optional<Bool>
        if (is_undefined(self.pc_restart_if_necessary))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.pc_restart_if_necessary)) show_error($"{_where} :: self.pc_restart_if_necessary expected bool", true);
            buffer_write(_buffer, buffer_bool, self.pc_restart_if_necessary);
        }

    }
}

/**
 * @func __TapTapConfig_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.TapTapConfig}
 * @ignore
 */
function __TapTapConfig_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new TapTapConfig();
    with (_inst)
    {
        // field: client_id, type: String
        buffer_read(_buffer, buffer_u32);
        self.client_id = buffer_read(_buffer, buffer_string);

        // field: client_token, type: String
        buffer_read(_buffer, buffer_u32);
        self.client_token = buffer_read(_buffer, buffer_string);

        // field: region, type: Int32
        self.region = buffer_read(_buffer, buffer_s32);

        // field: enable_log, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.enable_log = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.enable_log = undefined;
        }

        // field: portrait, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.portrait = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.portrait = undefined;
        }

        // field: preferred_language, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.preferred_language = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.preferred_language = undefined;
        }

        // field: game_version, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.game_version = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.game_version = undefined;
        }

        // field: channel, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.channel = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.channel = undefined;
        }

        // field: enable_event, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.enable_event = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.enable_event = undefined;
        }

        // field: compliance_show_switch_account, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.compliance_show_switch_account = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.compliance_show_switch_account = undefined;
        }

        // field: compliance_use_age_range, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.compliance_use_age_range = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.compliance_use_age_range = undefined;
        }

        // field: achievement_toast, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.achievement_toast = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.achievement_toast = undefined;
        }

        // field: pc_public_key, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.pc_public_key = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.pc_public_key = undefined;
        }

        // field: pc_restart_if_necessary, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.pc_restart_if_necessary = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.pc_restart_if_necessary = undefined;
        }

    }

    return _inst;
}

/**
 * @func __TapTapArchiveMeta_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.TapTapArchiveMeta} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __TapTapArchiveMeta_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: name, type: String
        if (!is_string(self.name)) show_error($"{_where} :: self.name expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.name));
        buffer_write(_buffer, buffer_string, self.name);

        // field: summary, type: String
        if (!is_string(self.summary)) show_error($"{_where} :: self.summary expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.summary));
        buffer_write(_buffer, buffer_string, self.summary);

        // field: extra, type: optional<String>
        if (is_undefined(self.extra))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.extra)) show_error($"{_where} :: self.extra expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.extra));
            buffer_write(_buffer, buffer_string, self.extra);
        }

        // field: playtime, type: optional<Int32>
        if (is_undefined(self.playtime))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.playtime)) show_error($"{_where} :: self.playtime expected number", true);
            buffer_write(_buffer, buffer_s32, self.playtime);
        }

    }
}

/**
 * @func __TapTapArchiveMeta_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.TapTapArchiveMeta}
 * @ignore
 */
function __TapTapArchiveMeta_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new TapTapArchiveMeta();
    with (_inst)
    {
        // field: name, type: String
        buffer_read(_buffer, buffer_u32);
        self.name = buffer_read(_buffer, buffer_string);

        // field: summary, type: String
        buffer_read(_buffer, buffer_u32);
        self.summary = buffer_read(_buffer, buffer_string);

        // field: extra, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.extra = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.extra = undefined;
        }

        // field: playtime, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.playtime = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.playtime = undefined;
        }

    }

    return _inst;
}

// #####################################################################
// # Functions
// #####################################################################

// Skipping function taptap_is_supported (no wrapper is required)


// Skipping function taptap_get_version (no wrapper is required)


// Skipping function taptap_get_backend (no wrapper is required)


// Skipping function taptap_get_last_error (no wrapper is required)


/**
 * @param {Struct.TapTapConfig} _config
 * @param {Function} _callback
 * @returns {Enum.TapTapStatus}
 */
function taptap_init(_config, _callback)
{
    var __available__ = __GMTapTap_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMTapTap_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _config, type: struct TapTapConfig
    if (_config.__uid != 3430488825) show_error($"{_GMFUNCTION_} :: _config expected TapTapConfig", true);
    __TapTapConfig_encode(_config, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __taptap_init(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

// Skipping function taptap_is_initialized (no wrapper is required)


// Skipping function taptap_shutdown (no wrapper is required)


/**
 * @param {Function} _callback
 * @returns {Enum.TapTapStatus}
 */
function taptap_set_system_listener(_callback)
{
    var __available__ = __GMTapTap_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMTapTap_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __taptap_set_system_listener(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {Enum.TapTapListener} _listener
 * @returns {Enum.TapTapStatus}
 */
function taptap_remove_listener(_listener)
{
    var __available__ = __GMTapTap_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _listener, type: enum TapTapListener

    if (!is_numeric(_listener)) show_error($"{_GMFUNCTION_} :: _listener expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _listener);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __taptap_remove_listener(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {String} _scopes
 * @param {Function} _callback
 * @returns {Enum.TapTapStatus}
 */
function taptap_login(_scopes, _callback)
{
    var __available__ = __GMTapTap_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMTapTap_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _scopes, type: String
    if (!is_string(_scopes)) show_error($"{_GMFUNCTION_} :: _scopes expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_scopes));
    buffer_write(__args_buffer__, buffer_string, _scopes);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __taptap_login(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {Function} _callback
 * @returns {Enum.TapTapStatus}
 */
function taptap_get_current_account(_callback)
{
    var __available__ = __GMTapTap_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMTapTap_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __taptap_get_current_account(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @returns {Enum.TapTapStatus}
 */
function taptap_logout()
{
    var __available__ = __GMTapTap_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __taptap_logout(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {Function} _callback
 * @returns {Enum.TapTapStatus}
 */
function taptap_compliance_set_listener(_callback)
{
    var __available__ = __GMTapTap_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMTapTap_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __taptap_compliance_set_listener(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {String} _user_identifier
 * @returns {Enum.TapTapStatus}
 */
function taptap_compliance_startup(_user_identifier)
{
    var __available__ = __GMTapTap_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __taptap_compliance_startup(_user_identifier, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @returns {Enum.TapTapStatus}
 */
function taptap_compliance_exit()
{
    var __available__ = __GMTapTap_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __taptap_compliance_exit(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

// Skipping function taptap_compliance_get_age_range (no wrapper is required)


// Skipping function taptap_compliance_get_remaining_time (no wrapper is required)


/**
 * @param {Real} _amount_fen
 * @param {Function} _callback
 * @returns {Enum.TapTapStatus}
 */
function taptap_compliance_check_payment_limit(_amount_fen, _callback)
{
    var __available__ = __GMTapTap_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMTapTap_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _amount_fen, type: Int32
    if (!is_numeric(_amount_fen)) show_error($"{_GMFUNCTION_} :: _amount_fen expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _amount_fen);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __taptap_compliance_check_payment_limit(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {Real} _amount_fen
 * @param {Function} _callback
 * @returns {Enum.TapTapStatus}
 */
function taptap_compliance_submit_payment(_amount_fen, _callback)
{
    var __available__ = __GMTapTap_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMTapTap_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _amount_fen, type: Int32
    if (!is_numeric(_amount_fen)) show_error($"{_GMFUNCTION_} :: _amount_fen expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _amount_fen);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __taptap_compliance_submit_payment(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {Function} _callback
 * @returns {Enum.TapTapStatus}
 */
function taptap_achievement_set_listener(_callback)
{
    var __available__ = __GMTapTap_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMTapTap_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __taptap_achievement_set_listener(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {String} _achievement_id
 * @returns {Enum.TapTapStatus}
 */
function taptap_achievement_unlock(_achievement_id)
{
    var __available__ = __GMTapTap_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __taptap_achievement_unlock(_achievement_id, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {String} _achievement_id
 * @param {Real} _steps
 * @returns {Enum.TapTapStatus}
 */
function taptap_achievement_increment(_achievement_id, _steps)
{
    var __available__ = __GMTapTap_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __taptap_achievement_increment(_achievement_id, _steps, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @returns {Enum.TapTapStatus}
 */
function taptap_achievement_show()
{
    var __available__ = __GMTapTap_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __taptap_achievement_show(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {Bool} _enabled
 * @returns {Enum.TapTapStatus}
 */
function taptap_achievement_set_toast_enabled(_enabled)
{
    var __available__ = __GMTapTap_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __taptap_achievement_set_toast_enabled(_enabled, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {Function} _callback
 * @returns {Enum.TapTapStatus}
 */
function taptap_leaderboard_set_listener(_callback)
{
    var __available__ = __GMTapTap_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMTapTap_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __taptap_leaderboard_set_listener(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {String} _leaderboard_id
 * @param {Enum.TapTapCollection} _collection
 * @returns {Enum.TapTapStatus}
 */
function taptap_leaderboard_open(_leaderboard_id, _collection)
{
    var __available__ = __GMTapTap_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _leaderboard_id, type: String
    if (!is_string(_leaderboard_id)) show_error($"{_GMFUNCTION_} :: _leaderboard_id expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_leaderboard_id));
    buffer_write(__args_buffer__, buffer_string, _leaderboard_id);

    // param: _collection, type: enum TapTapCollection

    if (!is_numeric(_collection)) show_error($"{_GMFUNCTION_} :: _collection expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _collection);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __taptap_leaderboard_open(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {String} _leaderboard_id
 * @param {Real} _score
 * @param {Function} _callback
 * @returns {Enum.TapTapStatus}
 */
function taptap_leaderboard_submit_score(_leaderboard_id, _score, _callback)
{
    var __available__ = __GMTapTap_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMTapTap_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _leaderboard_id, type: String
    if (!is_string(_leaderboard_id)) show_error($"{_GMFUNCTION_} :: _leaderboard_id expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_leaderboard_id));
    buffer_write(__args_buffer__, buffer_string, _leaderboard_id);

    // param: _score, type: Float64
    if (!is_numeric(_score)) show_error($"{_GMFUNCTION_} :: _score expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _score);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __taptap_leaderboard_submit_score(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {String} _leaderboard_id
 * @param {Enum.TapTapCollection} _collection
 * @param {String} _page
 * @param {String} _period_token
 * @param {Function} _callback
 * @returns {Enum.TapTapStatus}
 */
function taptap_leaderboard_load_scores(_leaderboard_id, _collection, _page, _period_token, _callback)
{
    var __available__ = __GMTapTap_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMTapTap_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _leaderboard_id, type: String
    if (!is_string(_leaderboard_id)) show_error($"{_GMFUNCTION_} :: _leaderboard_id expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_leaderboard_id));
    buffer_write(__args_buffer__, buffer_string, _leaderboard_id);

    // param: _collection, type: enum TapTapCollection

    if (!is_numeric(_collection)) show_error($"{_GMFUNCTION_} :: _collection expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _collection);

    // param: _page, type: String
    if (!is_string(_page)) show_error($"{_GMFUNCTION_} :: _page expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_page));
    buffer_write(__args_buffer__, buffer_string, _page);

    // param: _period_token, type: String
    if (!is_string(_period_token)) show_error($"{_GMFUNCTION_} :: _period_token expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_period_token));
    buffer_write(__args_buffer__, buffer_string, _period_token);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __taptap_leaderboard_load_scores(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {String} _leaderboard_id
 * @param {Enum.TapTapCollection} _collection
 * @param {String} _period_token
 * @param {Function} _callback
 * @returns {Enum.TapTapStatus}
 */
function taptap_leaderboard_load_player_score(_leaderboard_id, _collection, _period_token, _callback)
{
    var __available__ = __GMTapTap_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMTapTap_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _leaderboard_id, type: String
    if (!is_string(_leaderboard_id)) show_error($"{_GMFUNCTION_} :: _leaderboard_id expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_leaderboard_id));
    buffer_write(__args_buffer__, buffer_string, _leaderboard_id);

    // param: _collection, type: enum TapTapCollection

    if (!is_numeric(_collection)) show_error($"{_GMFUNCTION_} :: _collection expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _collection);

    // param: _period_token, type: String
    if (!is_string(_period_token)) show_error($"{_GMFUNCTION_} :: _period_token expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_period_token));
    buffer_write(__args_buffer__, buffer_string, _period_token);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __taptap_leaderboard_load_player_score(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {String} _leaderboard_id
 * @param {Enum.TapTapCollection} _collection
 * @param {String} _period_token
 * @param {Real} _max_count
 * @param {Function} _callback
 * @returns {Enum.TapTapStatus}
 */
function taptap_leaderboard_load_centered_scores(_leaderboard_id, _collection, _period_token, _max_count, _callback)
{
    var __available__ = __GMTapTap_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMTapTap_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _leaderboard_id, type: String
    if (!is_string(_leaderboard_id)) show_error($"{_GMFUNCTION_} :: _leaderboard_id expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_leaderboard_id));
    buffer_write(__args_buffer__, buffer_string, _leaderboard_id);

    // param: _collection, type: enum TapTapCollection

    if (!is_numeric(_collection)) show_error($"{_GMFUNCTION_} :: _collection expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _collection);

    // param: _period_token, type: String
    if (!is_string(_period_token)) show_error($"{_GMFUNCTION_} :: _period_token expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_period_token));
    buffer_write(__args_buffer__, buffer_string, _period_token);

    // param: _max_count, type: Int32
    if (!is_numeric(_max_count)) show_error($"{_GMFUNCTION_} :: _max_count expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _max_count);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __taptap_leaderboard_load_centered_scores(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {String} _open_id
 * @param {String} _union_id
 * @returns {Enum.TapTapStatus}
 */
function taptap_leaderboard_show_user_profile(_open_id, _union_id)
{
    var __available__ = __GMTapTap_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __taptap_leaderboard_show_user_profile(_open_id, _union_id, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {Function} _callback
 * @returns {Enum.TapTapStatus}
 */
function taptap_cloudsave_set_listener(_callback)
{
    var __available__ = __GMTapTap_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMTapTap_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __taptap_cloudsave_set_listener(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {Function} _callback
 * @returns {Enum.TapTapStatus}
 */
function taptap_cloudsave_list(_callback)
{
    var __available__ = __GMTapTap_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMTapTap_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __taptap_cloudsave_list(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {Struct.TapTapArchiveMeta} _meta
 * @param {String} _data_path
 * @param {String} _cover_path
 * @param {Function} _callback
 * @returns {Enum.TapTapStatus}
 */
function taptap_cloudsave_create(_meta, _data_path, _cover_path, _callback)
{
    var __available__ = __GMTapTap_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMTapTap_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _meta, type: struct TapTapArchiveMeta
    if (_meta.__uid != 2613741294) show_error($"{_GMFUNCTION_} :: _meta expected TapTapArchiveMeta", true);
    __TapTapArchiveMeta_encode(_meta, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);

    // param: _data_path, type: String
    if (!is_string(_data_path)) show_error($"{_GMFUNCTION_} :: _data_path expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_data_path));
    buffer_write(__args_buffer__, buffer_string, _data_path);

    // param: _cover_path, type: String
    if (!is_string(_cover_path)) show_error($"{_GMFUNCTION_} :: _cover_path expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_cover_path));
    buffer_write(__args_buffer__, buffer_string, _cover_path);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __taptap_cloudsave_create(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {String} _uuid
 * @param {Struct.TapTapArchiveMeta} _meta
 * @param {String} _data_path
 * @param {String} _cover_path
 * @param {Function} _callback
 * @returns {Enum.TapTapStatus}
 */
function taptap_cloudsave_update(_uuid, _meta, _data_path, _cover_path, _callback)
{
    var __available__ = __GMTapTap_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMTapTap_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _uuid, type: String
    if (!is_string(_uuid)) show_error($"{_GMFUNCTION_} :: _uuid expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_uuid));
    buffer_write(__args_buffer__, buffer_string, _uuid);

    // param: _meta, type: struct TapTapArchiveMeta
    if (_meta.__uid != 2613741294) show_error($"{_GMFUNCTION_} :: _meta expected TapTapArchiveMeta", true);
    __TapTapArchiveMeta_encode(_meta, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);

    // param: _data_path, type: String
    if (!is_string(_data_path)) show_error($"{_GMFUNCTION_} :: _data_path expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_data_path));
    buffer_write(__args_buffer__, buffer_string, _data_path);

    // param: _cover_path, type: String
    if (!is_string(_cover_path)) show_error($"{_GMFUNCTION_} :: _cover_path expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_cover_path));
    buffer_write(__args_buffer__, buffer_string, _cover_path);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __taptap_cloudsave_update(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {String} _uuid
 * @param {Function} _callback
 * @returns {Enum.TapTapStatus}
 */
function taptap_cloudsave_delete(_uuid, _callback)
{
    var __available__ = __GMTapTap_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMTapTap_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _uuid, type: String
    if (!is_string(_uuid)) show_error($"{_GMFUNCTION_} :: _uuid expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_uuid));
    buffer_write(__args_buffer__, buffer_string, _uuid);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __taptap_cloudsave_delete(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {String} _uuid
 * @param {String} _file_id
 * @param {String} _target_path
 * @param {Function} _callback
 * @returns {Enum.TapTapStatus}
 */
function taptap_cloudsave_get_data(_uuid, _file_id, _target_path, _callback)
{
    var __available__ = __GMTapTap_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMTapTap_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _uuid, type: String
    if (!is_string(_uuid)) show_error($"{_GMFUNCTION_} :: _uuid expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_uuid));
    buffer_write(__args_buffer__, buffer_string, _uuid);

    // param: _file_id, type: String
    if (!is_string(_file_id)) show_error($"{_GMFUNCTION_} :: _file_id expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_file_id));
    buffer_write(__args_buffer__, buffer_string, _file_id);

    // param: _target_path, type: String
    if (!is_string(_target_path)) show_error($"{_GMFUNCTION_} :: _target_path expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_target_path));
    buffer_write(__args_buffer__, buffer_string, _target_path);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __taptap_cloudsave_get_data(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {String} _uuid
 * @param {String} _file_id
 * @param {String} _target_path
 * @param {Function} _callback
 * @returns {Enum.TapTapStatus}
 */
function taptap_cloudsave_get_cover(_uuid, _file_id, _target_path, _callback)
{
    var __available__ = __GMTapTap_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMTapTap_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _uuid, type: String
    if (!is_string(_uuid)) show_error($"{_GMFUNCTION_} :: _uuid expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_uuid));
    buffer_write(__args_buffer__, buffer_string, _uuid);

    // param: _file_id, type: String
    if (!is_string(_file_id)) show_error($"{_GMFUNCTION_} :: _file_id expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_file_id));
    buffer_write(__args_buffer__, buffer_string, _file_id);

    // param: _target_path, type: String
    if (!is_string(_target_path)) show_error($"{_GMFUNCTION_} :: _target_path expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_target_path));
    buffer_write(__args_buffer__, buffer_string, _target_path);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __taptap_cloudsave_get_cover(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {Function} _callback
 * @returns {Enum.TapTapStatus}
 */
function taptap_license_set_listener(_callback)
{
    var __available__ = __GMTapTap_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMTapTap_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __taptap_license_set_listener(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {Bool} _force
 * @returns {Enum.TapTapStatus}
 */
function taptap_license_check(_force)
{
    var __available__ = __GMTapTap_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __taptap_license_check(_force, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {String} _dlc_ids
 * @param {Function} _callback
 * @returns {Enum.TapTapStatus}
 */
function taptap_dlc_query(_dlc_ids, _callback)
{
    var __available__ = __GMTapTap_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMTapTap_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _dlc_ids, type: String
    if (!is_string(_dlc_ids)) show_error($"{_GMFUNCTION_} :: _dlc_ids expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_dlc_ids));
    buffer_write(__args_buffer__, buffer_string, _dlc_ids);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __taptap_dlc_query(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {String} _dlc_id
 * @param {Function} _callback
 * @returns {Enum.TapTapStatus}
 */
function taptap_dlc_purchase(_dlc_id, _callback)
{
    var __available__ = __GMTapTap_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMTapTap_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _dlc_id, type: String
    if (!is_string(_dlc_id)) show_error($"{_GMFUNCTION_} :: _dlc_id expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_dlc_id));
    buffer_write(__args_buffer__, buffer_string, _dlc_id);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __taptap_dlc_purchase(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {Function} _callback
 * @returns {Enum.TapTapStatus}
 */
function taptap_moment_set_listener(_callback)
{
    var __available__ = __GMTapTap_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMTapTap_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __taptap_moment_set_listener(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {String} _scene_id
 * @returns {Enum.TapTapStatus}
 */
function taptap_moment_open(_scene_id)
{
    var __available__ = __GMTapTap_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __taptap_moment_open(_scene_id, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @returns {Enum.TapTapStatus}
 */
function taptap_moment_close()
{
    var __available__ = __GMTapTap_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __taptap_moment_close(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @returns {Enum.TapTapStatus}
 */
function taptap_moment_fetch_notification()
{
    var __available__ = __GMTapTap_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __taptap_moment_fetch_notification(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {String} _content
 * @param {String} _image_path
 * @returns {Enum.TapTapStatus}
 */
function taptap_moment_publish(_content, _image_path)
{
    var __available__ = __GMTapTap_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __taptap_moment_publish(_content, _image_path, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {String} _name
 * @param {String} _properties_json
 * @returns {Enum.TapTapStatus}
 */
function taptap_event_log(_name, _properties_json)
{
    var __available__ = __GMTapTap_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __taptap_event_log(_name, _properties_json, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {String} _user_id
 * @param {String} _properties_json
 * @returns {Enum.TapTapStatus}
 */
function taptap_event_set_user(_user_id, _properties_json)
{
    var __available__ = __GMTapTap_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __taptap_event_set_user(_user_id, _properties_json, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @returns {Enum.TapTapStatus}
 */
function taptap_event_clear_user()
{
    var __available__ = __GMTapTap_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __taptap_event_clear_user(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {String} _properties_json
 * @returns {Enum.TapTapStatus}
 */
function taptap_event_add_common(_properties_json)
{
    var __available__ = __GMTapTap_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __taptap_event_add_common(_properties_json, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @returns {Enum.TapTapStatus}
 */
function taptap_update_check_force()
{
    var __available__ = __GMTapTap_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __taptap_update_check_force(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @returns {Enum.TapTapStatus}
 */
function taptap_update_open()
{
    var __available__ = __GMTapTap_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __taptap_update_open(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @returns {Enum.TapTapStatus}
 */
function taptap_review_open()
{
    var __available__ = __GMTapTap_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __taptap_review_open(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/// @ignore
function __GMTapTap_get_decoders()
{
    static __decoders__ = [
        __TapTapConfig_decode,
        __TapTapArchiveMeta_decode
    ];
    return __decoders__;
}
/// @ignore
function __GMTapTap_get_dispatcher()
{
    static __dispatcher__ = new __GMNativeFunctionDispatcher(__GMTapTap_invocation_handler, __GMTapTap_get_decoders());
    return __dispatcher__;
}
/// @ignore
function __GMTapTap_is_available()
{
    static __available__ = extension_exists("GMTapTap");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export TapTapStatus, TapTapRegion, TapTapLanguage, TapTapCollection, TapTapListener, TapTapComplianceCode, TapTapComplianceAction, TapTapSystemState, TapTapConfig, TapTapArchiveMeta, taptap_init, taptap_set_system_listener, taptap_remove_listener, taptap_login, taptap_get_current_account, taptap_logout, taptap_compliance_set_listener, taptap_compliance_startup, taptap_compliance_exit, taptap_compliance_check_payment_limit, taptap_compliance_submit_payment, taptap_achievement_set_listener, taptap_achievement_unlock, taptap_achievement_increment, taptap_achievement_show, taptap_achievement_set_toast_enabled, taptap_leaderboard_set_listener, taptap_leaderboard_open, taptap_leaderboard_submit_score, taptap_leaderboard_load_scores, taptap_leaderboard_load_player_score, taptap_leaderboard_load_centered_scores, taptap_leaderboard_show_user_profile, taptap_cloudsave_set_listener, taptap_cloudsave_list, taptap_cloudsave_create, taptap_cloudsave_update, taptap_cloudsave_delete, taptap_cloudsave_get_data, taptap_cloudsave_get_cover, taptap_license_set_listener, taptap_license_check, taptap_dlc_query, taptap_dlc_purchase, taptap_moment_set_listener, taptap_moment_open, taptap_moment_close, taptap_moment_fetch_notification, taptap_moment_publish, taptap_event_log, taptap_event_set_user, taptap_event_clear_user, taptap_event_add_common, taptap_update_check_force, taptap_update_open, taptap_review_open
