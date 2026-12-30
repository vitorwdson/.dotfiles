-- Environment variables and autostart (runs after omarchy defaults)

------------------------- ENVIRONMENT ----------------------
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct") -- for Qt apps
hl.env("SSH_AUTH_SOCK", os.getenv("XDG_RUNTIME_DIR") .. "/gcr/ssh")
hl.env("XCURSOR_THEME", "breeze_cursors") -- kdePackages.breeze (nixos/omarchy.nix)
hl.env("OMARCHY_SCREENSHOT_DIR", os.getenv("HOME") .. "/Pictures/Screenshots") -- read by omarchy-capture-screenshot

------------------------- AUTOSTART (was exec-once) --------
hl.on("hyprland.start", function()
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    hl.exec_cmd("swaync")
    hl.exec_cmd("pypr")
    hl.exec_cmd("solaar --window=hide")
    hl.exec_cmd("hyprctl setcursor breeze_cursors 24")

    hl.exec_cmd("firefox", { workspace = "1 silent" })
    hl.exec_cmd("kitty --session ~/.config/kitty/startup.conf", { workspace = "2 silent" })
    -- Chat apps share a tabbed group on workspace 3 (conf/rules.lua). Each one
    -- only starts where it's installed (whatsapp-lite is per machine).
    hl.exec_cmd("command -v vesktop >/dev/null && exec vesktop", { workspace = "3 silent" })
    hl.exec_cmd("command -v whatsapp-lite >/dev/null && exec whatsapp-lite", { workspace = "3 silent" })
    hl.exec_cmd("spotify", { workspace = "4 silent" })
end)
