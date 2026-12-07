local opt = vim.opt
local o = vim.o
local g = vim.g

-- Layout
o.laststatus = 3
o.number = true
o.relativenumber = true
if
  not vim.tbl_contains(vim.v.argv, "--headless")
  and vim.fn.argc(-1) == 1
  and vim.fn.isdirectory(vim.fn.argv(0)) == 1
then
  local cwd = vim.fn.getcwd()
  local dir = vim.fn.fnamemodify(vim.fn.argv(0), ":p")
  vim.api.nvim_create_autocmd("VimEnter", {
    once = true,
    callback = function()
      -- Wait until the relative directory argument has been opened.
      if vim.fn.getcwd() == cwd and vim.fn.isdirectory(dir) == 1 then
        vim.api.nvim_set_current_dir(dir)
      end
    end,
  })
  -- Snacks opens the explorer before UIEnter. Quiet the placeholder window
  -- until the dashboard takes over, then let it save the editing defaults.
  local win = vim.api.nvim_get_current_win()
  local startup = vim.wo[win][0]
  startup.number = false
  startup.relativenumber = false
  o.laststatus = 0
  vim.api.nvim_create_autocmd("UIEnter", {
    once = true,
    callback = function()
      o.laststatus = 3
      if vim.api.nvim_win_is_valid(win) then
        vim.wo[win][0].number = true
        vim.wo[win][0].relativenumber = true
      end
    end,
  })
end
o.showmode = false
o.showtabline = 0
o.splitkeep = "screen"
o.splitbelow = true
o.splitright = true
-- Omit transient windows such as the explorer's empty backing split.
opt.sessionoptions:remove "blank"
o.numberwidth = 2
o.ruler = false
o.signcolumn = "yes"
o.cursorline = true
o.cursorlineopt = "number"

-- Editing
o.clipboard = "unnamedplus"
o.expandtab = true
o.shiftwidth = 2
o.smartindent = true
o.tabstop = 2
o.softtabstop = 2
o.ignorecase = true
o.smartcase = true
o.mouse = "a"
o.timeoutlen = 400
o.undofile = true
o.updatetime = 250
opt.whichwrap:append "<>[]hl"
opt.shortmess:append "sI"
opt.fillchars = { eob = " " }

-- Appearance
o.termguicolors = true
o.background = "dark"

-- Providers: the Python provider is required by molten-nvim.
-- Node is only used directly by copilot.lua, not by the node host.
g.loaded_node_provider = 0
g.loaded_perl_provider = 0
g.loaded_ruby_provider = 0

-- Use an activated environment if it can run Molten and the Python host.
-- Ordinary project venvs often lack pynvim, so keep the notebook venv as a fallback.
if not g.python3_host_prog then
  local fallback = vim.fn.expand "~/Test/AI-ML/bin/python3"
  local active = vim.env.VIRTUAL_ENV and vim.env.VIRTUAL_ENV .. "/bin/python3"
  if active and active ~= fallback and vim.fn.executable(active) == 1 then
    local ok, result = pcall(function()
      return vim
        .system({
          active,
          "-B",
          "-c",
          "from importlib.util import find_spec; raise SystemExit(not all(map(find_spec, ('pynvim', 'jupyter_client'))))",
        }, { timeout = 1000 })
        :wait()
    end)
    if ok and result.code == 0 then
      g.python3_host_prog = active
    end
  end
  if not g.python3_host_prog and vim.fn.executable(fallback) == 1 then
    g.python3_host_prog = fallback
  end
end

-- Let Snacks own the file explorer instead of netrw.
g.loaded_netrw = 1
g.loaded_netrwPlugin = 1
