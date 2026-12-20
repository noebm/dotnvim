{ neovim-unwrapped }:
# FIXME: Hover sizing reads stale concealment state; remove when Neovim
# measures Markdown height correctly without an explicit redraw.
# Upstream: https://github.com/neovim/neovim/blob/master/runtime/lua/vim/lsp/util.lua
neovim-unwrapped.overrideAttrs (old: {
  patches = (old.patches or [ ]) ++ [ ./hover-sizing.patch ];
})
