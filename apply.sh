#!/usr/bin/env bash
set -euo pipefail

DOT="$(cd "$(dirname "$0")" && pwd)"

# colors (off when output isn't a terminal, or NO_COLOR is set)
if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
  B=$'\e[1m' D=$'\e[2m' R=$'\e[0m'
  GRN=$'\e[32m' YLW=$'\e[33m' BLU=$'\e[34m' MAG=$'\e[35m'
else
  B='' D='' R='' GRN='' YLW='' BLU='' MAG=''
fi

section() { printf '\n%s::%s %s%s%s\n' "$MAG$B" "$R" "$B" "$1" "$R"; }
ok() { printf '  %s✔%s %s\n' "$GRN" "$R" "$1"; }
warn() { printf '  %s!%s %s\n' "$YLW" "$R" "$1"; }
info() { printf '  %s→%s %s\n' "$BLU" "$R" "$1"; }
hint() { printf '    %s%s%s\n' "$D" "$1" "$R"; }
short() { printf '%s' "${1/#"$HOME"/\~}"; }

link() {
  mkdir -p "$(dirname "$2")"
  if [ -e "$2" ] && [ ! -L "$2" ]; then
    mv "$2" "$2.bak.$(date +%s)"
    warn "backed up $(short "$2")"
  fi
  ln -sfn "$1" "$2"
  ok "linked $(short "$2")"
}

if [ -f "$DOT/packages/pacman.txt" ]; then
  section "Packages"
  sudo pacman -S --needed - <"$DOT/packages/pacman.txt"
fi



# grub themes (copied, not linked: GRUB can't follow links into $HOME)
if [ -d "$DOT/grub" ]; then
  section "GRUB themes"
  for t in "$DOT"/grub/*/; do
    [ -d "$t" ] || continue
    name="$(basename "$t")"
    sudo mkdir -p "/boot/grub/themes/$name"
    sudo rsync -a --delete "$t" "/boot/grub/themes/$name/"
    ok "synced $name"
  done
  info "set this in /etc/default/grub:"
  hint 'GRUB_THEME="/boot/grub/themes/<name>/theme.txt"'
  info "then run:"
  hint "sudo grub-mkconfig -o /boot/grub/grub.cfg"
fi

# sddm themes (copied, not linked: the sddm user can't read $HOME)
if [ -d "$DOT/sddm" ]; then
  section "SDDM themes"
  sudo mkdir -p /usr/share/sddm/themes
  for t in "$DOT"/sddm/*/; do
    [ -d "$t" ] || continue
    name="$(basename "$t")"
    sudo mkdir -p "/usr/share/sddm/themes/$name"
    sudo rsync -a --delete "$t" "/usr/share/sddm/themes/$name/"
    ok "synced $name"
  done
  info "set the active theme in /etc/sddm.conf.d/theme.conf:"
  hint "[Theme]"
  hint "Current=<name>"
fi


section "App configs"
# nvim
[ -d "$DOT/nvim" ] && link "$DOT/nvim" "$HOME/.config/nvim"

# yazi
[ -d "$DOT/yazi" ] && link "$DOT/yazi" "$HOME/.config/yazi"

# opencode
if [ -d "$DOT/opencode" ]; then
  [ -f "$DOT/opencode/cli.json" ] && link "$DOT/opencode/cli.json" "$HOME/.config/opencode/cli.json"
  [ -d "$DOT/opencode/themes" ] && link "$DOT/opencode/themes" "$HOME/.config/opencode/themes"
fi

# fastfetch
if command -v fastfetch >/dev/null 2>&1 && [ -d "$DOT/fastfetch" ]; then
  link "$DOT/fastfetch" "$HOME/.config/fastfetch"

  if [ -f "$HOME/.bashrc" ]; then
    chmod +x "$DOT/fastfetch/a-moon-shaped-pool/run.sh"
    if ! grep -q '^# >>> dotfiles fastfetch >>>$' "$HOME/.bashrc"; then
      printf '\n# >>> dotfiles fastfetch >>>\n"$HOME/.config/fastfetch/a-moon-shaped-pool/run.sh"\n# <<< dotfiles fastfetch <<<\n' >>"$HOME/.bashrc"
      ok "added fastfetch to ~/.bashrc"
    else
      sed -i 's|^fastfetch$|"$HOME/.config/fastfetch/a-moon-shaped-pool/run.sh"|' "$HOME/.bashrc"
      info "fastfetch already in ~/.bashrc"
    fi
  else
    warn "no ~/.bashrc found, skipped adding fastfetch"
  fi

  info "Fastfetch default: A Moon Shaped Pool (image logo)"
  hint "if your terminal cannot render images, replace the run.sh line in ~/.bashrc with:"
  hint "fastfetch -c ~/.config/fastfetch/hesitant-alien/config.jsonc"
fi

# zed theme
if command -v zed >/dev/null 2>&1 && [ -f "$DOT/zed/minimal-dark.json" ]; then
  link "$DOT/zed/minimal-dark.json" "$HOME/.config/zed/themes/minimal-dark.json"
fi

section "Browsers"
# browsers must have been launched once so the profile folder exists
BR="$DOT/browser"
if [ -d "$BR" ]; then
  # css is shared across firefox and librewolf
  for p in \
    "$HOME"/.config/mozilla/firefox/*.default* \
    "$HOME"/.mozilla/firefox/*.default* \
    "$HOME"/.config/librewolf/librewolf/*.default* \
    "$HOME"/.librewolf/*.default*; do
    [ -d "$p" ] || continue
    [ -f "$BR/userChrome.css" ] && link "$BR/userChrome.css" "$p/chrome/userChrome.css"
    [ -f "$BR/userContent.css" ] && link "$BR/userContent.css" "$p/chrome/userContent.css"
  done

fi


printf '\n%s✔ All done!%s\n' "$GRN$B" "$R"
[ -d "$BR" ] && info "restart your browser to apply changes"
