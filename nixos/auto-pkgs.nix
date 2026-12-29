{ inputs, pkgs, config, username, greeter, ... }:
{
  environment.systemPackages = with pkgs; [
    # AUTO-INSTALL
    exfatprogs
    ethtool
    warp
    warp
    element-desktop
    obs-studio
    cloudflared
    kdePackages.kde-cli-tools
    libxml2 libxslt
    lsof
    opencode
    claude-code
    file
    cairo
    mpv
    lazygit
    basedpyright
    tree-sitter
    biome
    js-beautify
    stylua
    vscode-langservers-extracted
    nss
    kdePackages.kdenlive
    ffmpeg-full
    virtiofsd
    swtpm
    # bottles
    rar
    rustup
    lshw
    vulkan-tools virtualgl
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
