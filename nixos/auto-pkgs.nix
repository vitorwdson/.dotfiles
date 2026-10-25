{ inputs, pkgs, config, username, greeter, ... }:
{
  environment.systemPackages = with pkgs; [
    # AUTO-INSTALL
    bottles
    ethtool
    godot
    warp
    warp
    element-desktop
    obs-studio
    cloudflared
    discord
    kdePackages.kde-cli-tools
    libxml2 libxslt
    lsof
    opencode # v2 via pkgs/opencode2-overlay.nix
    file
    cairo
    melonds
    mgba
    mpv
    xclicker
    lazygit
    basedpyright
    tree-sitter
    biome
    js-beautify
    stylua
    vscode-langservers-extracted
    nss
    ftb-app
    kdePackages.kdenlive
    ffmpeg-full
    virtiofsd
    swtpm
    # bottles
    rar
    rustup
    amdgpu_top
    lshw
    vulkan-tools virtualgl
    virtualboxKvm
    corectrl
    yt-dlp
    komikku
    foot
    parallel bat
    tealdeer
    bc
    nwg-look
    # obs-studio
  ];
}
