-- Plugin declarations and setup for native vim.pack.

local function gh(repo)
  return "https://github.com/" .. repo
end

local function cb(repo)
  return "https://codeberg.org/" .. repo
end

local jupyter = require "utils.jupyter"

local specs = {
  -- Core dependencies
  gh "nvim-lua/plenary.nvim",
  gh "nvim-tree/nvim-web-devicons",
  gh "nvim-treesitter/nvim-treesitter",
  gh "neovim/nvim-lspconfig",
  gh "mason-org/mason.nvim",

  -- Completion
  gh "hrsh7th/nvim-cmp",
  gh "hrsh7th/cmp-nvim-lsp",
  gh "hrsh7th/cmp-buffer",
  gh "hrsh7th/cmp-nvim-lua",
  gh "saadparwaiz1/cmp_luasnip",
  cb "FelipeLema/cmp-async-path",
  gh "L3MON4D3/LuaSnip",
  gh "rafamadriz/friendly-snippets",
  gh "windwp/nvim-autopairs",

  -- UI and editor integration
  gh "folke/which-key.nvim",
  gh "folke/noice.nvim",
  gh "MunifTanjim/nui.nvim",
  gh "folke/snacks.nvim",
  gh "lewis6991/gitsigns.nvim",
  gh "stevearc/conform.nvim",
  gh "folke/todo-comments.nvim",
  gh "folke/persistence.nvim",

  -- Workflows
  gh "CRAG666/code_runner.nvim",
  gh "zbirenbaum/copilot.lua",
  gh "GCBallesteros/jupytext.nvim",
  gh "benlubas/molten-nvim",
}

vim.pack.add(specs)

-- Formatting -------------------------------------------------------------------
require("conform").setup {
  formatters_by_ft = {
    lua = { "stylua" },
  },
}

-- Language servers are configured natively in lsp.lua.
require("mason").setup {
  ui = {
    icons = {
      package_pending = " ",
      package_installed = " ",
      package_uninstalled = " ",
    },
  },
  max_concurrent_installers = 10,
}

require "completion"

-- Treesitter -------------------------------------------------------------------
local ensure_treesitter = {
  "bash",
  "c",
  "css",
  "html",
  "javascript",
  "json",
  "lua",
  "luadoc",
  "markdown",
  "markdown_inline",
  "printf",
  "python",
  "tsx",
  "typescript",
  "vim",
  "vimdoc",
  "yaml",
}
vim.api.nvim_create_user_command("TSInstallAll", function()
  require("nvim-treesitter").install(ensure_treesitter, { summary = true })
end, {})

-- UI ---------------------------------------------------------------------------
require("which-key").setup {
  preset = "helix",
  spec = {
    { "<leader>b", group = "Buffer" },
    { "<leader>c", group = "Code" },
    { "<leader>e", group = "Evaluate" },
    { "<leader>f", group = "Find" },
    { "<leader>g", group = "Git" },
    { "<leader>q", group = "Session" },
    { "<leader>s", group = "Search" },
    { "<leader>u", group = "UI" },
    { "<leader>w", group = "Windows" },
  },
}

require("noice").setup {
  views = {
    cmdline_popup = { win_options = { winblend = 0 } },
  },
  lsp = {
    override = {
      ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
      ["vim.lsp.util.stylize_markdown"] = true,
      ["cmp.entry.get_documentation"] = true,
    },
  },
  routes = {
    {
      filter = {
        event = "msg_show",
        any = {
          { find = "%d+L, %d+B" },
          { find = "; after #%d+" },
          { find = "; before #%d+" },
        },
      },
      view = "mini",
    },
  },
  presets = {
    bottom_search = false,
    command_palette = true,
    long_message_to_split = true,
  },
}

local terminal = require "utils.terminal"
local plugin_count = #specs

require("snacks").setup {
  bigfile = { enabled = true },
  explorer = { enabled = true, replace_netrw = false },
  styles = {
    split = {
      on_win = function(win)
        if win.opts.position == "left" and win.opts.bo.filetype == "snacks_layout_box" then
          -- Settle the row before Snacks measures the sidebar and draws its list.
          terminal.arrange_horizontal_row()
        end
      end,
    },
    terminal = {
      wo = { winbar = "" },
      on_win = function(win)
        if win.opts.position == "bottom" then
          terminal.arrange_horizontal_row()
        end
        terminal.refresh()
      end,
    },
  },
  dashboard = {
    enabled = true,
    preset = {
      header = [[
███▄▄▄▄    ▄████████  ▄██████▄   ▄█    █▄   ▄█   ▄▄▄▄███▄▄▄▄
  ███▀▀▀██▄ ███    ███ ███    ███ ███    ███ ███ ▄██▀▀▀███▀▀▀██▄
  ███   ███ ███    █▀  ███    ███ ███    ███ ███ ███   ███   ███
  ███   ███ ███▄▄▄     ███    ███ ███    ███ ███ ███   ███   ███
  ███   ███ ███▀▀▀     ███    ███ ███    ███ ███ ███   ███   ███
  ███   ███ ███    █▄  ███    ███ ███    ███ ███ ███   ███   ███
  ███   ███ ███    ███ ███    ███ ███    ███ ███ ███   ███   ███
  ▀█   █▀   ▀████████  ▀██████▀   ▀██████▀  █▀   ▀█   ███   █▀

             ]],
    },
    sections = {
      { section = "header" },
      { section = "keys", gap = 1, padding = 1 },
      {
        align = "center",
        text = {
          { "  Neovim loaded ", hl = "footer" },
          { tostring(plugin_count), hl = "special" },
          { " plugins with vim.pack", hl = "footer" },
        },
      },
    },
  },
  indent = {
    enabled = true,
    animate = {
      easing = "inOutCubic",
      duration = { step = 10, total = 500 },
    },
  },
  input = { enabled = true },
  notifier = { enabled = true, timeout = 3000 },
  picker = {
    enabled = true,
    jump = { reuse_win = true },
    sources = {
      explorer = {
        layout = function()
          -- Snacks appends the hidden preview when resolving the layout.
          -- Reuse the sidebar split by giving each resolution its own list.
          return {
            hidden = { "input" },
            auto_hide = { "input" },
            preset = "sidebar",
            preview = false,
            layout = { width = 30, min_width = 30 },
          }
        end,
        win = {
          list = { keys = { ["<C-n>"] = "close" } },
          input = { keys = { ["<C-n>"] = "close" } },
        },
      },
    },
  },
  scroll = {
    animate = { duration = { step = 15, total = 250 } },
  },
  statuscolumn = { enabled = true },
  words = { enabled = true },
  zen = {
    toggles = {
      dim = false,
      git_signs = false,
      mini_diff_signs = false,
    },
    win = {
      backdrop = {
        transparent = false,
        blend = 99,
      },
    },
  },
}

_G.dd = function(...)
  Snacks.debug.inspect(...)
end
_G.bt = function()
  Snacks.debug.backtrace()
end

require("gitsigns").setup {
  signs = {
    delete = { text = "󰍵" },
    changedelete = { text = "󱕖" },
  },
}

require("todo-comments").setup {
  keywords = {
    FIX = {
      icon = " ",
      color = "error",
      alt = { "FIXME", "BUG", "FIXIT", "ISSUE" },
    },
    TODO = { icon = " ", color = "info" },
    HACK = { icon = " ", color = "warning", alt = { "DELETEME" } },
    WARN = { icon = " ", color = "warning", alt = { "WARNING", "XXX" } },
    PERF = { icon = " ", alt = { "OPTIM", "PERFORMANCE", "OPTIMIZE" } },
    NOTE = { icon = " ", color = "hint", alt = { "INFO" } },
    TEST = { icon = "⏲ ", color = "test", alt = { "TESTING", "PASSED", "FAILED" } },
  },
  highlight = {
    before = "bg",
  },
  colors = {
    error = { "DiagnosticError", "ErrorMsg", "#DC2626" },
    warning = { "DiagnosticWarn", "WarningMsg", "#FBBF24" },
    info = { "DiagnosticInfo", "#2563EB" },
    hint = { "DiagnosticHint", "#10B981" },
    default = { "Identifier", "#7C3AED" },
    test = { "Identifier", "#FF00FF" },
  },
}

require("persistence").setup {}

-- Workflow-specific configuration lives in lua/utils/.
require "utils.code_runner"
require "utils.copilot"
jupyter.setup()
