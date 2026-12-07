local api = vim.api
local devicons = require "nvim-web-devicons"
local M = {}

-- Statusline -------------------------------------------------------------------
local mode_map = {
  n = { " NORMAL", "Normal" },
  no = { "NORMAL", "Normal" },
  nov = { "NORMAL", "Normal" },
  noV = { "NORMAL", "Normal" },
  ["noCTRL-V"] = { "NORMAL", "Normal" },
  niI = { "NORMAL", "Normal" },
  niR = { "NORMAL", "Normal" },
  niV = { "NORMAL", "Normal" },
  nt = { " NTERMINAL", "NTerminal" },
  ntT = { "NTERMINAL", "NTerminal" },
  v = { " VISUAL", "Visual" },
  vs = { "V-CHAR", "Visual" },
  V = { "V-LINE", "Visual" },
  Vs = { "V-LINE", "Visual" },
  ["\22"] = { " V-BLOCK", "Visual" },
  i = { " INSERT", "Insert" },
  ic = { "INSERT", "Insert" },
  ix = { "INSERT", "Insert" },
  t = { " TERMINAL", "Terminal" },
  R = { " REPLACE", "Replace" },
  Rc = { "REPLACE", "Replace" },
  Rx = { "REPLACE", "Replace" },
  Rv = { "V-REPLACE", "Replace" },
  Rvc = { "V-REPLACE", "Replace" },
  Rvx = { "V-REPLACE", "Replace" },
  s = { " SELECT", "Select" },
  S = { "S-LINE", "Select" },
  ["\19"] = { "S-BLOCK", "Select" },
  c = { " COMMAND", "Command" },
  cv = { "COMMAND", "Command" },
  ce = { "COMMAND", "Command" },
  cr = { "COMMAND", "Command" },
  r = { "PROMPT", "Confirm" },
  rm = { "MORE", "Confirm" },
  ["r?"] = { "CONFIRM", "Confirm" },
  x = { "CONFIRM", "Confirm" },
  ["!"] = { "SHELL", "Terminal" },
}

local sep_l = ""
local sep_r = ""

local function escape(str)
  return (str or ""):gsub("%%", "%%%%")
end

local function status_window()
  local win = vim.g.statusline_winid
  if win and api.nvim_win_is_valid(win) then
    return win
  end
  return api.nvim_get_current_win()
end

local function filename(path)
  local name = vim.fs.basename(path)
  return name ~= "" and name or path
end

local function file_icon(name)
  return devicons.get_icon(name) or "󰈚"
end

local function git_segment(buf)
  local status = vim.b[buf].gitsigns_status_dict
  if not status or not status.head then
    return ""
  end

  local added = (status.added and status.added ~= 0) and ("  " .. status.added) or ""
  local changed = (status.changed and status.changed ~= 0) and ("  " .. status.changed) or ""
  local removed = (status.removed and status.removed ~= 0) and ("  " .. status.removed) or ""
  return "  " .. status.head .. added .. changed .. removed
end

local function lsp_segment(clients, width)
  if #clients == 0 then
    return ""
  end
  return width > 100 and "   LSP ~ " .. escape(clients[1].name) .. " " or "   LSP "
end

local diagnostic_segments = {
  { vim.diagnostic.severity.ERROR, "%#St_lspError# " },
  { vim.diagnostic.severity.WARN, "%#St_lspWarning# " },
  { vim.diagnostic.severity.HINT, "%#St_LspHints#󰛩 " },
  { vim.diagnostic.severity.INFO, "%#St_LspInfo#󰋼 " },
}

local function diagnostics_segment(buf)
  local counts = vim.diagnostic.count(buf)
  local parts = { " " }
  for _, segment in ipairs(diagnostic_segments) do
    local count = counts[segment[1]]
    if count and count > 0 then
      parts[#parts + 1] = segment[2] .. count .. " "
    end
  end
  return table.concat(parts)
end

local progress = {}
local progress_icons = { "", "󰪞", "󰪟", "󰪠", "󰪡", "󰪢", "󰪣", "󰪤", "󰪥", "" }

local function lsp_progress(clients)
  for _, client in ipairs(clients) do
    local tasks = progress[client.id]
    if tasks then
      local _, task = next(tasks)
      local text = task.title or ""
      if type(task.percentage) == "number" then
        local index = math.max(1, math.min(#progress_icons, math.floor(task.percentage / 10)))
        text = progress_icons[index] .. " " .. task.percentage .. "% " .. text
      end
      local count = task.message and task.message:match "^(%d+/%d+)"
      return count and text .. " " .. count or text
    end
  end
  return ""
end

function M.statusline()
  local win = status_window()
  local buf = api.nvim_win_get_buf(win)
  local global = vim.o.laststatus == 3
  local width = global and vim.o.columns or api.nvim_win_get_width(win)
  local clients = vim.lsp.get_clients { bufnr = buf }
  local parts = {}

  if win == api.nvim_get_current_win() then
    local mode = mode_map[api.nvim_get_mode().mode] or mode_map.n
    parts[#parts + 1] = "%#St_" .. mode[2] .. "Mode# " .. mode[1]
    parts[#parts + 1] = "%#St_" .. mode[2] .. "ModeSep#" .. sep_r
    parts[#parts + 1] = "%#St_EmptySpace#" .. sep_r
  end

  local name = filename(api.nvim_buf_get_name(buf))
  if name == "" then
    name = vim.bo[buf].filetype:match "^snacks_picker" and "Picker" or "Empty"
  end
  parts[#parts + 1] = "%#St_file# " .. file_icon(name) .. " %<" .. escape(vim.fn.strtrans(name)) .. " "
  parts[#parts + 1] = "%#St_file_sep#" .. sep_r
  parts[#parts + 1] = "%#St_gitIcons#" .. escape(git_segment(buf))
  parts[#parts + 1] = "%="
  if width >= 120 then
    parts[#parts + 1] = "%#St_LspMsg#" .. escape(lsp_progress(clients))
  end
  parts[#parts + 1] = "%="
  parts[#parts + 1] = diagnostics_segment(buf)
  parts[#parts + 1] = lsp_segment(clients, width)
  local pages = vim.fn.tabpagenr "$"
  if pages > 1 then
    local page = api.nvim_tabpage_get_number(api.nvim_win_get_tabpage(win))
    parts[#parts + 1] = (" Tab %d/%d "):format(page, pages)
  end
  if width > 85 then
    local tab, winnr = unpack(vim.fn.win_id2tabwin(win))
    local cwd = vim.fn.getcwd(winnr, tab)
    parts[#parts + 1] = "%#St_cwd_sep#" .. sep_l
    parts[#parts + 1] = "%#St_cwd_icon#󰉋 "
    parts[#parts + 1] = "%#St_cwd_text# " .. escape(filename(cwd)) .. " "
  end
  parts[#parts + 1] = "%#St_pos_sep#" .. sep_l
  parts[#parts + 1] = "%#St_pos_icon# %#St_pos_text# %l/%v "

  return table.concat(parts)
end

-- Buffer tabs are drawn inside editing windows so the explorer keeps its own header.
local winbar = [[%!v:lua.require'ui'.winbar()]]
local group = api.nvim_create_augroup("UserUi", { clear = true })
local spacer_ns = api.nvim_create_namespace "UserBufferTabSpacing"
local spacer_buffers = {}
local tabs, tab_indices = {}, {}
local total_width = 0
local marker_width, overflow_width, ellipsis_width

local function file_buffer(buf)
  local options = vim.bo[buf]
  return options.buflisted and options.buftype == "" and not options.filetype:match "^snacks_"
end

local function rebuild_tabs()
  local files, indices, counts = {}, {}, {}
  for _, buf in ipairs(api.nvim_list_bufs()) do
    if file_buffer(buf) then
      local path = api.nvim_buf_get_name(buf)
      local name = path == "" and "[No Name]" or vim.fn.strtrans(filename(path))
      local icon = file_icon(name)
      files[#files + 1] = { buf = buf, dir = vim.fs.dirname(path), name = name, icon = icon }
      indices[buf] = #files
      counts[name] = (counts[name] or 0) + 1
    end
  end

  -- Add just enough parent directories to distinguish matching basenames.
  local duplicates = #files > vim.tbl_count(counts)
  while duplicates do
    duplicates = false
    local next_counts = {}
    for _, file in ipairs(files) do
      if counts[file.name] > 1 then
        local parent = file.dir and vim.fs.basename(file.dir)
        if parent and parent ~= "" and parent ~= "." then
          file.name = vim.fn.strtrans(parent) .. "/" .. file.name
          file.dir = vim.fs.dirname(file.dir)
        else
          file.name = file.name .. " #" .. file.buf
        end
      end
      next_counts[file.name] = (next_counts[file.name] or 0) + 1
      duplicates = duplicates or next_counts[file.name] > 1
    end
    counts = next_counts
  end

  marker_width = vim.fn.strdisplaywidth " ●"
  overflow_width = vim.fn.strdisplaywidth "‹  ›"
  ellipsis_width = vim.fn.strdisplaywidth "…"
  local width = 0
  for _, file in ipairs(files) do
    file.name_width = vim.fn.strdisplaywidth(file.name)
    file.padding = vim.fn.strdisplaywidth(file.icon) + 3
    width = width + file.name_width + file.padding
  end
  tabs, tab_indices, total_width = files, indices, width
end

local function truncate(tab, width)
  if tab.name_width <= width then
    return tab.name
  end
  if width < ellipsis_width then
    return "."
  end
  local room = width - ellipsis_width
  local low, high = 0, room
  while low < high do
    local length = math.floor((low + high + 1) / 2)
    local prefix = vim.fn.strcharpart(tab.name, 0, length, true)
    if vim.fn.strdisplaywidth(prefix) <= room then
      low = length
    else
      high = length - 1
    end
  end
  return vim.fn.strcharpart(tab.name, 0, low, true) .. "…"
end

local function is_modified(tab)
  return api.nvim_buf_is_valid(tab.buf) and vim.bo[tab.buf].modified
end

local function tabs_fit(width)
  local remaining = width - total_width
  if remaining < 0 then
    return false
  end
  -- Only inspect modified flags when the markers could push the row over.
  if remaining < #tabs * marker_width then
    for _, tab in ipairs(tabs) do
      if is_modified(tab) then
        remaining = remaining - marker_width
        if remaining < 0 then
          return false
        end
      end
    end
  end
  return true
end

function M.winbar()
  if #tabs == 0 then
    return ""
  end
  local win = status_window()
  local buf = api.nvim_win_get_buf(win)
  local width = api.nvim_win_get_width(win)
  local active = tab_indices[buf]

  local first, last, limit = 1, #tabs, width
  local show_overflow = width > overflow_width
  if not tabs_fit(width) then
    local room = show_overflow and width - overflow_width or width
    limit = math.min(room, math.max(12, math.floor(room / #tabs)))
    local count = math.floor(room / limit)
    first = math.max(1, math.min((active or 1) - math.floor((count - 1) / 2), #tabs - count + 1))
    last = first + count - 1
  end

  local parts = {}
  if first > 1 and show_overflow then
    parts[#parts + 1] = "%#MonoWinBarNC#‹ "
  end
  for i = first, last do
    local tab = tabs[i]
    local suffix = i == active and "" or "NC"
    local label = "%#MonoWinBar" .. suffix .. "#"
    local modified = is_modified(tab)
    local marker = modified and " %#MonoWinBarModified" .. suffix .. "#●" or ""
    local room = limit - tab.padding - (modified and marker_width or 0)
    local name = room > 0 and " " .. tab.icon .. " " .. escape(truncate(tab, room)) .. marker .. " "
      or escape(truncate(tab, limit))
    parts[#parts + 1] = "%" .. tab.buf .. "@v:lua.require'ui'.switch_buffer@" .. label .. name .. "%X"
  end
  if last < #tabs and show_overflow then
    parts[#parts + 1] = "%#MonoWinBarNC# ›"
  end
  return table.concat(parts)
end

function M.switch_buffer(buf, _, button)
  local win = vim.fn.getmousepos().winid
  if button == "l" and api.nvim_win_is_valid(win) and api.nvim_buf_is_valid(buf) and file_buffer(buf) then
    api.nvim_set_current_win(win)
    vim.cmd.buffer(buf)
  end
end

local function show_first_line_spacing(win)
  if vim.fn.line("w0", win) == 1 then
    api.nvim_win_call(win, function()
      -- Neovim counts virtual lines above line one as top fill. Leave any
      -- existing fill and the rest of the view alone.
      if vim.fn.winsaveview().topfill == 0 then
        vim.fn.winrestview { topfill = 1 }
      end
    end)
  end
end

local function refresh_winbars(labels_changed)
  local windows, wanted, diff_buffers = {}, {}, {}
  for _, win in ipairs(api.nvim_list_wins()) do
    local buf = api.nvim_win_get_buf(win)
    local layout = api.nvim_win_get_config(win)
    local enabled = #tabs > 1 and layout.relative == "" and not layout.external and tab_indices[buf]

    local options = vim.wo[win]
    local current = options.winbar
    if enabled and current == "" then
      options.winbar = winbar
      current = winbar
    elseif not enabled and current == winbar then
      options.winbar = ""
    end
    if options.diff then
      diff_buffers[buf] = true
    elseif enabled and current == winbar then
      windows[win] = buf
      wanted[buf] = true
    end
  end

  for buf in pairs(spacer_buffers) do
    if not wanted[buf] or diff_buffers[buf] then
      if api.nvim_buf_is_valid(buf) then
        api.nvim_buf_clear_namespace(buf, spacer_ns, 0, -1)
      end
      spacer_buffers[buf] = nil
    end
  end
  for buf in pairs(wanted) do
    if not spacer_buffers[buf] and not diff_buffers[buf] then
      api.nvim_buf_set_extmark(buf, spacer_ns, 0, 0, {
        right_gravity = false,
        virt_lines = { { { " ", "Normal" } } },
        virt_lines_above = true,
        virt_lines_leftcol = true,
      })
      spacer_buffers[buf] = true
    end
  end
  for win, buf in pairs(windows) do
    if spacer_buffers[buf] then
      show_first_line_spacing(win)
    end
  end
  if labels_changed then
    vim.cmd "redrawstatus!"
  end
end

local refresh_pending = false
local tabs_dirty = true
local function update_tabs()
  if tabs_dirty then
    rebuild_tabs()
    tabs_dirty = false
    return true
  end
  return false
end

function M.cycle_file(direction)
  update_tabs()
  local current = tab_indices[api.nvim_get_current_buf()]
  if current and #tabs > 1 then
    local target = (current - 1 + direction * vim.v.count1) % #tabs + 1
    vim.cmd.buffer(tabs[target].buf)
  end
end

local function schedule_refresh()
  if refresh_pending or vim.v.vim_did_enter == 0 then
    return
  end
  refresh_pending = true
  -- BufDelete runs before the buffer is unlisted. Read the completed state.
  vim.schedule(function()
    refresh_pending = false
    refresh_winbars(update_tabs())
  end)
end

local function schedule_tab_refresh()
  tabs_dirty = true
  schedule_refresh()
end

api.nvim_create_autocmd({ "BufAdd", "BufDelete", "BufFilePost", "FileType" }, {
  group = group,
  callback = function(ev)
    if tab_indices[ev.buf] or file_buffer(ev.buf) then
      schedule_tab_refresh()
    end
  end,
})
api.nvim_create_autocmd("VimEnter", {
  group = group,
  once = true,
  callback = function()
    refresh_winbars(update_tabs())
  end,
})
api.nvim_create_autocmd({ "BufEnter", "BufWinEnter", "TabEnter", "WinNew", "WinClosed" }, {
  group = group,
  callback = schedule_refresh,
})
api.nvim_create_autocmd("OptionSet", {
  group = group,
  pattern = { "buflisted", "buftype", "ambiwidth" },
  callback = schedule_tab_refresh,
})
api.nvim_create_autocmd("OptionSet", {
  group = group,
  pattern = "diff",
  callback = schedule_refresh,
})
api.nvim_create_autocmd("BufModifiedSet", {
  group = group,
  callback = function(ev)
    if #tabs > 1 and tab_indices[ev.buf] then
      vim.cmd "redrawstatus!"
    end
  end,
})
api.nvim_create_autocmd("WinScrolled", {
  group = group,
  callback = function()
    for id, change in pairs(vim.v.event) do
      local win = tonumber(id)
      if
        win
        and api.nvim_win_is_valid(win)
        and change.topline ~= 0
        and not vim.wo[win].diff
        and vim.wo[win].winbar == winbar
        and spacer_buffers[api.nvim_win_get_buf(win)]
      then
        show_first_line_spacing(win)
      end
    end
  end,
})

api.nvim_create_autocmd("LspProgress", {
  group = group,
  callback = function(args)
    local data = args.data
    local task = data and data.params and data.params.value
    if type(task) ~= "table" or not task.kind or data.params.token == nil then
      return
    end
    local token = data.params.token
    local tasks = progress[data.client_id]
    if task.kind == "end" then
      if tasks then
        tasks[token] = nil
        if not next(tasks) then
          progress[data.client_id] = nil
        end
      end
    else
      tasks = tasks or {}
      tasks[token] = vim.tbl_extend("force", tasks[token] or {}, task)
      progress[data.client_id] = tasks
    end
    vim.cmd.redrawstatus()
  end,
})
api.nvim_create_autocmd("LspDetach", {
  group = group,
  callback = function(args)
    local id = args.data.client_id
    if progress[id] then
      vim.schedule(function()
        local client = vim.lsp.get_client_by_id(id)
        if not client or not next(client.attached_buffers) then
          progress[id] = nil
        end
      end)
    end
  end,
})

vim.o.statusline = [[%!v:lua.require'ui'.statusline()]]
schedule_refresh()

return M
