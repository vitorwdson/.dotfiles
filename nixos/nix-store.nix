{ ... }:

{
  nix.settings = {
    # While building/downloading, if free space on the store's filesystem
    # drops below min-free, nix runs a GC until max-free is available.
    min-free = 10 * 1024 * 1024 * 1024; # 10 GiB
    max-free = 30 * 1024 * 1024 * 1024; # 30 GiB
  };

  # min-free/max-free only collect unreferenced paths, so old generations
  # must be dropped regularly for them to become garbage.
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  # Hard-link identical files in the store.
  nix.optimise.automatic = true;

  boot.loader.grub.configurationLimit = 10;
}
