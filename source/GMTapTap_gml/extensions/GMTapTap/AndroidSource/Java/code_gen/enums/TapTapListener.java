// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.enums;

public enum TapTapListener
{
    System((int)0),
    Compliance((int)1),
    Achievement((int)2),
    Leaderboard((int)3),
    CloudSave((int)4),
    Ownership((int)5),
    Moment((int)6);

    private final int value;
    private TapTapListener(int v)
    {
        this.value = v;
    }
    public int value()
    {
        return this.value;
    }
    public static TapTapListener from(int v)
    {
        switch (v)
        {
            case 0:
                return TapTapListener.System;
            case 1:
                return TapTapListener.Compliance;
            case 2:
                return TapTapListener.Achievement;
            case 3:
                return TapTapListener.Leaderboard;
            case 4:
                return TapTapListener.CloudSave;
            case 5:
                return TapTapListener.Ownership;
            case 6:
                return TapTapListener.Moment;
            default:
                return null;
        }
    }
}