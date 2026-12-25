-- ┌─────────┐
-- │ Starter │
-- └─────────┘
-- This module picks the 'mini.starter' menu. It takes the first context menu in `menus`.
-- It applies the project's `start` contract over that menu.
-- It uses the default screen if neither a context menu nor a project contract exists.

local M = {}

-- Each module exposes `starter_config()`, which returns a `MiniStarter.config` table or `nil` when
-- its context does not apply.
local menus = { 'config.obsidian' }

local function context_menu()
  for _, name in ipairs(menus) do
    local ok, config = pcall(function() return require(name).starter_config() end)
    if ok and config then return config end
    -- A broken condition must not leave Neovim without a start screen.
    if not ok then
      vim.notify(('Starter menu %s: %s'):format(name, config), vim.log.levels.WARN)
    end
  end
end

-- <Tab> runs the `alt_action` of the item under the cursor, if it has one.
-- NOTE: 'mini.starter' keeps the cursor on the current item, and its content units keep each item table.
vim.api.nvim_create_autocmd('User', {
  pattern = 'MiniStarterOpened',
  desc = 'Map <Tab> to the alt_action of the current starter item',
  callback = function()
    vim.keymap.set('n', '<Tab>', function()
      for _, unit in ipairs(MiniStarter.get_content()[vim.fn.line('.')] or {}) do
        local action = unit.type == 'item' and unit.item.alt_action
        if type(action) == 'function' then return action() end
        if action then return vim.cmd(action) end
      end
    end, { buffer = true, nowait = true, desc = 'Alternative action of the item' })
  end,
})

local function is_item(x) return type(x) == 'table' and x.name ~= nil end

-- Project items replace base items with the same section and name.
-- Insert other items before the first entry that is not a plain item.
-- Thus, `mini.starter` section functions, such as recent files and builtin actions, stay last.
-- NOTE: Add both duplicate project items if the base has no matching section and name.
-- The user owns the project file and can see and fix these duplicates.
local function merge_items(base_items, project_items)
  local items, index = {}, {}
  for i, item in ipairs(base_items) do
    items[i] = item
    if is_item(item) and item.section then
      index[item.section .. '\0' .. item.name] = i
    end
  end
  local added = {}
  for _, item in ipairs(project_items) do
    local at = index[item.section .. '\0' .. item.name]
    if at then
      items[at] = item
    else
      table.insert(added, item)
    end
  end
  local tail = #items + 1
  for i, item in ipairs(items) do
    if not is_item(item) then
      tail = i
      break
    end
  end
  for i, item in ipairs(added) do
    table.insert(items, tail + i - 1, item)
  end
  return items
end

-- This function applies the project's `start` contract from 'lua/config/project.lua' to `base`,
-- the context menu or `nil`. `root` selects the project; `nil` selects the nearest at startup.
-- With `merge` and a base, it uses the project header and footer if present and merges the items.
-- Otherwise (`substitute`, or `merge` without a base), it returns the project menu followed by the
-- builtin actions of 'mini.starter'.
-- The project owns the menu.
-- `merge` can have no base because the default screen is never a base.
local function project_menu(base, root)
  local start
  start, root = require('config.project').contract('start', root)
  if not start then return base end
  if start.strategy == 'merge' and base then
    return vim.tbl_extend('force', base, {
      header = start.header or base.header,
      footer = start.footer or base.footer,
      items = merge_items(base.items, start.items),
    })
  end
  return {
    header = start.header
      or (
        'Project: '
        .. vim.fs.basename(root)
        .. '\n'
        .. vim.fn.fnamemodify(root, ':~')
      ),
    footer = start.footer,
    -- Copy the cached contract value. The builtin actions come last, as on the default screen.
    items = vim.list_extend(
      vim.list_extend({}, start.items),
      { require('mini.starter').sections.builtin_actions() }
    ),
  }
end

--- Return the argument for `MiniStarter.setup()`.
--- Outside a vault and a project it is the default screen plus recent vaults.
---@param root? string project whose `start` contract applies, default the startup one
function M.config(root)
  local base = context_menu()
  local ok, config = pcall(project_menu, base, root)
  if not ok then
    -- A broken project must not leave Neovim without a start screen.
    vim.notify(('Starter menu project: %s'):format(config), vim.log.levels.WARN)
    config = base
  end
  if config then return config end
  local sections = require('mini.starter').sections
  return {
    items = {
      require('config.obsidian').recent_vaults(3),
      sections.recent_files(5, false, false),
      sections.builtin_actions(),
    },
  }
end

return M
