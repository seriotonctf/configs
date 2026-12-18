#!/usr/bin/env bash
# Run as the desktop user from a checkout of configs.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"
repo=$PWD
theme=tidepool
packages=yes
while (($#)); do
  case $1 in
    --skip-packages) packages=no ;;
    --theme) shift; theme=${1:?expected tidepool or marmalade} ;;
    -h|--help) echo './install.sh [--theme tidepool|marmalade] [--skip-packages]'; exit 0 ;;
    *) echo "Unknown option: $1" >&2; exit 2 ;;
  esac
  shift
done
case "$theme" in tidepool|marmalade) ;; *) echo 'Unknown theme' >&2; exit 2 ;; esac
if (( EUID == 0 )); then echo 'Run as the desktop user. Only apt needs sudo.' >&2; exit 1; fi
if [[ $packages == yes ]]; then
  sudo apt-get update
  sudo apt-get install -y alacritty btop i3-wm i3status xserver-xorg xinit polybar rofi picom feh \
    imagemagick fontconfig zsh tmux neovim git curl ca-certificates xz-utils unzip fzf \
    xclip xdotool x11-utils x11-xserver-utils x11-xkb-utils flameshot libnotify-bin dunst \
    iproute2 procps util-linux python3 python3-venv python3-pip pipx gcc make ripgrep \
    nodejs npm pulseaudio-utils open-vm-tools-desktop
fi
for tool in git curl python3 tar fc-cache zsh i3 btop; do command -v "$tool" >/dev/null; done
cache="$HOME/.cache/configs/fonts"
mkdir -p "$cache" "$HOME/.local/bin"
stage=$(mktemp -d "$HOME/.cache/configs/stage.XXXXXXXX")
trap 'rm -rf -- "$stage"' EXIT
cfg="$stage/.config"
rice="$cfg/rice"
mkdir -p "$stage"/.local/{bin,fonts} "$stage/.wallpaper" "$cfg"/{tmux,rofi/launchers/type-1,fontconfig/conf.d} "$rice"
echo 'Checking Nerd Fonts v3.5.1'
while read -r hash file; do
  archive=$cache/$file
  if [[ ! -f $archive ]] || ! echo "$hash  $archive" | sha256sum -c --status; then
    curl --fail --silent --show-error --location --retry 3 \
      "https://github.com/ryanoasis/nerd-fonts/releases/download/v3.5.1/$file" -o "$stage/download"
    echo "$hash  $stage/download" | sha256sum -c --status
    mv "$stage/download" "$archive"
  fi
  dest="$stage/.local/fonts/${file%.tar.xz}"
  mkdir -p "$dest"
  # Keep all weights of the six selected families, without the alternate widths.
  tar -xJf "$archive" -C "$dest" --no-same-owner \
    --exclude='*NerdFontMono-*' --exclude='*NerdFontPropo-*' \
    --exclude='JetBrainsMonoNL*' --exclude='Monaspice[AKRX]*'
done < setup/fonts.sha256
cp setup/50-local-nerd-fonts.conf "$cfg/fontconfig/conf.d/"
clone() {
  local src=$1 dest=$HOME/$2
  if [[ ! -e $dest ]]; then
    echo "Installing $src"
    git clone --quiet --depth 1 "https://github.com/$src.git" "$dest"
  elif [[ ! -d $dest/.git ]]; then
    echo "Existing directory, keeping $dest"
  fi
}
clone ohmyzsh/ohmyzsh .oh-my-zsh
clone romkatv/powerlevel10k .oh-my-zsh/custom/themes/powerlevel10k
for plugin in zsh-completions zsh-autosuggestions zsh-syntax-highlighting; do
  clone "zsh-users/$plugin" ".oh-my-zsh/custom/plugins/$plugin"
done
for plugin in tpm tmux-sensible tmux-yank; do
  clone "tmux-plugins/$plugin" ".tmux/plugins/$plugin"
done
clone laktak/extrakto .tmux/plugins/extrakto

cp -R i3 polybar alacritty nvim btop setup/veil "$cfg/"
cp -R themes "$rice/"
cp -R tmux/themes "$cfg/tmux/"
ln -s tidepool.conf "$cfg/tmux/themes/current.conf"
cp tmux/tmux.conf "$stage/.tmux.conf"
cp zsh/*.zsh "$rice/"
cp setup/fehbg "$stage/.fehbg"
cp setup/bin/* "$stage/.local/bin/"
cp rofi/launcher.sh "$cfg/rofi/launchers/type-1/"
sed -i "s/tidepool.theme/$theme.theme/" "$cfg/btop/btop.conf"
cp wallpapers/* "$stage/.wallpaper/"
for pair in marmalade:sunbeam.jpg tidepool:reef.jpg fjord:reef.jpg kohl:marmalade.png glass:reef.jpg; do
  file=${pair#*:}
  ln -s "$HOME/.wallpaper/$file" "$rice/themes/${pair%:*}/wallpaper.${file##*.}"
done
ln -s "themes/$theme" "$rice/current"
chmod +x "$cfg"/i3/*.sh "$cfg"/polybar/{*.sh,scripts/*.sh} "$cfg"/tmux/themes/scripts/* \
  "$cfg"/rofi/launchers/type-1/launcher.sh "$rice"/themes/*/vpn.sh "$stage"/.local/bin/*
zsh -n "$rice/prompt.zsh"
if [[ ! -e "$HOME/.zshrc" && ! -L "$HOME/.zshrc" ]]; then
  printf '%s\n' 'source ~/.config/rice/prompt.zsh' > "$stage/.zshrc"
else
  echo 'Keeping your existing Zsh setup. See README.md for the optional prompt.'
fi
python3 "$repo/setup/deploy.py" "$stage"
fc-cache "$HOME/.local/fonts"
echo "Installed $theme. Log into i3. Super+Enter opens Alacritty, Super+Shift+T opens Veil."
