local api = vim.api
local group = api.nvim_create_augroup("UserJupyter", { clear = true })
local manifest_dirty = false

vim.g.molten_output_win_max_height = 15
vim.g.molten_auto_open_output = true
vim.g.molten_wrap_output = true
vim.g.molten_virt_text_output = true

local function update_manifest()
  if (manifest_dirty or vim.fn.exists ":MoltenInit" == 0) and vim.fn.has "python3" == 1 then
    local manifest = vim.g.loaded_remote_plugins
    local first_manifest = vim.fn.filereadable(manifest) == 0
    manifest_dirty = false
    vim.cmd.UpdateRemotePlugins()
    if first_manifest and vim.fn.filereadable(manifest) == 1 then
      vim.cmd.source(manifest)
    end
  end
end

api.nvim_create_autocmd("PackChanged", {
  group = group,
  callback = function(args)
    if args.data.spec.name == "molten-nvim" and (args.data.kind == "install" or args.data.kind == "update") then
      manifest_dirty = true
      if vim.v.vim_did_enter == 1 then
        vim.schedule(update_manifest)
      end
    end
  end,
})

local M = {}

function M.setup()
  -- The runtime defines UpdateRemotePlugins after init.lua has finished.
  api.nvim_create_autocmd("VimEnter", { group = group, once = true, callback = update_manifest })

  if vim.fn.executable "jupytext" == 1 then
    require("jupytext").setup {
      style = "percent",
      output_extension = "auto",
    }
  else
    api.nvim_create_autocmd({ "BufReadPost", "BufNewFile" }, {
      group = group,
      pattern = "*.ipynb",
      callback = function(args)
        vim.bo[args.buf].filetype = "json"
        vim.notify(".ipynb opened as JSON (jupytext is missing from PATH)", vim.log.levels.INFO)
      end,
    })
  end
end

return M
