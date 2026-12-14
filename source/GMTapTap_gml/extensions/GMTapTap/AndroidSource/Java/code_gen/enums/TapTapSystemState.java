// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.enums;

public enum TapTapSystemState
{
    Unknown((int)0),
    PlatformOnline((int)1),
    PlatformOffline((int)2),
    PlatformShutdown((int)3),
    DuplicateSession((int)4);

    private final int value;
    private TapTapSystemState(int v)
    {
        this.value = v;
    }
    public int value()
    {
        return this.value;
    }
    public static TapTapSystemState from(int v)
    {
        switch (v)
        {
            case 0:
                return TapTapSystemState.Unknown;
            case 1:
                return TapTapSystemState.PlatformOnline;
            case 2:
                return TapTapSystemState.PlatformOffline;
            case 3:
                return TapTapSystemState.PlatformShutdown;
            case 4:
                return TapTapSystemState.DuplicateSession;
            default:
                return null;
        }
    }
}