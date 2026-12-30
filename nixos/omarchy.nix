# Omarchy runtime on NixOS.
#
# Omarchy's tree lives in this repo: config/ (shipped as ~/.config), with the
# runtime pieces at:
#   ~/.config/hypr    - Hyprland Lua config (omarchy defaults, flattened, + user modules)
#   ~/.config/shell   - Quickshell QML desktop (bar, launcher, lock, panels)
#   ~/.config/themes  - theme collection
#   ~/.config/themed  - the few theme templates we ship (kitty, shell, gum, hyprland)
#   ~/.local/scripts/omarchy - omarchy-* runtime scripts (on PATH via zsh + uwsm env)
#
# Points the runtime at that tree and installs the commands those pieces call.
{ pkgs, lib, ... }:

let
  # ttfx (terminal text effects, used by the screensaver) — not in nixpkgs.
  ttfx = pkgs.callPackage ./pkgs/ttfx.nix { };
  # aether (image -> theme GUI) — not in nixpkgs.
  aether = pkgs.callPackage ./pkgs/aether.nix { };
in
{
  # Fold the WebP/JPEG2000/etc. image-format plugins into quickshell's Qt
  # wrapper so the wallpaper (Background.qml) can decode WebP theme
  # backgrounds. Arch omarchy gets this via its qt6-* package list.
  nixpkgs.overlays = [
    (final: prev: {
      quickshell = prev.quickshell.overrideAttrs (old: {
        buildInputs = (old.buildInputs or [ ]) ++ [ prev.kdePackages.qtimageformats ];
      });
    })
  ];

  environment.sessionVariables = {
    OMARCHY_PATH = "$HOME/.config";
    # The plain `gsettings` CLI (used by omarchy-theme-set-gnome) only finds
    # schemas through XDG_DATA_DIRS; without these it fails with "No schemas
    # installed" and color-scheme/icon-theme never reach dconf (or the portal
    # that libadwaita apps like Nautilus read dark mode from).
    XDG_DATA_DIRS = [
      "${pkgs.gsettings-desktop-schemas}/share/gsettings-schemas/${pkgs.gsettings-desktop-schemas.name}"
      "${pkgs.gtk3}/share/gsettings-schemas/${pkgs.gtk3.name}"
    ];
    XCURSOR_THEME = "breeze_cursors";
    XCURSOR_SIZE = "24";
  };

  # GNOME interface defaults (system dconf db). The user db wins, so
  # omarchy-theme-set-gnome can still flip to light themes / other icons.
  programs.dconf.enable = true;
  programs.dconf.profiles.user.databases = [
    {
      settings."org/gnome/desktop/interface" = {
        color-scheme = "prefer-dark";
        gtk-theme = "Adwaita-dark";
        icon-theme = "Yaru-red";
        cursor-theme = "breeze_cursors";
        cursor-size = lib.gvariant.mkInt32 24;
      };
    }
  ];

  # uwsm sources ~/.config/uwsm/env.d/* (shipped from this repo as
  # config/uwsm/env.d/20-omarchy), which exports OMARCHY_PATH and the omarchy
  # bin paths for graphical-session processes started via uwsm.

  environment.systemPackages = with pkgs; [
    # Desktop shell runtime
    quickshell
    gum
    jq
    glib # gsettings (GTK theme + color-scheme retint)

    ttfx # terminal text effects, used by the omarchy screensaver
    aether # image -> Omarchy theme GUI

    # Compositor utilities used by the shell and omarchy scripts
    hyprland # hyprctl scripting, monitor watch/focus helpers
    grim
    slurp
    satty
    wl-clipboard
    cliphist
    brightnessctl
    pamixer
    hyprsunset # blue-light filter / night light (bar nightlight plugin)

    swaynotificationcenter # notification daemon + control center
    inotify-tools
    socat
    ydotool
    wtype # clipboard paste / emoji insert
    libnotify # notify-send
    ddcutil # external monitor brightness
    power-profiles-daemon

    # Launcher / terminal integration
    uwsm
    xdg-terminal-exec
    kitty # omarchy default terminal (list: omarchy.list)

    # Portals; omarchy sets XDG_CURRENT_DESKTOP=Hyprland itself
    xdg-desktop-portal-hyprland
    xdg-desktop-portal-gtk

    # Fonts used by the shell (menu glyphs, emoji picker) and themes
    noto-fonts-color-emoji
    webp-pixbuf-loader # image picker thumbnails

    # GTK apps (swaync, dialogs) resolve the portal icon theme
    # org.gnome.desktop.interface icon-theme = breeze-dark.
    kdePackages.breeze-icons

    # Icon themes named by each theme's icons.theme (Yaru-red, Yaru-blue, ...)
    yaru-theme

    # Cursor theme (breeze_cursors / Breeze_Light)
    kdePackages.breeze

    # Thumbnail generators used by the theme background picker
    vips # vipsthumbnail
    ffmpegthumbnailer

    ffmpeg # theme background video support
  ];

  # Qt theming through qt6ct (Hyprland sets QT_QPA_PLATFORMTHEME=qt6ct in
  # config/hypr/conf/environment.lua). The module installs qt5ct + qt6ct and,
  # more importantly, puts the profile's qt-5/qt-6 plugin dirs on
  # QT_PLUGIN_PATH so Qt apps can load the platform theme plugin at all.
  # qt6ct.conf + palette are generated per omarchy theme by
  # config/omarchy/hooks/theme-set and config/themed/qt6ct-colors.conf.tpl.
  qt.enable = true;
  qt.platformTheme = "qt5ct";

  xdg.portal.enable = true;

  # ddcutil needs /dev/i2c-* access
  hardware.i2c.enable = true;
  users.users.vitorwdson.extraGroups = [ "i2c" ];

  services.power-profiles-daemon.enable = true;

  # Battery widget / low-battery warning / omarchy-battery-status (UPower)
  services.upower.enable = true;

  # Bar bluetooth widget + omarchy-bluetooth-* (bluez)
  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;
  # Pairing agent. Without one, bluetoothd rejects passkey confirmations
  # ("No agent available for request type 2") and devices never pair.
  # blueman-applet starts through XDG autostart (uwsm), like nm-applet.
  services.blueman.enable = true;
}
