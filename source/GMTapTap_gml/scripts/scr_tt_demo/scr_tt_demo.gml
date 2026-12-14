// GMTapTap demo helpers

// The Autotest configuration (Igor --config=Autotest) runs the checks at start-up
#macro GMTT_AUTOTEST false
#macro Autotest:GMTT_AUTOTEST true

// Not real keys: TapTap rejects them, which is all the autotest needs. Put your own in the extension options
// (GMTapTap > ClientId, ClientToken, PcPublicKey) to try the real services.
#macro GMTT_PLACEHOLDER_CLIENT_ID "gmtaptap_test_client"
#macro GMTT_PLACEHOLDER_CLIENT_TOKEN "gmtaptap_test_token"
#macro GMTT_PLACEHOLDER_PC_KEY "gmtaptap_test_public_key"
// Made-up ids, as the developer centre shows them
#macro GMTT_DEMO_LEADERBOARD "demo_board"
#macro GMTT_DEMO_ACHIEVEMENT "demo_first_win"

/// @returns {String} "Android", "iOS", "HTML5", "Windows", "macOS", "Linux"
function tt_platform()
{
    if (os_browser != browser_not_a_browser) return "HTML5";   // check first: os_type is the host OS in a browser
    switch (os_type)
    {
        case os_android: return "Android";
        case os_ios: return "iOS";
        case os_tvos: return "tvOS";
        case os_windows: return "Windows";
        case os_macosx: return "macOS";
        case os_linux: return "Linux";
    }
    return "os " + string(os_type);
}

/// @returns {Bool} true where GMTapTap talks to a TapTap SDK
function tt_platform_supported()
{
    var _p = tt_platform();
    return _p == "Android" || _p == "iOS" || _p == "Windows" || _p == "HTML5";
}

/// @returns {String} what taptap_get_backend should say here
function tt_expected_backend()
{
    switch (tt_platform())
    {
        case "Android": return "android";
        case "iOS": return "ios";
        case "Windows": return "pc";
        case "HTML5": return "minigame";
    }
    return "none";
}

/// @desc A short text for a callback result struct
function tt_describe(_r)
{
    if (!is_struct(_r)) return string(_r);
    var _s = "";
    var _names = struct_get_names(_r);
    array_sort(_names, true);
    for (var _i = 0; _i < array_length(_names); _i++)
    {
        var _v = _r[$ _names[_i]];
        var _t = is_struct(_v) ? "{" + tt_describe(_v) + "}" : (is_array(_v) ? "[" + string(array_length(_v)) + "]" : string(_v));
        if (string_length(_t) > 80) _t = string_copy(_t, 1, 80) + "...";
        _s += (_i > 0 ? " " : "") + _names[_i] + "=" + _t;
    }
    return _s;
}
