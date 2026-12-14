// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.enums;

public enum TapTapRegion
{
    CN((int)0),
    Global((int)1);

    private final int value;
    private TapTapRegion(int v)
    {
        this.value = v;
    }
    public int value()
    {
        return this.value;
    }
    public static TapTapRegion from(int v)
    {
        switch (v)
        {
            case 0:
                return TapTapRegion.CN;
            case 1:
                return TapTapRegion.Global;
            default:
                return null;
        }
    }
}