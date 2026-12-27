#!/usr/bin/env bash
W="${W:-36}" # max value width before wrapping
tmp="$(mktemp --suffix=.jsonc)"
trap 'rm -f "$tmp"' EXIT

VAL='38;2;200;200;200'
mods=()

esc() { sed -e 's/\\/\\\\/g' -e 's/"/\\"/g'; }
add() { mods+=("{ \"type\": \"custom\", \"format\": \"$1\" }"); }
box() { add "{#$1}$2"; }

# row <color> <module> <icon> <mid|last>
row() {
  local color="$1" mod="$2" icon="$3" kind="$4" branch cont out line seg first=1
  if [ "$kind" = last ]; then
    branch="└─"
    cont="      "
  else
    branch="├─"
    cont=" │    "
  fi

  out="$(fastfetch -c none -l none -s "$mod" --pipe 2>/dev/null |
    sed -e 's/^[^:]*:[[:space:]]*//' -e '/^[[:space:]]*$/d')"
  [ -z "$out" ] && out="—"

  while IFS= read -r line; do
    while IFS= read -r seg; do
      seg="$(printf '%s' "$seg" | sed 's/[[:space:]]*$//' | esc)"
      if [ "$first" = 1 ]; then
        add "{#$color} $branch $icon {#$VAL}$seg"
        first=0
      else
        add "{#$color}$cont{#$VAL}$seg"
      fi
    done < <(printf '%s\n' "$line" | fold -s -w "$W")
  done <<<"$out"
}

WHITE='38;2;245;245;245'
SILVER='38;2;140;140;140'
CHAR='38;2;95;95;95'

add ""
add ""

box "$WHITE" "┌───────────────── Hardware ─────────────────┐"
row "$WHITE" cpu $'\uf4bc' mid
row "$WHITE" gpu "󰍛" mid
row "$WHITE" memory "󰘚" mid
row "$WHITE" disk "󰋊" last
box "$WHITE" "└────────────────────────────────────────────┘"

box "$SILVER" "┌───────────────── Software ─────────────────┐"
row "$SILVER" os "󰌽" mid
row "$SILVER" kernel $'\uf17c' mid
row "$SILVER" wm "󰨇" mid
row "$SILVER" terminal "󰞷" mid
row "$SILVER" shell "󰞷" mid
row "$SILVER" uptime "󰅐" last
box "$SILVER" "└────────────────────────────────────────────┘"

box "$CHAR" "┌────────────────── Media ───────────────────┐"
row "$CHAR" media "󰝚" mid
row "$CHAR" player "󰲸" last
box "$CHAR" "└────────────────────────────────────────────┘"

{
  cat <<EOF
{
  "logo": {
    "type": "kitty-icat",
    "source": "$HOME/.config/fastfetch/a-moon-shaped-pool/a-moon-shaped-pool.png",
    "width": 38,
    "height": 19,
    "padding": { "top": 2, "left": 0, "right": 3, "bottom": 12 }
  },
  "display": { "separator": " " },
  "modules": [
EOF
  printf '%s' "${mods[0]}"
  for m in "${mods[@]:1}"; do printf ',\n%s' "$m"; done
  printf '\n  ]\n}\n'
} >"$tmp"

fastfetch -c "$tmp"
