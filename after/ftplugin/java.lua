-- ┌────────────────┐
-- │ Java behaviour │
-- └────────────────┘
--
-- This file sets indentation and supports `:make` and `:Run` (`:h ft-java-plugin`).

vim.bo.shiftwidth = 4
vim.bo.softtabstop = 4

local ft = require('config.ft')

ft.ts_fold()

-- Toggles for the jdtls settings in 'after/lsp/jdtls.lua', beside the 'mini.basics' toggles.
ft.lsp_toggle('jdtls', '\\R', 'reference lenses', {
  { 'java.referencesCodeLens.enabled', true, false },
})
ft.lsp_toggle('jdtls', '\\A', 'completion tuning', {
  { 'java.completion.guessMethodArguments', 'insertBestGuessedArguments', 'off' },
  { 'java.completion.matchCase', 'firstLetter', 'off' },
})

-- NOTE: A Surefire failure entry contains the first stack frame, inside JUnit (Neovim 0.12.4).
-- The test frame is a few entries below.
--
-- TODO: Add 'compiler/gradle.lua'.
-- Without a `pom.xml`, this file uses `compiler javac` for a Gradle project.
-- The quickfix list then stays empty, like a green build.
-- First, make `gradlew.bat compileJava` fail on purpose.
-- Then, read the raw output, probably with `--console=plain`.
local found = vim.fs.find('pom.xml', {
  upward = true,
  path = vim.fs.dirname(vim.api.nvim_buf_get_name(0)),
})[1]

if found then
  ft.maven(found)

  -- 'automatic' build updates can rewrite the '.classpath' while a checkout removes files.
  -- This command makes jdtls read the nearest 'pom.xml' again (`java/projectConfigurationUpdate`).
  vim.api.nvim_buf_create_user_command(0, 'JdtlsUpdateProject', function()
    local client = vim.lsp.get_clients({ bufnr = 0, name = 'jdtls' })[1]
    if client == nil then
      return vim.notify('jdtls is not attached to this buffer', vim.log.levels.WARN)
    end
    client:notify(
      'java/projectConfigurationUpdate',
      { uri = vim.uri_from_fname(found) }
    )
    vim.notify('jdtls: updating ' .. vim.fn.fnamemodify(found, ':~:.'))
  end, { desc = 'Update the jdtls project from its pom.xml' })
  ft.undo('silent! delcommand JdtlsUpdateProject')
else
  ft.build('javac')
  require('config.run').command(
    function(args)
      return vim.list_extend({ 'java', vim.api.nvim_buf_get_name(0) }, args)
    end
  )
end

ft.undo('setlocal shiftwidth< softtabstop<')
