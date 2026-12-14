/// The demo: one button per GMTapTap feature. Init uses the extension options (GMTapTap > ClientId, ClientToken,
/// PcPublicKey, Global) or placeholder keys TapTap rejects. Every result goes to the log on the right and to the debug
/// output ("GMTT: ..." lines).
display_set_gui_size(1280, 720);
if (GMTT_AUTOTEST) { room_goto(rm_tt_tests); instance_destroy(); exit; }

lines = [];
log = function(_s)
{
    show_debug_message("GMTT: " + _s);
    array_push(lines, _s);
    if (array_length(lines) > 26) array_delete(lines, 0, 1);
};
// A callback that logs what it got
logger = function(_tag)
{
    return method({ tag: _tag, owner: other }, function(_r) { owner.log(tag + ": " + tt_describe(_r)); });
};
status = function(_tag, _s) { log(_tag + " -> " + taptap_status_name(_s) + (_s == TapTapStatus.Ok ? "" : " (" + (taptap_get_last_error() ?? "") + ")")); };

log(taptap_get_version() ?? "GMTapTap is not loaded on this platform");
log("platform " + tt_platform() + ", backend " + string(taptap_get_backend()) + ", supported " + string(taptap_is_supported()));

// Listeners first: TapTap may report things as soon as it starts
status("system listener", taptap_set_system_listener(logger("SYSTEM")));
status("compliance listener", taptap_compliance_set_listener(method(self, function(_r)
{
    log("COMPLIANCE: " + tt_describe(_r));
    // TapTap PC: the game shows the anti-addiction messages itself
    if (_r.code == TapTapComplianceCode.Action && _r.action == TapTapComplianceAction.Exit) log("TapTap asks the game to quit now");
})));
status("achievement listener", taptap_achievement_set_listener(logger("ACHIEVEMENT")));
status("leaderboard listener", taptap_leaderboard_set_listener(logger("LEADERBOARD")));
status("cloud save listener", taptap_cloudsave_set_listener(logger("CLOUDSAVE")));
status("license listener", taptap_license_set_listener(logger("LICENSE")));
status("moment listener", taptap_moment_set_listener(logger("MOMENT")));

open_id = "";
last_save = undefined;

buttons = [
    { text: "Init", run: function()
        {
            var _c = taptap_config_from_options();
            if (_c.client_id == "")
            {
                _c.client_id = GMTT_PLACEHOLDER_CLIENT_ID;
                _c.client_token = GMTT_PLACEHOLDER_CLIENT_TOKEN;
                _c.pc_public_key = GMTT_PLACEHOLDER_PC_KEY;
                log("no ClientId in the extension options: using placeholder keys (TapTap will reject them)");
            }
            _c.enable_log = true;
            status("taptap_init", taptap_init(_c, logger("INIT")));
        } },
    { text: "Log in", run: function()
        {
            status("taptap_login", taptap_login("public_profile", method(self, function(_r)
            {
                log("LOGIN: " + tt_describe(_r));
                if (_r.success && is_struct(_r.account)) open_id = _r.account.open_id;
            })));
        } },
    { text: "Current account", run: function() { status("get_current_account", taptap_get_current_account(logger("ACCOUNT"))); } },
    { text: "Compliance (real name + anti-addiction)", run: function() { status("compliance_startup", taptap_compliance_startup(open_id)); } },
    { text: "Unlock achievement", run: function() { status("achievement_unlock", taptap_achievement_unlock(GMTT_DEMO_ACHIEVEMENT)); } },
    { text: "Show achievements", run: function() { status("achievement_show", taptap_achievement_show()); } },
    { text: "Submit score", run: function() { status("submit_score", taptap_leaderboard_submit_score(GMTT_DEMO_LEADERBOARD, irandom_range(1, 1000), logger("SUBMIT"))); } },
    { text: "Load scores", run: function() { status("load_scores", taptap_leaderboard_load_scores(GMTT_DEMO_LEADERBOARD, TapTapCollection.Public, "", "", logger("SCORES"))); } },
    { text: "Open leaderboard", run: function() { status("leaderboard_open", taptap_leaderboard_open(GMTT_DEMO_LEADERBOARD, TapTapCollection.Public)); } },
    { text: "Cloud save: list", run: function() { status("cloudsave_list", taptap_cloudsave_list(logger("SAVES"))); } },
    { text: "Cloud save: upload", run: function()
        {
            var _path = taptap_save_path("gmtaptap_demo.sav");
            var _b = buffer_create(64, buffer_grow, 1);
            buffer_write(_b, buffer_string, "GMTapTap demo save " + date_datetime_string(date_current_datetime()));
            buffer_save(_b, _path);
            buffer_delete(_b);
            var _m = new TapTapArchiveMeta();
            _m.name = "Demo save"; _m.summary = "Saved by the GMTapTap demo"; _m.playtime = floor(current_time / 1000);
            status("cloudsave_create", taptap_cloudsave_create(_m, _path, "", logger("SAVE")));
        } },
    { text: "License check", run: function() { status("license_check", taptap_license_check(false)); } },
    { text: "Moments (community)", run: function() { status("moment_open", taptap_moment_open("")); } },
];
