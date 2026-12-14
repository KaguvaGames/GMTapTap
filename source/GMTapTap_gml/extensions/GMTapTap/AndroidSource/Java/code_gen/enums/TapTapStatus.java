// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.enums;

public enum TapTapStatus
{
    Ok((int)0),
    NotInitialized((int)-1),
    NotSupported((int)-2),
    InvalidArgument((int)-3),
    AlreadyInitialized((int)-4),
    NoActivity((int)-5),
    Busy((int)-6),
    NotLoggedIn((int)-7),
    Cancelled((int)-8),
    RestartRequired((int)-9),
    PlatformNotFound((int)-10),
    SdkError((int)-100);

    private final int value;
    private TapTapStatus(int v)
    {
        this.value = v;
    }
    public int value()
    {
        return this.value;
    }
    public static TapTapStatus from(int v)
    {
        switch (v)
        {
            case 0:
                return TapTapStatus.Ok;
            case -1:
                return TapTapStatus.NotInitialized;
            case -2:
                return TapTapStatus.NotSupported;
            case -3:
                return TapTapStatus.InvalidArgument;
            case -4:
                return TapTapStatus.AlreadyInitialized;
            case -5:
                return TapTapStatus.NoActivity;
            case -6:
                return TapTapStatus.Busy;
            case -7:
                return TapTapStatus.NotLoggedIn;
            case -8:
                return TapTapStatus.Cancelled;
            case -9:
                return TapTapStatus.RestartRequired;
            case -10:
                return TapTapStatus.PlatformNotFound;
            case -100:
                return TapTapStatus.SdkError;
            default:
                return null;
        }
    }
}