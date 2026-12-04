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

-- HACK: The live scope of 'mini.extra' sends `workspace/symbol` on every keystroke
-- and has no debounce option, so this picker waits 300 ms without typing.
-- Delete it when nvim-mini/mini.nvim#2611 lands
-- (mini.nvim 24cf4ad, locked 2026-11-25, not retested).
M.workspace_symbols = function()
  local timer = vim.uv.new_timer()
  vim.api.nvim_create_autocmd('User', {
    pattern = 'MiniPickStop',
    once = true,
    callback = function()
      timer:stop()
      timer:close()
    end,
  })

  local on_list = function(data)
    if not MiniPick.is_picker_active() then return end
    local items = vim.tbl_map(function(item)
      local text = item.text or ''
      local path = item.filename
      item.path = path
      item.text = ('%s│%s│%s│ %s'):format(
        vim.fn.fnamemodify(path, ':p:.'),
        item.lnum or 1,
        item.col or 1,
        text
      )
      item.text_start_col = item.text:len() - text:len()
      return item
    end, data.items)
    MiniPick.set_picker_items(items, { do_match = false })
  end

  local match = function(_, _, query)
    timer:stop()
    if #query == 0 then
      return MiniPick.set_picker_items({}, { do_match = false })
    end
    timer:start(
      300,
      0,
      vim.schedule_wrap(function()
        if not MiniPick.is_picker_active() then return end
        local buf_id =
          vim.api.nvim_win_get_buf(MiniPick.get_picker_state().windows.target)
        vim.api.nvim_buf_call(
          buf_id,
          function()
            vim.lsp.buf.workspace_symbol(table.concat(query), { on_list = on_list })
          end
        )
      end)
    )
  end

  MiniPick.start({
    source = {
      name = 'LSP (workspace_symbol_live)',
      items = {},
      show = M.show,
      match = match,
    },
  })
end

return M
