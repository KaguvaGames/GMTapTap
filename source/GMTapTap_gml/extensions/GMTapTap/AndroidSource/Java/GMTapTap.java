package ${YYAndroidPackageName};

import ${YYAndroidPackageName}.GMExtWire.ArrayStream;
import ${YYAndroidPackageName}.GMExtWire.GMFunction;
import ${YYAndroidPackageName}.GMExtWire.StructStream;
import ${YYAndroidPackageName}.enums.*;
import ${YYAndroidPackageName}.records.*;

import android.app.Activity;
import android.os.Handler;
import android.os.Looper;
import android.util.Log;

import com.taptap.sdk.achievement.TapAchievementCallback;
import com.taptap.sdk.achievement.TapTapAchievement;
import com.taptap.sdk.achievement.TapTapAchievementResult;
import com.taptap.sdk.achievement.TapTapAchievementType;
import com.taptap.sdk.achievement.options.TapTapAchievementOptions;
import com.taptap.sdk.cloudsave.ArchiveData;
import com.taptap.sdk.cloudsave.ArchiveMetadata;
import com.taptap.sdk.cloudsave.TapTapCloudSave;
import com.taptap.sdk.cloudsave.internal.TapCloudSaveCallback;
import com.taptap.sdk.cloudsave.internal.TapCloudSaveRequestCallback;
import com.taptap.sdk.compliance.TapTapCompliance;
import com.taptap.sdk.compliance.TapTapComplianceCallback;
import com.taptap.sdk.compliance.bean.CheckPaymentResult;
import com.taptap.sdk.compliance.option.TapTapComplianceOptions;
import com.taptap.sdk.core.TapTapEvent;
import com.taptap.sdk.core.TapTapEventOptions;
import com.taptap.sdk.core.TapTapSdk;
import com.taptap.sdk.core.TapTapSdkBaseOptions;
import com.taptap.sdk.core.TapTapSdkOptions;
import com.taptap.sdk.initializer.api.TapInitCallback;
import com.taptap.sdk.kit.internal.callback.TapTapCallback;
import com.taptap.sdk.kit.internal.exception.TapTapException;
import com.taptap.sdk.leaderboard.androidx.TapTapLeaderboard;
import com.taptap.sdk.leaderboard.callback.ITapTapLeaderboardResponseCallback;
import com.taptap.sdk.leaderboard.callback.TapTapLeaderboardCallback;
import com.taptap.sdk.leaderboard.data.request.LeaderboardCollection;
import com.taptap.sdk.leaderboard.data.request.SubmitScoresRequest;
import com.taptap.sdk.leaderboard.data.response.LeaderboardScoresResponse;
import com.taptap.sdk.leaderboard.data.response.SubmitScoresResponse;
import com.taptap.sdk.leaderboard.data.response.UserScoreResponse;
import com.taptap.sdk.leaderboard.data.response.common.Leaderboard;
import com.taptap.sdk.leaderboard.data.response.common.Score;
import com.taptap.sdk.license.TapTapDLCCallback;
import com.taptap.sdk.license.TapTapLicense;
import com.taptap.sdk.license.TapTapLicenseCallback;
import com.taptap.sdk.login.AccessToken;
import com.taptap.sdk.login.TapTapAccount;
import com.taptap.sdk.login.TapTapLogin;
import com.taptap.sdk.moment.TapTapMoment;
import com.taptap.sdk.moment.model.PublishMetaData;
import com.taptap.sdk.review.TapTapReview;
import com.taptap.sdk.update.TapTapUpdate;
import com.taptap.sdk.update.TapTapUpdateCallback;

import org.json.JSONObject;

import java.io.File;
import java.io.FileOutputStream;
import java.util.ArrayDeque;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.concurrent.atomic.AtomicBoolean;

/**
 * GMTapTap on Android: the generated GMTapTapInterface implemented over TapSDK Android 4.11.x (Kotlin, used from Java).
 *
 * Threads: GameMaker calls these methods on its game thread. TapSDK's UI calls (login, compliance, leaderboards,
 * moments, license) run on the main thread here (posted). TapSDK answers on the main thread or its own threads; every
 * answer goes back to GML through a GMFunction, which ExtensionCore queues for the game thread (no second queue here).
 *
 * Every one-shot callback is called exactly once (call + release), also when the call fails before it reaches TapSDK.
 * Listeners: what TapSDK reports before GML sets a listener is kept (up to 32 payloads) and delivered when it is set.
 *
 * Name clash trap: com.taptap.sdk.core.TapTapRegion / TapTapLanguage have the same simple names as GMTapTap's enums,
 * so they are written out in full and never imported.
 */
public class GMTapTap extends GMTapTapInternal {

    private static final String TAG = "yoyo";
    private static final String VERSION = "1.0.0";
    private static final int MAX_PENDING = 32;
    private static final long INIT_FALLBACK_MS = 10000;

    // TapTapListener order
    private static final int L_SYSTEM = 0, L_COMPLIANCE = 1, L_ACHIEVEMENT = 2, L_LEADERBOARD = 3, L_CLOUDSAVE = 4,
            L_OWNERSHIP = 5, L_MOMENT = 6, L_COUNT = 7;

    private final Handler main = new Handler(Looper.getMainLooper());
    private final Object lock = new Object();

    private volatile boolean initialized = false;
    private volatile boolean initRunning = false;
    private volatile boolean isCn = true;
    private volatile String lastError = "";

    // guarded by lock
    private final GMFunction[] listeners = new GMFunction[L_COUNT];
    @SuppressWarnings("unchecked")
    private final ArrayDeque<StructStream>[] pending = new ArrayDeque[L_COUNT];
    private GMFunction loginCb = null;
    private GMFunction dlcQueryCb = null;
    private GMFunction dlcPurchaseCb = null;
    private boolean sdkCallbacksRegistered = false;

    public GMTapTap() {
        for (int i = 0; i < L_COUNT; i++) pending[i] = new ArrayDeque<>();
    }

    // ------------------------------------------------------------------------------------------------ helpers

    private interface Extra { void add(StructStream r); }

    private static Optional<Double> undefined() { return Optional.empty(); }

    private static String s(String v) { return v == null ? "" : v; }

    private static double d(Long v) { return v == null ? 0.0 : v.doubleValue(); }

    private static Activity activity() { return RunnerActivity.CurrentActivity; }

    private TapTapStatus ok() {
        lastError = "";
        return TapTapStatus.Ok;
    }

    private TapTapStatus fail(TapTapStatus status, String fn, String what) {
        lastError = fn + ": " + what;
        Log.w(TAG, "GMTapTap: " + lastError);
        return status;
    }

    private static StructStream result(TapTapStatus status, String message, double code) {
        return new StructStream()
                .kv("success", status == TapTapStatus.Ok)
                .kv("status", status.value())
                .kv("error_code", code)
                .kv("error_message", message);
    }

    private StructStream okResult() {
        lastError = "";
        return result(TapTapStatus.Ok, "", 0);
    }

    private StructStream failResult(TapTapStatus status, String message, double code) {
        lastError = message;
        return result(status, message, code);
    }

    private static void answer(GMFunction cb, StructStream r) {
        cb.call(r);
        cb.release();
    }

    /** Fails a one-shot call: records the error, calls the callback once with `extra` fields, releases it. */
    private TapTapStatus failCb(TapTapStatus status, String fn, String what, GMFunction cb, Extra extra) {
        fail(status, fn, what);
        StructStream r = result(status, lastError, 0);
        extra.add(r);
        answer(cb, r);
        return status;
    }

    /** Answers a one-shot callback with an SDK failure (exception text + code) and `extra` fields. */
    private void sdkFail(GMFunction cb, String fn, int code, String message, Extra extra) {
        StructStream r = failResult(TapTapStatus.SdkError, fn + ": " + s(message), code);
        extra.add(r);
        answer(cb, r);
    }

    private TapTapStatus notInitialized(String fn) {
        return fail(TapTapStatus.NotInitialized, fn, "call taptap_init first");
    }

    private TapTapStatus notInitializedCb(String fn, GMFunction cb, Extra extra) {
        return failCb(TapTapStatus.NotInitialized, fn, "call taptap_init first", cb, extra);
    }

    private TapTapStatus needCn(String fn) {
        return fail(TapTapStatus.NotSupported, fn, "only for TapTapRegion.CN apps");
    }

    private TapTapStatus needCnCb(String fn, GMFunction cb, Extra extra) {
        return failCb(TapTapStatus.NotSupported, fn, "only for TapTapRegion.CN apps", cb, extra);
    }

    /** Sends a listener payload, or keeps it until the listener is set. */
    private void deliver(int kind, StructStream payload) {
        GMFunction l;
        synchronized (lock) {
            l = listeners[kind];
            if (l == null) {
                ArrayDeque<StructStream> q = pending[kind];
                q.addLast(payload);
                while (q.size() > MAX_PENDING) q.removeFirst();
                return;
            }
        }
        l.call(payload);
    }

    private TapTapStatus setListener(int kind, GMFunction cb) {
        GMFunction old;
        List<StructStream> queued;
        synchronized (lock) {
            old = listeners[kind];
            listeners[kind] = cb;
            queued = new ArrayList<>(pending[kind]);
            pending[kind].clear();
        }
        if (old != null) old.release();
        for (StructStream p : queued) cb.call(p);
        return ok();
    }

    private void onMain(Runnable r) {
        main.post(() -> {
            try {
                r.run();
            } catch (Throwable t) {
                Log.e(TAG, "GMTapTap: " + t);
            }
        });
    }

    private static List<String> csv(String text, int limit) {
        List<String> out = new ArrayList<>();
        if (text == null) return out;
        for (String part : text.split(",")) {
            if (out.size() >= limit) break;
            String t = part.trim();
            if (!t.isEmpty()) out.add(t);
        }
        return out;
    }

    private static JSONObject jsonOrNull(String text) throws org.json.JSONException {
        if (text == null || text.trim().isEmpty()) return null;
        return new JSONObject(text);
    }

    private static LeaderboardCollection collection(TapTapCollection c) {
        return c == TapTapCollection.Friends ? LeaderboardCollection.FRIENDS : LeaderboardCollection.PUBLIC;
    }

    private static String collectionLabel(TapTapCollection c) {
        return c == TapTapCollection.Friends ? "friends" : "public";
    }

    private static com.taptap.sdk.core.TapTapLanguage language(int v) {
        com.taptap.sdk.core.TapTapLanguage[] all = com.taptap.sdk.core.TapTapLanguage.values();
        // GMTapTap's TapTapLanguage has TapSDK's order (AUTO, ZH_HANS, EN, ZH_HANT, JA, KO, TH, ID, DE, ES, FR, PT, RU, TR, VI)
        return v >= 0 && v < all.length ? all[v] : com.taptap.sdk.core.TapTapLanguage.AUTO;
    }

    // ------------------------------------------------------------------------------------------------ structs

    static StructStream accountStruct(TapTapAccount a) {
        AccessToken t = a.getAccessToken();
        String scopes = "";
        if (t != null && t.getScopes() != null) scopes = String.join(",", t.getScopes());
        return new StructStream()
                .kv("open_id", s(a.getOpenId()))
                .kv("union_id", s(a.getUnionId()))
                .kv("name", s(a.getName()))
                .kv("avatar", s(a.getAvatar()))
                .kv("email", s(a.getEmail()))
                .kv("kid", t == null ? "" : s(t.getKid()))
                .kv("mac_key", t == null ? "" : s(t.getMacKey()))
                .kv("token_type", t == null ? "" : s(t.getTokenType()))
                .kv("mac_algorithm", t == null ? "" : s(t.getMacAlgorithm()))
                .kv("scopes", scopes);
    }

    static StructStream scoreStruct(Score sc) {
        Score.User u = sc.getUser();
        return new StructStream()
                .kv("rank", d(sc.getRank()))
                .kv("rank_display", s(sc.getRankDisplay()))
                .kv("score", d(sc.getScore()))
                .kv("score_display", s(sc.getScoreDisplay()))
                .kv("submitted_time", d(sc.getScoreSubmittedTime()))
                .kv("name", u == null ? "" : s(u.getName()))
                .kv("avatar", u == null ? "" : s(u.getAvatar()))
                .kv("open_id", u == null ? "" : s(u.getOpenid()))
                .kv("union_id", u == null ? "" : s(u.getUnionid()));
    }

    static void addBoard(StructStream r, Leaderboard b) {
        if (b == null) {
            r.kv("board", undefined());
            return;
        }
        Leaderboard.Period p = b.getPeriod();
        r.kv("board", new StructStream()
                .kv("leaderboard_id", s(b.getId()))
                .kv("name", s(b.getName()))
                .kv("period_token", p == null ? "" : s(p.getPeriodToken()))
                .kv("period_display", p == null ? "" : s(p.getDisplay())));
    }

    static ArrayStream scoresArray(List<Score> scores) {
        ArrayStream a = new ArrayStream();
        if (scores == null) return a;
        int n = 0;
        for (Score sc : scores) {
            if (sc == null) continue;
            if (++n > 1000) break;
            a.add(scoreStruct(sc));
        }
        return a;
    }

    static StructStream archiveStruct(ArchiveData a) {
        return new StructStream()
                .kv("uuid", s(a.getUuid()))
                .kv("file_id", s(a.getFileId()))
                .kv("name", s(a.getName()))
                .kv("summary", s(a.getSummary()))
                .kv("extra", s(a.getExtra()))
                .kv("playtime", (double) a.getPlaytime())
                .kv("save_size", (double) a.getSaveSize())
                .kv("cover_size", (double) a.getCoverSize())
                .kv("created_time", (double) a.getCreatedTime())
                .kv("modified_time", (double) a.getModifiedTime());
    }

    private static final Extra X_NONE = r -> {};
    private static final Extra X_INIT = r -> r.kv("restart_required", false);
    private static final Extra X_LOGIN = r -> r.kv("account", undefined()).kv("code", "");
    private static final Extra X_ACCOUNT = r -> r.kv("logged_in", false).kv("account", undefined());
    private static final Extra X_PAYMENT = r -> r.kv("allow", false).kv("title", "").kv("description", "");
    private static final Extra X_SUBMIT = r -> r.kv("leaderboard_id", "").kv("period_token", "").kv("new_best", false)
            .kv("raw_score", 0.0).kv("score_display", "");
    private static final Extra X_SCORES = r -> r.kv("board", undefined()).kv("scores", new ArrayStream()).kv("next_page", "");
    private static final Extra X_PLAYER_SCORE = r -> r.kv("board", undefined()).kv("score", undefined());
    private static final Extra X_CENTERED = r -> r.kv("board", undefined()).kv("scores", new ArrayStream());
    private static final Extra X_SAVES = r -> r.kv("saves", new ArrayStream());
    private static final Extra X_ARCHIVE = r -> r.kv("archive", undefined());
    private static final Extra X_UUID = r -> r.kv("uuid", "");
    private static final Extra X_FILE = r -> r.kv("path", "").kv("size", 0.0);
    private static final Extra X_DLCS = r -> r.kv("dlcs", new ArrayStream());
    private static final Extra X_PURCHASE = r -> r.kv("dlc_id", "").kv("purchased", false);

    // ------------------------------------------------------------------------------------------------ setup

    @Override
    public boolean taptap_is_supported() { return true; }

    @Override
    public String taptap_get_version() { return "GMTapTap " + VERSION + " (Android, TapSDK 4.11.3)"; }

    @Override
    public String taptap_get_backend() { return "android"; }

    @Override
    public String taptap_get_last_error() { return lastError; }

    @Override
    public TapTapStatus taptap_init(TapTapConfig config, GMFunction callback) {
        final String fn = "taptap_init";
        if (initialized || initRunning) return failCb(TapTapStatus.AlreadyInitialized, fn, "already initialized", callback, X_INIT);
        if (config.client_id() == null || config.client_id().isEmpty())
            return failCb(TapTapStatus.InvalidArgument, fn, "client_id is empty", callback, X_INIT);
        if (config.client_token() == null || config.client_token().isEmpty())
            return failCb(TapTapStatus.InvalidArgument, fn, "client_token is empty", callback, X_INIT);
        if (config.region() != TapTapRegion.CN.value() && config.region() != TapTapRegion.Global.value())
            return failCb(TapTapStatus.InvalidArgument, fn, "region must be TapTapRegion.CN or TapTapRegion.Global", callback, X_INIT);
        final Activity act = activity();
        if (act == null) return failCb(TapTapStatus.NoActivity, fn, "no Activity yet", callback, X_INIT);

        initRunning = true;
        isCn = config.region() == TapTapRegion.CN.value();
        final AtomicBoolean answered = new AtomicBoolean(false);
        final GMFunction cb = callback;
        onMain(() -> {
            try {
                int region = isCn ? com.taptap.sdk.core.TapTapRegion.CN : com.taptap.sdk.core.TapTapRegion.GLOBAL;
                com.taptap.sdk.core.TapTapLanguage lang = language(config.preferred_language().orElse(0));
                String gameVersion = config.game_version().orElse(null);
                boolean log = config.enable_log().orElse(false);
                TapTapSdkOptions options = config.portrait().isPresent()
                        ? new TapTapSdkOptions(config.client_id(), config.client_token(), region, gameVersion, log, lang,
                                config.portrait().get() ? 0 : 1)
                        : new TapTapSdkOptions(config.client_id(), config.client_token(), region, gameVersion, log, lang);

                List<TapTapSdkBaseOptions> extra = new ArrayList<>();
                TapTapEventOptions.Builder ev = TapTapEventOptions.builder()
                        .enableTapTapEvent(config.enable_event().orElse(true));
                if (config.channel().isPresent() && !config.channel().get().isEmpty()) ev.channel(config.channel().get());
                extra.add(ev.build());
                if (isCn) {
                    extra.add(new TapTapComplianceOptions(config.compliance_show_switch_account().orElse(false),
                            config.compliance_use_age_range().orElse(true)));
                    extra.add(new TapTapAchievementOptions(config.achievement_toast().orElse(true)));
                }

                TapTapSdk.addInitCallback(new TapInitCallback() {
                    @Override
                    public void onInitSuccess() {
                        if (!answered.compareAndSet(false, true)) return;
                        initialized = true;
                        initRunning = false;
                        answer(cb, okResult().kv("restart_required", false));
                    }

                    @Override
                    public void onInitFail(int code, String message) {
                        if (!answered.compareAndSet(false, true)) return;
                        initRunning = false;
                        StructStream r = failResult(TapTapStatus.SdkError, fn + ": " + s(message), code);
                        X_INIT.add(r);
                        answer(cb, r);
                    }
                });
                TapTapSdk.init(act.getApplicationContext(), options, extra.toArray(new TapTapSdkBaseOptions[0]));
                registerSdkCallbacks();
                // If TapSDK reports nothing, init() returning without an exception is the answer
                main.postDelayed(() -> {
                    if (!answered.compareAndSet(false, true)) return;
                    initialized = true;
                    initRunning = false;
                    answer(cb, okResult().kv("restart_required", false));
                }, INIT_FALLBACK_MS);
            } catch (Throwable t) {
                if (!answered.compareAndSet(false, true)) return;
                initRunning = false;
                StructStream r = failResult(TapTapStatus.SdkError, fn + ": " + t, 0);
                X_INIT.add(r);
                answer(cb, r);
            }
        });
        return ok();
    }

    /** TapSDK's global callbacks, registered once after init. Each one feeds a GML listener. */
    private void registerSdkCallbacks() {
        synchronized (lock) {
            if (sdkCallbacksRegistered) return;
            sdkCallbacksRegistered = true;
        }
        try {
            TapTapCompliance.registerComplianceCallback(new TapTapComplianceCallback() {
                @Override
                public void onComplianceResult(int code, Map<String, ?> extra) {
                    String json = "";
                    try {
                        if (extra != null && !extra.isEmpty()) json = new JSONObject(extra).toString();
                    } catch (Throwable ignored) {
                    }
                    deliver(L_COMPLIANCE, new StructStream().kv("code", code).kv("extra", json).kv("action", 0)
                            .kv("title", "").kv("description", "").kv("duration_seconds", 0.0));
                }
            });
        } catch (Throwable t) {
            Log.w(TAG, "GMTapTap: compliance callback: " + t);
        }
        try {
            TapTapAchievement.registerCallback(new TapAchievementCallback() {
                @Override
                public void onAchievementSuccess(int code, TapTapAchievementResult r) {
                    boolean platinum = r != null && r.getAchievementType() == TapTapAchievementType.PLATINUM;
                    deliver(L_ACHIEVEMENT, result(TapTapStatus.Ok, "", 0)
                            .kv("code", code)
                            .kv("achievement_id", r == null ? "" : s(r.getAchievementId()))
                            .kv("name", r == null ? "" : s(r.getAchievementName()))
                            .kv("platinum", platinum)
                            .kv("current_steps", r == null ? 0.0 : (double) r.getCurrentSteps())
                            .kv("newly_unlocked", code == 70001));
                }

                @Override
                public void onAchievementFailure(String id, int code, String message) {
                    deliver(L_ACHIEVEMENT, result(TapTapStatus.SdkError, s(message), code)
                            .kv("code", code)
                            .kv("achievement_id", s(id))
                            .kv("name", "")
                            .kv("platinum", false)
                            .kv("current_steps", 0.0)
                            .kv("newly_unlocked", false));
                }
            });
        } catch (Throwable t) {
            Log.w(TAG, "GMTapTap: achievement callback: " + t);
        }
        try {
            TapTapLeaderboard.registerLeaderboardCallback(new TapTapLeaderboardCallback() {
                @Override
                public void onLeaderboardResult(int code, String message) {
                    deliver(L_LEADERBOARD, new StructStream().kv("code", code).kv("message", s(message)));
                }
            });
        } catch (Throwable t) {
            Log.w(TAG, "GMTapTap: leaderboard callback: " + t);
        }
        try {
            TapTapCloudSave.registerCloudSaveCallback(new TapCloudSaveCallback() {
                @Override
                public void onResult(int code) {
                    deliver(L_CLOUDSAVE, new StructStream().kv("code", code));
                }
            });
        } catch (Throwable t) {
            Log.w(TAG, "GMTapTap: cloud save callback: " + t);
        }
        try {
            TapTapLicense.registerLicenseCallback(new TapTapLicenseCallback() {
                @Override
                public void onLicenseSuccess() {
                    deliver(L_OWNERSHIP, new StructStream().kv("kind", "game").kv("dlc_id", "").kv("owned", true));
                }
            });
            TapTapLicense.registerDLCCallback(new TapTapDLCCallback() {
                @Override
                public void onQueryResult(int code, HashMap<String, Integer> result) {
                    GMFunction cb;
                    synchronized (lock) {
                        cb = dlcQueryCb;
                        dlcQueryCb = null;
                    }
                    if (cb == null) return;
                    if (code != 0) {
                        TapTapStatus st = code == 1 ? TapTapStatus.PlatformNotFound : TapTapStatus.SdkError;
                        StructStream r = failResult(st, code == 1 ? "taptap_dlc_query: the TapTap app is not installed"
                                : "taptap_dlc_query: TapTap could not query the DLCs", code);
                        X_DLCS.add(r);
                        answer(cb, r);
                        return;
                    }
                    ArrayStream a = new ArrayStream();
                    if (result != null) {
                        for (Map.Entry<String, Integer> e : result.entrySet()) {
                            Integer v = e.getValue();
                            a.add(new StructStream().kv("dlc_id", s(e.getKey())).kv("owned", v != null && v == 1)
                                    .kv("name", "").kv("original_price", -1.0).kv("discounted_price", -1.0));
                        }
                    }
                    answer(cb, okResult().kv("dlcs", a));
                }

                @Override
                public void onPurchaseResult(String sku, int status) {
                    GMFunction cb;
                    synchronized (lock) {
                        cb = dlcPurchaseCb;
                        dlcPurchaseCb = null;
                    }
                    boolean bought = status == 1;
                    if (bought) deliver(L_OWNERSHIP, new StructStream().kv("kind", "dlc").kv("dlc_id", s(sku)).kv("owned", true));
                    if (cb == null) return;
                    if (status == -1) {
                        StructStream r = failResult(TapTapStatus.SdkError, "taptap_dlc_purchase: TapTap reported a purchase error", status);
                        r.kv("dlc_id", s(sku)).kv("purchased", false);
                        answer(cb, r);
                    } else {
                        answer(cb, okResult().kv("dlc_id", s(sku)).kv("purchased", bought));
                    }
                }
            });
        } catch (Throwable t) {
            Log.w(TAG, "GMTapTap: license callback: " + t);
        }
        try {
            TapTapMoment.setCallback(new TapTapMoment.TapTapMomentCallback() {
                @Override
                public void onCallback(int code, String message) {
                    deliver(L_MOMENT, new StructStream().kv("code", code).kv("message", s(message)));
                }
            });
        } catch (Throwable t) {
            Log.w(TAG, "GMTapTap: moment callback: " + t);
        }
    }

    @Override
    public boolean taptap_is_initialized() { return initialized; }

    @Override
    public void taptap_shutdown() {
        // TapSDK has no shutdown: GMTapTap only drops its listeners and pending callbacks
        synchronized (lock) {
            for (int i = 0; i < L_COUNT; i++) {
                if (listeners[i] != null) listeners[i].release();
                listeners[i] = null;
                pending[i].clear();
            }
            if (loginCb != null) loginCb.release();
            if (dlcQueryCb != null) dlcQueryCb.release();
            if (dlcPurchaseCb != null) dlcPurchaseCb.release();
            loginCb = dlcQueryCb = dlcPurchaseCb = null;
        }
    }

    @Override
    public TapTapStatus taptap_set_system_listener(GMFunction callback) { return setListener(L_SYSTEM, callback); }

    @Override
    public TapTapStatus taptap_remove_listener(TapTapListener listener) {
        if (listener == null) return fail(TapTapStatus.InvalidArgument, "taptap_remove_listener", "unknown TapTapListener");
        int k = listener.value();
        GMFunction old;
        synchronized (lock) {
            old = listeners[k];
            listeners[k] = null;
            pending[k].clear();
        }
        if (old != null) old.release();
        return ok();
    }

    // ------------------------------------------------------------------------------------------------ login

    @Override
    public TapTapStatus taptap_login(String scopes, GMFunction callback) {
        final String fn = "taptap_login";
        if (!initialized) return notInitializedCb(fn, callback, X_LOGIN);
        final Activity act = activity();
        if (act == null) return failCb(TapTapStatus.NoActivity, fn, "no Activity", callback, X_LOGIN);
        List<String> list = csv(scopes, 16);
        if (list.isEmpty()) list.add("public_profile");
        synchronized (lock) {
            if (loginCb != null) return failCb(TapTapStatus.Busy, fn, "a login is already running", callback, X_LOGIN);
            loginCb = callback;
        }
        final String[] arr = list.toArray(new String[0]);
        onMain(() -> {
            try {
                TapTapLogin.loginWithScopes(act, arr, new TapTapCallback<TapTapAccount>() {
                    @Override
                    public void onSuccess(TapTapAccount account) {
                        GMFunction cb = takeLogin();
                        if (cb == null) return;
                        if (account == null) {
                            sdkFail(cb, fn, 0, "TapTap returned no account", X_LOGIN);
                            return;
                        }
                        answer(cb, okResult().kv("account", accountStruct(account)).kv("code", ""));
                    }

                    @Override
                    public void onCancel() {
                        GMFunction cb = takeLogin();
                        if (cb == null) return;
                        StructStream r = failResult(TapTapStatus.Cancelled, fn + ": the player cancelled the login", 0);
                        X_LOGIN.add(r);
                        answer(cb, r);
                    }

                    @Override
                    public void onFail(TapTapException e) {
                        GMFunction cb = takeLogin();
                        if (cb != null) sdkFail(cb, fn, 0, e == null ? "login failed" : e.getMessage(), X_LOGIN);
                    }
                });
            } catch (Throwable t) {
                GMFunction cb = takeLogin();
                if (cb != null) sdkFail(cb, fn, 0, t.toString(), X_LOGIN);
            }
        });
        return ok();
    }

    private GMFunction takeLogin() {
        synchronized (lock) {
            GMFunction cb = loginCb;
            loginCb = null;
            return cb;
        }
    }

    @Override
    public TapTapStatus taptap_get_current_account(GMFunction callback) {
        final String fn = "taptap_get_current_account";
        if (!initialized) return notInitializedCb(fn, callback, X_ACCOUNT);
        try {
            TapTapAccount a = TapTapLogin.getCurrentTapAccount();
            StructStream r = okResult().kv("logged_in", a != null);
            if (a != null) r.kv("account", accountStruct(a));
            else r.kv("account", undefined());
            answer(callback, r);
            return TapTapStatus.Ok;
        } catch (Throwable t) {
            return failCb(TapTapStatus.SdkError, fn, t.toString(), callback, X_ACCOUNT);
        }
    }

    @Override
    public TapTapStatus taptap_logout() {
        if (!initialized) return notInitialized("taptap_logout");
        try {
            TapTapLogin.logout();
            return ok();
        } catch (Throwable t) {
            return fail(TapTapStatus.SdkError, "taptap_logout", t.toString());
        }
    }

    // ------------------------------------------------------------------------------------------------ compliance

    @Override
    public TapTapStatus taptap_compliance_set_listener(GMFunction callback) { return setListener(L_COMPLIANCE, callback); }

    @Override
    public TapTapStatus taptap_compliance_startup(String user_identifier) {
        final String fn = "taptap_compliance_startup";
        if (!initialized) return notInitialized(fn);
        if (!isCn) return needCn(fn);
        if (user_identifier == null || user_identifier.isEmpty())
            return fail(TapTapStatus.InvalidArgument, fn, "user_identifier is empty (use the account's open_id)");
        final Activity act = activity();
        if (act == null) return fail(TapTapStatus.NoActivity, fn, "no Activity");
        onMain(() -> TapTapCompliance.startup(act, user_identifier));
        return ok();
    }

    @Override
    public TapTapStatus taptap_compliance_exit() {
        if (!initialized) return notInitialized("taptap_compliance_exit");
        if (!isCn) return needCn("taptap_compliance_exit");
        onMain(TapTapCompliance::exit);
        return ok();
    }

    @Override
    public int taptap_compliance_get_age_range() {
        if (!initialized || !isCn) return -1;
        try {
            return TapTapCompliance.getAgeRange();
        } catch (Throwable t) {
            return -1;
        }
    }

    @Override
    public int taptap_compliance_get_remaining_time() {
        if (!initialized || !isCn) return -1;
        try {
            return TapTapCompliance.getRemainingTime();
        } catch (Throwable t) {
            return -1;
        }
    }

    @Override
    public TapTapStatus taptap_compliance_check_payment_limit(int amount_fen, GMFunction callback) {
        final String fn = "taptap_compliance_check_payment_limit";
        if (!initialized) return notInitializedCb(fn, callback, X_PAYMENT);
        if (!isCn) return needCnCb(fn, callback, X_PAYMENT);
        if (amount_fen <= 0) return failCb(TapTapStatus.InvalidArgument, fn, "amount_fen must be > 0", callback, X_PAYMENT);
        final Activity act = activity();
        if (act == null) return failCb(TapTapStatus.NoActivity, fn, "no Activity", callback, X_PAYMENT);
        final AtomicBoolean done = new AtomicBoolean(false);
        onMain(() -> {
            try {
                TapTapCompliance.checkPaymentLimit(act, amount_fen, new TapTapCallback<CheckPaymentResult>() {
                    @Override
                    public void onSuccess(CheckPaymentResult r) {
                        if (!done.compareAndSet(false, true)) return;
                        answer(callback, okResult().kv("allow", r != null && r.getStatus())
                                .kv("title", r == null ? "" : s(r.getTitle()))
                                .kv("description", r == null ? "" : s(r.getDescription())));
                    }

                    @Override
                    public void onCancel() {
                        if (!done.compareAndSet(false, true)) return;
                        StructStream r = failResult(TapTapStatus.Cancelled, fn + ": cancelled", 0);
                        X_PAYMENT.add(r);
                        answer(callback, r);
                    }

                    @Override
                    public void onFail(TapTapException e) {
                        if (!done.compareAndSet(false, true)) return;
                        sdkFail(callback, fn, 0, e == null ? "failed" : e.getMessage(), X_PAYMENT);
                    }
                });
            } catch (Throwable t) {
                if (done.compareAndSet(false, true)) sdkFail(callback, fn, 0, t.toString(), X_PAYMENT);
            }
        });
        return ok();
    }

    @Override
    @SuppressWarnings({"rawtypes", "unchecked"})
    public TapTapStatus taptap_compliance_submit_payment(int amount_fen, GMFunction callback) {
        final String fn = "taptap_compliance_submit_payment";
        if (!initialized) return notInitializedCb(fn, callback, X_NONE);
        if (!isCn) return needCnCb(fn, callback, X_NONE);
        if (amount_fen <= 0) return failCb(TapTapStatus.InvalidArgument, fn, "amount_fen must be > 0", callback, X_NONE);
        final AtomicBoolean done = new AtomicBoolean(false);
        onMain(() -> {
            try {
                // TapTapCallback<kotlinx.serialization.json.JsonElement>: raw, so no kotlinx type is named here
                TapTapCompliance.submitPayment(amount_fen, (TapTapCallback) new TapTapCallback<Object>() {
                    @Override
                    public void onSuccess(Object r) {
                        if (done.compareAndSet(false, true)) answer(callback, okResult());
                    }

                    @Override
                    public void onCancel() {
                        if (done.compareAndSet(false, true)) answer(callback, failResult(TapTapStatus.Cancelled, fn + ": cancelled", 0));
                    }

                    @Override
                    public void onFail(TapTapException e) {
                        if (done.compareAndSet(false, true)) sdkFail(callback, fn, 0, e == null ? "failed" : e.getMessage(), X_NONE);
                    }
                });
            } catch (Throwable t) {
                if (done.compareAndSet(false, true)) sdkFail(callback, fn, 0, t.toString(), X_NONE);
            }
        });
        return ok();
    }

    // ------------------------------------------------------------------------------------------------ achievements

    @Override
    public TapTapStatus taptap_achievement_set_listener(GMFunction callback) { return setListener(L_ACHIEVEMENT, callback); }

    @Override
    public TapTapStatus taptap_achievement_unlock(String achievement_id) {
        final String fn = "taptap_achievement_unlock";
        if (!initialized) return notInitialized(fn);
        if (!isCn) return needCn(fn);
        if (achievement_id == null || achievement_id.isEmpty()) return fail(TapTapStatus.InvalidArgument, fn, "achievement_id is empty");
        onMain(() -> TapTapAchievement.unlock(achievement_id));
        return ok();
    }

    @Override
    public TapTapStatus taptap_achievement_increment(String achievement_id, int steps) {
        final String fn = "taptap_achievement_increment";
        if (!initialized) return notInitialized(fn);
        if (!isCn) return needCn(fn);
        if (achievement_id == null || achievement_id.isEmpty() || steps <= 0)
            return fail(TapTapStatus.InvalidArgument, fn, "needs an achievement_id and steps > 0");
        onMain(() -> TapTapAchievement.increment(achievement_id, steps));
        return ok();
    }

    @Override
    public TapTapStatus taptap_achievement_show() {
        if (!initialized) return notInitialized("taptap_achievement_show");
        if (!isCn) return needCn("taptap_achievement_show");
        onMain(TapTapAchievement::showAchievements);
        return ok();
    }

    @Override
    public TapTapStatus taptap_achievement_set_toast_enabled(boolean enabled) {
        if (!initialized) return notInitialized("taptap_achievement_set_toast_enabled");
        if (!isCn) return needCn("taptap_achievement_set_toast_enabled");
        onMain(() -> TapTapAchievement.setToastEnable(enabled));
        return ok();
    }

    // ------------------------------------------------------------------------------------------------ leaderboards

    @Override
    public TapTapStatus taptap_leaderboard_set_listener(GMFunction callback) { return setListener(L_LEADERBOARD, callback); }

    @Override
    public TapTapStatus taptap_leaderboard_open(String leaderboard_id, TapTapCollection collection) {
        final String fn = "taptap_leaderboard_open";
        if (!initialized) return notInitialized(fn);
        if (!isCn) return needCn(fn);
        if (leaderboard_id == null || leaderboard_id.isEmpty()) return fail(TapTapStatus.InvalidArgument, fn, "leaderboard_id is empty");
        final Activity act = activity();
        if (act == null) return fail(TapTapStatus.NoActivity, fn, "no Activity");
        final String label = collectionLabel(collection);
        onMain(() -> TapTapLeaderboard.openLeaderboard(act, leaderboard_id, label));
        return ok();
    }

    /** A one-shot leaderboard callback: answered exactly once. */
    private abstract class LbCallback<T> implements ITapTapLeaderboardResponseCallback<T> {
        final GMFunction cb;
        final String fn;
        final Extra extra;
        final AtomicBoolean done = new AtomicBoolean(false);

        LbCallback(GMFunction cb, String fn, Extra extra) {
            this.cb = cb;
            this.fn = fn;
            this.extra = extra;
        }

        abstract StructStream build(T data);

        @Override
        public void onSuccess(T data) {
            if (!done.compareAndSet(false, true)) return;
            try {
                answer(cb, build(data));
            } catch (Throwable t) {
                sdkFail(cb, fn, 0, t.toString(), extra);
            }
        }

        @Override
        public void onFailure(int code, String message) {
            if (!done.compareAndSet(false, true)) return;
            TapTapStatus st = code == 500102 ? TapTapStatus.NotLoggedIn : TapTapStatus.SdkError;
            StructStream r = failResult(st, fn + ": " + s(message), code);
            extra.add(r);
            answer(cb, r);
        }

        void failWith(Throwable t) {
            if (done.compareAndSet(false, true)) sdkFail(cb, fn, 0, t.toString(), extra);
        }
    }

    @Override
    public TapTapStatus taptap_leaderboard_submit_score(String leaderboard_id, double score, GMFunction callback) {
        final String fn = "taptap_leaderboard_submit_score";
        if (!initialized) return notInitializedCb(fn, callback, X_SUBMIT);
        if (!isCn) return needCnCb(fn, callback, X_SUBMIT);
        if (leaderboard_id == null || leaderboard_id.isEmpty())
            return failCb(TapTapStatus.InvalidArgument, fn, "leaderboard_id is empty", callback, X_SUBMIT);
        final LbCallback<SubmitScoresResponse> lb = new LbCallback<SubmitScoresResponse>(callback, fn, X_SUBMIT) {
            @Override
            StructStream build(SubmitScoresResponse data) {
                List<SubmitScoresResponse.Item> items = data == null ? null : data.getItems();
                SubmitScoresResponse.Item it = items == null || items.isEmpty() ? null : items.get(0);
                SubmitScoresResponse.Item.Score sc = it == null ? null : it.getScore();
                return okResult()
                        .kv("leaderboard_id", it == null ? leaderboard_id : s(it.getLeaderboardId()))
                        .kv("period_token", it == null ? "" : s(it.getPeriodToken()))
                        .kv("new_best", sc != null && sc.getNewBest())
                        .kv("raw_score", sc == null ? 0.0 : (double) sc.getRawScore())
                        .kv("score_display", sc == null ? "" : s(sc.getScoreDisplay()));
            }
        };
        final List<SubmitScoresRequest.ScoreItem> list = new ArrayList<>();
        list.add(new SubmitScoresRequest.ScoreItem(leaderboard_id, (long) score));
        onMain(() -> {
            try {
                TapTapLeaderboard.submitScores(list, lb);
            } catch (Throwable t) {
                lb.failWith(t);
            }
        });
        return ok();
    }

    @Override
    public TapTapStatus taptap_leaderboard_load_scores(String leaderboard_id, TapTapCollection collection, String page,
                                                       String period_token, GMFunction callback) {
        final String fn = "taptap_leaderboard_load_scores";
        if (!initialized) return notInitializedCb(fn, callback, X_SCORES);
        if (!isCn) return needCnCb(fn, callback, X_SCORES);
        if (leaderboard_id == null || leaderboard_id.isEmpty())
            return failCb(TapTapStatus.InvalidArgument, fn, "leaderboard_id is empty", callback, X_SCORES);
        final LbCallback<LeaderboardScoresResponse> lb = new LbCallback<LeaderboardScoresResponse>(callback, fn, X_SCORES) {
            @Override
            StructStream build(LeaderboardScoresResponse data) {
                StructStream r = okResult();
                addBoard(r, data == null ? null : data.getLeaderboard());
                return r.kv("scores", scoresArray(data == null ? null : data.getScores()))
                        .kv("next_page", data == null ? "" : s(data.getNextPage()));
            }
        };
        final String pg = page == null || page.isEmpty() ? null : page;
        final String pt = period_token == null || period_token.isEmpty() ? null : period_token;
        final LeaderboardCollection coll = collection(collection);
        onMain(() -> {
            try {
                TapTapLeaderboard.loadLeaderboardScores(leaderboard_id, coll, pg, pt, lb);
            } catch (Throwable t) {
                lb.failWith(t);
            }
        });
        return ok();
    }

    @Override
    public TapTapStatus taptap_leaderboard_load_player_score(String leaderboard_id, TapTapCollection collection,
                                                             String period_token, GMFunction callback) {
        final String fn = "taptap_leaderboard_load_player_score";
        if (!initialized) return notInitializedCb(fn, callback, X_PLAYER_SCORE);
        if (!isCn) return needCnCb(fn, callback, X_PLAYER_SCORE);
        if (leaderboard_id == null || leaderboard_id.isEmpty())
            return failCb(TapTapStatus.InvalidArgument, fn, "leaderboard_id is empty", callback, X_PLAYER_SCORE);
        final LbCallback<UserScoreResponse> lb = new LbCallback<UserScoreResponse>(callback, fn, X_PLAYER_SCORE) {
            @Override
            StructStream build(UserScoreResponse data) {
                StructStream r = okResult();
                addBoard(r, data == null ? null : data.getLeaderboard());
                Score sc = data == null ? null : data.getCurrentUserScore();
                if (sc != null) r.kv("score", scoreStruct(sc));
                else r.kv("score", undefined());
                return r;
            }
        };
        final String pt = period_token == null || period_token.isEmpty() ? null : period_token;
        final LeaderboardCollection coll = collection(collection);
        onMain(() -> {
            try {
                TapTapLeaderboard.loadCurrentPlayerLeaderboardScore(leaderboard_id, coll, pt, lb);
            } catch (Throwable t) {
                lb.failWith(t);
            }
        });
        return ok();
    }

    @Override
    public TapTapStatus taptap_leaderboard_load_centered_scores(String leaderboard_id, TapTapCollection collection,
                                                                String period_token, int max_count, GMFunction callback) {
        final String fn = "taptap_leaderboard_load_centered_scores";
        if (!initialized) return notInitializedCb(fn, callback, X_CENTERED);
        if (!isCn) return needCnCb(fn, callback, X_CENTERED);
        if (leaderboard_id == null || leaderboard_id.isEmpty() || max_count < 1 || max_count > 25)
            return failCb(TapTapStatus.InvalidArgument, fn, "needs a leaderboard_id and max_count 1-25", callback, X_CENTERED);
        final LbCallback<LeaderboardScoresResponse> lb = new LbCallback<LeaderboardScoresResponse>(callback, fn, X_CENTERED) {
            @Override
            StructStream build(LeaderboardScoresResponse data) {
                StructStream r = okResult();
                addBoard(r, data == null ? null : data.getLeaderboard());
                return r.kv("scores", scoresArray(data == null ? null : data.getScores()));
            }
        };
        final String pt = period_token == null || period_token.isEmpty() ? null : period_token;
        final LeaderboardCollection coll = collection(collection);
        onMain(() -> {
            try {
                TapTapLeaderboard.loadPlayerCenteredScores(leaderboard_id, coll, pt, Integer.valueOf(max_count), lb);
            } catch (Throwable t) {
                lb.failWith(t);
            }
        });
        return ok();
    }

    @Override
    public TapTapStatus taptap_leaderboard_show_user_profile(String open_id, String union_id) {
        final String fn = "taptap_leaderboard_show_user_profile";
        if (!initialized) return notInitialized(fn);
        if (!isCn) return needCn(fn);
        if ((open_id == null || open_id.isEmpty()) && (union_id == null || union_id.isEmpty()))
            return fail(TapTapStatus.InvalidArgument, fn, "give an open_id or a union_id");
        final Activity act = activity();
        if (act == null) return fail(TapTapStatus.NoActivity, fn, "no Activity");
        onMain(() -> TapTapLeaderboard.showTapUserProfile(act, s(open_id), s(union_id)));
        return ok();
    }

    // ------------------------------------------------------------------------------------------------ cloud save

    @Override
    public TapTapStatus taptap_cloudsave_set_listener(GMFunction callback) { return setListener(L_CLOUDSAVE, callback); }

    /** One cloud-save request: TapSDK calls exactly one of its methods; anything unexpected still answers once. */
    private class SaveCallback implements TapCloudSaveRequestCallback {
        final GMFunction cb;
        final String fn;
        final Extra extra;
        final String targetPath;
        final AtomicBoolean done = new AtomicBoolean(false);

        SaveCallback(GMFunction cb, String fn, Extra extra, String targetPath) {
            this.cb = cb;
            this.fn = fn;
            this.extra = extra;
            this.targetPath = targetPath;
        }

        void send(StructStream r) {
            if (done.compareAndSet(false, true)) answer(cb, r);
        }

        void archive(ArchiveData a) {
            StructStream r = okResult();
            if (a != null) r.kv("archive", archiveStruct(a));
            else r.kv("archive", undefined());
            send(r);
        }

        void file(byte[] data) {
            if (done.get()) return;
            try {
                File f = new File(targetPath);
                File dir = f.getParentFile();
                if (dir != null && !dir.exists()) dir.mkdirs();
                try (FileOutputStream out = new FileOutputStream(f)) {
                    if (data != null) out.write(data);
                }
                send(okResult().kv("path", targetPath).kv("size", data == null ? 0.0 : (double) data.length));
            } catch (Throwable t) {
                StructStream r = failResult(TapTapStatus.InvalidArgument, fn + ": could not write " + targetPath + ": " + t, 0);
                extra.add(r);
                send(r);
            }
        }

        @Override
        public void onArchiveCreated(ArchiveData a) { archive(a); }

        @Override
        public void onArchiveUpdated(ArchiveData a) { archive(a); }

        @Override
        public void onArchiveDeleted(ArchiveData a) { send(okResult().kv("uuid", a == null ? "" : s(a.getUuid()))); }

        @Override
        public void onArchiveListResult(List<ArchiveData> list) {
            ArrayStream arr = new ArrayStream();
            if (list != null) {
                int n = 0;
                for (ArchiveData a : list) {
                    if (a == null) continue;
                    if (++n > 1000) break;
                    arr.add(archiveStruct(a));
                }
            }
            send(okResult().kv("saves", arr));
        }

        @Override
        public void onArchiveDataResult(byte[] data) { file(data); }

        @Override
        public void onArchiveCoverResult(byte[] data) { file(data); }

        @Override
        public void onRequestError(int code, String message) {
            if (done.get()) return;
            StructStream r = failResult(TapTapStatus.SdkError, fn + ": " + s(message), code);
            extra.add(r);
            send(r);
        }

        void failWith(Throwable t) {
            if (done.get()) return;
            StructStream r = failResult(TapTapStatus.SdkError, fn + ": " + t, 0);
            extra.add(r);
            send(r);
        }
    }

    private static ArchiveMetadata metadata(TapTapArchiveMeta m) {
        ArchiveMetadata.Builder b = new ArchiveMetadata.Builder()
                .setName(s(m.name()))
                .setSummary(s(m.summary()));
        if (m.extra().isPresent()) b.setExtra(m.extra().get());
        if (m.playtime().isPresent()) b.setPlaytime(m.playtime().get());
        return b.build();
    }

    @Override
    public TapTapStatus taptap_cloudsave_list(GMFunction callback) {
        final String fn = "taptap_cloudsave_list";
        if (!initialized) return notInitializedCb(fn, callback, X_SAVES);
        if (!isCn) return needCnCb(fn, callback, X_SAVES);
        final SaveCallback sc = new SaveCallback(callback, fn, X_SAVES, null);
        try {
            TapTapCloudSave.getArchiveList(sc);
        } catch (Throwable t) {
            sc.failWith(t);
        }
        return ok();
    }

    @Override
    public TapTapStatus taptap_cloudsave_create(TapTapArchiveMeta meta, String data_path, String cover_path, GMFunction callback) {
        final String fn = "taptap_cloudsave_create";
        if (!initialized) return notInitializedCb(fn, callback, X_ARCHIVE);
        if (!isCn) return needCnCb(fn, callback, X_ARCHIVE);
        if (meta == null || meta.name() == null || meta.name().isEmpty() || data_path == null || data_path.isEmpty())
            return failCb(TapTapStatus.InvalidArgument, fn, "needs meta.name and data_path", callback, X_ARCHIVE);
        if (!new File(data_path).isFile())
            return failCb(TapTapStatus.InvalidArgument, fn, "data_path is not a file: " + data_path, callback, X_ARCHIVE);
        final SaveCallback sc = new SaveCallback(callback, fn, X_ARCHIVE, null);
        try {
            TapTapCloudSave.createArchive(metadata(meta), data_path, cover_path == null || cover_path.isEmpty() ? null : cover_path, sc);
        } catch (Throwable t) {
            sc.failWith(t);
        }
        return ok();
    }

    @Override
    public TapTapStatus taptap_cloudsave_update(String uuid, TapTapArchiveMeta meta, String data_path, String cover_path,
                                                GMFunction callback) {
        final String fn = "taptap_cloudsave_update";
        if (!initialized) return notInitializedCb(fn, callback, X_ARCHIVE);
        if (!isCn) return needCnCb(fn, callback, X_ARCHIVE);
        if (uuid == null || uuid.isEmpty() || meta == null || meta.name() == null || meta.name().isEmpty()
                || data_path == null || data_path.isEmpty())
            return failCb(TapTapStatus.InvalidArgument, fn, "needs uuid, meta.name and data_path", callback, X_ARCHIVE);
        if (!new File(data_path).isFile())
            return failCb(TapTapStatus.InvalidArgument, fn, "data_path is not a file: " + data_path, callback, X_ARCHIVE);
        final SaveCallback sc = new SaveCallback(callback, fn, X_ARCHIVE, null);
        try {
            TapTapCloudSave.updateArchive(uuid, metadata(meta), data_path,
                    cover_path == null || cover_path.isEmpty() ? null : cover_path, sc);
        } catch (Throwable t) {
            sc.failWith(t);
        }
        return ok();
    }

    @Override
    public TapTapStatus taptap_cloudsave_delete(String uuid, GMFunction callback) {
        final String fn = "taptap_cloudsave_delete";
        if (!initialized) return notInitializedCb(fn, callback, X_UUID);
        if (!isCn) return needCnCb(fn, callback, X_UUID);
        if (uuid == null || uuid.isEmpty()) return failCb(TapTapStatus.InvalidArgument, fn, "uuid is empty", callback, X_UUID);
        final SaveCallback sc = new SaveCallback(callback, fn, X_UUID, null);
        try {
            TapTapCloudSave.deleteArchive(uuid, sc);
        } catch (Throwable t) {
            sc.failWith(t);
        }
        return ok();
    }

    private TapTapStatus getFile(boolean cover, String uuid, String file_id, String target_path, GMFunction callback) {
        final String fn = cover ? "taptap_cloudsave_get_cover" : "taptap_cloudsave_get_data";
        if (!initialized) return notInitializedCb(fn, callback, X_FILE);
        if (!isCn) return needCnCb(fn, callback, X_FILE);
        if (uuid == null || uuid.isEmpty() || file_id == null || file_id.isEmpty() || target_path == null || target_path.isEmpty())
            return failCb(TapTapStatus.InvalidArgument, fn, "needs uuid, file_id and target_path", callback, X_FILE);
        final SaveCallback sc = new SaveCallback(callback, fn, X_FILE, target_path);
        try {
            if (cover) TapTapCloudSave.getArchiveCover(uuid, file_id, sc);
            else TapTapCloudSave.getArchiveData(uuid, file_id, sc);
        } catch (Throwable t) {
            sc.failWith(t);
        }
        return ok();
    }

    @Override
    public TapTapStatus taptap_cloudsave_get_data(String uuid, String file_id, String target_path, GMFunction callback) {
        return getFile(false, uuid, file_id, target_path, callback);
    }

    @Override
    public TapTapStatus taptap_cloudsave_get_cover(String uuid, String file_id, String target_path, GMFunction callback) {
        return getFile(true, uuid, file_id, target_path, callback);
    }

    // ------------------------------------------------------------------------------------------------ license and DLC

    @Override
    public TapTapStatus taptap_license_set_listener(GMFunction callback) { return setListener(L_OWNERSHIP, callback); }

    @Override
    public TapTapStatus taptap_license_check(boolean force) {
        final String fn = "taptap_license_check";
        if (!initialized) return notInitialized(fn);
        final Activity act = activity();
        if (act == null) return fail(TapTapStatus.NoActivity, fn, "no Activity");
        onMain(() -> TapTapLicense.checkLicense(act, force));
        return ok();
    }

    @Override
    public TapTapStatus taptap_dlc_query(String dlc_ids, GMFunction callback) {
        final String fn = "taptap_dlc_query";
        if (!initialized) return notInitializedCb(fn, callback, X_DLCS);
        final List<String> ids = csv(dlc_ids, 21);
        if (ids.isEmpty() || ids.size() > 20)
            return failCb(TapTapStatus.InvalidArgument, fn, "give 1-20 comma-separated DLC ids", callback, X_DLCS);
        final Activity act = activity();
        if (act == null) return failCb(TapTapStatus.NoActivity, fn, "no Activity", callback, X_DLCS);
        synchronized (lock) {
            if (dlcQueryCb != null) return failCb(TapTapStatus.Busy, fn, "a DLC query is already running", callback, X_DLCS);
            dlcQueryCb = callback;
        }
        onMain(() -> {
            try {
                TapTapLicense.queryDLC(act, ids);
            } catch (Throwable t) {
                GMFunction cb;
                synchronized (lock) {
                    cb = dlcQueryCb;
                    dlcQueryCb = null;
                }
                if (cb != null) sdkFail(cb, fn, 0, t.toString(), X_DLCS);
            }
        });
        return ok();
    }

    @Override
    public TapTapStatus taptap_dlc_purchase(String dlc_id, GMFunction callback) {
        final String fn = "taptap_dlc_purchase";
        if (!initialized) return notInitializedCb(fn, callback, X_PURCHASE);
        if (dlc_id == null || dlc_id.isEmpty()) return failCb(TapTapStatus.InvalidArgument, fn, "dlc_id is empty", callback, X_PURCHASE);
        final Activity act = activity();
        if (act == null) return failCb(TapTapStatus.NoActivity, fn, "no Activity", callback, X_PURCHASE);
        synchronized (lock) {
            if (dlcPurchaseCb != null) return failCb(TapTapStatus.Busy, fn, "a DLC purchase is already running", callback, X_PURCHASE);
            dlcPurchaseCb = callback;
        }
        onMain(() -> {
            try {
                TapTapLicense.purchaseDLC(act, dlc_id);
            } catch (Throwable t) {
                GMFunction cb;
                synchronized (lock) {
                    cb = dlcPurchaseCb;
                    dlcPurchaseCb = null;
                }
                if (cb != null) sdkFail(cb, fn, 0, t.toString(), X_PURCHASE);
            }
        });
        return ok();
    }

    // ------------------------------------------------------------------------------------------------ moments

    @Override
    public TapTapStatus taptap_moment_set_listener(GMFunction callback) { return setListener(L_MOMENT, callback); }

    @Override
    public TapTapStatus taptap_moment_open(String scene_id) {
        if (!initialized) return notInitialized("taptap_moment_open");
        if (!isCn) return needCn("taptap_moment_open");
        onMain(() -> {
            if (scene_id == null || scene_id.isEmpty()) TapTapMoment.open();
            else TapTapMoment.openScene(scene_id);
        });
        return ok();
    }

    @Override
    public TapTapStatus taptap_moment_close() {
        if (!initialized) return notInitialized("taptap_moment_close");
        if (!isCn) return needCn("taptap_moment_close");
        onMain(TapTapMoment::close);
        return ok();
    }

    @Override
    public TapTapStatus taptap_moment_fetch_notification() {
        if (!initialized) return notInitialized("taptap_moment_fetch_notification");
        if (!isCn) return needCn("taptap_moment_fetch_notification");
        onMain(TapTapMoment::fetchNotification);
        return ok();
    }

    @Override
    public TapTapStatus taptap_moment_publish(String content, String image_path) {
        final String fn = "taptap_moment_publish";
        if (!initialized) return notInitialized(fn);
        if (!isCn) return needCn(fn);
        final List<String> images = new ArrayList<>();
        if (image_path != null && !image_path.isEmpty()) {
            if (!new File(image_path).isFile()) return fail(TapTapStatus.InvalidArgument, fn, "image_path is not a file: " + image_path);
            images.add(image_path);
        }
        final String text = s(content);
        onMain(() -> TapTapMoment.publish(new PublishMetaData(text, new ArrayList<>(), images)));
        return ok();
    }

    // ------------------------------------------------------------------------------------------------ events

    @Override
    public TapTapStatus taptap_event_log(String name, String properties_json) {
        final String fn = "taptap_event_log";
        if (!initialized) return notInitialized(fn);
        if (name == null || name.isEmpty()) return fail(TapTapStatus.InvalidArgument, fn, "name is empty");
        try {
            TapTapEvent.logEvent(name, jsonOrNull(properties_json));
            return ok();
        } catch (org.json.JSONException e) {
            return fail(TapTapStatus.InvalidArgument, fn, "properties_json is not a JSON object");
        } catch (Throwable t) {
            return fail(TapTapStatus.SdkError, fn, t.toString());
        }
    }

    @Override
    public TapTapStatus taptap_event_set_user(String user_id, String properties_json) {
        final String fn = "taptap_event_set_user";
        if (!initialized) return notInitialized(fn);
        if (user_id == null || user_id.isEmpty()) return fail(TapTapStatus.InvalidArgument, fn, "user_id is empty");
        try {
            TapTapEvent.setUserId(user_id, jsonOrNull(properties_json));
            return ok();
        } catch (org.json.JSONException e) {
            return fail(TapTapStatus.InvalidArgument, fn, "properties_json is not a JSON object");
        } catch (Throwable t) {
            return fail(TapTapStatus.SdkError, fn, t.toString());
        }
    }

    @Override
    public TapTapStatus taptap_event_clear_user() {
        if (!initialized) return notInitialized("taptap_event_clear_user");
        try {
            TapTapEvent.clearUser();
            return ok();
        } catch (Throwable t) {
            return fail(TapTapStatus.SdkError, "taptap_event_clear_user", t.toString());
        }
    }

    @Override
    public TapTapStatus taptap_event_add_common(String properties_json) {
        final String fn = "taptap_event_add_common";
        if (!initialized) return notInitialized(fn);
        try {
            JSONObject o = jsonOrNull(properties_json);
            if (o == null) return fail(TapTapStatus.InvalidArgument, fn, "properties_json is empty");
            TapTapEvent.addCommon(o);
            return ok();
        } catch (org.json.JSONException e) {
            return fail(TapTapStatus.InvalidArgument, fn, "properties_json is not a JSON object");
        } catch (Throwable t) {
            return fail(TapTapStatus.SdkError, fn, t.toString());
        }
    }

    // ------------------------------------------------------------------------------------------------ update and review

    @Override
    public TapTapStatus taptap_update_check_force() {
        if (!initialized) return notInitialized("taptap_update_check_force");
        if (!isCn) return needCn("taptap_update_check_force");
        onMain(TapTapUpdate::checkForceUpdate);
        return ok();
    }

    @Override
    public TapTapStatus taptap_update_open() {
        final String fn = "taptap_update_open";
        if (!initialized) return notInitialized(fn);
        if (!isCn) return needCn(fn);
        final Activity act = activity();
        if (act == null) return fail(TapTapStatus.NoActivity, fn, "no Activity");
        onMain(() -> TapTapUpdate.updateGame(act, new TapTapUpdateCallback() {
            @Override
            public void onCancel() {
            }
        }));
        return ok();
    }

    @Override
    public TapTapStatus taptap_review_open() {
        if (!initialized) return notInitialized("taptap_review_open");
        if (!isCn) return needCn("taptap_review_open");
        onMain(TapTapReview::openReview);
        return ok();
    }
}
