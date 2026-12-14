// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.enums;

public enum TapTapComplianceCode
{
    LoginSuccess((int)500),
    Exited((int)1000),
    SwitchAccount((int)1001),
    PeriodRestrict((int)1030),
    DurationLimit((int)1050),
    AgeLimit((int)1100),
    InvalidClientOrNetworkError((int)1200),
    RealNameStop((int)9002),
    Action((int)8002);

    private final int value;
    private TapTapComplianceCode(int v)
    {
        this.value = v;
    }
    public int value()
    {
        return this.value;
    }
    public static TapTapComplianceCode from(int v)
    {
        switch (v)
        {
            case 500:
                return TapTapComplianceCode.LoginSuccess;
            case 1000:
                return TapTapComplianceCode.Exited;
            case 1001:
                return TapTapComplianceCode.SwitchAccount;
            case 1030:
                return TapTapComplianceCode.PeriodRestrict;
            case 1050:
                return TapTapComplianceCode.DurationLimit;
            case 1100:
                return TapTapComplianceCode.AgeLimit;
            case 1200:
                return TapTapComplianceCode.InvalidClientOrNetworkError;
            case 9002:
                return TapTapComplianceCode.RealNameStop;
            case 8002:
                return TapTapComplianceCode.Action;
            default:
                return null;
        }
    }
}