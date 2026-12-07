local map = vim.keymap.set
local terminal = require "utils.terminal"

-- Core -------------------------------------------------------------------------
map("i", "jk", "<ESC>", { desc = "Leave insert mode" })
map("n", ";", ":", { desc = "Enter command mode" })
map("n", "<Esc>", "<cmd>noh<CR>", { desc = "Clear highlights" })
map("n", "<C-s>", "<cmd>w<CR>", { desc = "Save file" })
map("n", "<C-c>", "<cmd>%y+<CR>", { desc = "Copy whole file" })

map("i", "<C-e>", "<End>", { desc = "Move to line end" })
map("i", "<C-h>", "<Left>", { desc = "Move left" })
map("i", "<C-l>", "<Right>", { desc = "Move right" })
map("i", "<C-j>", "<Down>", { desc = "Move down" })
map("i", "<C-k>", "<Up>", { desc = "Move up" })

map("n", "<C-h>", "<C-w>h", { desc = "Window left" })
map("n", "<C-l>", "<C-w>l", { desc = "Window right" })
map("n", "<C-j>", "<C-w>j", { desc = "Window down" })
map("n", "<C-k>", "<C-w>k", { desc = "Window up" })

map("n", "<leader>rn", "<cmd>set rnu!<CR>", { desc = "Toggle relative numbers" })
map({ "n", "x" }, "<leader>fm", function()
  require("conform").format { lsp_format = "fallback" }
end, { desc = "Format file" })
map("n", "<leader>ds", vim.diagnostic.setloclist, { desc = "Diagnostics to location list" })
map("n", "<leader>/", "gcc", { desc = "Toggle comment", remap = true })
map("v", "<leader>/", "gc", { desc = "Toggle comment", remap = true })

-- Buffers (the tab strip lives in ui.lua) --------------------------------------
map("n", "<leader>b", "<cmd>enew<CR>", { desc = "New buffer" })
map("n", "<Tab>", function()
  require("ui").cycle_file(1)
end, { desc = "Next file buffer" })
map("n", "<S-Tab>", function()
  require("ui").cycle_file(-1)
end, { desc = "Previous file buffer" })
map("n", "<leader>x", function()
  Snacks.bufdelete()
end, { desc = "Close buffer" })
map("n", "<leader>bd", function()
  Snacks.bufdelete()
end, { desc = "Delete buffer" })

-- File explorer and pickers ----------------------------------------------------
map("n", "<C-n>", function()
  Snacks.explorer()
end, { desc = "Toggle file explorer" })

map("n", "<leader>F", function()
  Snacks.picker.files { layout = "ivy" }
end, { desc = "Find files (ivy)" })
map("n", "<leader>ff", function()
  Snacks.picker.files()
end, { desc = "Find files" })
map("n", "<leader>fa", function()
  Snacks.picker.files { hidden = true, ignored = true, follow = true }
end, { desc = "Find all files" })
map("n", "<leader>fw", function()
  Snacks.picker.grep()
end, { desc = "Live grep" })
map("n", "<leader>fb", function()
  Snacks.picker.buffers()
end, { desc = "Find buffers" })
map("n", "<leader>fh", function()
  Snacks.picker.help()
end, { desc = "Find help" })
map("n", "<leader>fo", function()
  Snacks.picker.recent()
end, { desc = "Recent files" })
map("n", "<leader>fz", function()
  Snacks.picker.lines()
end, { desc = "Find in current buffer" })
map("n", "<leader>ma", function()
  Snacks.picker.marks()
end, { desc = "Find marks" })
map("n", "<leader>cm", function()
  Snacks.picker.git_log()
end, { desc = "Git commits" })
map("n", "<leader>gt", function()
  Snacks.picker.git_status()
end, { desc = "Git status" })
map("n", "<leader>pt", terminal.pick, { desc = "Pick terminal" })
map("n", "<leader>th", function()
  Snacks.picker.colorschemes()
end, { desc = "Colorschemes" })
map("n", "<leader>ch", function()
  Snacks.picker.keymaps()
end, { desc = "Keymaps" })

-- Git --------------------------------------------------------------------------
map({ "n", "v" }, "<leader>gB", function()
  Snacks.gitbrowse()
end, { desc = "Git browse" })
map("n", "<leader>gb", function()
  Snacks.git.blame_line()
end, { desc = "Git blame line" })
map("n", "<leader>gf", function()
  Snacks.lazygit.log_file()
end, { desc = "Lazygit file history" })
map("n", "<leader>gg", function()
  Snacks.lazygit()
end, { desc = "Lazygit" })
map("n", "<leader>gl", function()
  Snacks.lazygit.log()
end, { desc = "Lazygit log" })
map("n", "<leader>cR", function()
  Snacks.rename.rename_file()
end, { desc = "Rename file" })

-- Terminals (native Snacks terminal replaces NvChad's term module) -------------
map("t", "<C-x>", "<C-\\><C-N>", { desc = "Leave terminal mode" })
map("n", "<leader>h", function()
  terminal.open { position = "bottom", height = 0.3 }
end, { desc = "New horizontal terminal" })
map("n", "<leader>v", function()
  terminal.open { position = "right", width = 0.4 }
end, { desc = "New vertical terminal" })
map({ "n", "t" }, "<A-h>", function()
  Snacks.terminal(nil, { count = 2, win = { position = "bottom", height = 0.3 } })
end, { desc = "Toggle horizontal terminal" })
map({ "n", "t" }, "<A-v>", function()
  Snacks.terminal(nil, { count = 3, win = { position = "right", width = 0.4 } })
end, { desc = "Toggle vertical terminal" })
map({ "n", "t" }, "<A-i>", function()
  Snacks.terminal(nil, { count = 4, win = { position = "float" } })
end, { desc = "Toggle floating terminal" })
map("n", "<C-/>", function()
  Snacks.terminal()
end, { desc = "Toggle terminal" })
map("n", "<C-_>", function()
  Snacks.terminal()
end, { desc = "Toggle terminal" })

-- Sessions ---------------------------------------------------------------------
map("n", "<leader>qs", function()
  require("persistence").load()
end, { desc = "Restore session" })
map("n", "<leader>qS", function()
  require("persistence").select()
end, { desc = "Select session" })
map("n", "<leader>ql", function()
  require("persistence").load { last = true }
end, { desc = "Restore last session" })
map("n", "<leader>qd", function()
  require("persistence").stop()
end, { desc = "Do not save session" })

-- Noice ------------------------------------------------------------------------
map("n", "<leader>sn", "", { desc = "+noice" })
map("c", "<S-Enter>", function()
  require("noice").redirect(vim.fn.getcmdline())
end, { desc = "Redirect command line" })
map("n", "<leader>snl", function()
  require("noice").cmd "last"
end, { desc = "Noice last message" })
map("n", "<leader>snh", function()
  require("noice").cmd "history"
end, { desc = "Noice history" })
map("n", "<leader>sna", function()
  require("noice").cmd "all"
end, { desc = "Noice all" })
map("n", "<leader>snd", function()
  require("noice").cmd "dismiss"
end, { desc = "Dismiss notifications" })
map("n", "<leader>snt", function()
  require("noice").cmd "pick"
end, { desc = "Noice picker" })
map({ "i", "n", "s" }, "<c-f>", function()
  if not require("noice.lsp").scroll(4) then
    return "<c-f>"
  end
end, { silent = true, expr = true, desc = "Scroll forward" })
map({ "i", "n", "s" }, "<c-b>", function()
  if not require("noice.lsp").scroll(-4) then
    return vim.fn.mode() == "i" and "<C-o>^" or "<C-b>"
  end
end, { silent = true, expr = true, desc = "Scroll backward or move to line start" })

-- Which-key helpers ------------------------------------------------------------
map("n", "<leader>wK", "<cmd>WhichKey<CR>", { desc = "Show all keymaps" })
map("n", "<leader>wk", function()
  vim.cmd("WhichKey " .. vim.fn.input "WhichKey: ")
end, { desc = "Query a keymap" })

-- Code runner ------------------------------------------------------------------
map("n", "<leader>R", ":RunFile<CR>", { desc = "Run current file" })
map("n", "<leader>Q", ":RunClose<CR>", { desc = "Close runner window" })

-- Jupyter / molten -------------------------------------------------------------
map("n", "<leader>e", ":MoltenEvaluateOperator<CR>", { desc = "Molten evaluate operator", silent = true })
map("n", "<leader>ee", ":MoltenEvaluateLine<CR>", { desc = "Molten evaluate line", silent = true })
map("n", "<leader>eb", ":MoltenEvaluateBlock<CR>", { desc = "Molten evaluate cell/block", silent = true })
map("n", "<leader>er", ":MoltenReevaluateCell<CR>", { desc = "Molten re-evaluate cell", silent = true })
map("v", "<leader>ev", ":<C-u>MoltenEvaluateVisual<CR>gv", { desc = "Molten evaluate visual", silent = true })
map("n", "<leader>eo", ":MoltenShowOutput<CR>", { desc = "Molten show output", silent = true })
map("n", "<leader>eh", ":MoltenHideOutput<CR>", { desc = "Molten hide output", silent = true })
map("n", "<leader>ed", ":MoltenDelete<CR>", { desc = "Molten delete cell", silent = true })
map("n", "<leader>eO", ":noautocmd MoltenEnterOutput<CR>", { desc = "Molten enter output", silent = true })
map("n", "<leader>mx", ":MoltenOpenInBrowser<CR>", { desc = "Molten open output in browser", silent = true })

-- UI toggles -------------------------------------------------------------------
Snacks.toggle.option("spell", { name = "Spelling" }):map "<leader>us"
Snacks.toggle.option("wrap", { name = "Wrap" }):map "<leader>uw"
Snacks.toggle.option("relativenumber", { name = "Relative numbers" }):map "<leader>uL"
Snacks.toggle.diagnostics():map "<leader>ud"
Snacks.toggle.line_number():map "<leader>ul"
Snacks.toggle
  .option("conceallevel", { off = 0, on = vim.o.conceallevel > 0 and vim.o.conceallevel or 2 })
  :map "<leader>uc"
Snacks.toggle.treesitter():map "<leader>uT"
Snacks.toggle.option("background", { off = "light", on = "dark", name = "Dark background" }):map "<leader>ub"
Snacks.toggle.inlay_hints():map "<leader>uh"
Snacks.toggle.indent():map "<leader>ug"
Snacks.toggle.dim():map "<leader>uD"

-- Scratch, notifications, zen, news -------------------------------------------
map("n", "<leader>z", function()
  Snacks.zen()
end, { desc = "Toggle zen mode" })
map("n", "<leader>Z", function()
  Snacks.zen.zoom()
end, { desc = "Toggle zoom" })
map("n", "<leader>.", function()
  Snacks.scratch()
end, { desc = "Toggle scratch buffer" })
map("n", "<leader>S", function()
  Snacks.scratch.select()
end, { desc = "Select scratch buffer" })
map("n", "<leader>n", function()
  Snacks.notifier.show_history()
end, { desc = "Notification history" })
map("n", "<leader>un", function()
  Snacks.notifier.hide()
end, { desc = "Dismiss notifications" })
map("n", "]]", function()
  Snacks.words.jump(vim.v.count1)
end, { desc = "Next reference" })
map("n", "[[", function()
  Snacks.words.jump(-vim.v.count1)
end, { desc = "Previous reference" })
map("n", "<leader>N", function()
  Snacks.win {
    file = vim.api.nvim_get_runtime_file("doc/news.txt", false)[1],
    width = 0.6,
    height = 0.6,
    wo = {
      spell = false,
      wrap = false,
      signcolumn = "yes",
      statuscolumn = " ",
      conceallevel = 3,
    },
  }
end, { desc = "Neovim news" })
