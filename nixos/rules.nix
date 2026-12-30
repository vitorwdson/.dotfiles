# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, lib, pkgs, ... }:

{
  # ZSA (Moonlander) udev rules for Keymapp / Oryx / flashing. Uses ZSA's
  # upstream rules, which grant the seat user access via uaccess (no plugdev
  # group, which NixOS doesn't have).
  hardware.keyboard.zsa.enable = true;

  # Logitech HID++ manager (MX Vertical). The module only installs the
  # package and udev rules. The package ships its user unit under
  # share/systemd/user, which systemd.packages doesn't read, so the agent's
  # unit is defined here (mirrors the packaged one).
  programs.openlogi.enable = true;
  systemd.user.services.openlogi-agent = {
    description = "OpenLogi background agent (Logitech HID++ device control)";
    after = [ "graphical-session.target" ];
    wantedBy = [ "graphical-session.target" ];
    serviceConfig = {
      ExecStart = "${config.programs.openlogi.package}/bin/openlogi-agent";
      Restart = "on-failure";
      RestartSec = 5;
    };
  };
}
