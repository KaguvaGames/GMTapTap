// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.records;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.codecs.*;

import java.nio.ByteBuffer;
import java.util.Optional;

public record TapTapConfig(String client_id, String client_token, int region, java.util.Optional<Boolean> enable_log, java.util.Optional<Boolean> portrait, java.util.Optional<Integer> preferred_language, java.util.Optional<String> game_version, java.util.Optional<String> channel, java.util.Optional<Boolean> enable_event, java.util.Optional<Boolean> compliance_show_switch_account, java.util.Optional<Boolean> compliance_use_age_range, java.util.Optional<Boolean> achievement_toast, java.util.Optional<String> pc_public_key, java.util.Optional<Boolean> pc_restart_if_necessary) implements GMExtWire.ITypedStruct
{
    public static final int CODEC_ID = 0;
    @Override
    public void encode(GMExtWire.IByteWriter b)
    {
        TapTapConfigCodec.write(b, this);
    }
}
