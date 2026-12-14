// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.codecs;

import java.nio.ByteBuffer;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import java.util.Optional;
import ${YYAndroidPackageName}.records.*;

public final class TapTapArchiveMetaCodec {
    private TapTapArchiveMetaCodec()
    {
    }
    public static TapTapArchiveMeta read(ByteBuffer b)
    {
        String name = GMExtWire.readString(b);

        String summary = GMExtWire.readString(b);

        java.util.Optional<String> extra = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            String __opt_extra = GMExtWire.readString(b);
            extra = java.util.Optional.of(__opt_extra);
        }

        java.util.Optional<Integer> playtime = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            int __opt_playtime = GMExtWire.readI32(b);
            playtime = java.util.Optional.of(__opt_playtime);
        }

        return new TapTapArchiveMeta(name, summary, extra, playtime);
    }

    public static void write(GMExtWire.IByteWriter b, TapTapArchiveMeta obj)
    {
        GMExtWire.writeString(b, obj.name());

        GMExtWire.writeString(b, obj.summary());

        GMExtWire.writeBool(b, obj.extra() != null && obj.extra().isPresent());
        if (obj.extra() != null && obj.extra().isPresent())
        {
            GMExtWire.writeString(b, obj.extra().get());
        }

        GMExtWire.writeBool(b, obj.playtime() != null && obj.playtime().isPresent());
        if (obj.playtime() != null && obj.playtime().isPresent())
        {
            GMExtWire.writeI32(b, obj.playtime().get());
        }

    }
}