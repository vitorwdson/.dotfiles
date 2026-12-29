{ inputs, pkgs, config, username, greeter, ... }:
let
  tokyo-night-sddm = pkgs.libsForQt5.callPackage ./pkgs/tokyo-night-sddm.nix { };
  stable = import <nixos-stable> { config = { allowUnfree = true; }; };
in
{
  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
    withUWSM  = true;
  };
  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  xdg.mime.defaultApplications = {
    "inode/directory" = "org.gnome.Nautilus.desktop";
  } // builtins.listToAttrs (map (t: { name = t; value = "imv-dir.desktop"; }) [
    "image/png" "image/jpeg" "image/gif" "image/webp" "image/avif"
    "image/bmp" "image/tiff" "image/svg+xml" "image/heif" "image/jxl"
  ]);

  services = {
    displayManager = {
      sddm = {
        enable = true;
        autoNumlock = true;
        theme = "tokyo-night-sddm";
        extraPackages = [ pkgs.kdePackages.qt5compat ];
      };
      defaultSession = "hyprland-uwsm";
      autoLogin = {
        enable = true;
        user = "vitorwdson";
      };
    };
    libinput.enable = true;
    xserver.enable = true;
    xserver.excludePackages = [ pkgs.xterm ];
  };

  environment.systemPackages = with pkgs; [
    adwaita-icon-theme
    nautilus
    xdg-utils
    shared-mime-info

    loupe
    imv
    udiskie
    xwayland
    hyprpicker
    playerctl
    pyprland
    hyprpolkitagent
    networkmanagerapplet

    tokyo-night-sddm
  ];

  services.udisks2.enable = true;
  security.polkit.enable = true;
}

