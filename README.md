

##  Dotfiles 

All configuration files in this repository are licensed under **CC-BY-NC-4.0** unless stated otherwise.

### 1. New Setup (Fresh Machine)

```bash
git clone git@github.com:samusz/dotfiles.git ~/dotfiles
mkdir -p ~/.config ~/.local/bin
```

# Link Neovim (LazyVim)

```bash
rm -rf ~/.config/nvim
ln -s ~/dotfiles/nvim ~/.config/nvim
```

# Link Niri, Waybar, Emacs, and helper scripts

```bash
ln -sf ~/dotfiles/niri/config.kdl ~/.config/niri/config.kdl
ln -sf ~/dotfiles/waybar/config.jsonc ~/.config/waybar/config.jsonc
ln -sf ~/dotfiles/waybar/style.css ~/.config/waybar/style.css
for f in ~/dotfiles/bin/*; do ln -sf "$f" ~/.local/bin/"$(basename "$f")"; done
```

> Launch `nvim` once to let `lazy.nvim` bootstrap and install LazyVim plugins automatically.

### 2. Manual Update of a Config File

1. Edit the file inside `~/dotfiles/` (because `~/.config/*` files are symlinks, changes apply immediately).
2. Update the header at the top of the file:
   - `Last update:` set to `YYYY-MM-DD`
   - `Changes:` brief summary of what changed
3. Validate if applicable (for example, `niri validate -c ~/.config/niri/config.kdl`).
4. Commit and push from `~/dotfiles`:


```bash
cd ~/dotfiles
git status -s
git add 
git commit -m ": "
git push origin main
```
