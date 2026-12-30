{ inputs, pkgs, config, lib, username, greeter, ... }:
let
  tokyo-night-sddm = pkgs.libsForQt5.callPackage ./pkgs/tokyo-night-sddm.nix { };
  stable = import <nixos-stable> { config = { allowUnfree = true; }; };
in
{
  options.dotfiles.autoLogin.enable = lib.mkEnableOption "automatic login at SDDM (keyring stays locked)";

  config = {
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
        # tokyo-night-sddm was written for Qt 5's default "Basic" controls
        # style. On the Qt 6 greeter the Linux default is Fusion, which draws
        # an opaque box behind the user icon (an unstyled disabled Button).
        settings.General.GreeterEnvironment = "QT_QUICK_CONTROLS_STYLE=Basic";
      };
      defaultSession = "hyprland-uwsm";
      autoLogin = lib.mkIf config.dotfiles.autoLogin.enable {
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
    seahorse # keyring manager
  ];

  services.udisks2.enable = true;
  security.polkit.enable = true;

  # Keyring + SSH agent (gcr). SDDM's password login unlocks the keyring; with
  # auto-login it stays locked and prompts once per boot.
  services.gnome.gnome-keyring.enable = true;
  services.gnome.gcr-ssh-agent.enable = true;
  # gcr-ssh-agent and gnome-keyring ask this D-Bus service for passphrase dialogs.
  # GNOME's shell provides it; under Hyprland gcr_3's gcr-prompter must.
  services.dbus.packages = [ pkgs.gcr_3 ];
  security.pam.services.sddm.enableGnomeKeyring = true;
  };
}
