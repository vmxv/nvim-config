-- Initialize completion and snippets on the first insert.
local function setup_completion()
  local luasnip = require "luasnip"
  luasnip.config.set_config {
    keep_roots = true,
    link_roots = true,
    exit_roots = false,
    link_children = true,
    update_events = "TextChanged,TextChangedI",
  }
  require("luasnip.loaders.from_vscode").lazy_load()
  require("luasnip.loaders.from_snipmate").lazy_load()
  require("luasnip.loaders.from_lua").lazy_load()

  vim.api.nvim_create_autocmd("InsertLeave", {
    callback = function(args)
      local session = luasnip.session
      if session.current_nodes[args.buf] and not session.jump_active then
        luasnip.unlink_current()
      end
    end,
  })

  local cmp = require "cmp"
  cmp.setup {
    completion = { completeopt = "menu,menuone" },
    snippet = {
      expand = function(args)
        luasnip.lsp_expand(args.body)
      end,
    },
    mapping = {
      ["<C-p>"] = cmp.mapping.select_prev_item(),
      ["<C-n>"] = cmp.mapping.select_next_item(),
      ["<C-d>"] = cmp.mapping.scroll_docs(-4),
      ["<C-f>"] = cmp.mapping.scroll_docs(4),
      ["<C-Space>"] = cmp.mapping.complete(),
      ["<C-e>"] = cmp.mapping.close(),
      ["<CR>"] = cmp.mapping.confirm { behavior = cmp.ConfirmBehavior.Insert, select = true },
      ["<Tab>"] = cmp.mapping(function(fallback)
        if cmp.visible() then
          cmp.select_next_item()
        elseif luasnip.expand_or_jumpable() then
          luasnip.expand_or_jump()
        else
          fallback()
        end
      end, { "i", "s" }),
      ["<S-Tab>"] = cmp.mapping(function(fallback)
        if cmp.visible() then
          cmp.select_prev_item()
        elseif luasnip.jumpable(-1) then
          luasnip.jump(-1)
        else
          fallback()
        end
      end, { "i", "s" }),
    },
    sources = {
      { name = "nvim_lsp" },
      { name = "luasnip" },
      { name = "buffer" },
      { name = "nvim_lua" },
      { name = "async_path" },
    },
  }

  local autopairs = require "nvim-autopairs"
  autopairs.setup {
    fast_wrap = {},
    disable_filetype = { "TelescopePrompt", "snacks_picker_input", "vim" },
  }
  cmp.event:on("confirm_done", require("nvim-autopairs.completion.cmp").on_confirm_done())
end

vim.api.nvim_create_autocmd("InsertEnter", { once = true, callback = setup_completion })
