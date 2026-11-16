-- ┌────────────────┐
-- │ Rust behaviour │
-- └────────────────┘
--
-- This file adds a `'` mapping that does not break lifetimes, and `:Run`, to '$VIMRUNTIME/ftplugin/rust.vim'.

-- 'mini.pairs' pairs `'`, and this pairing is wrong for lifetimes.
-- This mapping inserts the key as itself, so pairing stops in this buffer (`:h MiniPairs.unmap_buf()`).
vim.keymap.set('i', "'", "'", { buf = 0, desc = 'Insert a plain quote' })

-- `:Run` follows 'lua/config/run.lua'; cargo reports an error if it cannot select a binary.
-- Without a 'Cargo.toml' above the file, `:Run` compiles it with `rustc` and runs it.
-- It uses edition 2024, which `cargo new` writes.
local root = vim.fs.root(0, 'Cargo.toml')
local run = require('config.run')

run.command(function(args)
  if root == nil then return run.compiled({ 'rustc', '--edition', '2024' }, args) end
  return vim.list_extend({ 'cargo', 'run' }, args), nil, root
end)

if root == nil then
  vim.notify_once(
    'No Cargo.toml found above this file. Cargo and Clippy checks require a Cargo project. '
      .. 'Run `cargo init` in the intended project directory.',
    vim.log.levels.WARN
  )
end

require('config.ft').undo("silent! iunmap <buffer> '")
