-- ┌────────────┐
-- │ Formatting │
-- └────────────┘
-- This module formats the lines that differ from the 'mini.diff' reference.
-- These are the same hunks that the gutter marks.
-- 'lua/config/toolchain.lua' selects the formatter. `on_save()` selects the buffers to format on save.

local M = {}

-- NOTE: The end column must be a real column of an existing line.
-- `math.huge` is not an integer, so 'conform.nvim' silently formats nothing.
-- An empty range also formats nothing silently.
-- The code therefore skips a line that no longer exists.
local format_range = function(from, to)
  local last = vim.api.nvim_buf_get_lines(0, to - 1, to, false)[1]
  if last == nil then
    vim.notify(
      'Skipped a hunk: the buffer changed while formatting',
      vim.log.levels.WARN
    )
    return nil, false
  end
  local err, did_edit = require('conform').format({
    range = { start = { from, 0 }, ['end'] = { to, #last } },
  })
  return err, did_edit
end

-- A CLI formatter or the LSP fallback must exist.
-- The function warns once if neither exists (`:h conform.list_formatters_to_run()`).
local has_formatter = function(conform)
  local formatters, lsp = conform.list_formatters_to_run(0)
  if #formatters > 0 or lsp then return true end
  local ft = vim.bo.filetype == '' and '<no filetype>' or vim.bo.filetype
  vim.notify(
    'No formatter for ' .. ft .. ', and no language server to format',
    vim.log.levels.WARN
  )
  return false
end

local conform_or_notify = function()
  local ok, conform = pcall(require, 'conform')
  if ok then return conform end
  vim.notify("'conform.nvim' is not loaded yet", vim.log.levels.ERROR)
  return nil
end

--- Add the last empty line of a note of an Obsidian vault after Prettier removes it.
--- `did_edit` joins the line with the format in one undo step; without it, the line stays apart from the last edit.
-- NOTE: A 'conform.nvim' formatter can not add it: `vim.lsp.util.apply_text_edits()` removes a new empty last line.
M.blank_last_line = function(buf, did_edit)
  if vim.bo[buf].filetype ~= 'markdown' or not vim.fs.root(buf, '.obsidian') then
    return
  end
  if vim.api.nvim_buf_get_lines(buf, -2, -1, false)[1] == '' then return end
  if did_edit then pcall(vim.cmd.undojoin) end
  vim.api.nvim_buf_set_lines(buf, -1, -1, false, { '' })
end

M.buffer = function()
  local conform = conform_or_notify()
  if not conform then return end
  local buf = vim.api.nvim_get_current_buf()
  conform.format({}, function(_, did_edit) M.blank_last_line(buf, did_edit) end)
end

--- Format changed lines from bottom to top because formatting shifts line numbers below.
M.changed = function()
  local conform = conform_or_notify()
  if not conform then return end
  if not has_formatter(conform) then return end

  -- Without reference text, nothing is "unchanged", so format the whole buffer.
  -- Outside a repository, 'mini.diff' does not attach. Untracked files have data but no reference
  -- text or hunks.
  -- NOTE: Reference text arrives asynchronously, about 130 ms after opening the file, as measured.
  -- Wait to avoid formatting a whole tracked file.
  local data = MiniDiff.get_buf_data(0)
  if data ~= nil and data.ref_text == nil then
    local has_ref = function() return (MiniDiff.get_buf_data(0) or {}).ref_text end
    vim.wait(500, function() return has_ref() ~= nil end, 10)
    data = MiniDiff.get_buf_data(0)
  end
  if data == nil or data.ref_text == nil then
    vim.notify(
      'No diff reference here: formatted the whole buffer',
      vim.log.levels.WARN
    )
    return M.buffer()
  end

  local ranges = {}
  for _, hunk in ipairs(data.hunks) do
    -- A "delete" hunk has no buffer lines to format.
    if hunk.buf_count > 0 then
      table.insert(ranges, { hunk.buf_start, hunk.buf_start + hunk.buf_count - 1 })
    end
  end
  if #ranges == 0 then return vim.notify('No changed lines to format') end

  table.sort(ranges, function(a, b) return a[1] > b[1] end)
  local formatted, failed = 0, 0
  for _, range in ipairs(ranges) do
    local err, did_edit = format_range(range[1], range[2])
    if err ~= nil then
      failed = failed + 1
    elseif did_edit then
      formatted = formatted + 1
    end
  end
  local msg = ('Formatted %d of %d changed hunk(s)'):format(formatted, #ranges)
  if failed > 0 then
    vim.notify(msg .. (', %d failed'):format(failed), vim.log.levels.ERROR)
  else
    vim.notify(msg)
  end
end

--- Format a Visual selection.
-- HACK: `conform.format()` uses `#line - 1` with an end-exclusive `#line` for the selection end
-- column.
-- Through a `<Cmd>` mapping, it edits nothing, and the `'<`/`'>` marks are stale.
-- Read the live selection with `getpos('v')` and `getpos('.')`.
-- Format its line span with `format_range()`
-- (conform.nvim 016802d, locked 2026-11-01, not retested).
M.selection = function()
  local conform = conform_or_notify()
  if not conform then return end
  if not has_formatter(conform) then return end
  local from, to = vim.fn.getpos('v')[2], vim.fn.getpos('.')[2]
  if from > to then
    from, to = to, from
  end
  format_range(from, to)
end

-- Return whether `buf` is in the templates folder that the `obsidian` contract of its vault declares.
-- NOTE: Windows paths ignore case, so the comparison is in lower case.
local in_templates = function(buf)
  local name = vim.fs.normalize(vim.api.nvim_buf_get_name(buf))
  local spec, root = require('config.project').contract_at('obsidian', name)
  local folder = spec and spec.templates and spec.templates.folder
  if type(folder) ~= 'string' then return false end
  local fold = vim.fn.has('win32') == 1 and string.lower or function(s) return s end
  return vim.fs.relpath(fold(vim.fs.joinpath(root, folder)), fold(name)) ~= nil
end

--- Return the 'conform.nvim' options to format `buf` on save and the callback that conform runs after the format,
--- or `nil` to skip it.
-- `vim.g.format_on_save` is the main switch ('plugin/10_options.lua'). If it is not `true`, nothing formats on save.
-- Otherwise, the first setting that is not `nil` decides, in this order:
-- 1. `vim.b[buf].format_on_save`, for one buffer (an ftplugin, an autocmd, or `:let b:format_on_save = v:false`).
-- 2. The `format_on_save` contract of the project that contains the file ('lua/config/project.lua').
-- 3. A Markdown note inside an Obsidian vault (a parent directory has '.obsidian/'): `true`, but `false` in the
--    templates folder of the vault `obsidian` contract ('lua/config/project.lua').
-- 4. `format_on_save = true` of the language in 'lua/config/toolchain.lua', for each filetype of its `formatters`.
-- Otherwise the buffer does not format on save.
M.on_save = function(buf)
  if vim.g.format_on_save ~= true then return end
  local enabled = vim.b[buf].format_on_save
  local ft = vim.bo[buf].filetype
  if enabled == nil then
    local spec = require('config.project').contract_at(
      'format_on_save',
      vim.api.nvim_buf_get_name(buf)
    )
    if type(spec) == 'function' then
      enabled = spec(buf)
    elseif spec and vim.list_contains(spec, ft) then
      enabled = true
    end
  end
  -- NOTE: Only notes: obsidian.nvim attaches only to Markdown, and '.base' files have no formatter.
  -- A template is not a note: the formatter breaks its `{{…}}` placeholders.
  if enabled == nil and ft == 'markdown' and vim.fs.root(buf, '.obsidian') then
    enabled = not in_templates(buf)
  end
  if enabled == nil then
    enabled = require('config.toolchain').format_on_save()[ft]
  end
  if enabled then
    return {}, function(_, did_edit) M.blank_last_line(buf, did_edit) end
  end
end

return M
