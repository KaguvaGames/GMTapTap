/// Autotest: checks every GMTapTap path that runs without a TapTap account: argument checks, calls before init,
/// init with placeholder keys (TapTap rejects them, or there is no TapTap here), every one-shot callback called
/// exactly once, listeners. On HTML5 with ?taptap_mock=1 it also runs the success paths against GMTapTap's fake `tap`.
/// Results go to the screen, to the debug output ("GMTT: ..." lines) and to gmtaptap_autotest_log.txt in the save
/// folder. The Autotest configuration runs it at start-up, then ends the game on desktop.
#macro TT_LOG_FILE "gmtaptap_autotest_log.txt"

passed = 0; failed = 0; skipped = 0;
lines = [];
done = false;
step_index = 0;
step_frames = 0;
started_at = current_time;

if (file_exists(TT_LOG_FILE)) file_delete(TT_LOG_FILE);

log = function(_s)
{
    show_debug_message("GMTT: " + _s);
    array_push(lines, _s);
    if (array_length(lines) > 400) array_delete(lines, 0, 1);
    var _f = file_text_open_append(TT_LOG_FILE);
    if (_f >= 0) { file_text_write_string(_f, _s); file_text_writeln(_f); file_text_close(_f); }
};
check = function(_ok, _what)
{
    if (_ok) passed++; else failed++;
    log((_ok ? "PASS " : "FAIL ") + _what);
    return _ok;
};
skip = function(_what) { skipped++; log("SKIP " + _what); };

platform = tt_platform();
supported = tt_platform_supported();     // a TapTap SDK is behind the calls
mobile = platform == "Android" || platform == "iOS";
web = platform == "HTML5";
windows = platform == "Windows";
initialized = false;                      // taptap_init succeeded (phones, or HTML5 with the mock)
mock = false;
speed_fps = game_get_speed(gamespeed_fps);

// Before init: NotInitialized where an SDK is behind the call, NotSupported on the stubs
want_pre = supported ? TapTapStatus.NotInitialized : TapTapStatus.NotSupported;

expect_status = function(_got, _want, _what)
{
    return check(_got == _want, _what + " -> " + taptap_status_name(_got) + " (want " + taptap_status_name(_want) + ")"
        + (_got == _want ? "" : " last error: " + string(taptap_get_last_error())));
};
expect_one_of = function(_got, _wants, _what)
{
    var _ok = false, _names = "";
    for (var _i = 0; _i < array_length(_wants); _i++) { if (_got == _wants[_i]) _ok = true; _names += (_i > 0 ? "/" : "") + taptap_status_name(_wants[_i]); }
    return check(_ok, _what + " -> " + taptap_status_name(_got) + " (want " + _names + ")" + (_ok ? "" : " last error: " + string(taptap_get_last_error())));
};

// One-shot callbacks: every one must be called exactly once. calls[$ name] = { n, last }
calls = {};
once = function(_name)
{
    var _slot = { n: 0, last: undefined };
    calls[$ _name] = _slot;
    return method(_slot, function(_r) { n++; last = _r; });
};
slot = function(_name) { return calls[$ _name]; };
// A callback that was called once with status _want (and the fields a failure must still carry)
called_once = function(_name, _want, _fields)
{
    var _s = slot(_name);
    var _ok = _s.n == 1 && is_struct(_s.last) && _s.last.status == _want && is_bool(_s.last.success) == true
        && _s.last.success == (_want == TapTapStatus.Ok) && is_string(_s.last.error_message) && is_numeric(_s.last.error_code);
    var _missing = "";
    if (_ok) for (var _i = 0; _i < array_length(_fields); _i++) if (!struct_exists(_s.last, _fields[_i])) _missing += " " + _fields[_i];
    return check(_ok && _missing == "", _name + ": called once, " + taptap_status_name(_want)
        + (_missing == "" ? "" : ", missing" + _missing) + " (n=" + string(_s.n) + " " + tt_describe(_s.last) + ")");
};
// The listeners: every payload they got
heard = { achievement: [], leaderboard: [], compliance: [] };
listener_into = function(_array) { return method({ a: _array }, function(_r) { array_push(a, _r); }); };

wait_for = function(_name, _seconds) { return slot(_name).n == 0 && step_frames < _seconds * speed_fps; };

// ---------------------------------------------------------------------------------------------------------------------
// The steps: each runs every frame until it returns true. step_frames counts the frames of the current step.
// ---------------------------------------------------------------------------------------------------------------------
steps = [];

// 1. library
array_push(steps, function()
{
    log("platform " + platform + ", os_type " + string(os_type) + ", browser " + string(os_browser));
    var _v = taptap_get_version();
    if (!check(is_string(_v), "taptap_get_version returns a string")) { log("the extension is not loaded here: stopping"); step_index = 999; return true; }
    log("version: " + _v + ", backend: " + taptap_get_backend());
    check(string_pos("GMTapTap 1.0.0", _v) == 1, "version starts with GMTapTap 1.0.0");
    check(bool(taptap_is_supported()) == supported, "taptap_is_supported is " + string(supported));
    check(taptap_get_backend() == tt_expected_backend(), "taptap_get_backend is " + tt_expected_backend());
    check(is_string(taptap_get_last_error()), "taptap_get_last_error returns a string");
    check(!taptap_is_initialized(), "not initialized at start");
    check(taptap_compliance_get_age_range() == -1, "age range is -1 before compliance");
    check(taptap_compliance_get_remaining_time() == -1, "remaining time is -1 before compliance");
    return true;
});

// 2. before taptap_init
array_push(steps, function()
{
    if (step_frames == 0)
    {
        expect_status(taptap_login("public_profile", once("pre_login")), want_pre, "login before init");
        expect_status(taptap_get_current_account(once("pre_account")), want_pre, "get_current_account before init");
        expect_status(taptap_leaderboard_submit_score(GMTT_DEMO_LEADERBOARD, 10, once("pre_submit")), want_pre, "submit_score before init");
        expect_status(taptap_cloudsave_list(once("pre_saves")), want_pre, "cloudsave_list before init");
        expect_status(taptap_dlc_query("dlc_a", once("pre_dlc")), want_pre, "dlc_query before init");
        expect_status(taptap_compliance_check_payment_limit(600, once("pre_pay")), want_pre, "check_payment_limit before init");
        expect_status(taptap_achievement_unlock(GMTT_DEMO_ACHIEVEMENT), want_pre, "achievement_unlock before init");
        expect_status(taptap_leaderboard_open(GMTT_DEMO_LEADERBOARD, TapTapCollection.Public), want_pre, "leaderboard_open before init");
        expect_status(taptap_logout(), want_pre, "logout before init");
        check(string_length(taptap_get_last_error()) > 0, "last_error says why (" + taptap_get_last_error() + ")");
        // Listeners may be set any time, on every platform
        expect_status(taptap_achievement_set_listener(listener_into(heard.achievement)), TapTapStatus.Ok, "set achievement listener before init");
        expect_status(taptap_leaderboard_set_listener(listener_into(heard.leaderboard)), TapTapStatus.Ok, "set leaderboard listener before init");
        expect_status(taptap_compliance_set_listener(listener_into(heard.compliance)), TapTapStatus.Ok, "set compliance listener before init");
        expect_status(taptap_set_system_listener(function(_r) {}), TapTapStatus.Ok, "set system listener before init");
        expect_status(taptap_remove_listener(TapTapListener.System), TapTapStatus.Ok, "remove_listener(System)");
        expect_status(taptap_remove_listener(99), TapTapStatus.InvalidArgument, "remove_listener(99)");
        return false;
    }
    if (step_frames < 20) return false;
    called_once("pre_login", want_pre, ["account", "code"]);
    called_once("pre_account", want_pre, ["logged_in", "account"]);
    called_once("pre_submit", want_pre, ["leaderboard_id", "period_token", "new_best", "raw_score", "score_display"]);
    called_once("pre_saves", want_pre, ["saves"]);
    called_once("pre_dlc", want_pre, ["dlcs"]);
    called_once("pre_pay", want_pre, ["allow", "title", "description"]);
    check(is_undefined(slot("pre_login").last.account), "a failed login has account undefined");
    check(is_array(slot("pre_saves").last.saves) && array_length(slot("pre_saves").last.saves) == 0, "a failed list has saves = []");
    return true;
});

// 3. bad configs
array_push(steps, function()
{
    var _want = supported ? TapTapStatus.InvalidArgument : TapTapStatus.NotSupported;
    if (step_frames == 0)
    {
        var _c = new TapTapConfig();
        _c.client_id = ""; _c.client_token = GMTT_PLACEHOLDER_CLIENT_TOKEN; _c.region = TapTapRegion.CN;
        _c.pc_public_key = GMTT_PLACEHOLDER_PC_KEY;
        expect_status(taptap_init(_c, once("init_no_id")), _want, "init with an empty client_id");
        _c.client_id = GMTT_PLACEHOLDER_CLIENT_ID; _c.region = 7;
        expect_status(taptap_init(_c, once("init_region")), _want, "init with region 7");
        if (windows)
        {
            _c.region = TapTapRegion.CN; _c.pc_public_key = "";
            expect_status(taptap_init(_c, once("init_no_key")), TapTapStatus.InvalidArgument, "Windows: init without pc_public_key");
        }
        check(!taptap_is_initialized(), "still not initialized after bad configs");
        return false;
    }
    if (step_frames < 20) return false;
    called_once("init_no_id", _want, ["restart_required"]);
    called_once("init_region", _want, ["restart_required"]);
    if (windows) called_once("init_no_key", TapTapStatus.InvalidArgument, ["restart_required"]);
    return true;
});

// 4. taptap_init with placeholder keys
array_push(steps, function()
{
    if (step_frames == 0)
    {
        var _c = new TapTapConfig();
        _c.client_id = GMTT_PLACEHOLDER_CLIENT_ID; _c.client_token = GMTT_PLACEHOLDER_CLIENT_TOKEN; _c.region = TapTapRegion.CN;
        _c.pc_public_key = GMTT_PLACEHOLDER_PC_KEY;
        _c.pc_restart_if_necessary = false;   // never relaunch through TapTap PC from a test
        _c.enable_log = true;
        init_status = taptap_init(_c, once("init"));
        log("taptap_init -> " + taptap_status_name(init_status) + " " + string(taptap_get_last_error()));
        if (!supported) expect_status(init_status, TapTapStatus.NotSupported, "init on " + platform);
        else if (windows) expect_one_of(init_status, [TapTapStatus.PlatformNotFound, TapTapStatus.RestartRequired, TapTapStatus.SdkError, TapTapStatus.Ok],
                                        "Windows init (no TapTap PC client running)");
        else if (web) expect_one_of(init_status, [TapTapStatus.PlatformNotFound, TapTapStatus.Ok], "HTML5 init");
        else expect_status(init_status, TapTapStatus.Ok, platform + " init is accepted");
        return false;
    }
    if (wait_for("init", 20)) return false;
    var _s = slot("init");
    check(_s.n == 1, "init callback called once (" + tt_describe(_s.last) + ")");
    if (_s.n == 0) return true;
    if (init_status != TapTapStatus.Ok) check(_s.last.status == init_status, "init callback status = the returned status");
    check(is_bool(_s.last.restart_required), "init result has restart_required");
    initialized = taptap_is_initialized();
    check(initialized == (_s.last.status == TapTapStatus.Ok), "is_initialized matches the init result (" + string(initialized) + ")");
    if (web)
    {
        mock = initialized;
        if (!mock) skip("HTML5 success paths: open the page with ?taptap_mock=1 to run them against GMTapTap's fake tap");
    }
    if (windows && _s.last.status == TapTapStatus.PlatformNotFound) log("Windows: " + _s.last.error_message);
    if (windows && initialized) log("Windows: TapSDK PC started: TapTap PC is running and logged in on this machine");
    return true;
});

// 5. a second init
array_push(steps, function()
{
    if (!initialized) return true;
    if (step_frames == 0)
    {
        var _c = new TapTapConfig();
        _c.client_id = GMTT_PLACEHOLDER_CLIENT_ID; _c.client_token = GMTT_PLACEHOLDER_CLIENT_TOKEN; _c.region = TapTapRegion.CN;
        _c.pc_public_key = GMTT_PLACEHOLDER_PC_KEY;
        expect_status(taptap_init(_c, once("init_again")), TapTapStatus.AlreadyInitialized, "a second init");
        return false;
    }
    if (step_frames < 10) return false;
    called_once("init_again", TapTapStatus.AlreadyInitialized, ["restart_required"]);
    return true;
});

// 6. argument checks after init (these never reach TapTap)
array_push(steps, function()
{
    if (!initialized) { skip("argument checks after init: init did not succeed here"); return true; }
    if (step_frames == 0)
    {
        expect_status(taptap_achievement_unlock(""), TapTapStatus.InvalidArgument, "achievement_unlock(\"\")");
        expect_status(taptap_achievement_increment(GMTT_DEMO_ACHIEVEMENT, 0), TapTapStatus.InvalidArgument, "achievement_increment with 0 steps");
        expect_status(taptap_leaderboard_open("", TapTapCollection.Public), TapTapStatus.InvalidArgument, "leaderboard_open(\"\")");
        taptap_leaderboard_submit_score("", 5, once("submit_empty"));
        taptap_leaderboard_load_centered_scores(GMTT_DEMO_LEADERBOARD, TapTapCollection.Public, "", 0, once("centered_zero"));
        if (!web)
        {
            var _m = new TapTapArchiveMeta(); _m.name = "x"; _m.summary = "";
            taptap_cloudsave_create(_m, taptap_save_path("gmtaptap_no_such_file.sav"), "", once("save_missing_file"));
            taptap_dlc_query("", once("dlc_empty"));
            taptap_compliance_check_payment_limit(0, once("pay_zero"));
        }
        return false;
    }
    if (step_frames < 20) return false;
    called_once("submit_empty", TapTapStatus.InvalidArgument, ["leaderboard_id", "new_best"]);
    called_once("centered_zero", TapTapStatus.InvalidArgument, ["board", "scores"]);
    if (!web)
    {
        called_once("save_missing_file", TapTapStatus.InvalidArgument, ["archive"]);
        called_once("dlc_empty", TapTapStatus.InvalidArgument, ["dlcs"]);
        called_once("pay_zero", TapTapStatus.InvalidArgument, ["allow"]);
    }
    return true;
});

// 7. services that this platform doesn't have answer NotSupported, with their callbacks once
array_push(steps, function()
{
    if (!initialized) return true;
    if (step_frames == 0)
    {
        if (web)
        {
            expect_status(taptap_cloudsave_list(once("web_saves")), TapTapStatus.NotSupported, "HTML5 cloudsave_list");
            expect_status(taptap_get_current_account(once("web_account")), TapTapStatus.NotSupported, "HTML5 get_current_account");
            expect_status(taptap_dlc_query("dlc_a", once("web_dlc")), TapTapStatus.NotSupported, "HTML5 dlc_query");
            expect_status(taptap_moment_open(""), TapTapStatus.NotSupported, "HTML5 moment_open");
            expect_status(taptap_event_log("gm_test", ""), TapTapStatus.NotSupported, "HTML5 event_log");
            expect_status(taptap_compliance_startup("x"), TapTapStatus.NotSupported, "HTML5 compliance_startup");
        }
        else if (windows)
        {
            expect_status(taptap_moment_open(""), TapTapStatus.NotSupported, "Windows moment_open");
            expect_status(taptap_event_log("gm_test", ""), TapTapStatus.NotSupported, "Windows event_log");
            expect_status(taptap_review_open(), TapTapStatus.NotSupported, "Windows review_open");
            expect_status(taptap_leaderboard_show_user_profile("a", ""), TapTapStatus.NotSupported, "Windows show_user_profile");
        }
        else if (mobile)
        {
            expect_status(taptap_event_log("gm_test", ""), TapTapStatus.Ok, platform + " event_log");
            expect_status(taptap_event_log("gm_test", "{not json"), TapTapStatus.InvalidArgument, platform + " event_log with bad JSON");
            expect_status(taptap_event_add_common("{\"gm\":1}"), TapTapStatus.Ok, platform + " event_add_common");
            taptap_get_current_account(once("mobile_account"));
        }
        return false;
    }
    if (step_frames < 20) return false;
    if (web)
    {
        called_once("web_saves", TapTapStatus.NotSupported, ["saves"]);
        called_once("web_account", TapTapStatus.NotSupported, ["logged_in", "account"]);
        called_once("web_dlc", TapTapStatus.NotSupported, ["dlcs"]);
    }
    if (mobile)
    {
        called_once("mobile_account", TapTapStatus.Ok, ["logged_in", "account"]);
        log("logged in: " + string(slot("mobile_account").last.logged_in));
    }
    return true;
});

// 8. HTML5 with the mock: the success paths
array_push(steps, function()
{
    if (!mock) return true;
    if (step_frames == 0)
    {
        expect_status(taptap_login("public_profile", once("mock_login")), TapTapStatus.Ok, "mock login");
        expect_status(taptap_achievement_unlock(GMTT_DEMO_ACHIEVEMENT), TapTapStatus.Ok, "mock achievement_unlock");
        expect_status(taptap_achievement_unlock("missing_achievement"), TapTapStatus.Ok, "mock achievement_unlock (unknown id)");
        expect_status(taptap_achievement_increment("demo_steps", 2), TapTapStatus.Ok, "mock achievement_increment");
        expect_status(taptap_leaderboard_submit_score(GMTT_DEMO_LEADERBOARD, 100, once("mock_submit1")), TapTapStatus.Ok, "mock submit 100");
        return false;
    }
    if (step_frames == 1)
    {
        expect_status(taptap_login("public_profile", once("mock_login_busy")), TapTapStatus.Busy, "a second login while one runs");
        return false;
    }
    if (wait_for("mock_submit1", 5) || wait_for("mock_login", 5)) return false;
    if (step_frames < 30) return false;
    called_once("mock_login", TapTapStatus.Ok, ["account", "code"]);
    called_once("mock_login_busy", TapTapStatus.Busy, ["account", "code"]);
    check(string_length(slot("mock_login").last.code) > 0, "mock login gives a code (" + slot("mock_login").last.code + ")");
    called_once("mock_submit1", TapTapStatus.Ok, ["leaderboard_id", "period_token", "new_best", "raw_score", "score_display"]);
    var _r = slot("mock_submit1").last;
    check(_r.new_best && _r.raw_score == 100 && _r.leaderboard_id == GMTT_DEMO_LEADERBOARD, "submit 100: a new best of 100");
    var _ok = 0, _bad = 0, _steps = 0;
    for (var _i = 0; _i < array_length(heard.achievement); _i++)
    {
        var _a = heard.achievement[_i];
        if (_a.success && _a.achievement_id == GMTT_DEMO_ACHIEVEMENT) _ok++;
        if (!_a.success && _a.achievement_id == "missing_achievement" && _a.status == TapTapStatus.SdkError) _bad++;
        if (_a.success && _a.achievement_id == "demo_steps") _steps = _a.current_steps;
    }
    check(_ok == 1, "achievement listener: the unlock arrived once");
    check(_bad == 1, "achievement listener: the unknown id arrived as a failure");
    check(_steps == 2, "achievement listener: current_steps 2 after +2");
    return true;
});

array_push(steps, function()
{
    if (!mock) return true;
    if (step_frames == 0)
    {
        taptap_leaderboard_submit_score(GMTT_DEMO_LEADERBOARD, 50, once("mock_submit2"));
        taptap_leaderboard_load_scores(GMTT_DEMO_LEADERBOARD, TapTapCollection.Public, "", "", once("mock_scores"));
        taptap_leaderboard_load_player_score(GMTT_DEMO_LEADERBOARD, TapTapCollection.Public, "", once("mock_mine"));
        taptap_leaderboard_load_centered_scores(GMTT_DEMO_LEADERBOARD, TapTapCollection.Friends, "", 5, once("mock_centered"));
        taptap_leaderboard_load_scores("missing_board", TapTapCollection.Public, "", "", once("mock_missing"));
        expect_status(taptap_leaderboard_open(GMTT_DEMO_LEADERBOARD, TapTapCollection.Public), TapTapStatus.Ok, "mock leaderboard_open");
        return false;
    }
    if (wait_for("mock_missing", 5) || step_frames < 30) return false;
    called_once("mock_submit2", TapTapStatus.Ok, ["new_best", "raw_score"]);
    check(!slot("mock_submit2").last.new_best && slot("mock_submit2").last.raw_score == 100, "submit 50 after 100: not a new best, raw_score stays 100");
    called_once("mock_scores", TapTapStatus.Ok, ["board", "scores", "next_page"]);
    var _sc = slot("mock_scores").last;
    check(is_struct(_sc.board) && _sc.board.leaderboard_id == GMTT_DEMO_LEADERBOARD && _sc.board.period_token != "", "load_scores: the board struct");
    check(array_length(_sc.scores) == 1 && _sc.scores[0].score == 100 && _sc.scores[0].rank == 1 && _sc.scores[0].open_id != "", "load_scores: one score of 100 at rank 1");
    check(_sc.next_page == "", "load_scores: no next page");
    called_once("mock_mine", TapTapStatus.Ok, ["board", "score"]);
    check(is_struct(slot("mock_mine").last.score) && slot("mock_mine").last.score.score == 100, "load_player_score: 100");
    called_once("mock_centered", TapTapStatus.Ok, ["board", "scores"]);
    called_once("mock_missing", TapTapStatus.SdkError, ["board", "scores", "next_page"]);
    check(slot("mock_missing").last.error_code == 500001, "an unknown board fails with TapTap's code 500001");
    return true;
});

// 9. every one-shot callback once (wait so a late second call would show), then shutdown
array_push(steps, function()
{
    if (step_frames < 2 * speed_fps) return false;
    var _names = struct_get_names(calls);
    array_sort(_names, true);
    var _bad = "";
    for (var _i = 0; _i < array_length(_names); _i++) if (calls[$ _names[_i]].n != 1) _bad += " " + _names[_i] + "=" + string(calls[$ _names[_i]].n);
    check(_bad == "", "every one of " + string(array_length(_names)) + " one-shot callbacks ran exactly once" + _bad);
    log("listeners heard: achievement " + string(array_length(heard.achievement)) + ", leaderboard " + string(array_length(heard.leaderboard))
        + ", compliance " + string(array_length(heard.compliance)));
    taptap_shutdown();
    if (!mobile) check(!taptap_is_initialized(), "not initialized after taptap_shutdown");
    if (!mobile) skip(platform + ": login, compliance, cloud save, achievements and leaderboards against TapTap need a TapTap account (TESTING.md)");
    else skip(platform + ": login and every TapTap service need a TapTap account and a person (TESTING.md)");
    return true;
});
