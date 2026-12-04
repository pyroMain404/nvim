-- ┌───────────────────┐
-- │ Picker item shows │
-- └───────────────────┘
-- 'plugin/30_mini.lua' sets this module as 'mini.pick' `source.show` (`:h MiniPick-source.show`).

local M = {}

local shorten_path = function(path)
  local head, tail = path:match('^(.*[/\\])([^/\\]+[/\\][^/\\]+[/\\][^/\\]+)$')
  if head == nil then return path end
  return vim.fn.pathshorten(head .. 'x'):sub(1, -2) .. tail
end
local shorten = function(s) return (s:gsub('^[^%z]+', shorten_path, 1)) end

-- 'mini.extra' gives an LSP symbol `path│lnum│col│ symbol`, which a long path hides.
-- Show the symbol first. A jar class has a `jdt://` URI, so show its jar.
local symbol_item = function(item)
  local symbol = item.text:sub(item.text_start_col + 1)
  local path, where = item.path, nil
  if path:find('^jdt://') then
    path = path:gsub('[?#].*', '')
    where = vim.uri_decode(path:match('^jdt://contents/([^/]+)') or path)
  else
    where = shorten_path(vim.fn.fnamemodify(path, ':.')) .. ':' .. (item.lnum or 1)
  end
  return { text = symbol .. ' │ ' .. where, path = path }
end

M.show = function(buf_id, items, query)
  local has_path = false
  -- NOTE: Keep the real `path` beside the shortened `text` because the icon needs it.
  local short = vim.tbl_map(function(item)
    local text = type(item) == 'table' and item.text or item
    if type(text) ~= 'string' then return item end
    if item.kind and item.text_start_col and item.path then
      has_path = true
      return symbol_item(item)
    end
    has_path = has_path or text:find('[/\\]') ~= nil
    local path = type(item) == 'table' and item.path or text:match('^[^%z]+')
    return { text = shorten(text), path = path }
  end, items)
  MiniPick.default_show(buf_id, short, query, { show_icons = has_path })
end

return M
