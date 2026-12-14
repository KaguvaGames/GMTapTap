// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.codecs;

import java.nio.ByteBuffer;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import java.util.Optional;
import ${YYAndroidPackageName}.records.*;

public final class TapTapConfigCodec {
    private TapTapConfigCodec()
    {
    }
    public static TapTapConfig read(ByteBuffer b)
    {
        String client_id = GMExtWire.readString(b);

        String client_token = GMExtWire.readString(b);

        int region = GMExtWire.readI32(b);

        java.util.Optional<Boolean> enable_log = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            boolean __opt_enable_log = GMExtWire.readBool(b);
            enable_log = java.util.Optional.of(__opt_enable_log);
        }

        java.util.Optional<Boolean> portrait = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            boolean __opt_portrait = GMExtWire.readBool(b);
            portrait = java.util.Optional.of(__opt_portrait);
        }

        java.util.Optional<Integer> preferred_language = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            int __opt_preferred_language = GMExtWire.readI32(b);
            preferred_language = java.util.Optional.of(__opt_preferred_language);
        }

        java.util.Optional<String> game_version = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            String __opt_game_version = GMExtWire.readString(b);
            game_version = java.util.Optional.of(__opt_game_version);
        }

        java.util.Optional<String> channel = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            String __opt_channel = GMExtWire.readString(b);
            channel = java.util.Optional.of(__opt_channel);
        }

        java.util.Optional<Boolean> enable_event = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            boolean __opt_enable_event = GMExtWire.readBool(b);
            enable_event = java.util.Optional.of(__opt_enable_event);
        }

        java.util.Optional<Boolean> compliance_show_switch_account = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            boolean __opt_compliance_show_switch_account = GMExtWire.readBool(b);
            compliance_show_switch_account = java.util.Optional.of(__opt_compliance_show_switch_account);
        }

        java.util.Optional<Boolean> compliance_use_age_range = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            boolean __opt_compliance_use_age_range = GMExtWire.readBool(b);
            compliance_use_age_range = java.util.Optional.of(__opt_compliance_use_age_range);
        }

        java.util.Optional<Boolean> achievement_toast = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            boolean __opt_achievement_toast = GMExtWire.readBool(b);
            achievement_toast = java.util.Optional.of(__opt_achievement_toast);
        }

        java.util.Optional<String> pc_public_key = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            String __opt_pc_public_key = GMExtWire.readString(b);
            pc_public_key = java.util.Optional.of(__opt_pc_public_key);
        }

        java.util.Optional<Boolean> pc_restart_if_necessary = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            boolean __opt_pc_restart_if_necessary = GMExtWire.readBool(b);
            pc_restart_if_necessary = java.util.Optional.of(__opt_pc_restart_if_necessary);
        }

        return new TapTapConfig(client_id, client_token, region, enable_log, portrait, preferred_language, game_version, channel, enable_event, compliance_show_switch_account, compliance_use_age_range, achievement_toast, pc_public_key, pc_restart_if_necessary);
    }

    public static void write(GMExtWire.IByteWriter b, TapTapConfig obj)
    {
        GMExtWire.writeString(b, obj.client_id());

        GMExtWire.writeString(b, obj.client_token());

        GMExtWire.writeI32(b, obj.region());

        GMExtWire.writeBool(b, obj.enable_log() != null && obj.enable_log().isPresent());
        if (obj.enable_log() != null && obj.enable_log().isPresent())
        {
            GMExtWire.writeBool(b, obj.enable_log().get());
        }

        GMExtWire.writeBool(b, obj.portrait() != null && obj.portrait().isPresent());
        if (obj.portrait() != null && obj.portrait().isPresent())
        {
            GMExtWire.writeBool(b, obj.portrait().get());
        }

        GMExtWire.writeBool(b, obj.preferred_language() != null && obj.preferred_language().isPresent());
        if (obj.preferred_language() != null && obj.preferred_language().isPresent())
        {
            GMExtWire.writeI32(b, obj.preferred_language().get());
        }

        GMExtWire.writeBool(b, obj.game_version() != null && obj.game_version().isPresent());
        if (obj.game_version() != null && obj.game_version().isPresent())
        {
            GMExtWire.writeString(b, obj.game_version().get());
        }

        GMExtWire.writeBool(b, obj.channel() != null && obj.channel().isPresent());
        if (obj.channel() != null && obj.channel().isPresent())
        {
            GMExtWire.writeString(b, obj.channel().get());
        }

        GMExtWire.writeBool(b, obj.enable_event() != null && obj.enable_event().isPresent());
        if (obj.enable_event() != null && obj.enable_event().isPresent())
        {
            GMExtWire.writeBool(b, obj.enable_event().get());
        }

        GMExtWire.writeBool(b, obj.compliance_show_switch_account() != null && obj.compliance_show_switch_account().isPresent());
        if (obj.compliance_show_switch_account() != null && obj.compliance_show_switch_account().isPresent())
        {
            GMExtWire.writeBool(b, obj.compliance_show_switch_account().get());
        }

        GMExtWire.writeBool(b, obj.compliance_use_age_range() != null && obj.compliance_use_age_range().isPresent());
        if (obj.compliance_use_age_range() != null && obj.compliance_use_age_range().isPresent())
        {
            GMExtWire.writeBool(b, obj.compliance_use_age_range().get());
        }

        GMExtWire.writeBool(b, obj.achievement_toast() != null && obj.achievement_toast().isPresent());
        if (obj.achievement_toast() != null && obj.achievement_toast().isPresent())
        {
            GMExtWire.writeBool(b, obj.achievement_toast().get());
        }

        GMExtWire.writeBool(b, obj.pc_public_key() != null && obj.pc_public_key().isPresent());
        if (obj.pc_public_key() != null && obj.pc_public_key().isPresent())
        {
            GMExtWire.writeString(b, obj.pc_public_key().get());
        }

        GMExtWire.writeBool(b, obj.pc_restart_if_necessary() != null && obj.pc_restart_if_necessary().isPresent());
        if (obj.pc_restart_if_necessary() != null && obj.pc_restart_if_necessary().isPresent())
        {
            GMExtWire.writeBool(b, obj.pc_restart_if_necessary().get());
        }

    }
}