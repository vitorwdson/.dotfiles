# GRUB bootloader. EFI (removable path, ESP at /boot) by default; machines that
# boot in legacy BIOS mode set dotfiles.boot.biosDevice in /etc/nixos/local.nix
# to install GRUB into that disk's MBR instead.
{ config, lib, ... }:

let
  cfg = config.dotfiles.boot;
in
{
  options.dotfiles.boot.biosDevice = lib.mkOption {
    type = lib.types.nullOr lib.types.str;
    default = null;
    example = "/dev/disk/by-id/nvme-SSSTC_CL1-4D256_SS1C86490L2BR19D7139";
    description = ''
      Disk to install GRUB on for legacy BIOS boot. null (default) installs
      GRUB for EFI into /boot instead. Check with `ls /sys/firmware/efi`:
      if it doesn't exist, the machine boots in BIOS mode.
    '';
  };

  config.boot.loader = lib.mkMerge [
    {
      timeout = 10;

      grub = {
        enable = true;
        useOSProber = true;
        extraEntriesBeforeNixOS = false;
        extraEntries = ''
          menuentry "Reboot" {
            reboot
          }
          menuentry "Poweroff" {
            halt
          }
        '';
      };
    }

    (lib.mkIf (cfg.biosDevice == null) {
      efi.efiSysMountPoint = "/boot";

      grub = {
        efiSupport = true;
        efiInstallAsRemovable = true; # Otherwise /boot/EFI/BOOT/BOOTX64.EFI isn't generated
        devices = [ "nodev" ];
      };
    })

    (lib.mkIf (cfg.biosDevice != null) {
      grub.devices = [ cfg.biosDevice ];
    })
  ];
}
