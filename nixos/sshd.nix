{ inputs, pkgs, config, username, greeter, ... }:
{
    services.tailscale.enable = true;

    services.openssh = {
        enable = true;
        openFirewall = false;
        settings = {
            PasswordAuthentication = false;
            KbdInteractiveAuthentication = false;
            PermitRootLogin = "no";
            AuthenticationMethods = "publickey";
        };
    };
}
