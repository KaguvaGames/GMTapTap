// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.enums;

public enum TapTapCollection
{
    Public((int)0),
    Friends((int)1);

    private final int value;
    private TapTapCollection(int v)
    {
        this.value = v;
    }
    public int value()
    {
        return this.value;
    }
    public static TapTapCollection from(int v)
    {
        switch (v)
        {
            case 0:
                return TapTapCollection.Public;
            case 1:
                return TapTapCollection.Friends;
            default:
                return null;
        }
    }
}