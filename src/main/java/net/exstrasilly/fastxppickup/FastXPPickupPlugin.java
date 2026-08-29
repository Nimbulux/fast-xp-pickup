package net.exstrasilly.fastxppickup;

import org.bukkit.Bukkit;
import org.bukkit.entity.Player;
import org.bukkit.event.EventHandler;
import org.bukkit.event.Listener;
import org.bukkit.event.player.PlayerExpCooldownChangeEvent;
import org.bukkit.plugin.java.JavaPlugin;

public class FastXPPickupPlugin extends JavaPlugin implements Listener {

    private static final String PERMISSION = "fastxppickup.pickup";

    @Override
    public void onEnable() {
        Bukkit.getPluginManager().registerEvents(this, this);

        getLogger().info("====================");
        getLogger().info("Nimbulux_ Build! - Fast XP Pickup enabled");
        getLogger().info("XP orb pickup delay removed for all players!");
        getLogger().info("====================");

        // Safety net: force the cooldown to 0 every tick (works even if the
        // event never fires on some server versions).
        Bukkit.getScheduler().runTaskTimer(this, () -> {
            for (Player player : Bukkit.getOnlinePlayers()) {
                int cooldown = player.getExpCooldown();
                if (cooldown > 0 && player.hasPermission(PERMISSION)) {
                    player.setExpCooldown(0);
                }
            }
        }, 1L, 1L);
    }

    @EventHandler
    public void onExpCooldown(PlayerExpCooldownChangeEvent event) {
        if (event.getPlayer().hasPermission(PERMISSION)) {
            event.setNewCooldown(0);
        }
    }
}
