-- Native LSP setup (Neovim 0.12): vim.lsp.config() + vim.lsp.enable().
-- nvim-lspconfig supplies the server definitions; Mason supplies the binaries.

local capabilities = require("cmp_nvim_lsp").default_capabilities()

vim.lsp.config("*", {
  capabilities = capabilities,
  on_init = function(client)
    -- Keep the muted look: semantic tokens are not used.
    if client:supports_method "textDocument/semanticTokens/full" then
      client.server_capabilities.semanticTokensProvider = nil
    end
  end,
})

vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      runtime = { version = "LuaJIT" },
      workspace = {
        library = {
          vim.env.VIMRUNTIME .. "/lua",
          "${3rd}/luv/library",
        },
      },
    },
  },
})

vim.lsp.enable { "lua_ls", "html", "cssls", "pyright" }

local severity = vim.diagnostic.severity
vim.diagnostic.config {
  virtual_text = { prefix = "" },
  signs = {
    text = {
      [severity.ERROR] = "󰅙",
      [severity.WARN] = "",
      [severity.INFO] = "󰋼",
      [severity.HINT] = "󰌵",
    },
  },
  underline = true,
  float = { border = "single" },
}
