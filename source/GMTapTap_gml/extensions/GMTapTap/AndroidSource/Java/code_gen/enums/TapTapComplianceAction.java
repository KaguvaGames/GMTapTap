// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.enums;

public enum TapTapComplianceAction
{
    None((int)0),
    Toast((int)1),
    Alert((int)2),
    Exit((int)3);

    private final int value;
    private TapTapComplianceAction(int v)
    {
        this.value = v;
    }
    public int value()
    {
        return this.value;
    }
    public static TapTapComplianceAction from(int v)
    {
        switch (v)
        {
            case 0:
                return TapTapComplianceAction.None;
            case 1:
                return TapTapComplianceAction.Toast;
            case 2:
                return TapTapComplianceAction.Alert;
            case 3:
                return TapTapComplianceAction.Exit;
            default:
                return null;
        }
    }
}