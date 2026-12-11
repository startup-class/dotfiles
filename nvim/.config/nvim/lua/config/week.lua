-- Week planner: weekly notes (Areas/Weekly/YYYY-Www.md) are the task spine for #agent tasks.
-- The `week` CLI (<vault>/.claude/week-agents/week) does the work; this adds keymaps for it,
-- reloads the note live while agents update it, and slims the UI in the narrow spine pane.
--
--   <leader>ad  dispatch the #agent task under the cursor      <leader>aD  dispatch all queued
--   <leader>ao  jump to the agent pane for the task here       <leader>as  status of #agent tasks
--   <leader>aw  open this week's note

local WEEK = vim.fn.expand("~/.local/bin/week")
local group = vim.api.nvim_create_augroup("week_spine", { clear = true })

local function is_weekly(buf)
  return vim.api.nvim_buf_get_name(buf):match("/Areas/Weekly/%d%d%d%d%-W%d%d%.md$") ~= nil
end

local function week(args, on_ok)
  vim.cmd("silent! update")
  vim.system(vim.list_extend({ WEEK }, args), { text = true }, function(r)
    vim.schedule(function()
      local out = vim.trim((r.stdout or "") .. "\n" .. (r.stderr or ""))
      vim.cmd("silent! checktime")
      if r.code ~= 0 then
        vim.notify(out, vim.log.levels.ERROR, { title = "week " .. args[1] })
      elseif on_ok then
        on_ok(out)
      elseif out ~= "" then
        vim.notify(out, vim.log.levels.INFO, { title = "week " .. args[1] })
      end
    end)
  end)
end

-- The ^ag-xxxxxx ID of the task under the cursor, or of the task owning this sub-item.
local function task_id_here()
  local lnum = vim.fn.line(".")
  local indent = math.huge
  for l = lnum, 1, -1 do
    local line = vim.fn.getline(l)
    if line:match("^%s*$") then break end
    local ind = #line:match("^%s*")
    if l == lnum or ind < indent then
      local id = line:match("%^(ag%-%x+)%s*$")
      if id then return id end
      indent = math.min(indent, ind)
      if ind == 0 then break end
    end
  end
end

local function attach(buf)
  if vim.b[buf].week_attached or not is_weekly(buf) then return end
  vim.b[buf].week_attached = true
  local map = function(lhs, rhs, desc) vim.keymap.set("n", lhs, rhs, { buffer = buf, desc = desc }) end
  map("<leader>ad", function() week({ "dispatch", "--line", tostring(vim.fn.line(".")) }) end, "Dispatch task under cursor")
  map("<leader>aD", function() week({ "dispatch" }) end, "Dispatch all queued #agent tasks")
  map("<leader>as", function() week({ "status" }) end, "#agent task status")
  map("<leader>ao", function()
    local id = task_id_here()
    if not id then return vim.notify("No ^ag- task here", vim.log.levels.WARN) end
    week({ "focus", id })
  end, "Jump to this task's agent pane")
  map("<leader>aw", function()
    week({ "path" }, function(path) vim.cmd.edit(vim.fn.fnameescape(vim.trim(path))) end)
  end, "Open this week's note")
  pcall(function() require("which-key").add({ { "<leader>a", group = "week agents", buffer = buf } }) end)
end

-- Narrow spine pane: give the text all the columns.
local function slim(win)
  if vim.api.nvim_win_get_width(win) < 70 then
    local wo = vim.wo[win]
    wo.number, wo.relativenumber, wo.signcolumn, wo.foldcolumn = false, false, "no", "0"
    wo.wrap, wo.linebreak = true, true
  end
end

vim.o.autoread = true
vim.api.nvim_create_autocmd({ "BufEnter", "BufWinEnter" }, {
  group = group,
  pattern = "*/Areas/Weekly/*.md",
  callback = function(ev)
    attach(ev.buf)
    slim(vim.api.nvim_get_current_win())
  end,
})
vim.api.nvim_create_autocmd("VimResized", {
  group = group,
  callback = function()
    for _, win in ipairs(vim.api.nvim_list_wins()) do
      if is_weekly(vim.api.nvim_win_get_buf(win)) then slim(win) end
    end
  end,
})

-- Agents edit the note through `week mark`; pick up their changes while the buffer is clean.
local timer = vim.uv.new_timer()
timer:start(2000, 2000, vim.schedule_wrap(function()
  if vim.fn.mode() ~= "n" then return end
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_loaded(buf) and is_weekly(buf) and not vim.bo[buf].modified then
      vim.cmd("silent! checktime " .. buf)
    end
  end
end))

-- This module loads on VeryLazy, after the file given on the command line was opened.
for _, buf in ipairs(vim.api.nvim_list_bufs()) do
  if vim.api.nvim_buf_is_loaded(buf) then attach(buf) end
end
for _, win in ipairs(vim.api.nvim_list_wins()) do
  if is_weekly(vim.api.nvim_win_get_buf(win)) then slim(win) end
end
