# configs

An i3 desktop for Kali Linux on X11. Tidepool is the default theme. Marmalade uses warm colours and an orange tabby wallpaper.

## Install

Run as your desktop user. The installer uses sudo for apt and saves replaced files in `~/.dotfiles-backup-*`.

```sh
git clone https://github.com/seriotonctf/configs.git
cd configs
./install.sh
```

Use `./install.sh --theme marmalade` to start with Marmalade. Use `--skip-packages` if the system packages are already installed.

Log out and choose **i3** at the login screen. Neovim downloads its plugins and language tools on first launch.

## Shortcuts

| Keys | Action |
| --- | --- |
| Super + Enter | Open Alacritty |
| Super + D | Open the app launcher |
| Super + Shift + T | Choose a theme |
| Super + Shift + W | Choose a wallpaper |
| Super + 1 to 0 | Switch workspaces |
| Ctrl + B, then T | Choose a tmux theme |

Polybar and tmux show the local VPN address when connected. Click the address in Polybar to copy it. Check the bars before sharing screenshots.

## Terminal

JetBrains Mono is selected by default. To switch fonts, uncomment one preset at the top of `~/.config/alacritty/alacritty.toml` and comment out the previous one.

The installer leaves an existing `~/.zshrc` alone. To try the bundled Powerlevel10k prompt in a clean Zsh session, run `zsh -f` and then `source ~/.config/rice/prompt.zsh`. If there is no startup file, the installer creates one that loads the prompt.
