-- ┌──────────────────────┐
-- │ FIXME/HACK/TODO/NOTE │
-- └──────────────────────┘
-- This module defines the four marker words and their case variants once.
-- The 'mini.hipatterns' highlighters in 'plugin/30_mini.lua' come from `highlighter()`.
-- `setup()` creates the commands for `<Leader>ft` and `<Leader>fT`. `toggle()` is `\m`.

local M = {}

M.words = {
  fixme = { 'FIXME', 'Fixme', 'fixme' },
  hack = { 'HACK', 'Hack', 'hack' },
  todo = { 'TODO', 'Todo', 'todo' },
  note = { 'NOTE', 'Note', 'note' },
}

local order = { 'fixme', 'hack', 'todo', 'note' }
local label =
  table.concat(vim.tbl_map(function(k) return M.words[k][1] end, order), '/')

local variants = {}
for _, key in ipairs(order) do
  vim.list_extend(variants, M.words[key])
end

-- A marker is the first word of its line, after comment leaders, bullets and spaces.
-- The same word inside a sentence is prose, not a marker.
local pattern = function(word) return '^[%p%s]*()' .. vim.pesc(word) .. '()%f[%W]' end

-- Returns the column of the marker of `line`, or `nil` when the line has none.
local marker_col = function(line)
  for _, word in ipairs(variants) do
    local _, _, col = line:find(pattern(word))
    if col ~= nil then return col end
  end
end

-- Highlighting is on by default and off in an Obsidian vault.
-- `b:markers_hl` holds the state of one buffer: the default is stored on the first check, because
-- the check searches the file system.
local enabled = function(buf)
  if vim.b[buf].markers_hl == nil then
    vim.b[buf].markers_hl = not require('config.obsidian').in_vault(buf)
  end
  return vim.b[buf].markers_hl
end

-- A `group` function that returns `nil` skips the match (`:h MiniHipatterns-examples`).
-- Only the markers follow the toggle: the other highlighters of the buffer stay active.
M.highlighter = function(words, group)
  return {
    pattern = vim.tbl_map(pattern, words),
    group = function(buf) return enabled(buf) and group or nil end,
  }
end

M.toggle = function()
  local buf = vim.api.nvim_get_current_buf()
  vim.b[buf].markers_hl = not enabled(buf)
  MiniHipatterns.update(buf)
  vim.notify('Marker highlighting ' .. (vim.b[buf].markers_hl and 'on' or 'off'))
end

-- This function does not use `MiniHipatterns.get_matches()`.
-- That function reads extmarks that a debounced timer sets, so its results can be stale or empty
-- right after a buffer change.
-- A synchronous scan of the same words returns an immediate result.
-- Unlike the picker, a location list persists and supports navigation with `]q`/`[q`.
local buffer_markers = function()
  local bufnr = vim.api.nvim_get_current_buf()
  local items = {}
  for lnum, line in ipairs(vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)) do
    local col = marker_col(line)
    if col ~= nil then
      table.insert(
        items,
        { bufnr = bufnr, lnum = lnum, col = col, text = vim.trim(line) }
      )
    end
  end
  if #items == 0 then
    return vim.notify(
      'No ' .. label .. ' markers in this buffer',
      vim.log.levels.INFO
    )
  end
  vim.fn.setloclist(0, {}, ' ', { items = items, title = 'Hipatterns (buffer)' })
  vim.cmd('lopen')
end

-- NOTE: Call `rg` directly through `vim.system()`.
-- Shell quoting of the `\b(...)` alternation caused "Can't open errorfile".
-- 'grepformat' parses its `--vimgrep` output as `:grep` does.
local project_markers = function()
  if vim.fn.executable('rg') == 0 then
    return vim.notify(
      '`rg` not found on PATH: required for :HipatternsGrep',
      vim.log.levels.ERROR
    )
  end
  local regex = '^[[:punct:][:space:]]*(' .. table.concat(variants, '|') .. ')\\b'
  vim.system(
    { 'rg', '--vimgrep', '-uu', regex },
    { text = true, cwd = vim.fn.getcwd() },
    function(out)
      vim.schedule(function()
        local lines = vim.split(out.stdout or '', '\n', { trimempty = true })
        local items =
          vim.fn.getqflist({ lines = lines, efm = vim.o.grepformat }).items
        -- `rg` reports the column where the match starts, which is the comment leader.
        for _, item in ipairs(items) do
          item.col = marker_col(item.text)
        end
        vim.fn.setqflist({}, ' ', { items = items, title = 'Hipatterns (project)' })
        if #items > 0 then
          vim.cmd('copen')
        else
          vim.notify(
            'No ' .. label .. ' markers found in the project',
            vim.log.levels.INFO
          )
        end
      end)
    end
  )
end

M.setup = function()
  vim.api.nvim_create_user_command('HipatternsLoc', buffer_markers, {
    desc = 'FIXME/HACK/TODO/NOTE markers of the current buffer, in the location list',
  })
  vim.api.nvim_create_user_command('HipatternsGrep', project_markers, {
    desc = 'FIXME/HACK/TODO/NOTE markers of the whole project, in the quickfix list',
  })
end

return M
