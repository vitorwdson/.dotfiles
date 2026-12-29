{ lib, pkgs, config, ... }:
{
  options.dotfiles.gaming.enable = lib.mkEnableOption "gaming and related programs";

  config = lib.mkIf config.dotfiles.gaming.enable {
    programs.steam = {
      enable = true;
      remotePlay.openFirewall = true; # Open ports in the firewall for Steam Remote Play
      dedicatedServer.openFirewall = true; # Open ports in the firewall for Source Dedicated Server
    };

    programs.gamemode.enable = true;

    environment.systemPackages = with pkgs; [
      # AUTO-INSTALL
      gamemode
      gamescope
      mangohud
      # stable.heroic
      # lutris
      wine
      winetricks
      prismlauncher
      mcaselector
      protonup-ng

      bottles
      melonds
      mgba
      ftb-app
      xclicker

      sunshine
      discord
      vesktop
      corectrl
      amdgpu_top
      godot
    ];
  };
}
