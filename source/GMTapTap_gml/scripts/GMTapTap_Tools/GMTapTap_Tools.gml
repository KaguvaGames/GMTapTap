// GMTapTap helpers (hand-written; extgen does not touch this file).

/// @desc A TapTapConfig filled from the extension options (GMTapTap > ClientId, ClientToken, PcPublicKey, Global).
///       Change any other field before passing it to taptap_init. Fields are "" when their option is empty.
/// @returns {Struct.TapTapConfig}
function taptap_config_from_options()
{
    var _id = extension_get_option_value("GMTapTap", "ClientId");
    var _token = extension_get_option_value("GMTapTap", "ClientToken");
    var _key = extension_get_option_value("GMTapTap", "PcPublicKey");
    var _global = extension_get_option_value("GMTapTap", "Global");
    if (is_string(_global)) _global = (string_lower(_global) == "true" || _global == "1");

    var _config = new TapTapConfig();
    _config.client_id = is_string(_id) ? string_trim(_id) : "";
    _config.client_token = is_string(_token) ? string_trim(_token) : "";
    _config.region = (_global == true) ? TapTapRegion.Global : TapTapRegion.CN;
    if (is_string(_key) && string_trim(_key) != "") _config.pc_public_key = string_trim(_key);
    return _config;
}

/// @desc The name of a TapTapStatus value, for logs.
/// @param {Real} _status
/// @returns {String}
function taptap_status_name(_status)
{
    switch (_status)
    {
        case TapTapStatus.Ok: return "Ok";
        case TapTapStatus.NotInitialized: return "NotInitialized";
        case TapTapStatus.NotSupported: return "NotSupported";
        case TapTapStatus.InvalidArgument: return "InvalidArgument";
        case TapTapStatus.AlreadyInitialized: return "AlreadyInitialized";
        case TapTapStatus.NoActivity: return "NoActivity";
        case TapTapStatus.Busy: return "Busy";
        case TapTapStatus.NotLoggedIn: return "NotLoggedIn";
        case TapTapStatus.Cancelled: return "Cancelled";
        case TapTapStatus.RestartRequired: return "RestartRequired";
        case TapTapStatus.PlatformNotFound: return "PlatformNotFound";
        case TapTapStatus.SdkError: return "SdkError";
    }
    if (is_undefined(_status)) return "undefined (GMTapTap is not loaded on this platform)";
    return "TapTapStatus(" + string(_status) + ")";
}

/// @desc A full path in the game's save folder, for the cloud-save functions (they take paths, not buffers).
/// @param {String} _name e.g. "slot1.sav"
/// @returns {String}
function taptap_save_path(_name)
{
    return game_save_id + _name;
}
