-- ┌────────────────────────────────┐
-- │ Picker item shows and mappings │
-- └────────────────────────────────┘
-- 'plugin/30_mini.lua' sets `show` as 'mini.pick' `source.show` (`:h MiniPick-source.show`)
-- and `mappings` as its `mappings` (`:h MiniPick-actions`).

local M = {}

local shorten_path = function(path)
  local head, tail = path:match('^(.*[/\\])([^/\\]+[/\\][^/\\]+[/\\][^/\\]+)$')
  if head == nil then return path end
  return vim.fn.pathshorten(head .. 'x'):sub(1, -2) .. tail
end
local shorten = function(s) return (s:gsub('^[^%z]+', shorten_path, 1)) end

M.show = function(buf_id, items, query)
  local has_path = false
  -- NOTE: Keep the real `path` beside the shortened `text` because the icon needs it.
  local short = vim.tbl_map(function(item)
    local text = type(item) == 'table' and item.text or item
    if type(text) ~= 'string' then return item end
    has_path = has_path or text:find('[/\\]') ~= nil
    local path = type(item) == 'table' and item.path or text:match('^[^%z]+')
    return { text = shorten(text), path = path }
  end, items)
  MiniPick.default_show(buf_id, short, query, { show_icons = has_path })
end

-- NOTE: A custom action gets no picker, so it feeds the keys of built-in actions.
local feed = function(keys) vim.api.nvim_feedkeys(vim.keycode(keys), 'ni', false) end

-- Insert mode keys in the prompt; `<C-h>` was `scroll_left`.
M.mappings = {
  scroll_left = '<M-h>',
  backspace = { char = '<C-h>', func = function() feed('<BS>') end },
  caret_home = {
    char = '<Home>',
    func = function() feed(('<Left>'):rep(MiniPick.get_picker_state().caret - 1)) end,
  },
  caret_end = {
    char = '<End>',
    func = function()
      local caret = MiniPick.get_picker_state().caret
      feed(('<Right>'):rep(#MiniPick.get_picker_query() - caret + 1))
    end,
  },
}

return M
