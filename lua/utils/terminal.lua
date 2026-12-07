local api = vim.api
local M = {}

-- Snacks keys sessions by count, command and cwd. Keep fresh terminals separate
-- from each other and from the four slots used by the toggle mappings.
local next_id = 4
function M.open(win)
  next_id = next_id + 1
  return Snacks.terminal.open(nil, { count = next_id, win = win })
end

function M.pick()
  local terminals = Snacks.terminal.list()
  if #terminals == 0 then
    vim.notify("No open terminals", vim.log.levels.INFO)
    return
  end
  table.sort(terminals, function(a, b)
    return a.buf < b.buf
  end)
  vim.ui.select(terminals, {
    prompt = "Pick terminal",
    format_item = function(terminal)
      local id = vim.b[terminal.buf].snacks_terminal.id
      return ("%d  %s"):format(id, vim.b[terminal.buf].term_title or vim.o.shell)
    end,
  }, function(terminal)
    if terminal and terminal:buf_valid() then
      terminal:show():focus()
    end
  end)
end

function M.arrange_horizontal_row()
  local row, sidebar = {}, nil
  for _, win in ipairs(api.nvim_tabpage_list_wins(0)) do
    local layout = vim.w[win].snacks_win
    if layout and layout.relative == "editor" and api.nvim_win_get_config(win).relative == "" then
      local buf = api.nvim_win_get_buf(win)
      -- Snacks marks the buffer before it starts the terminal job.
      if layout.position == "bottom" and vim.b[buf].snacks_terminal then
        row[#row + 1] = win
      elseif layout.position == "left" and vim.bo[buf].filetype == "snacks_layout_box" then
        sidebar = win
      end
    end
  end
  local first, last = row[1], row[#row]
  if not first then
    return
  end

  -- Tabpage windows are in layout order. Leave manually rearranged splits alone.
  local top = api.nvim_win_get_position(first)[1]
  local height = api.nvim_win_get_height(first)
  local left = api.nvim_win_get_position(first)[2]
  local col = left
  for _, win in ipairs(row) do
    local pos = api.nvim_win_get_position(win)
    if pos[1] ~= top or pos[2] ~= col or api.nvim_win_get_height(win) ~= height then
      return
    end
    col = col + api.nvim_win_get_width(win) + 1
  end

  if sidebar and top < api.nvim_win_get_position(sidebar)[1] + api.nvim_win_get_height(sidebar) then
    -- A newly opened sidebar can wrap an existing terminal row. Move the
    -- windows as a group so buffers, jobs and focus survive the layout change.
    api.nvim_win_set_config(first, { split = "below", win = -1, height = height })
    for i = 2, #row do
      api.nvim_win_set_config(row[i], { split = "right", win = row[i - 1] })
    end
    left = api.nvim_win_get_position(first)[2]
    col = api.nvim_win_get_position(last)[2] + api.nvim_win_get_width(last) + 1
  end

  -- Budget one column for each separator. Snacks divides the outer width,
  -- which asks for more cells than the terminal splits can actually use.
  local available = col - left - #row
  local width, remainder = math.floor(available / #row), available % #row
  for i = 1, #row - 1 do
    local target = width + (i <= remainder and 1 or 0)
    if api.nvim_win_get_width(row[i]) ~= target then
      api.nvim_win_set_width(row[i], target)
    end
  end
end

local pending = false
function M.refresh()
  if pending then
    return
  end
  pending = true
  -- Run after Snacks has opened, resized or closed its windows.
  vim.schedule(function()
    pending = false
    M.arrange_horizontal_row()
  end)
end

api.nvim_create_autocmd({ "VimResized", "WinClosed", "TabEnter" }, {
  group = api.nvim_create_augroup("UserTerminalLayout", { clear = true }),
  callback = M.refresh,
})

return M
