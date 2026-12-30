-- Hyprland config — Lua format (Hyprland 0.55+)
-- Omarchy-based setup. Omarchy upstream ships these defaults under
-- $OMARCHY_PATH/default/hypr; here the tree is flattened into ~/.config/hypr.
-- Each require()d file is an isolated scope: an error in one file does not
-- stop the others from loading.

------------------------- MONITORS -------------------------
-- LG monitor at 75 Hz (matched by name, not port). Uses the exact 75 Hz timing
-- from the monitor's EDID as a modeline: some GPUs (e.g. the laptop's Intel
-- HDMI port) drop the 174.5 MHz mode from the list, and Hyprland's own 75 Hz
-- fallback timing is "out of range" for this monitor.
hl.monitor({
    output = "desc:LG Electronics LG FULL HD",
    mode = "modeline 174.5 1920 1968 2000 2080 1080 1083 1088 1119 +hsync +vsync",
    position = "auto",
    scale = 1,
})
-- Anything else (laptop panel, external monitors): native mode
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

-- KVM docking: when the LG is connected (KVM switched to this machine), turn the
-- laptop panel off so everything moves to the LG; when it disconnects, turn the
-- panel back on. The re-enable can't be left to omarchy's monitor watcher: with
-- the panel off and the LG gone, Hyprland's placeholder output counts as an
-- "active external monitor", so its recovery skips the panel. omarchy-hw-laptop
-- keeps this a no-op on the desktop, which shares this config.
local function is_lg(mon)
    return mon and mon.description and mon.description:find("LG Electronics LG FULL HD", 1, true)
end
local function lg_dock(mon)
    if is_lg(mon) then
        hl.exec_cmd("omarchy-hw-laptop && omarchy-hyprland-monitor-internal off")
    end
end
hl.on("monitor.added", lg_dock)
hl.on("monitor.removed", function(mon)
    if is_lg(mon) then
        hl.exec_cmd("omarchy-hw-laptop && omarchy-hyprland-monitor-internal on")
    end
end)
-- Also cover logging in with the KVM already on the laptop
hl.on("hyprland.start", function()
    for _, mon in ipairs(hl.get_monitors()) do
        lg_dock(mon)
    end
end)

------------------------- BOOTSTRAP ------------------------
-- Wipes omarchy/hypr/theme modules so reloads pick up file changes and adds
-- ~/.local/state, ~/.config and $OMARCHY_PATH to package.path.
dofile((os.getenv("OMARCHY_PATH") or "/home/vitorwdson/.config") .. "/hypr/bootstrap.lua")

------------------------- OMARCHY DEFAULTS -----------------
-- Loads helpers, autostart, bindings, envs, looknfeel, input, windows, the
-- app window rules and the current theme's hyprland.lua.
-- Skip omarchy's default keybinds; conf/keybinds.lua holds the personal set.
_G.omarchy_default_bindings = false
require("hypr.omarchy")

------------------------- PERSONAL MODULES -----------------
require("hypr.conf.options")
require("hypr.conf.animations")
require("hypr.conf.rules")
require("hypr.conf.keybinds")
require("hypr.conf.environment")

------------------------- RUNTIME TOGGLES ------------------
-- State written by omarchy scripts (clamshell / laptop-display toggle, etc.)
-- under ~/.local/state/omarchy/toggles/hypr; must load last so it can override.
require("hypr.toggles")
