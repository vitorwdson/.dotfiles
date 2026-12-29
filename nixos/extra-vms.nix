{ lib, pkgs, config, ... }:
{
  options.dotfiles.extraVms.enable = lib.mkEnableOption "Waydroid and VirtualBox";

  config = lib.mkIf config.dotfiles.extraVms.enable {
    virtualisation.waydroid.enable = true;
    environment.systemPackages = [ pkgs.virtualboxKvm ];
  };
}
