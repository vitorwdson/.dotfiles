{ lib, pkgs, config, ... }:
let
  cfg = config.dotfiles.wireguard;
in
{
  options.dotfiles.wireguard = {
    enable = lib.mkEnableOption "WireGuard tunnel (wg0)";

    address = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      example = [ "10.0.0.2/32" ];
      description = "This machine's address(es) inside the VPN. Unique per machine.";
    };

    dns = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Optional DNS servers to use while the tunnel is up.";
    };

    privateKeyFile = lib.mkOption {
      type = lib.types.str;
      default = "/etc/wireguard/wg0.key";
      description = "Root-only file holding this machine's private key. Never put it in the repo or the Nix store.";
    };

    peer = {
      publicKey = lib.mkOption { type = lib.types.str; description = "Server public key."; };
      endpoint = lib.mkOption { type = lib.types.str; example = "vpn.example.com:51820"; description = "Server host:port."; };
      allowedIPs = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        example = [ "10.0.0.0/24" ];
        description = "Networks routed through the tunnel.";
      };
      persistentKeepalive = lib.mkOption { type = lib.types.int; default = 25; };
    };

    openSsh = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Allow SSH (port 22) from other VPN machines, on the wg0 interface only.";
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [{
      assertion = cfg.address != [ ];
      message = "dotfiles.wireguard.address must be set (in /etc/nixos/local.nix).";
    }];

    environment.systemPackages = [ pkgs.wireguard-tools ];

    networking.wg-quick.interfaces.wg0 = {
      address = cfg.address;
      dns = cfg.dns;
      privateKeyFile = cfg.privateKeyFile;
      autostart = true;
      peers = [{
        publicKey = cfg.peer.publicKey;
        endpoint = cfg.peer.endpoint;
        allowedIPs = cfg.peer.allowedIPs;
        persistentKeepalive = cfg.peer.persistentKeepalive;
      }];
    };

    networking.firewall.interfaces.wg0.allowedTCPPorts = lib.mkIf cfg.openSsh [ 22 ];
  };
}
