# dotfiles

My dotfiles

## How to use

```bash
git clone https://github.com/radwire/dotfiles.git
cd dotfiles
chmod +x apply.sh
./apply.sh
```

### Fastfetch

Default theme: **A Moon Shaped Pool**. It uses an image logo via the Kitty graphics protocol, so it needs a terminal that can render images, such as Kitty, Ghostty, or WezTerm.

If your terminal cannot render images, use **Hesitant Alien** instead. Replace the A Moon Shaped Pool `run.sh` line inside the dotfiles Fastfetch block in `~/.bashrc` with:

```bash
fastfetch -c ~/.config/fastfetch/hesitant-alien/config.jsonc
```
