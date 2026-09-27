final: prev:

let
  # opencode v2, built from upstream's own nix files (nixpkgs still has v1.x).
  # Pinned to the v2 branch head this was last verified at.
  src = builtins.fetchGit {
    url = "https://github.com/anomalyco/opencode.git";
    ref = "v2";
    rev = "f0ed4f67dfeae39336260f505b78cbbe15ecc1af";
  };

  node_modules = final.callPackage "${src}/nix/node_modules.nix" {
    rev = "f0ed4f6";
    # Upstream's nix/hashes.json doesn't match on this channel's toolchain
    # (bun version differs), so pin the hash observed from building here.
    # To update: swap in lib.fakeHash, rebuild, read the "got:" value.
    hash = "sha256-aVE36jaHfkvtzMyQv8ssMovGMHHgLKDk0GyxYeMOkVU=";
  };

  # v2 dropped the `opencode completion` subcommand upstream's opencode.nix
  # still uses for shell completions; the new interface is the
  # `--completions <bash|zsh> ` flag. Patch the postInstall to match.
  opencode = (final.callPackage "${src}/nix/opencode.nix" {
    inherit node_modules;
  }).overrideAttrs (old: {
    postInstall = ''
      installShellCompletion --cmd opencode \
        --bash <($out/bin/opencode --completions bash) \
        --zsh <($out/bin/opencode --completions zsh)

      installShellCompletion --cmd opencode2 \
        --bash <($out/bin/opencode2 --completions bash) \
        --zsh <($out/bin/opencode2 --completions zsh)
    '';
  });
in
{
  inherit opencode;
}
