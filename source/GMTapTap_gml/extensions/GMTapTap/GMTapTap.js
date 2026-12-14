// GMTapTap for HTML5: TapTap H5 mini-games (TapTap 小游戏, H5 type).
//
// A GameMaker HTML5 build uploaded to TapTap as an H5 mini-game runs inside TapTap's app, which injects a global `tap`
// object (the mini-game API: tap.login, tap.createAchievementManager, tap.getLeaderboardManager, ...). This file maps
// GMTapTap's functions onto it. In an ordinary browser there is no `tap`: taptap_init answers PlatformNotFound and
// every other call NotInitialized, and every one-shot callback is still called exactly once.
//
// What H5 mini-games have here: init, login (a code for your server's code2Session), achievements, leaderboards.
// Compliance, cloud save (files through tap.getFileSystemManager, not GameMaker's), moments, DLC, events, update and
// review answer TapTapStatus.NotSupported.
//
// Test mock: with ?taptap_mock=1 in the page URL (or window.GMTAPTAP_MOCK = true before the game starts) and no real
// `tap`, a small fake `tap` is installed so the success paths can be tested in a browser. It never runs inside TapTap.
//
// Wire format: GMTapTap's GML wrappers (scripts/GMTapTap_API, made by extgen) write each call's arguments into an
// ExtensionCore buffer and pass its address; in the browser runner that is the buffer's ArrayBuffer, so this file
// reads the same bytes the native code reads (little endian; string = u32 length + bytes + NUL; bool = 1 byte;
// optional = presence byte; struct = fields in order; callback = u64 handle). Status codes go into the return buffer
// as an s32. Callbacks are queued here and handed to ExtensionCore through __EXT_NATIVE__GMTapTap_invocation_handler.

(function () {
    "use strict";

    var VERSION = "GMTapTap 1.0.0 (HTML5)";

    // TapTapStatus
    var OK = 0, NOT_INITIALIZED = -1, NOT_SUPPORTED = -2, INVALID_ARGUMENT = -3, ALREADY_INITIALIZED = -4,
        BUSY = -6, NOT_LOGGED_IN = -7, CANCELLED = -8, PLATFORM_NOT_FOUND = -10, SDK_ERROR = -100;
    // TapTapListener
    var L_SYSTEM = 0, L_COMPLIANCE = 1, L_ACHIEVEMENT = 2, L_LEADERBOARD = 3, L_CLOUDSAVE = 4, L_OWNERSHIP = 5,
        L_MOMENT = 6, L_COUNT = 7;
    var MAX_PENDING = 32;
    // ExtensionCore wire tags
    var T_STRUCT = 255, T_ARRAY = 254, T_UNDEFINED = 251, T_BOOL = 10, T_STRING = 11, T_F64 = 9, T_S32 = 6;

    var enc = (typeof TextEncoder !== "undefined") ? new TextEncoder() : null;
    var dec = (typeof TextDecoder !== "undefined") ? new TextDecoder() : null;

    var st = {
        lastError: "",
        queue: [],
        listeners: [],
        pending: [],
        initialized: false,
        loginRunning: false,
        achievements: null,
        leaderboards: null,
        mock: false
    };
    for (var i = 0; i < L_COUNT; i++) { st.listeners.push(null); st.pending.push([]); }

    function fail(code, fn, what) {
        st.lastError = fn + ": " + what;
        console.warn("GMTapTap: " + st.lastError);
        return code;
    }
    function ok() { st.lastError = ""; return OK; }

    // -----------------------------------------------------------------------------------------------------------------
    // Reading arguments
    // -----------------------------------------------------------------------------------------------------------------

    function toArrayBuffer(p) {
        if (p instanceof ArrayBuffer) return p;
        if (p && p.buffer instanceof ArrayBuffer) return p.buffer;
        return null;
    }

    function Reader(p) {
        var ab = toArrayBuffer(p);
        this.ok = ab !== null;
        this.v = this.ok ? new DataView(ab) : null;
        this.b = this.ok ? new Uint8Array(ab) : null;
        this.p = 0;
    }
    Reader.prototype.u8 = function () { return this.v.getUint8(this.p++); };
    Reader.prototype.bool = function () { return this.u8() !== 0; };
    Reader.prototype.s32 = function () { var x = this.v.getInt32(this.p, true); this.p += 4; return x; };
    Reader.prototype.u32 = function () { var x = this.v.getUint32(this.p, true); this.p += 4; return x; };
    Reader.prototype.f64 = function () { var x = this.v.getFloat64(this.p, true); this.p += 8; return x; };
    Reader.prototype.u64 = function () {          // kept as two halves: written back unchanged
        var lo = this.v.getUint32(this.p, true), hi = this.v.getUint32(this.p + 4, true);
        this.p += 8;
        return { lo: lo, hi: hi };
    };
    Reader.prototype.str = function () {
        var n = this.u32(), s;
        if (dec) s = dec.decode(this.b.subarray(this.p, this.p + n));
        else { s = ""; for (var k = 0; k < n; k++) s += String.fromCharCode(this.b[this.p + k]); }
        this.p += n + 1;                         // + the NUL buffer_string writes
        return s;
    };
    Reader.prototype.opt = function (read) { return this.bool() ? read.call(this) : undefined; };

    // Writes an s32 status into the GML return buffer
    function ret(p, status) {
        var ab = toArrayBuffer(p);
        if (ab && ab.byteLength >= 4) new DataView(ab).setInt32(0, status, true);
        return 0;
    }

    // -----------------------------------------------------------------------------------------------------------------
    // Callback packets (the same bytes as gm::wire on the other platforms)
    // -----------------------------------------------------------------------------------------------------------------

    function Sink() { this.bytes = []; }
    Sink.prototype.u8 = function (x) { this.bytes.push(x & 255); };
    Sink.prototype.u16 = function (x) { this.bytes.push(x & 255, (x >>> 8) & 255); };
    Sink.prototype.u32 = function (x) { this.bytes.push(x & 255, (x >>> 8) & 255, (x >>> 16) & 255, (x >>> 24) & 255); };
    Sink.prototype.f64 = function (x) {
        var b = new Uint8Array(new Float64Array([+x || 0]).buffer);
        for (var k = 0; k < 8; k++) this.bytes.push(b[k]);
    };
    Sink.prototype.u64 = function (h) { this.u32(h.lo); this.u32(h.hi); };
    Sink.prototype.rawStr = function (s) {
        s = (s === undefined || s === null) ? "" : String(s);
        var e;
        if (enc) e = enc.encode(s);
        else { e = []; for (var k = 0; k < s.length; k++) e.push(s.charCodeAt(k) & 127); }
        this.u32(e.length);
        for (var j = 0; j < e.length; j++) this.bytes.push(e[j]);
        this.bytes.push(0);
    };
    // A tagged value: string, number (f64, or s32 when wrapped with S32()), bool, undefined, plain object, array
    function S32(v) { return { __s32: v | 0 }; }
    Sink.prototype.value = function (v) {
        if (v === undefined || v === null) { this.u8(T_UNDEFINED); return; }
        if (typeof v === "boolean") { this.u8(T_BOOL); this.u8(v ? 1 : 0); return; }
        if (typeof v === "string") { this.u8(T_STRING); this.rawStr(v); return; }
        if (typeof v === "number") { this.u8(T_F64); this.f64(v); return; }
        if (typeof v === "object" && "__s32" in v) {
            this.u8(T_S32);
            var b = [v.__s32 & 255, (v.__s32 >>> 8) & 255, (v.__s32 >>> 16) & 255, (v.__s32 >>> 24) & 255];
            for (var k = 0; k < 4; k++) this.bytes.push(b[k]);
            return;
        }
        if (Array.isArray(v)) {
            this.u8(T_ARRAY); this.u16(v.length);
            for (var a = 0; a < v.length; a++) this.value(v[a]);
            return;
        }
        var keys = Object.keys(v);
        this.u8(T_STRUCT); this.u16(keys.length);
        for (var n = 0; n < keys.length; n++) { this.value(keys[n]); this.value(v[keys[n]]); }
    };

    function callHandle(h, payload) {
        var s = new Sink();
        s.u64(h); s.u8(1);                        // command 1: execute
        s.u8(T_ARRAY); s.u16(1);                  // one argument: the result struct
        s.value(payload);
        st.queue.push(s.bytes);
    }
    function releaseHandle(h) {
        var s = new Sink();
        s.u64(h); s.u8(2);                        // command 2: release
        st.queue.push(s.bytes);
    }
    function result(status, message, code, extra) {
        var r = { success: status === OK, status: S32(status), error_code: +code || 0, error_message: message || "" };
        if (extra) for (var k in extra) if (Object.prototype.hasOwnProperty.call(extra, k)) r[k] = extra[k];
        return r;
    }
    // A one-shot callback: called once, then released
    function answer(h, status, message, code, extra) {
        callHandle(h, result(status, message, code, extra));
        releaseHandle(h);
    }
    // Fails a one-shot call: records the error, answers the callback, returns the status
    function failCb(h, status, fn, what, extra) {
        fail(status, fn, what);
        answer(h, status, st.lastError, 0, extra);
        return status;
    }
    // A guard so an SDK that calls back twice (or success and fail) answers GML once
    function once(f) {
        var done = false;
        return function () { if (done) return; done = true; f.apply(null, arguments); };
    }

    function deliver(kind, payload) {
        var h = st.listeners[kind];
        if (h) { callHandle(h, payload); return; }
        var q = st.pending[kind];
        q.push(payload);
        while (q.length > MAX_PENDING) q.shift();
    }

    function setListener(kind, h) {
        if (st.listeners[kind]) releaseHandle(st.listeners[kind]);
        st.listeners[kind] = h;
        var q = st.pending[kind].splice(0);
        for (var k = 0; k < q.length; k++) callHandle(h, q[k]);
        return ok();
    }

    // -----------------------------------------------------------------------------------------------------------------
    // The `tap` object
    // -----------------------------------------------------------------------------------------------------------------

    function tapApi() {
        return (typeof tap !== "undefined" && tap && typeof tap === "object") ? tap : null;   // eslint-disable-line no-undef
    }

    function mockWanted() {
        try {
            if (typeof window === "undefined") return false;
            if (window.GMTAPTAP_MOCK === true) return true;
            return /[?&]taptap_mock=1(&|$)/.test(String(window.location && window.location.search));
        } catch (e) { return false; }
    }

    // A tiny fake `tap` for tests in an ordinary browser (see the header). Leaderboard and achievement ids that start
    // with "missing" fail like unknown ids do in TapTap.
    function installMock() {
        var later = function (f) { setTimeout(f, 30); };
        var achListeners = [], steps = {}, boards = {};
        var ach = {
            registerListener: function (l) { achListeners.push(l); },
            unregisterListener: function (l) { achListeners = achListeners.filter(function (x) { return x !== l; }); },
            unlockAchievement: function (o) {
                later(function () {
                    achListeners.forEach(function (l) {
                        if (/^missing/.test(o.achievementId)) { if (l.onAchievementFailure) l.onAchievementFailure(o.achievementId, 80020, "achievement not found"); }
                        else if (l.onAchievementSuccess) l.onAchievementSuccess(0, { achievementId: o.achievementId, achievementName: "Mock " + o.achievementId, achievementType: 0 });
                    });
                });
            },
            incrementAchievement: function (o) {
                steps[o.achievementId] = (steps[o.achievementId] || 0) + o.steps;
                later(function () {
                    achListeners.forEach(function (l) {
                        if (l.onAchievementSuccess) l.onAchievementSuccess(0, { achievementId: o.achievementId, achievementName: "Mock " + o.achievementId, achievementType: 0, currentStep: steps[o.achievementId] });
                    });
                });
            },
            showAchievements: function () {}
        };
        function board(id) { return { id: id, name: "Mock " + id, period: { periodToken: "mock-period", display: "Mock period" } }; }
        function scoreOf(id) {
            var s = boards[id];
            return s === undefined ? null : { rank: 1, rankDisplay: "1", score: s, scoreDisplay: String(s), user: { name: "Mock player", avatar: { url: "" }, openid: "mock_openid", unionid: "mock_unionid" } };
        }
        var lb = {
            openLeaderboard: function (o) { later(function () { if (o.callback && o.callback.onSuccess) o.callback.onSuccess({}); }); },
            submitScores: function (o) {
                later(function () {
                    var it = o.scores[0];
                    if (/^missing/.test(it.leaderboardId)) { o.callback.onFailure(500001, "leaderboard not found"); return; }
                    var prev = boards[it.leaderboardId], best = prev === undefined || it.score > prev;
                    if (best) boards[it.leaderboardId] = Math.floor(it.score);
                    o.callback.onSuccess({ results: [{ leaderboardId: it.leaderboardId, openid: "mock_openid", unionid: "mock_unionid", periodToken: "mock-period",
                        scoreResult: { newBest: best, rawScore: boards[it.leaderboardId], scoreDisplay: String(boards[it.leaderboardId]) } }] });
                });
            },
            loadLeaderboardScores: function (o) {
                later(function () {
                    if (/^missing/.test(o.leaderboardId)) { o.callback.onFailure(500001, "leaderboard not found"); return; }
                    var s = scoreOf(o.leaderboardId);
                    o.callback.onSuccess({ leaderboard: board(o.leaderboardId), scores: s ? [s] : [], isTruncated: false, nextContinuationToken: "" });
                });
            },
            loadCurrentPlayerLeaderboardScore: function (o) {
                later(function () {
                    if (/^missing/.test(o.leaderboardId)) { o.callback.onFailure(500001, "leaderboard not found"); return; }
                    o.callback.onSuccess({ leaderboard: board(o.leaderboardId), currentUserScore: scoreOf(o.leaderboardId) });
                });
            },
            loadPlayerCenteredScores: function (o) {
                later(function () {
                    if (/^missing/.test(o.leaderboardId)) { o.callback.onFailure(500001, "leaderboard not found"); return; }
                    var s = scoreOf(o.leaderboardId);
                    o.callback.onSuccess({ leaderboard: board(o.leaderboardId), scores: s ? [s] : [] });
                });
            }
        };
        window.tap = {
            __gmtaptapMock: true,
            login: function (o) { setTimeout(function () { if (o.success) o.success({ code: "mock_code_" + Date.now() }); if (o.complete) o.complete(); }, 400); },
            createAchievementManager: function () { return ach; },
            getLeaderboardManager: function () { return lb; }
        };
        st.mock = true;
        console.log("GMTapTap: test mock of the TapTap H5 `tap` API installed (?taptap_mock=1)");
    }

    function errText(e) {
        if (!e) return "unknown error";
        if (typeof e === "string") return e;
        return e.errMsg || e.message || e.msg || JSON.stringify(e);
    }

    function avatarUrl(a) {
        if (!a) return "";
        if (typeof a === "string") return a;
        return a.url || a.uri || "";
    }

    function boardStruct(b) {
        if (!b) return undefined;
        var p = b.period || {};
        return { leaderboard_id: b.id || "", name: b.name || "", period_token: p.periodToken || "", period_display: p.display || "" };
    }

    function scoreStruct(s) {
        var u = s.user || {};
        return {
            rank: +s.rank || 0, rank_display: s.rankDisplay !== undefined ? String(s.rankDisplay) : String(s.rank || ""),
            score: +s.score || 0, score_display: s.scoreDisplay !== undefined ? String(s.scoreDisplay) : String(s.score || ""),
            submitted_time: +(s.scoreSubmittedTime || s.submittedTime) || 0,
            name: u.name || "", avatar: avatarUrl(u.avatar), open_id: u.openid || "", union_id: u.unionid || ""
        };
    }

    function scoresArray(list) {
        var out = [];
        if (!Array.isArray(list)) return out;
        for (var k = 0; k < list.length && k < 1000; k++) if (list[k]) out.push(scoreStruct(list[k]));
        return out;
    }

    function collectionName(c) { return c === 1 ? "friends" : "public"; }

    function leaderboardStatus(code) { return code === 500102 ? NOT_LOGGED_IN : SDK_ERROR; }

    // -----------------------------------------------------------------------------------------------------------------
    // Entry points (externalName = __EXT_NATIVE__<function>)
    // -----------------------------------------------------------------------------------------------------------------

    var api = {};

    api.__EXT_NATIVE__taptap_is_supported = function () { return 1; };
    api.__EXT_NATIVE__taptap_get_version = function () { return VERSION; };
    api.__EXT_NATIVE__taptap_get_backend = function () { return "minigame"; };
    api.__EXT_NATIVE__taptap_get_last_error = function () { return st.lastError; };
    api.__EXT_NATIVE__taptap_is_initialized = function () { return st.initialized ? 1 : 0; };

    api.__EXT_NATIVE__taptap_shutdown = function () {
        for (var k = 0; k < L_COUNT; k++) {
            if (st.listeners[k]) releaseHandle(st.listeners[k]);
            st.listeners[k] = null;
            st.pending[k].length = 0;
        }
        st.initialized = false;
        return 0;
    };

    var X_INIT = { restart_required: false };

    api.__EXT_NATIVE__taptap_init = function (args, len, rp, rs) {
        var fn = "taptap_init";
        var r = new Reader(args); if (!r.ok) return ret(rp, fail(SDK_ERROR, fn, "no argument buffer"));
        var c = {};
        c.client_id = r.str();
        c.client_token = r.str();
        c.region = r.s32();
        c.enable_log = r.opt(r.bool);
        c.portrait = r.opt(r.bool);
        c.preferred_language = r.opt(r.s32);
        c.game_version = r.opt(r.str);
        c.channel = r.opt(r.str);
        c.enable_event = r.opt(r.bool);
        c.compliance_show_switch_account = r.opt(r.bool);
        c.compliance_use_age_range = r.opt(r.bool);
        c.achievement_toast = r.opt(r.bool);
        c.pc_public_key = r.opt(r.str);
        c.pc_restart_if_necessary = r.opt(r.bool);
        var h = r.u64();

        if (st.initialized) return ret(rp, failCb(h, ALREADY_INITIALIZED, fn, "already initialized", X_INIT));
        if (!c.client_id) return ret(rp, failCb(h, INVALID_ARGUMENT, fn, "client_id is empty", X_INIT));
        if (c.region !== 0 && c.region !== 1) return ret(rp, failCb(h, INVALID_ARGUMENT, fn, "region must be TapTapRegion.CN or .Global", X_INIT));
        if (!tapApi() && mockWanted()) installMock();
        var T = tapApi();
        if (!T) return ret(rp, failCb(h, PLATFORM_NOT_FOUND, fn, "not running inside TapTap (no `tap` object: upload the game as a TapTap H5 mini-game)", X_INIT));
        try {
            if (typeof T.createAchievementManager === "function") {
                st.achievements = T.createAchievementManager({ toastEnable: c.achievement_toast !== false });
                if (st.achievements && typeof st.achievements.registerListener === "function") {
                    st.achievements.registerListener({
                        onAchievementSuccess: function (code, a) {
                            a = a || {};
                            deliver(L_ACHIEVEMENT, result(OK, "", 0, {
                                code: S32(code || 0), achievement_id: a.achievementId || "", name: a.achievementName || "",
                                platinum: a.achievementType === 1, current_steps: +(a.currentStep || a.currentSteps) || 0,
                                newly_unlocked: code !== 70002
                            }));
                        },
                        onAchievementFailure: function (id, code, msg) {
                            deliver(L_ACHIEVEMENT, result(SDK_ERROR, msg || "", code, {
                                code: S32(code || 0), achievement_id: id || "", name: "", platinum: false, current_steps: 0,
                                newly_unlocked: false
                            }));
                        }
                    });
                }
            }
            if (typeof T.getLeaderboardManager === "function") st.leaderboards = T.getLeaderboardManager();
        } catch (e) {
            return ret(rp, failCb(h, SDK_ERROR, fn, String(e), X_INIT));
        }
        st.initialized = true;
        st.lastError = "";
        answer(h, OK, "", 0, X_INIT);
        return ret(rp, OK);
    };

    function notInit(fn) { return fail(NOT_INITIALIZED, fn, "call taptap_init first"); }
    function unsupported(fn) { return fail(NOT_SUPPORTED, fn, "not available in TapTap H5 mini-games"); }

    // Reads a callback-only argument buffer and answers NotSupported (or NotInitialized)
    function unsupportedCb(fn, extra) {
        return function (args, len, rp, rs) {
            var r = new Reader(args); if (!r.ok) return ret(rp, SDK_ERROR);
            return ret(rp, failCb(r.u64(), st.initialized ? NOT_SUPPORTED : NOT_INITIALIZED, fn,
                                  st.initialized ? "not available in TapTap H5 mini-games" : "call taptap_init first", extra));
        };
    }

    api.__EXT_NATIVE__taptap_set_system_listener = function (args, len, rp, rs) {
        var r = new Reader(args); if (!r.ok) return ret(rp, SDK_ERROR);
        return ret(rp, setListener(L_SYSTEM, r.u64()));
    };
    api.__EXT_NATIVE__taptap_remove_listener = function (args, len, rp, rs) {
        var r = new Reader(args); if (!r.ok) return ret(rp, SDK_ERROR);
        var k = r.s32();
        if (k < 0 || k >= L_COUNT) return ret(rp, fail(INVALID_ARGUMENT, "taptap_remove_listener", "unknown TapTapListener"));
        if (st.listeners[k]) releaseHandle(st.listeners[k]);
        st.listeners[k] = null;
        st.pending[k].length = 0;
        return ret(rp, ok());
    };
    function listenerSetter(kind) {
        return function (args, len, rp, rs) {
            var r = new Reader(args); if (!r.ok) return ret(rp, SDK_ERROR);
            return ret(rp, setListener(kind, r.u64()));
        };
    }
    api.__EXT_NATIVE__taptap_compliance_set_listener = listenerSetter(L_COMPLIANCE);
    api.__EXT_NATIVE__taptap_achievement_set_listener = listenerSetter(L_ACHIEVEMENT);
    api.__EXT_NATIVE__taptap_leaderboard_set_listener = listenerSetter(L_LEADERBOARD);
    api.__EXT_NATIVE__taptap_cloudsave_set_listener = listenerSetter(L_CLOUDSAVE);
    api.__EXT_NATIVE__taptap_license_set_listener = listenerSetter(L_OWNERSHIP);
    api.__EXT_NATIVE__taptap_moment_set_listener = listenerSetter(L_MOMENT);

    // ---- login
    var X_LOGIN = { account: undefined, code: "" };

    api.__EXT_NATIVE__taptap_login = function (args, len, rp, rs) {
        var fn = "taptap_login";
        var r = new Reader(args); if (!r.ok) return ret(rp, SDK_ERROR);
        r.str();                                  // scopes: tap.login has none
        var h = r.u64();
        if (!st.initialized) return ret(rp, failCb(h, NOT_INITIALIZED, fn, "call taptap_init first", X_LOGIN));
        if (st.loginRunning) return ret(rp, failCb(h, BUSY, fn, "a login is already running", X_LOGIN));
        var T = tapApi();
        if (!T || typeof T.login !== "function") return ret(rp, failCb(h, NOT_SUPPORTED, fn, "tap.login is missing", X_LOGIN));
        st.loginRunning = true;
        var done = once(function (status, msg, code, extra) {
            st.loginRunning = false;
            if (status === OK) st.lastError = ""; else st.lastError = fn + ": " + msg;
            answer(h, status, status === OK ? "" : st.lastError, code, extra);
        });
        try {
            T.login({
                timeout: 30000,
                success: function (res) {
                    if (res && res.code) done(OK, "", 0, { account: undefined, code: String(res.code) });
                    else done(SDK_ERROR, "tap.login gave no code", 0, X_LOGIN);
                },
                fail: function (err) {
                    var m = errText(err);
                    done(/cancel/i.test(m) ? CANCELLED : SDK_ERROR, m, (err && err.errno) || 0, X_LOGIN);
                }
            });
        } catch (e) {
            done(SDK_ERROR, String(e), 0, X_LOGIN);
        }
        return ret(rp, ok());
    };
    api.__EXT_NATIVE__taptap_get_current_account = unsupportedCb("taptap_get_current_account", { logged_in: false, account: undefined });
    api.__EXT_NATIVE__taptap_logout = function (rp) {
        return ret(rp, st.initialized ? unsupported("taptap_logout") : notInit("taptap_logout"));
    };

    // ---- compliance (TapTap applies anti-addiction to mini-games itself)
    api.__EXT_NATIVE__taptap_compliance_startup = function (id, rp) {
        return ret(rp, st.initialized ? unsupported("taptap_compliance_startup") : notInit("taptap_compliance_startup"));
    };
    api.__EXT_NATIVE__taptap_compliance_exit = function (rp) {
        return ret(rp, st.initialized ? unsupported("taptap_compliance_exit") : notInit("taptap_compliance_exit"));
    };
    api.__EXT_NATIVE__taptap_compliance_get_age_range = function () { return -1; };
    api.__EXT_NATIVE__taptap_compliance_get_remaining_time = function () { return -1; };
    api.__EXT_NATIVE__taptap_compliance_check_payment_limit = function (args, len, rp, rs) {
        var r = new Reader(args); if (!r.ok) return ret(rp, SDK_ERROR);
        r.s32();
        return ret(rp, failCb(r.u64(), st.initialized ? NOT_SUPPORTED : NOT_INITIALIZED, "taptap_compliance_check_payment_limit",
                              st.initialized ? "not available in TapTap H5 mini-games" : "call taptap_init first",
                              { allow: false, title: "", description: "" }));
    };
    api.__EXT_NATIVE__taptap_compliance_submit_payment = function (args, len, rp, rs) {
        var r = new Reader(args); if (!r.ok) return ret(rp, SDK_ERROR);
        r.s32();
        return ret(rp, failCb(r.u64(), st.initialized ? NOT_SUPPORTED : NOT_INITIALIZED, "taptap_compliance_submit_payment",
                              st.initialized ? "not available in TapTap H5 mini-games" : "call taptap_init first", null));
    };

    // ---- achievements
    function achievementCall(fn, call) {
        if (!st.initialized) return notInit(fn);
        if (!st.achievements) return fail(NOT_SUPPORTED, fn, "tap.createAchievementManager is missing (base library < 1.5.0)");
        try { call(st.achievements); } catch (e) { return fail(SDK_ERROR, fn, String(e)); }
        return ok();
    }
    api.__EXT_NATIVE__taptap_achievement_unlock = function (id, rp) {
        if (!id) return ret(rp, fail(st.initialized ? INVALID_ARGUMENT : NOT_INITIALIZED, "taptap_achievement_unlock",
                                     st.initialized ? "achievement_id is empty" : "call taptap_init first"));
        return ret(rp, achievementCall("taptap_achievement_unlock", function (m) { m.unlockAchievement({ achievementId: String(id) }); }));
    };
    api.__EXT_NATIVE__taptap_achievement_increment = function (id, steps, rp) {
        var fn = "taptap_achievement_increment";
        id = id ? String(id) : ""; steps = Math.trunc(+steps || 0);
        if (!st.initialized) return ret(rp, notInit(fn));
        if (!id || steps <= 0) return ret(rp, fail(INVALID_ARGUMENT, fn, "needs an achievement_id and steps > 0"));
        return ret(rp, achievementCall(fn, function (m) { m.incrementAchievement({ achievementId: id, steps: steps }); }));
    };
    api.__EXT_NATIVE__taptap_achievement_show = function (rp) {
        return ret(rp, achievementCall("taptap_achievement_show", function (m) { m.showAchievements(); }));
    };
    api.__EXT_NATIVE__taptap_achievement_set_toast_enabled = function (enabled, rp) {
        var fn = "taptap_achievement_set_toast_enabled";
        if (!st.initialized) return ret(rp, notInit(fn));
        if (!st.achievements || typeof st.achievements.setToastEnable !== "function")
            return ret(rp, fail(NOT_SUPPORTED, fn, "H5 mini-games set the toast once, with TapTapConfig.achievement_toast"));
        return ret(rp, achievementCall(fn, function (m) { m.setToastEnable(!!enabled); }));
    };

    // ---- leaderboards
    var X_SUBMIT = { leaderboard_id: "", period_token: "", new_best: false, raw_score: 0, score_display: "" };
    var X_SCORES = { board: undefined, scores: [], next_page: "" };
    var X_PLAYER = { board: undefined, score: undefined };
    var X_CENTERED = { board: undefined, scores: [] };

    // Runs a leaderboard request; build(res) makes the result fields, extra is what a failure carries
    function leaderboardRequest(fn, h, extra, call, build) {
        if (!st.initialized) return failCb(h, NOT_INITIALIZED, fn, "call taptap_init first", extra);
        if (!st.leaderboards) return failCb(h, NOT_SUPPORTED, fn, "tap.getLeaderboardManager is missing", extra);
        var done = once(function (status, msg, code, fields) {
            if (status === OK) st.lastError = ""; else st.lastError = fn + ": " + msg;
            answer(h, status, status === OK ? "" : st.lastError, code, fields);
        });
        var callback = {
            onSuccess: function (res) {
                var fields;
                try { fields = build(res || {}); } catch (e) { done(SDK_ERROR, String(e), 0, extra); return; }
                done(OK, "", 0, fields);
            },
            onFailure: function (code, msg) { done(leaderboardStatus(code), msg || ("error " + code), code, extra); }
        };
        try { call(st.leaderboards, callback); } catch (e) { done(SDK_ERROR, String(e), 0, extra); }
        return ok();
    }

    api.__EXT_NATIVE__taptap_leaderboard_open = function (args, len, rp, rs) {
        var fn = "taptap_leaderboard_open";
        var r = new Reader(args); if (!r.ok) return ret(rp, SDK_ERROR);
        var id = r.str(), coll = r.s32();
        if (!st.initialized) return ret(rp, notInit(fn));
        if (!id) return ret(rp, fail(INVALID_ARGUMENT, fn, "leaderboard_id is empty"));
        if (!st.leaderboards) return ret(rp, fail(NOT_SUPPORTED, fn, "tap.getLeaderboardManager is missing"));
        try {
            st.leaderboards.openLeaderboard({
                leaderboardId: id, collection: collectionName(coll),
                callback: {
                    onSuccess: function () {},
                    onFailure: function (code, msg) { deliver(L_LEADERBOARD, { code: S32(code || 0), message: msg || "" }); }
                }
            });
        } catch (e) { return ret(rp, fail(SDK_ERROR, fn, String(e))); }
        return ret(rp, ok());
    };

    api.__EXT_NATIVE__taptap_leaderboard_submit_score = function (args, len, rp, rs) {
        var fn = "taptap_leaderboard_submit_score";
        var r = new Reader(args); if (!r.ok) return ret(rp, SDK_ERROR);
        var id = r.str(), score = r.f64(), h = r.u64();
        if (st.initialized && !id) return ret(rp, failCb(h, INVALID_ARGUMENT, fn, "leaderboard_id is empty", X_SUBMIT));
        return ret(rp, leaderboardRequest(fn, h, X_SUBMIT, function (m, cb) {
            m.submitScores({ scores: [{ leaderboardId: id, score: Math.trunc(score) }], callback: cb });
        }, function (res) {
            var it = (res.results && res.results[0]) || {};
            var sr = it.scoreResult || {};
            return {
                leaderboard_id: it.leaderboardId || id, period_token: it.periodToken || "", new_best: !!sr.newBest,
                raw_score: +sr.rawScore || 0, score_display: sr.scoreDisplay !== undefined ? String(sr.scoreDisplay) : ""
            };
        }));
    };

    api.__EXT_NATIVE__taptap_leaderboard_load_scores = function (args, len, rp, rs) {
        var fn = "taptap_leaderboard_load_scores";
        var r = new Reader(args); if (!r.ok) return ret(rp, SDK_ERROR);
        var id = r.str(), coll = r.s32(), page = r.str(), period = r.str(), h = r.u64();
        if (st.initialized && !id) return ret(rp, failCb(h, INVALID_ARGUMENT, fn, "leaderboard_id is empty", X_SCORES));
        return ret(rp, leaderboardRequest(fn, h, X_SCORES, function (m, cb) {
            var o = { leaderboardId: id, collection: collectionName(coll), callback: cb };
            if (page) o.continuationToken = page;
            if (period) o.periodToken = period;
            m.loadLeaderboardScores(o);
        }, function (res) {
            return {
                board: boardStruct(res.leaderboard), scores: scoresArray(res.scores),
                next_page: res.isTruncated ? String(res.nextContinuationToken || "") : ""
            };
        }));
    };

    api.__EXT_NATIVE__taptap_leaderboard_load_player_score = function (args, len, rp, rs) {
        var fn = "taptap_leaderboard_load_player_score";
        var r = new Reader(args); if (!r.ok) return ret(rp, SDK_ERROR);
        var id = r.str(), coll = r.s32(), period = r.str(), h = r.u64();
        if (st.initialized && !id) return ret(rp, failCb(h, INVALID_ARGUMENT, fn, "leaderboard_id is empty", X_PLAYER));
        return ret(rp, leaderboardRequest(fn, h, X_PLAYER, function (m, cb) {
            var o = { leaderboardId: id, collection: collectionName(coll), callback: cb };
            if (period) o.periodToken = period;
            m.loadCurrentPlayerLeaderboardScore(o);
        }, function (res) {
            return { board: boardStruct(res.leaderboard), score: res.currentUserScore ? scoreStruct(res.currentUserScore) : undefined };
        }));
    };

    api.__EXT_NATIVE__taptap_leaderboard_load_centered_scores = function (args, len, rp, rs) {
        var fn = "taptap_leaderboard_load_centered_scores";
        var r = new Reader(args); if (!r.ok) return ret(rp, SDK_ERROR);
        var id = r.str(), coll = r.s32(), period = r.str(), max = r.s32(), h = r.u64();
        if (st.initialized && (!id || max < 1 || max > 25))
            return ret(rp, failCb(h, INVALID_ARGUMENT, fn, "needs a leaderboard_id and max_count 1-25", X_CENTERED));
        return ret(rp, leaderboardRequest(fn, h, X_CENTERED, function (m, cb) {
            var o = { leaderboardId: id, collection: collectionName(coll), maxCount: max, callback: cb };
            if (period) o.periodToken = period;
            m.loadPlayerCenteredScores(o);
        }, function (res) {
            return { board: boardStruct(res.leaderboard), scores: scoresArray(res.scores) };
        }));
    };

    api.__EXT_NATIVE__taptap_leaderboard_show_user_profile = function (open_id, union_id, rp) {
        var fn = "taptap_leaderboard_show_user_profile";
        return ret(rp, st.initialized ? unsupported(fn) : notInit(fn));
    };

    // ---- cloud save: H5 games keep files in tap.getFileSystemManager(), not in GameMaker's save folder
    var X_FILE = { path: "", size: 0 };
    api.__EXT_NATIVE__taptap_cloudsave_list = unsupportedCb("taptap_cloudsave_list", { saves: [] });
    function cloudUnsupported(fn, extra, read) {
        return function (args, len, rp, rs) {
            var r = new Reader(args); if (!r.ok) return ret(rp, SDK_ERROR);
            read(r);
            return ret(rp, failCb(r.u64(), st.initialized ? NOT_SUPPORTED : NOT_INITIALIZED, fn,
                                  st.initialized ? "not available in TapTap H5 mini-games" : "call taptap_init first", extra));
        };
    }
    function readMeta(r) { r.str(); r.str(); r.opt(r.str); r.opt(r.s32); }
    api.__EXT_NATIVE__taptap_cloudsave_create = cloudUnsupported("taptap_cloudsave_create", { archive: undefined },
        function (r) { readMeta(r); r.str(); r.str(); });
    api.__EXT_NATIVE__taptap_cloudsave_update = cloudUnsupported("taptap_cloudsave_update", { archive: undefined },
        function (r) { r.str(); readMeta(r); r.str(); r.str(); });
    api.__EXT_NATIVE__taptap_cloudsave_delete = cloudUnsupported("taptap_cloudsave_delete", { uuid: "" },
        function (r) { r.str(); });
    api.__EXT_NATIVE__taptap_cloudsave_get_data = cloudUnsupported("taptap_cloudsave_get_data", X_FILE,
        function (r) { r.str(); r.str(); r.str(); });
    api.__EXT_NATIVE__taptap_cloudsave_get_cover = cloudUnsupported("taptap_cloudsave_get_cover", X_FILE,
        function (r) { r.str(); r.str(); r.str(); });

    // ---- license and DLC
    api.__EXT_NATIVE__taptap_license_check = function (force, rp) {
        return ret(rp, st.initialized ? unsupported("taptap_license_check") : notInit("taptap_license_check"));
    };
    api.__EXT_NATIVE__taptap_dlc_query = cloudUnsupported("taptap_dlc_query", { dlcs: [] }, function (r) { r.str(); });
    api.__EXT_NATIVE__taptap_dlc_purchase = cloudUnsupported("taptap_dlc_purchase", { dlc_id: "", purchased: false },
        function (r) { r.str(); });

    // ---- moments, events, update, review
    function plain(fn) {
        return function () {
            var rp = arguments[arguments.length - 2];   // (..., return buffer, its size)
            return ret(rp, st.initialized ? unsupported(fn) : notInit(fn));
        };
    }
    api.__EXT_NATIVE__taptap_moment_open = plain("taptap_moment_open");
    api.__EXT_NATIVE__taptap_moment_close = plain("taptap_moment_close");
    api.__EXT_NATIVE__taptap_moment_fetch_notification = plain("taptap_moment_fetch_notification");
    api.__EXT_NATIVE__taptap_moment_publish = plain("taptap_moment_publish");
    api.__EXT_NATIVE__taptap_event_log = plain("taptap_event_log");
    api.__EXT_NATIVE__taptap_event_set_user = plain("taptap_event_set_user");
    api.__EXT_NATIVE__taptap_event_clear_user = plain("taptap_event_clear_user");
    api.__EXT_NATIVE__taptap_event_add_common = plain("taptap_event_add_common");
    api.__EXT_NATIVE__taptap_update_check_force = plain("taptap_update_check_force");
    api.__EXT_NATIVE__taptap_update_open = plain("taptap_update_open");
    api.__EXT_NATIVE__taptap_review_open = plain("taptap_review_open");

    // ExtensionCore polls this every frame: [254, u16 count, packets...]. Only the packets that fit go out; the rest
    // wait for the next frame. Never answer -size to make GML grow the buffer: in a browser, buffer_read after the
    // resize reads past the old used size and gets garbage (found in GMGameAnalytics).
    api.__EXT_NATIVE__GMTapTap_invocation_handler = function (p, len) {
        if (st.queue.length === 0) return 0;
        var ab = toArrayBuffer(p);
        if (!ab) return 0;
        var room = Math.min(len, ab.byteLength), count = 0, need = 3, k, j;
        while (count < st.queue.length && count < 65535 && need + st.queue[count].length <= room) need += st.queue[count++].length;
        if (count === 0) {   // one packet larger than the whole buffer: drop it rather than block the queue forever
            console.error("GMTapTap: a callback of " + st.queue[0].length + " bytes does not fit the " + room + "-byte buffer; dropped");
            st.queue.shift();
            return 0;
        }
        var u8 = new Uint8Array(ab);
        u8[0] = T_ARRAY; u8[1] = count & 255; u8[2] = (count >>> 8) & 255;
        var o = 3;
        for (k = 0; k < count; k++) {
            var b = st.queue[k];
            for (j = 0; j < b.length; j++) u8[o++] = b[j];
        }
        st.queue.splice(0, count);
        return need;
    };

    // GameMaker calls extension functions by their externalName as globals
    for (var name in api) {
        if (Object.prototype.hasOwnProperty.call(api, name)) window[name] = api[name];
    }
})();
