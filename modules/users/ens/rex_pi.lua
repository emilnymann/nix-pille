local M = {}

---@type string?
M._pinned_block_id = nil

---@param path? string
---@return string?
local function norm_path(path)
  if type(path) ~= "string" or path == "" then
    return nil
  end
  local p = vim.fs.normalize(vim.fn.fnamemodify(path, ":p"))
  if #p > 1 then
    p = p:gsub("/+$", "")
  end
  return p
end

---@param dir? string
---@param path? string
---@return boolean
local function is_within(dir, path)
  if not dir or not path then
    return false
  end
  if path == dir then
    return true
  end
  if dir == "/" then
    return vim.startswith(path, "/")
  end
  return vim.startswith(path, dir .. "/")
end

---@param args string[]
---@param stdin? string
---@return boolean ok, string stdout, string stderr
local function rex_exec(args, stdin)
  if vim.fn.executable("rex") ~= 1 then
    return false, "", "rex executable not found in PATH"
  end
  local cmd = vim.list_extend({ "rex" }, args)
  local ok, obj = pcall(function()
    return vim.system(cmd, { text = true, stdin = stdin }):wait(3000)
  end)
  if not ok or not obj then
    return false, "", "failed to invoke rex"
  end
  return obj.code == 0, obj.stdout or "", obj.stderr or ""
end

---@param args string[]
---@return table? data, string? err
local function rex_json(args)
  local ok, stdout, stderr = rex_exec(args)
  if not ok then
    local msg = vim.trim(stderr)
    return nil, msg ~= "" and msg or ("rex " .. table.concat(args, " ") .. " failed")
  end
  local decoded_ok, data = pcall(vim.json.decode, stdout)
  if not decoded_ok or type(data) ~= "table" then
    return nil, "invalid JSON from rex"
  end
  return data, nil
end

---@param entry any
---@return boolean
local function is_pi_entry(entry)
  if type(entry) ~= "table" then
    return false
  end
  for _, field in ipairs({ entry.argv0, entry.name, entry.script, entry.invoked_path, entry.path }) do
    if type(field) == "string" and field ~= "" then
      local base = (field:match("([^/]+)$") or field):gsub("^%-", "")
      if base == "pi" or base == ".pi-wrapped" then
        return true
      end
    end
  end
  return false
end

---@param proc table
---@return boolean is_pi, string? cwd
local function inspect_pi_proc(proc)
  if type(proc) ~= "table" then
    return false, nil
  end
  if is_pi_entry(proc.foreground) then
    return true, norm_path(proc.foreground.cwd)
  end
  if type(proc.ancestors) == "table" then
    for _, anc in ipairs(proc.ancestors) do
      if is_pi_entry(anc) then
        local cwd = (type(proc.foreground) == "table" and proc.foreground.cwd) or anc.cwd
        return true, norm_path(cwd)
      end
    end
  end
  return false, nil
end

---@class RexPiPane
---@field block_id string
---@field window_id string
---@field window_index integer
---@field window_label string
---@field session_id string
---@field session_label string
---@field cwd? string
---@field title? string

---@param session_id string
---@param me_block_id? string
---@return RexPiPane[]
local function scan_session(session_id, me_block_id)
  local wdata = rex_json({ "window", "ls", "-s", session_id, "--json" })
  if not wdata or type(wdata.windows) ~= "table" then
    return {}
  end

  local candidates = {}
  local seen = {}
  for widx, win in ipairs(wdata.windows) do
    for _, layer in ipairs(win.layers or {}) do
      for _, block in ipairs(layer.blocks or {}) do
        local bid = block.block_id
        if bid and bid ~= me_block_id and not seen[bid] and block.creator_name == "com.superlogical.terminal" then
          seen[bid] = true
          candidates[#candidates + 1] = {
            block_id = bid,
            window_id = win.window_id,
            window_index = widx,
            window_label = win.label or ("Window " .. tostring(widx)),
            session_id = wdata.session_id or session_id,
            session_label = wdata.label or session_id,
          }
        end
      end
    end
  end

  if #candidates == 0 then
    return {}
  end

  -- Query all candidate block processes concurrently
  local proc_jobs = {}
  for i, c in ipairs(candidates) do
    proc_jobs[i] = vim.system({ "rex", "block", "call", "-b", c.block_id, "process" }, { text = true })
  end

  local pi_panes = {}
  local title_jobs = {}
  for i, job in ipairs(proc_jobs) do
    local res = job:wait(2000)
    if res and res.code == 0 and res.stdout then
      local ok, proc = pcall(vim.json.decode, res.stdout)
      if ok and type(proc) == "table" then
        local is_pi, cwd = inspect_pi_proc(proc)
        if is_pi then
          local pane = candidates[i]
          pane.cwd = cwd
          pi_panes[#pi_panes + 1] = pane
          title_jobs[#pi_panes] = vim.system({ "rex", "block", "call", "-b", pane.block_id, "title" }, { text = true })
        end
      end
    end
  end

  for i, job in ipairs(title_jobs) do
    local res = job:wait(1500)
    if res and res.code == 0 and res.stdout then
      local ok, info = pcall(vim.json.decode, res.stdout)
      if ok and type(info) == "table" and type(info.title) == "string" and info.title ~= "" then
        pi_panes[i].title = info.title
      end
    end
  end

  return pi_panes
end

---@return table? me, RexPiPane[] panes, string? err
local function discover_pi_panes()
  local me, err = rex_json({ "whoami", "--json" })
  if not me then
    return nil, {}, err or "could not connect to Rex server"
  end

  local panes = {}
  if me.session_id then
    panes = scan_session(me.session_id, me.block_id)
  end

  if #panes == 0 then
    local sdata = rex_json({ "session", "ls", "--json" })
    if sdata and type(sdata.sessions) == "table" then
      for _, sess in ipairs(sdata.sessions) do
        if sess.session_id and sess.session_id ~= me.session_id then
          vim.list_extend(panes, scan_session(sess.session_id, me.block_id))
        end
      end
    end
  end

  return me, panes, nil
end

---@param pane RexPiPane
---@param me table
---@param ref_path? string
---@param nvim_cwd? string
---@return integer
local function score_pane(pane, me, ref_path, nvim_cwd)
  local score = 0
  if pane.session_id == me.session_id then
    score = score + 10
  end
  if pane.window_id == me.window_id then
    score = score + 100
  end
  if pane.cwd then
    if ref_path and is_within(pane.cwd, ref_path) then
      score = score + 50
    elseif nvim_cwd and (is_within(pane.cwd, nvim_cwd) or is_within(nvim_cwd, pane.cwd)) then
      score = score + 30
    end
  end
  return score
end

---@param pane RexPiPane
---@param me table
---@return string
local function format_pane_label(pane, me)
  local parts = {}
  parts[#parts + 1] = pane.title or "pi"
  if pane.cwd then
    parts[#parts + 1] = vim.fn.fnamemodify(pane.cwd, ":~")
  end
  if pane.window_id == me.window_id then
    parts[#parts + 1] = "[this tab]"
  elseif pane.session_id == me.session_id then
    parts[#parts + 1] = string.format("[tab %d: %s]", pane.window_index, pane.window_label)
  else
    parts[#parts + 1] = string.format("[%s / tab %d]", pane.session_label, pane.window_index)
  end
  if pane.block_id == M._pinned_block_id then
    parts[#parts + 1] = "(pinned)"
  end
  return table.concat(parts, "  ")
end

---@param me table
---@param pane RexPiPane
local function focus_pane(me, pane)
  if pane.window_id and pane.window_id ~= me.window_id then
    rex_exec({ "window", "focus", "-s", pane.session_id, pane.window_id })
  end
  rex_exec({ "block", "focus", "-s", pane.session_id, "-w", pane.window_id, pane.block_id })
end

---@param pane RexPiPane
---@return boolean
local function supports_bracketed_paste(pane)
  local data = rex_json({ "block", "call", "-b", pane.block_id, "modes" })
  if not data or type(data.modes) ~= "table" then
    return true
  end
  for _, m in ipairs(data.modes) do
    if m.name == "bracketed_paste" or m.number == 2004 then
      return m.set == true
    end
  end
  return true
end

---@param me table
---@param pane RexPiPane
---@param text string
local function send_and_focus(me, pane, text)
  local payload = text
  if supports_bracketed_paste(pane) then
    payload = "\27[200~" .. text .. "\27[201~"
  end
  local ok, _, stderr = rex_exec({ "send", "-b", pane.block_id }, payload)
  if not ok then
    vim.notify("rex send failed: " .. vim.trim(stderr), vim.log.levels.ERROR)
    return
  end
  focus_pane(me, pane)
end

---@param opts { force_pick?: boolean, ref_path?: string, nvim_cwd?: string, me?: table, panes?: RexPiPane[] }
---@param cb fun(me: table, pane: RexPiPane)
local function resolve_target(opts, cb)
  local me, panes, err = opts.me, opts.panes, nil
  if not me or not panes then
    me, panes, err = discover_pi_panes()
  end
  if not me then
    vim.notify("Rex Pi: " .. (err or "unavailable"), vim.log.levels.ERROR)
    return
  end
  if #panes == 0 then
    vim.notify("No running Pi pane found in Rex (use <leader>aa to open one)", vim.log.levels.WARN)
    return
  end

  if not opts.force_pick and M._pinned_block_id then
    for _, pane in ipairs(panes) do
      if pane.block_id == M._pinned_block_id then
        cb(me, pane)
        return
      end
    end
    M._pinned_block_id = nil
  end

  table.sort(panes, function(a, b)
    return score_pane(a, me, opts.ref_path, opts.nvim_cwd) > score_pane(b, me, opts.ref_path, opts.nvim_cwd)
  end)

  if not opts.force_pick then
    -- Prefer a unique Pi pane in the same Rex window
    local same_win = vim.tbl_filter(function(p)
      return p.window_id == me.window_id
    end, panes)
    if #same_win == 1 then
      cb(me, same_win[1])
      return
    end
    if #same_win > 1 then
      local matched = vim.tbl_filter(function(p)
        return p.cwd and ((opts.ref_path and is_within(p.cwd, opts.ref_path)) or is_within(p.cwd, opts.nvim_cwd))
      end, same_win)
      if #matched == 1 then
        cb(me, matched[1])
        return
      end
    end

    -- Otherwise, prefer a unique Pi pane in the same session matching cwd/file
    local same_sess_cwd = vim.tbl_filter(function(p)
      return p.session_id == me.session_id
        and p.cwd
        and ((opts.ref_path and is_within(p.cwd, opts.ref_path)) or is_within(p.cwd, opts.nvim_cwd))
    end, panes)
    if #same_sess_cwd == 1 then
      cb(me, same_sess_cwd[1])
      return
    end

    if #panes == 1 then
      cb(me, panes[1])
      return
    end
  end

  vim.ui.select(panes, {
    prompt = "Select Rex Pi pane:",
    format_item = function(pane)
      return format_pane_label(pane, me)
    end,
  }, function(choice)
    if choice then
      M._pinned_block_id = choice.block_id
      cb(me, choice)
    end
  end)
end

---@param abs_path? string
---@param target_cwd? string
---@param nvim_cwd? string
---@return string?
local function format_ref_path(abs_path, target_cwd, nvim_cwd)
  if not abs_path then
    return nil
  end
  if target_cwd and is_within(target_cwd, abs_path) then
    local ok, rel = pcall(vim.fs.relpath, target_cwd, abs_path)
    if ok and rel and rel ~= "" and rel ~= "." then
      return rel
    end
  end
  if not target_cwd and nvim_cwd and is_within(nvim_cwd, abs_path) then
    local ok, rel = pcall(vim.fs.relpath, nvim_cwd, abs_path)
    if ok and rel and rel ~= "" and rel ~= "." then
      return rel
    end
  end
  return abs_path
end

---@param path string
---@param start_line? integer
---@param end_line? integer
---@return string
local function format_location(path, start_line, end_line)
  if not start_line then
    return "@" .. path
  end
  if end_line and end_line ~= start_line then
    return string.format("@%s:L%d-L%d", path, start_line, end_line)
  end
  return string.format("@%s:L%d", path, start_line)
end

---@param lines string[]
---@return string[]
local function dedent_lines(lines)
  local min_indent = nil
  for _, line in ipairs(lines) do
    if line:match("%S") then
      local indent = #(line:match("^(%s*)") or "")
      if not min_indent or indent < min_indent then
        min_indent = indent
      end
    end
  end
  if not min_indent or min_indent == 0 then
    return lines
  end
  local out = {}
  for i, line in ipairs(lines) do
    out[i] = line:sub(min_indent + 1)
  end
  return out
end

---@param lines string[]
---@return string
local function make_fence(lines)
  local max_ticks = 2
  for _, line in ipairs(lines) do
    for ticks in line:gmatch("`+") do
      if #ticks > max_ticks then
        max_ticks = #ticks
      end
    end
  end
  return string.rep("`", max_ticks + 1)
end

---@class RexPiSnapshot
---@field abs_path? string
---@field nvim_cwd? string
---@field filetype string
---@field is_visual boolean
---@field line integer
---@field start_line? integer
---@field end_line? integer
---@field lines? string[]

---@return RexPiSnapshot
local function capture_snapshot()
  local buf = vim.api.nvim_get_current_buf()
  local mode = vim.fn.mode()
  local is_visual = mode == "v" or mode == "V" or mode == "\22"
  local snap = {
    abs_path = norm_path(vim.api.nvim_buf_get_name(buf)),
    nvim_cwd = norm_path(vim.fn.getcwd(0)),
    filetype = vim.bo[buf].filetype or "",
    is_visual = is_visual,
    line = vim.api.nvim_win_get_cursor(0)[1],
  }

  if is_visual then
    local p1 = vim.fn.getpos("v")
    local p2 = vim.fn.getpos(".")
    snap.start_line = math.min(p1[2], p2[2])
    snap.end_line = math.max(p1[2], p2[2])
    snap.lines = vim.fn.getregion(p1, p2, { type = mode })
    local esc = vim.api.nvim_replace_termcodes("<Esc>", true, false, true)
    vim.api.nvim_feedkeys(esc, "nx", false)
  end

  return snap
end

--- Send file reference (normal mode) or location reference (visual mode) and focus Pi.
function M.send_file()
  local snap = capture_snapshot()
  if not snap.abs_path then
    vim.notify("Current buffer has no file path", vim.log.levels.WARN)
    return
  end

  resolve_target({ ref_path = snap.abs_path, nvim_cwd = snap.nvim_cwd }, function(me, pane)
    local path = format_ref_path(snap.abs_path, pane.cwd, snap.nvim_cwd)
    if not path then
      return
    end
    local ref
    if snap.is_visual then
      ref = format_location(path, snap.start_line, snap.end_line)
    else
      ref = format_location(path)
    end
    send_and_focus(me, pane, ref .. " ")
  end)
end

--- Send current line location reference (normal mode) and focus Pi.
function M.send_line()
  local snap = capture_snapshot()
  if not snap.abs_path then
    vim.notify("Current buffer has no file path", vim.log.levels.WARN)
    return
  end

  resolve_target({ ref_path = snap.abs_path, nvim_cwd = snap.nvim_cwd }, function(me, pane)
    local path = format_ref_path(snap.abs_path, pane.cwd, snap.nvim_cwd)
    if not path then
      return
    end
    local ref = format_location(path, snap.line)
    send_and_focus(me, pane, ref .. " ")
  end)
end

--- Send location reference + fenced snippet for the visual selection and focus Pi.
function M.send_selection()
  local snap = capture_snapshot()
  if not snap.is_visual or not snap.lines or #snap.lines == 0 then
    vim.notify("No visual selection to send", vim.log.levels.WARN)
    return
  end

  resolve_target({ ref_path = snap.abs_path, nvim_cwd = snap.nvim_cwd }, function(me, pane)
    local path = format_ref_path(snap.abs_path, pane.cwd, snap.nvim_cwd)
    local lines = dedent_lines(snap.lines)
    local fence = make_fence(lines)
    local lang = snap.filetype ~= "" and snap.filetype or ""

    local parts = {}
    if path then
      parts[#parts + 1] = format_location(path, snap.start_line, snap.end_line)
    end
    parts[#parts + 1] = fence .. lang
    vim.list_extend(parts, lines)
    parts[#parts + 1] = fence

    send_and_focus(me, pane, table.concat(parts, "\n") .. "\n")
  end)
end

--- Focus the target Pi pane, or open a new Rex split running `pi --continue` if none matches.
function M.focus_or_open()
  local nvim_cwd = norm_path(vim.fn.getcwd(0))
  local buf_path = norm_path(vim.api.nvim_buf_get_name(0))
  local me, panes, err = discover_pi_panes()
  if not me then
    vim.notify("Rex Pi: " .. (err or "unavailable"), vim.log.levels.ERROR)
    return
  end

  local has_relevant = false
  for _, pane in ipairs(panes) do
    if
      pane.block_id == M._pinned_block_id
      or pane.window_id == me.window_id
      or (pane.cwd and ((buf_path and is_within(pane.cwd, buf_path)) or is_within(pane.cwd, nvim_cwd)))
    then
      has_relevant = true
      break
    end
  end

  if not has_relevant then
    local args = { "split", "--split=right", "--label=pi" }
    if nvim_cwd then
      vim.list_extend(args, { "-c", nvim_cwd })
    end
    vim.list_extend(args, { "--", "pi", "--continue" })
    local ok, _, stderr = rex_exec(args)
    if not ok then
      vim.notify("Failed to open Pi split: " .. vim.trim(stderr), vim.log.levels.ERROR)
    end
    return
  end

  resolve_target({ ref_path = buf_path, nvim_cwd = nvim_cwd, me = me, panes = panes }, function(m, pane)
    focus_pane(m, pane)
  end)
end

--- Pick and pin which Rex Pi pane Neovim targets.
function M.select_target()
  local nvim_cwd = norm_path(vim.fn.getcwd(0))
  local buf_path = norm_path(vim.api.nvim_buf_get_name(0))
  resolve_target({ force_pick = true, ref_path = buf_path, nvim_cwd = nvim_cwd }, function(me, pane)
    vim.notify("Targeted Rex Pi pane: " .. format_pane_label(pane, me), vim.log.levels.INFO)
  end)
end

return M
