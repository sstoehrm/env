# Neovim itself and the LazyVim base come from Omarchy's omarchy-nvim package.
# base-devel, ripgrep, fzf, luarocks, imagemagick and wl-clipboard are already
# present, so this is only the extras the config expects.

pkg fish tectonic

# Omarchy ships ttf-jetbrains-mono-nerd-basic; the other families come from
# [extra] rather than GitHub zips.
pkg ttf-firacode-nerd ttf-hack-nerd ttf-jetbrains-mono-nerd ttf-meslo-nerd

if have mmdc; then
  skip "mermaid-cli already installed"
elif ! have npm; then
  # Optional, so a missing npm should not stop the steps after this one.
  warn "npm not found, skipping mermaid-cli (run: ./install.sh nodejs neovim)"
else
  info "installing mermaid-cli"
  npm install -g @mermaid-js/mermaid-cli
  ok "mermaid-cli installed"
fi

info "$(fc-list | grep -ci nerd) Nerd Fonts installed"
