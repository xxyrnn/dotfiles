# xyrn's dotfiles

## Installation

My distro is Arch Linux, so this guide uses `pacman` as package manager, but you can use your preferred one: as far as I know,
the only package with a different name is `base-devel`, which is `build-essential` in Debian-based distros (and Fedora?).

Furthermore, this guide uses `fish` as shell and `helix` and `micro` as terminal editors, but you can use your preferred ones.
The repo also contains configurations for `bash` and `zsh` as shells and `neovim` as terminal editor.

1. Install dependencies:

   ```bash
   sudo pacman -Sy base-devel python3 npm
   ```
  
2. Install software:
   ```bash
   sudo pacman -Sy polkit polkit-gnome ly hyprland quickshell kitty pipewire fish helix rofi zed nwg-look qt5ct qt6ct wiremix \
      btop pfetch networkmanager iwd nm-applet blueman awww hyprpm udiskie yazi fastfetch btop wleave bat lsd ripgrep plocate
   ```
  
3. Download [`fast-syntax-highlighting`](https://github.com/zdharma-continuum/fast-syntax-highlighting) **(ONLY NEEDED IF YOU USE `zsh`)**:

   ```bash
   git clone https://github.com/zdharma-continuum/fast-syntax-highlighting.git /usr/share/zsh/plugins/
   ```

4. Clone the repo and `cd` into it:

   ```bash
   git clone https://github.com/xxyrnn/dotfiles.git && cd dotfiles
   ```

5. Make `install.sh` executable and run it:

   ```bash
   chmod +x install.sh && ./install.sh
   ```

---

## Configuration

### Shell

If needed, edit the following line in `~/.bashrc` (for `bash`) or `~/.zshrc` (for `zsh`) with your preferred locale:

```bash
export LC_ALL="en_US.UTF-8"
```

or in `~/.config/fish/conf.d/environment.fish` if you use `fish`:

```fish
set -gx LC_ALL "en_US.UTF-8"
```

> [!NOTE]
> If you don't know what locale you're using, run `cat /etc/locale.conf` and use the value of the `LANG` variable.

### GTK

To remove the buttons (minimize, maximize, close) from GTK3/GTK4 window decorations run the following command:

```bash
gsettings set org.gnome.desktop.wm.preferences button-layout ':'
```
