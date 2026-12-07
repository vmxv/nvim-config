local autocmd = vim.api.nvim_create_autocmd

-- Opening a directory should focus its tree even if the sidebar is already open.
-- Ctrl-n keeps the separate toggle behavior.
local explorer_group = vim.api.nvim_create_augroup("UserExplorer", { clear = true })
autocmd("BufEnter", {
  group = explorer_group,
  callback = function(ev)
    if ev.file == "" or vim.bo[ev.buf].buftype ~= "" or vim.fn.isdirectory(ev.file) == 0 then
      return
    end
    local picker = Snacks.picker.get({ source = "explorer" })[1]
    if picker then
      picker:set_cwd(ev.file)
      picker:find()
      picker:focus()
    else
      picker = Snacks.explorer { cwd = ev.file }
    end
    if vim.v.vim_did_enter == 1 then
      Snacks.bufdelete(ev.buf)
    else
      -- Reuse the startup buffer for the dashboard or the first selected file.
      vim.api.nvim_buf_set_name(ev.buf, "")
      picker:show()
      autocmd("UIEnter", {
        group = explorer_group,
        once = true,
        callback = function()
          if not picker.closed then
            picker:focus()
          end
        end,
      })
    end
  end,
})

-- Treesitter highlighting for every filetype that has a parser installed.
autocmd("FileType", {
  group = vim.api.nvim_create_augroup("UserTreesitter", { clear = true }),
  pattern = "*",
  callback = function(args)
    if vim.bo[args.buf].buftype == "" then
      pcall(vim.treesitter.start, args.buf)
    end
  end,
})

-- LSP keymaps are buffer-local and installed only when a server attaches.
autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("UserLspAttach", { clear = true }),
  callback = function(args)
    local function opts(desc)
      return { buffer = args.buf, desc = "LSP " .. desc }
    end

    vim.keymap.set("n", "gD", vim.lsp.buf.declaration, opts "Go to declaration")
    vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts "Go to definition")
    vim.keymap.set("n", "<leader>D", vim.lsp.buf.type_definition, opts "Go to type definition")
    vim.keymap.set("n", "<leader>ra", vim.lsp.buf.rename, opts "Rename symbol")
    vim.keymap.set("n", "<leader>wa", vim.lsp.buf.add_workspace_folder, opts "Add workspace folder")
    vim.keymap.set("n", "<leader>wr", vim.lsp.buf.remove_workspace_folder, opts "Remove workspace folder")
    vim.keymap.set("n", "<leader>wl", function()
      print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
    end, opts "List workspace folders")
  end,
})
