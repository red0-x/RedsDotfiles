return {
  -- completion popup hidden until <C-Space> (hide again with <C-e>)
  {
    "saghen/blink.cmp",
    opts = {
      completion = {
        menu = { auto_show = false },
        ghost_text = { enabled = false },
        documentation = { auto_show = false },
      },
      keymap = { ["<C-Space>"] = { "show", "show_documentation", "hide_documentation" } },
      signature = { enabled = false },
    },
  },
  -- no inline error text. view with <leader>cd (line) or <leader>xx (list)
  {
    "neovim/nvim-lspconfig",
    opts = { diagnostics = { virtual_text = false, underline = true } },
  },
}
