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
    hl.exec_cmd("vesktop", { workspace = "3 silent" })
    hl.exec_cmd("spotify", { workspace = "4 silent" })
end)
