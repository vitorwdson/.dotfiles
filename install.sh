#!/usr/bin/env bash

SCRIPT_DIR=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )

echo ""
echo "Linking config files and scripts..."
echo ""
echo ""

if [[ ! -d "$SCRIPT_DIR/config/nvim" ]]; then
    if [[ -d "$HOME/.ssh" ]]; then
        git clone git@github.com:vitorwdson/nvim-config.git "$SCRIPT_DIR/config/nvim"
    else
        git clone https://github.com/vitorwdson/nvim-config.git "$SCRIPT_DIR/config/nvim"
    fi
fi

if [[ ! -d "$SCRIPT_DIR/backup" ]]; then
    mkdir -p "$SCRIPT_DIR/backup/.config/systemd/user"
    mkdir -p "$SCRIPT_DIR/backup/.local"
fi

function install_config() {
    local path="$1"
    local name=$(basename "$path")
    local destiny_folder="$2"
    local destiny="$HOME/$destiny_folder$name"
    local backup="$SCRIPT_DIR/backup/$destiny_folder$name"

    if [[ -L "$destiny" ]]; then
        unlink "$destiny"
    fi

    if [[ -e "$destiny" ]]; then
        cp -r "$destiny" "$backup"
        rm -rf "$destiny"
    fi

    echo "Linking $path to $destiny"
    ln -s "$path" "$destiny"
}

configs=($SCRIPT_DIR/config/*)
for f in "${configs[@]}"; do
    install_config "$f" ".config/"
done

locals=($SCRIPT_DIR/local/*)
for f in "${locals[@]}"; do
    install_config "$f" ".local/"
done

install_config "$SCRIPT_DIR/.tmux-sessionizer" ""

if [ -d "/etc/nixos" ]; then
    sudo ln -s $SCRIPT_DIR/nixos/configuration.nix /etc/nixos/configuration.nix
    if [ ! -f /etc/nixos/local.nix ]; then
        echo '{ ... }: { }' | sudo tee /etc/nixos/local.nix > /dev/null
        echo "Created /etc/nixos/local.nix (everything optional is off)."
    fi
    if [ ! -d /sys/firmware/efi ]; then
        echo "This machine boots in legacy BIOS mode: set dotfiles.boot.biosDevice = \"/dev/disk/by-id/<disk>\"; in /etc/nixos/local.nix (GRUB goes into that disk's MBR)."
    fi
    echo "Optional switches for /etc/nixos/local.nix: dotfiles.boot.biosDevice, dotfiles.gaming.enable, dotfiles.audio.enable, dotfiles.samba.enable, dotfiles.extraVms.enable, dotfiles.autoLogin.enable, dotfiles.wireguard.*"
    echo "WireGuard: create /etc/wireguard/wg0.key (root-only), then set dotfiles.wireguard.{enable,address,peer} in local.nix:"
    echo "  sudo mkdir -p /etc/wireguard && sudo chmod 700 /etc/wireguard"
    echo "  nix-shell -p wireguard-tools --run 'wg genkey' | sudo tee /etc/wireguard/wg0.key >/dev/null && sudo chmod 600 /etc/wireguard/wg0.key"
    echo "  sudo cat /etc/wireguard/wg0.key | nix-shell -p wireguard-tools --run 'wg pubkey'   # public key to add on the server"
elif [ -f "/etc/arch-release" ]; then
    echo ""
    read -p "Do you wish to install yay and some core packages? (y/N): " confirm
    echo ""

    if [[ "$confirm" =~ ^[Yy]$ ]]; then
        $SCRIPT_DIR/arch-linux/install-yay.sh
        $SCRIPT_DIR/arch-linux/core.sh
    fi
else
    echo ""
    read -p "Do you wish to install the required packages (apt, dnf)? (y/N): " confirm
    echo ""

    if [[ "$confirm" =~ ^[Yy]$ ]]; then
        echo "installing required packages..."
        echo ""

        apt=$(command -v apt)
        dnf=$(command -v dnf)
        pacman=$(command -v pacman)

        function install_package() {
            if [ ! -z "$apt" ]; then
                sudo apt install $1
            elif [ ! -z "$dnf" ]; then
                sudo dnf install $1
            else
                echo "Automatic installation not supported for this system, please install $1"
            fi
        }

        zsh=$(command -v zsh)
        if [ -z "$zsh" ]; then
            echo "Installing zsh"
            install_package zsh
        fi

        tmux=$(command -v tmux)
        if [ -z "$tmux" ]; then
            echo "Installing tmux"
            install_package tmux
        fi

        fzf=$(command -v fzf)
        if [ -z "$fzf" ]; then
            echo "Installing fzf"
            install_package fzf
        fi

        ripgrep=$(command -v rg)
        if [ -z "$ripgrep" ]; then
            echo "Installing ripgrep"
            install_package ripgrep
        fi

        sudo git clone https://github.com/tmux-plugins/tpm /usr/share/tmux-plugin-manager
    fi
fi

echo ""
read -p "Do you wish to install oh-my-zsh and it's plugins? (y/N): " confirm
echo ""

if [[ "$confirm" =~ ^[Yy]$ ]]; then
    OHMYZSH_DIR="$HOME/.oh-my-zsh"
    if [[ ! -d "$OHMYZSH_DIR" ]]; then
        echo "Installing oh-my-zsh"
        sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
    fi

    ZSH_CUSTOM="$HOME/.oh-my-zsh/custom"
    if [[ ! -d "$ZSH_CUSTOM/themes/powerlevel10k" ]]; then
        echo "Installing powerlevel10k"
        git clone --depth=1 https://github.com/romkatv/powerlevel10k.git ${ZSH_CUSTOM}/themes/powerlevel10k
    fi

    if [[ ! -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" ]]; then
        echo "Installing zsh-syntax-highlighting"
        git clone https://github.com/zsh-users/zsh-syntax-highlighting.git ${ZSH_CUSTOM}/plugins/zsh-syntax-highlighting
    fi

    if [[ ! -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ]]; then
        echo "Installing zsh-autosuggestions"
        git clone https://github.com/zsh-users/zsh-autosuggestions ${ZSH_CUSTOM}/plugins/zsh-autosuggestions
    fi
fi

install_config "$SCRIPT_DIR/zsh/.zshrc" ""
install_config "$SCRIPT_DIR/zsh/.p10k.zsh" ""

echo ""
read -p "Do you wish to set zsh as the default shell? (y/N): " confirm
echo ""

if [[ $confirm =~ ^[Yy]$ ]]; then
    zsh=$(command -v zsh)
    if [ "$SHELL" != "$zsh" ]; then
        echo "Your default shell is not zsh, trying to change..."

        if [ ! -z "$dnf" ]; then
            echo "Insert \"/bin/zsh\""
            sudo lchsh $USER
        else
            chsh -s $(zsh)
        fi
    fi
fi

echo ""
echo ""
echo "Here are some programs you might need to install and the (current) way to install them:"
echo ""
echo "Kitty:"
echo "curl -L https://sw.kovidgoyal.net/kitty/installer.sh | sh /dev/stdin"
echo ""
echo "OpenLogi (Logitech mouse settings; see https://openlogi.org/docs/installation):"
echo "Install the .rpm from https://github.com/AprilNEA/OpenLogi/releases/latest, then:"
echo "systemctl --user enable --now openlogi-agent.service"

echo ""
echo ""
echo "Linking omarchy extras (fonts, xdg-terminal-exec list)..."
mkdir -p "$HOME/.local/share/fonts" "$HOME/.local/share/xdg-terminal-exec"
for target in fonts/omarchy xdg-terminal-exec; do
    destiny="$HOME/.local/share/$target"
    if [[ -L "$destiny" ]]; then
        unlink "$destiny"
    elif [[ -e "$destiny" ]]; then
        mv "$destiny" "$destiny.bak.omarchy"
    fi
    ln -s "$SCRIPT_DIR/config/$target" "$destiny"
    echo "Linking $SCRIPT_DIR/config/$target to $destiny"
done
fc-cache -f "$HOME/.local/share/fonts/omarchy" 2>/dev/null || true
echo ""

echo ""
echo "Some other useful links:"
echo ""
echo "Configuring flashing/training for my moonlander:"
echo "https://github.com/zsa/wally/wiki/Linux-install"
echo ""
echo "Download a nerd font (FiraCode Nerd Font, the best one)"
echo "https://www.nerdfonts.com/font-downloads"
