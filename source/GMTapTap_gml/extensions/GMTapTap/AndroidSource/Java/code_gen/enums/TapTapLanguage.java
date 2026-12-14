// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.enums;

public enum TapTapLanguage
{
    Auto((int)0),
    ZhHans((int)1),
    En((int)2),
    ZhHant((int)3),
    Ja((int)4),
    Ko((int)5),
    Th((int)6),
    Id((int)7),
    De((int)8),
    Es((int)9),
    Fr((int)10),
    Pt((int)11),
    Ru((int)12),
    Tr((int)13),
    Vi((int)14);

    private final int value;
    private TapTapLanguage(int v)
    {
        this.value = v;
    }
    public int value()
    {
        return this.value;
    }
    public static TapTapLanguage from(int v)
    {
        switch (v)
        {
            case 0:
                return TapTapLanguage.Auto;
            case 1:
                return TapTapLanguage.ZhHans;
            case 2:
                return TapTapLanguage.En;
            case 3:
                return TapTapLanguage.ZhHant;
            case 4:
                return TapTapLanguage.Ja;
            case 5:
                return TapTapLanguage.Ko;
            case 6:
                return TapTapLanguage.Th;
            case 7:
                return TapTapLanguage.Id;
            case 8:
                return TapTapLanguage.De;
            case 9:
                return TapTapLanguage.Es;
            case 10:
                return TapTapLanguage.Fr;
            case 11:
                return TapTapLanguage.Pt;
            case 12:
                return TapTapLanguage.Ru;
            case 13:
                return TapTapLanguage.Tr;
            case 14:
                return TapTapLanguage.Vi;
            default:
                return null;
        }
    }
}