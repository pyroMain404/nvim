-- ┌─────────────┐
-- │  obsidian   │
-- └─────────────┘
-- This module sets up obsidian.nvim lazily for multiple vaults and provides the vault start menu.

local M = {}

-- A vault is the nearest ancestor directory named '.obsidian'.
-- NOTE: `MiniMisc.find_root()` cannot match directories and shares its cache with
-- `setup_auto_root()`.
-- Call `vim.fs.find()` directly.
local find_root = function(dir)
  local marker = vim.fs.find(
    { '.obsidian' },
    { path = dir, upward = true, type = 'directory' }
  )[1]
  return marker and vim.fs.dirname(marker) or nil
end

local find_vault_root = function(buf_id)
  local path = vim.api.nvim_buf_get_name(buf_id)
  return path ~= '' and find_root(vim.fs.dirname(path)) or nil
end

-- Return the `obsidian` contract of the vault '.nvim.lua' ('lua/config/project.lua').
-- Call this after `vim.pack.add()`: the plugin validator is in obsidian.nvim.
local vault_overrides = function(root)
  local project = require('config.project')
  project.source(root)
  local overrides = project.contract('obsidian', root)
  if not overrides then return nil end
  -- The plugin raises an error for invalid `overrides`. Report the problems and use no overrides.
  local errors = require('obsidian.config').validate(overrides, true)
  if #errors == 0 then return overrides end
  vim.notify(
    root
      .. '/.nvim.lua: "obsidian" is not valid, it is ignored:\n'
      .. table.concat(errors, '\n'),
    vim.log.levels.WARN
  )
end

-- HACK: obsidian.nvim b19c440 offers no `[[` completion in the frontmatter, where Obsidian
-- completes links in properties (`direttori: "[[...]]"`). The wrapper checks the same regions
-- without the frontmatter (`INLINE_EXCLUSIONS`). Delete this when the plugin completes links in
-- properties (obsidian.nvim b19c440, locked 2026-12-16, not retested).
local patch_frontmatter_links = function()
  local util = require('obsidian.completion.util')
  local Document = require('obsidian.parse.document')
  local trigger_is_excluded, body =
    util.trigger_is_excluded, Document.BODY_EXCLUSIONS
  util.trigger_is_excluded = function(...)
    Document.BODY_EXCLUSIONS = Document.INLINE_EXCLUSIONS
    local ok, excluded = pcall(trigger_is_excluded, ...)
    Document.BODY_EXCLUSIONS = body
    if not ok then error(excluded, 0) end
    return excluded
  end
end

-- HACK: obsidian.nvim 979ee64 shows only `entry.text` when it exists.
-- For ambiguous links, `text` contains the first line of each note, so all picker rows show the
-- frontmatter `---`.
-- The code shows the path.
-- For entries at the start of a file, it also shows the first nonempty line after the frontmatter.
-- Delete this when `make_display()` shows the path itself (obsidian.nvim 979ee64,
-- locked 2026-11-25, not retested).
local patch_make_display = function()
  local first_body_line = function(path)
    local ok, lines = pcall(vim.fn.readfile, path, '', 200)
    if not ok then return nil end
    local from = 1
    if lines[1] == '---' then
      from = vim.fn.index(lines, '---', 1) + 2
      if from < 3 then return nil end
    end
    return vim
      .iter(lines)
      :skip(from - 1)
      :find(function(line) return line:find('%S') end)
  end
  local picker_util = require('obsidian.picker.util')
  local make_display = picker_util.make_display
  picker_util.make_display = function(entry)
    if type(entry) ~= 'table' or not entry.filename or not entry.text then
      return make_display(entry)
    end
    local shown = vim.deepcopy(entry)
    shown.text = nil
    if entry.lnum == 1 then
      shown.lnum, shown.col = nil, nil
      entry = { text = first_body_line(entry.filename) or entry.text }
    end
    return make_display(shown) .. '  ' .. entry.text
  end
end

-- Draw the GFM pipe table `rows` (header, delimiter, body) as a grid like
-- 'render-markdown.nvim' with `pipe_table.grid`.
-- shortcut: an escaped `\|` or a `|` in a code span splits a cell; parse cells if notes use them.
local table_grid = function(rows)
  local split = function(line)
    local cells =
      vim.split(vim.trim(line):gsub('^|', ''):gsub('|$', ''), '|', { plain = true })
    return vim.tbl_map(vim.trim, cells)
  end
  local head = split(rows[1])
  local align = vim.tbl_map(
    function(cell)
      return cell:find(':$') and (cell:find('^:') and 'center' or 'right') or 'left'
    end,
    split(rows[2])
  )
  local body = vim.tbl_map(split, vim.list_slice(rows, 3))
  local widths = {}
  for c, cell in ipairs(head) do
    widths[c] = vim.fn.strdisplaywidth(cell)
    for _, cells in ipairs(body) do
      widths[c] = math.max(widths[c], vim.fn.strdisplaywidth(cells[c] or ''))
    end
  end
  local rule = function(left, mid, right)
    local parts = vim.tbl_map(function(w) return ('─'):rep(w + 2) end, widths)
    return { { left .. table.concat(parts, mid) .. right, 'RenderMarkdownTableRow' } }
  end
  -- Table groups color borders only; cell text uses the groups of the Markdown highlight query.
  local row = function(cells, border, text_hl)
    local chunks = { { '│', border } }
    for c, w in ipairs(widths) do
      local text = cells[c] or ''
      local gap = w - vim.fn.strdisplaywidth(text)
      local pad = align[c] == 'right' and gap
        or align[c] == 'center' and math.floor(gap / 2)
        or 0
      chunks[#chunks + 1] =
        { (' '):rep(pad + 1) .. text .. (' '):rep(gap - pad + 1), text_hl }
      chunks[#chunks + 1] = { '│', border }
    end
    return chunks
  end
  local out = {
    rule('┌', '┬', '┐'),
    row(head, 'RenderMarkdownTableHead', '@markup.heading'),
    rule('├', '┼', '┤'),
  }
  for i, cells in ipairs(body) do
    if i > 1 then out[#out + 1] = rule('├', '┼', '┤') end
    out[#out + 1] = row(cells, 'RenderMarkdownTableRow', 'Normal')
  end
  out[#out + 1] = rule('└', '┴', '┘')
  return out
end

-- The 0-based index of the view named `view` in the '.base' text `yaml`, else 0.
local base_view_index = function(yaml, view)
  local config = require('bases.engine.base_parser').parse_string(yaml)
  for i, v in ipairs(config and config.views or {}) do
    if v.name == view then return i - 1 end
  end
  return 0
end

-- HACK: obsidian.nvim b19c440 draws note embeds as raw Markdown `virt_lines` on every note.
-- 'render-markdown.nvim' never renders virtual lines, so tables and headings stay raw.
-- Embeds hide in source and show headings in heading colors and tables as grids. An embedded
-- heading covers its link line instead of opening the virtual lines.
-- Delete this when the plugin offers an embed render option (obsidian.nvim b19c440,
-- locked 2026-12-16, not retested).
local patch_embed = function()
  local embed = require('obsidian.embed')
  local ns = vim.api.nvim_create_namespace('obsidian-nvim-embeds')
  local title_ns = vim.api.nvim_create_namespace('config.obsidian.embed_title')
  -- A line that holds only `![[note#heading]]`.
  local embed_line = '^%s*!%[%[[^%]]-#[^%^%]][^%]]*%]%]%s*$'
  -- Per buffer, the chunks of each title extmark id: a heading, or the first line of a table.
  local titles = {}

  -- Live shows the source of the cursor line, like the 'render-markdown.nvim' anti-conceal.
  -- shortcut: Neovim counts concealed text when it wraps, so a link longer than the window keeps
  -- an empty wrapped row, and the title lands there if the `#` lies past the window width.
  local draw_titles = function(buf)
    local cursor = vim.b[buf].markdown_om == 'live'
      and buf == vim.api.nvim_get_current_buf()
      and vim.fn.line('.') - 1
    for id, chunks in pairs(titles[buf] or {}) do
      local pos =
        vim.api.nvim_buf_get_extmark_by_id(buf, title_ns, id, { details = true })
      if pos[1] and not pos[3].invalid then
        -- Edits move the extmark with the text: show the title only while the line is the link.
        local line = vim.api.nvim_buf_get_lines(buf, pos[1], pos[1] + 1, false)[1]
        local show = pos[1] ~= cursor and line:find(embed_line)
        vim.api.nvim_buf_set_extmark(buf, title_ns, pos[1], pos[2], {
          id = id,
          end_row = pos[3].end_row,
          end_col = pos[3].end_col,
          invalidate = true,
          conceal = show and '' or nil,
          virt_text = show and vim.list_extend(
            vim.list_slice(chunks),
            { { (' '):rep(vim.o.columns) } }
          ) or nil,
          virt_text_win_col = show and 0 or nil,
          hl_mode = 'combine',
          -- 'mini.hipatterns' recreates its `§` with the default 4096, and at equal priority the
          -- newest extmark draws on top.
          priority = 4097,
        })
      end
    end
  end

  -- obsidian.nvim draws only Markdown embeds, and the inline embeds of 'bases.nvim' ignore the
  -- view and the embedding note. This draws `![[x.base#view]]` for the note, as Obsidian does.
  -- The first table line covers the link line, as an embedded heading does.
  local base_ns = vim.api.nvim_create_namespace('bases_inline') -- the one of 'bases.inline.render'
  local base_line = '^%s*!%[%[([^%]#|]+%.base)#?([^%]|]*)%]%]%s*$'
  -- Per buffer, the number of the latest draw: the result of an older query is dropped.
  local base_draws = {}
  local draw_bases = function(buf)
    vim.api.nvim_buf_clear_namespace(buf, base_ns, 0, -1)
    local draw = (base_draws[buf] or 0) + 1
    base_draws[buf] = draw
    local root = tostring(Obsidian.dir)
    local note =
      vim.fs.relpath(root, vim.fs.normalize(vim.api.nvim_buf_get_name(buf)))
    for row, line in ipairs(vim.api.nvim_buf_get_lines(buf, 0, -1, false)) do
      local base, view = line:match(base_line)
      local file = base and vim.fs.joinpath(root, base)
      if file and vim.uv.fs_stat(file) then
        local yaml = table.concat(vim.fn.readfile(file), '\n')
        local index = base_view_index(yaml, view)
        local engine = require('bases.engine')
        engine.on_ready(function(ready_err)
          if ready_err then return end
          engine.query_string(yaml, note, index, function(err, data)
            local valid = base_draws[buf] == draw
              and vim.api.nvim_buf_is_valid(buf)
              and row <= vim.api.nvim_buf_line_count(buf)
            if not valid then return end
            local render = require('bases.inline.render')
            local embed = { line_end = row }
            local id = err and render.apply_error(buf, embed, err)
            if not id then
              -- HACK: bases.nvim fcd28b7 counts cell columns from 0, and its inline renderer
              -- reads them from 1, so a link starts one cell early. Delete this when the plugin
              -- fixes `inline/render.lua` (bases.nvim fcd28b7, locked 2026-12-18, not retested).
              local result = render.render_embed(data)
              for _, list in ipairs({ result.links, result.cells }) do
                for _, cell in ipairs(list) do
                  cell.col_start, cell.col_end = cell.col_start + 1, cell.col_end + 1
                end
              end
              id = render.apply_virtual_lines(buf, embed, result)
            end
            local virt = vim.api.nvim_buf_get_extmark_by_id(
              buf,
              base_ns,
              id,
              { details = true }
            )[3].virt_lines
            vim.api.nvim_buf_set_extmark(buf, base_ns, row - 1, 0, {
              id = id,
              virt_lines = virt[2] and vim.list_slice(virt, 2) or nil,
            })
            local link = vim.api.nvim_buf_get_lines(buf, row - 1, row, false)[1]
            local title = vim.api.nvim_buf_set_extmark(buf, title_ns, row - 1, 0, {
              end_col = #link,
              invalidate = true,
            })
            titles[buf][title] = virt[1]
            draw_titles(buf)
          end)
        end)
      end
    end
  end

  local attach = embed.attach
  -- `b:markdown_om` is the state from 'lua/config/markdown.lua', which calls this on each change.
  embed.attach = function(buf)
    if vim.b[buf].markdown_om == 'source' then return embed.detach(buf) end
    attach(buf)
  end

  local detach = embed.detach
  embed.detach = function(buf)
    detach(buf)
    titles[buf] = nil
    pcall(vim.api.nvim_del_augroup_by_name, 'config.obsidian.embed.' .. buf)
    if vim.api.nvim_buf_is_valid(buf) then
      vim.api.nvim_buf_clear_namespace(buf, title_ns, 0, -1)
      vim.api.nvim_buf_clear_namespace(buf, base_ns, 0, -1)
    end
    base_draws[buf] = nil
  end

  -- An embed of a missing note makes `search.resolve_note` scan the vault with ripgrep: about
  -- 400 ms for each link on Google Drive, at each refresh. A path link (`folder/note`) resolves
  -- from the vault root, as in Obsidian, so a missing file is an empty preview at once.
  -- shortcut: a partial path (`Oblivion/Oblivion - origini`) also counts as missing; resolve it
  -- by suffix if notes use that form.
  local search = require('obsidian.search')
  local resolve_note = search.resolve_note
  local resolve_path = function(query, opts)
    if query:find('/', 1, true) then
      local file = query:find('%.md$') and query or query .. '.md'
      local root = require('obsidian.api').resolve_workspace_dir()
      if not vim.uv.fs_stat(vim.fs.joinpath(tostring(root), file)) then return {} end
    end
    return resolve_note(query, opts)
  end

  -- The heading of `![[note#heading]]` leaves the virtual lines and covers the link, which stays
  -- a real line for the cursor.
  local refresh = embed.refresh
  embed.refresh = function(buf)
    search.resolve_note = resolve_path
    local ok, err = pcall(refresh, buf)
    search.resolve_note = resolve_note
    if not ok then error(err, 0) end
    if not vim.api.nvim_buf_is_valid(buf) then return end
    vim.api.nvim_buf_clear_namespace(buf, title_ns, 0, -1)
    titles[buf] = {}
    draw_bases(buf)
    local marks = vim.api.nvim_buf_get_extmarks(buf, ns, 0, -1, { details = true })
    for _, mark in ipairs(marks) do
      local row, virt = mark[2], mark[4].virt_lines
      local line = vim.api.nvim_buf_get_lines(buf, row, row + 1, false)[1]
      -- The first virtual line is the separator chunk plus the heading chunk.
      local title = #virt[1] == 2 and virt[1][2]
      if
        title
        and tostring(title[2]):find('^RenderMarkdownH%d$')
        and line:find(embed_line)
      then
        vim.api.nvim_buf_del_extmark(buf, ns, mark[1])
        vim.api.nvim_buf_set_extmark(buf, ns, row, 0, {
          virt_lines = virt[2] and vim.list_slice(virt, 2) or nil,
        })
        -- On the `#` the title draws over the `§` of 'lua/config/markdown.lua': on one column,
        -- overlays draw by priority. It conceals the rest, which would wrap below it.
        local hash = line:find('#', 1, true) - 1
        local id = vim.api.nvim_buf_set_extmark(buf, title_ns, row, hash, {
          end_col = #line,
          invalidate = true,
        })
        titles[buf][id] = { title }
      end
    end
    draw_titles(buf)
    local group =
      vim.api.nvim_create_augroup('config.obsidian.embed.' .. buf, { clear = true })
    if vim.b[buf].markdown_om == 'live' then
      local last_row
      local events = { 'CursorMoved', 'CursorMovedI', 'TextChanged', 'TextChangedI' }
      vim.api.nvim_create_autocmd(events, {
        group = group,
        buffer = buf,
        callback = function(ev)
          -- A cursor move changes which title shows only when it changes row.
          local row = vim.fn.line('.')
          if row == last_row and ev.event:find('^Cursor') then return end
          last_row = row
          draw_titles(buf)
        end,
      })
    end
  end

  local ts = require('obsidian.ts')
  local to_virt_lines = ts.to_virt_lines
  ts.to_virt_lines = function(lines)
    local raw, out, fence, i = to_virt_lines(lines), {}, false, 1
    while i <= #lines do
      local line = lines[i]
      if line:find('^%s*```') or line:find('^%s*~~~') then fence = not fence end
      local hashes, title = line:match('^(#+)%s+(.*)')
      -- shortcut: a table without a leading `|` stays raw; detect it if notes use that form.
      local is_table = not fence
        and line:find('^%s*|')
        and lines[i + 1]
        and lines[i + 1]:find('^%s*|[%s:|-]*$')
        and lines[i + 1]:find('-')
      if is_table then
        local last = i + 1
        while lines[last + 1] and lines[last + 1]:find('^%s*|') do
          last = last + 1
        end
        vim.list_extend(out, table_grid(vim.list_slice(lines, i, last)))
        i = last + 1
      else
        local heading = not fence and hashes and #hashes <= 6
        out[#out + 1] = heading and { { title, 'RenderMarkdownH' .. #hashes } }
          or raw[i]
        i = i + 1
      end
    end
    return out
  end
end

-- HACK: bases.nvim fcd28b7 treats only a path that starts with '/' as absolute.
-- It puts the vault in front of a Windows path ('G:\...'), and the query cannot read the file.
-- The wrapper removes that prefix. Delete this when the plugin accepts drive letters
-- (bases.nvim fcd28b7, locked 2026-12-18, not retested).
-- HACK: obsidian.nvim b19c440 reads `[[x.base#view]]` as a heading link and warns that the
-- heading does not exist. The wrapper opens the base on that view, with the linking note as
-- `this`, as Obsidian does for an embedded view.
local patch_bases_query = function(root)
  local engine = require('bases.engine')
  local key = function(path) return vim.fs.normalize(vim.fn.fnamemodify(path, ':p')) end
  -- Per '.base' file, the note that followed a link to it last.
  local this_notes = {}
  local query = engine.query
  engine.query = function(base_path, view_index, callback)
    base_path = base_path:gsub('^' .. vim.pesc(root) .. '/(%a:[\\/])', '%1')
    local note = this_notes[key(base_path)]
    if not note then return query(base_path, view_index, callback) end
    local yaml = table.concat(vim.fn.readfile(base_path), '\n')
    engine.query_string(yaml, note, view_index, callback)
  end

  local definition = require('obsidian.lsp.handlers._definition')
  local follow_link = definition.follow_link
  definition.follow_link = function(link, callback, opts)
    local base, view = link:match('^%[%[([^%]#|]+%.base)#?([^%]|]*)')
    local file = base and vim.fs.joinpath(root, base)
    if not (file and vim.uv.fs_stat(file)) then
      return follow_link(link, callback, opts)
    end
    local source =
      vim.fs.normalize(vim.api.nvim_buf_get_name(opts and opts.bufnr or 0))
    this_notes[key(file)] = vim.fs.relpath(root, source)
    local buf = vim.fn.bufadd(file)
    local yaml = table.concat(vim.fn.readfile(file), '\n')
    vim.b[buf].bases_view_index = base_view_index(yaml, view)
    -- A loaded base buffer does not read its file again when it opens.
    if vim.api.nvim_buf_is_loaded(buf) then
      require('bases').refresh(buf, { silent = true })
    end
    local start = { line = 0, character = 0 }
    callback(nil, {
      {
        uri = vim.uri_from_fname(file),
        range = { start = start, ['end'] = start },
      },
    })
  end
end

-- HACK: bases.nvim fcd28b7 has no `this.file`, no fields on a file value and no `link.asFile()`.
-- Its `linksTo()` and `hasLink()` compare link text with paths and skip frontmatter links.
-- These wrappers resolve a link as Obsidian does: the exact path, else the note with that name.
-- Delete this when the plugin supports embedded views (bases.nvim fcd28b7, upstream issue #1,
-- locked 2026-12-18, not retested).
local patch_bases_links = function()
  local types = require('bases.engine.expr.types')
  local methods = require('bases.engine.expr.methods')
  local query_engine = require('bases.engine.query_engine')
  local Evaluator =
    getmetatable(require('bases.engine.expr.evaluator').new({})).__index

  -- The index of the running query, and its notes by lowercase name, built on first use.
  local index, by_name
  local execute = query_engine.execute
  query_engine.execute = function(config, note_index, ...)
    index, by_name = note_index, nil
    return execute(config, note_index, ...)
  end

  -- shortcut: two notes with the same name resolve to the first path, where Obsidian picks the
  -- nearest one; resolve relative to the linking note if the vault repeats note names.
  local resolve = function(target)
    target = target:gsub('[#|].*$', ''):gsub('%.md$', '')
    local note = index:get(target .. '.md')
    if note then return note end
    if not by_name then
      by_name = {}
      for path, n in pairs(index:all()) do
        local key = n.basename:lower()
        if not by_name[key] or path < by_name[key].path then by_name[key] = n end
      end
    end
    return by_name[(target:match('[^/]+$') or ''):lower()]
  end

  -- The note path that a file, a link or a link text points to.
  local target_path = function(value)
    if value.type == 'file' then return value.value.path end
    local text = value.type == 'link' and value.path
      or value.type == 'string' and value.value
    local note = text and resolve(text)
    return note and note.path
  end

  -- True if a frontmatter value holds a `[[link]]` to `path`.
  local function links_to(value, path)
    if type(value) == 'table' then
      for _, v in pairs(value) do
        if links_to(v, path) then return true end
      end
    elseif type(value) == 'string' then
      for link in value:gmatch('%[%[([^%]]+)%]%]') do
        local note = resolve(link)
        if note and note.path == path then return true end
      end
    end
    return false
  end

  -- Obsidian counts the links of the body and of the frontmatter.
  local has_link = function(note, value)
    local path = value and target_path(value)
    if not path then return false end
    for _, link in ipairs(note.links or {}) do
      local linked = resolve(link)
      if linked and linked.path == path then return true end
    end
    return links_to(note.frontmatter, path)
  end

  local dispatch = methods.dispatch
  methods.dispatch = function(receiver, name, args, ...)
    if receiver.type == 'file' and name == 'hasLink' then
      return types.boolean(has_link(receiver.value, args[1]))
    elseif receiver.type == 'link' and (name == 'asFile' or name == 'linksTo') then
      local note = resolve(receiver.path)
      if name == 'asFile' then return note and types.file(note) or types.null() end
      return types.boolean(note ~= nil and has_link(note, args[1]))
    end
    return dispatch(receiver, name, args, ...)
  end

  -- A file value has the fields of `file.*`, for example `brano.asFile().folder`.
  local file_field = function(note, field)
    local value = Evaluator.resolve_file_property({ note_data = note }, field)
    if value.type ~= 'null' then return value end
  end
  local get_field = methods.get_field
  methods.get_field = function(receiver, field)
    if receiver.type == 'file' then return file_field(receiver.value, field) end
    return get_field(receiver, field)
  end

  local resolve_this = Evaluator.resolve_this_property
  Evaluator.resolve_this_property = function(self, property)
    local field = property:match('^file%.(.+)$')
    if property == 'file' then
      return self.this_file and types.file(self.this_file) or types.null()
    elseif field then
      return self.this_file and file_field(self.this_file, field) or types.null()
    end
    return resolve_this(self, property)
  end
end

-- HACK: bases.nvim fcd28b7 stores the cell positions of a '.base' buffer as display columns
-- counted from 0, but highlights and cursor moves read byte columns counted from 1. The link
-- color and the `<Tab>`, `c` and sort targets then start one column early, and each '│' and
-- accented letter moves them more to the left. The wrapper changes the positions to byte
-- columns and draws the highlights again. Delete this when the plugin counts bytes
-- (bases.nvim fcd28b7, locked 2026-12-18, not retested).
local patch_bases_columns = function()
  local render = require('bases.render')
  local draw = render.render
  render.render = function(buf, data, use_markdown)
    draw(buf, data, use_markdown)
    local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
    -- An empty first line is the error message of the plugin: no table, no new positions.
    if lines[1] == '' then return end
    -- The 1-indexed byte where the 0-indexed display column `col` of `line` starts.
    local to_byte = function(line, col)
      local width, i = 1, 1
      while width <= col and i <= #line do
        local size = vim.str_utf_end(line, i) + 1
        width = width + vim.fn.strdisplaywidth(line:sub(i, i + size - 1))
        i = i + size
      end
      return i
    end
    for _, key in ipairs({ 'bases_links', 'bases_cells', 'bases_headers' }) do
      local items = vim.b[buf][key] or {}
      for _, item in ipairs(items) do
        local line = lines[item.row]
        item.col_start, item.col_end =
          to_byte(line, item.col_start), to_byte(line, item.col_end)
      end
      vim.b[buf][key] = items
    end
    if use_markdown then return end
    render.highlight_links(buf, vim.b[buf].bases_links)
    local sort = vim.b[buf].bases_sort or data.defaultSort
    render.highlight_sorted_header(buf, vim.b[buf].bases_headers, sort)
  end
end

local enter_note = function(note)
  -- `<Leader>ev` opens the `:Obsidian` command picker, with selection commands in Visual mode.
  for mode, rhs in pairs({ n = '<Cmd>Obsidian<CR>', x = ':Obsidian<CR>' }) do
    vim.keymap.set(
      mode,
      '<Leader>ev',
      rhs,
      { buf = note.bufnr, desc = 'Esplora vault' }
    )
  end
  -- `<Leader>oc` toggles the checkbox, on each selected line in Visual mode.
  for mode, rhs in pairs({
    n = '<Cmd>Obsidian toggle_checkbox<CR>',
    x = ':Obsidian toggle_checkbox<CR>',
  }) do
    vim.keymap.set(
      mode,
      '<Leader>oc',
      rhs,
      { buf = note.bufnr, desc = 'Toggle checkbox' }
    )
  end
  -- 'includeexpr' cannot follow headings or `[[#heading]]`.
  -- NOTE: The plugin rewrites the link of a note it creates only when it gets the link range,
  -- which `:Obsidian follow_link` passes. The link text alone keeps the link as written.
  vim.keymap.set('n', 'gf', function()
    local link = require('obsidian.api').cursor_link()
    if not link then return 'gf' end
    -- An expression mapping cannot open a buffer (`:h textlock`).
    vim.schedule(function() require('obsidian.actions').follow_link(link) end)
    return ''
  end, { buf = note.bufnr, expr = true, desc = 'Follow Obsidian link or file' })
  -- Replace the plugin's `]o` / `[o`, which hide 'mini.bracketed' conflict markers in vault notes.
  for key, direction in pairs({ [']x'] = 'next', ['[x'] = 'prev' }) do
    vim.keymap.set(
      'n',
      key,
      function() require('obsidian.actions').nav_link(direction, true) end,
      { buf = note.bufnr, desc = 'Obsidian ' .. direction .. ' link' }
    )
  end
end

local obsidian_loaded = false
local obsidian_roots = {}
local plugin_specs

-- Install and set up the plugins on the first vault visit. Later vaults only register a workspace.
-- obsidian.nvim selects the active workspace in its own `FileType` autocmd.
local load_vault = function(specs, root)
  if obsidian_roots[root] then return end

  if not obsidian_loaded then
    vim.pack.add(specs)
    if #vim.api.nvim_get_runtime_file('lua/obsidian/init.lua', false) == 0 then
      vim.notify_once(
        'obsidian.nvim is unavailable; run :checkhealth config',
        vim.log.levels.ERROR
      )
      return
    end
    -- Keep the plugin's `<CR>`, `]o`, `[o` maps off. It reads this flag once per note.
    vim.g.obsidian_default_keymap = false
    require('obsidian').setup({
      legacy_commands = false,
      picker = { name = 'mini.pick' },
      -- 'render-markdown.nvim' renders notes; the plugin stopped detecting it on its own.
      ui = { enabled = false },
      -- `:Obsidian toggle_checkbox` switches only between unchecked and checked.
      checkbox = { order = { ' ', 'x' } },
      templates = {
        substitutions = {
          -- This aliases 'tmpl_persona', which Obsidian's Templates cannot compute.
          first_word = function(ctx)
            local title = ctx.partial_note and ctx.partial_note:display_name()
            return title and title:match('%S+') or ''
          end,
        },
      },
      callbacks = { enter_note = enter_note },
      workspaces = {
        { name = root, path = root, overrides = vault_overrides(root) },
      },
    })
    patch_make_display()
    patch_embed()
    patch_frontmatter_links()
    -- NOTE: 'bases.nvim' indexes one vault, the first one visited.
    -- Its inline embeds ignore `#view` and `this`; `patch_embed()` draws `.base` embeds instead.
    require('bases').setup({ vault_path = root, inline = { enabled = false } })
    -- A link in a table has the color of a wikilink in the note, without the underline.
    vim.api.nvim_set_hl(0, 'BasesLink', { link = 'RenderMarkdownWikiLink' })
    patch_bases_query(root)
    patch_bases_links()
    patch_bases_columns()
    obsidian_loaded = true
  else
    table.insert(
      Obsidian.workspaces,
      require('obsidian.workspace').new({
        name = root,
        path = root,
        overrides = vault_overrides(root),
      })
    )
  end
  obsidian_roots[root] = true
end

local setup_obsidian = function(specs, ev)
  local root = find_vault_root(ev.buf)
  if not root then return end
  local first = not obsidian_loaded
  load_vault(specs, root)
  -- NOTE: The first '.base' file is read before 'bases.nvim' adds its `BufReadCmd`.
  if first and vim.api.nvim_buf_get_name(ev.buf):match('%.base$') then
    vim.schedule(function() vim.api.nvim_buf_call(ev.buf, vim.cmd.edit) end)
  end
end

-- Return whether the buffer file is inside a vault, whatever its type.
---@param buf integer
function M.in_vault(buf) return find_vault_root(buf) ~= nil end

-- Run `:Obsidian <subcommand>` in the vault `root`. A vault '.nvim.lua' uses it for start items.
-- No note buffer exists on the start screen to trigger the lazy load.
function M.command(root, subcommand)
  load_vault(plugin_specs, root)
  if not obsidian_loaded then return end -- load_vault() already reported why
  if Obsidian.workspace.name ~= root then require('obsidian.workspace').set(root) end
  vim.cmd('Obsidian ' .. subcommand)
end

---@param specs table[] vim.pack specs of obsidian.nvim and bases.nvim
function M.setup(specs)
  plugin_specs = specs
  -- NOTE: obsidian.nvim attaches only to `FileType` markdown/quarto; '*.base' loads 'bases.nvim'.
  Config.new_autocmd(
    { 'BufReadPre', 'BufNewFile' },
    { '*.md', '*.markdown', '*.qmd', '*.base' },
    function(ev) setup_obsidian(specs, ev) end,
    'Setup obsidian.nvim for vault'
  )

  -- Startup buffers from `-c`/session/`--cmd` have already triggered `BufReadPre`.
  vim.schedule(function()
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
      if vim.api.nvim_buf_is_loaded(buf) and vim.bo[buf].filetype == 'markdown' then
        setup_obsidian(specs, { buf = buf })
      end
    end
  end)
end

-- Return a 'mini.starter' section function listing the most recent vaults from `v:oldfiles`.
-- Selecting one runs the vault '.nvim.lua', changes the cwd, rebuilds the menu for it and reopens
-- the start screen.
---@param n integer maximum number of vaults
---@param skip? string vault root to leave out
function M.recent_vaults(n, skip)
  return function()
    local items, seen = {}, { [skip or ''] = true }
    for _, file in ipairs(vim.v.oldfiles) do
      if #items >= n then break end
      local root = vim.uv.fs_stat(file) and find_root(vim.fs.dirname(file))
      if root and not seen[root] then
        seen[root] = true
        table.insert(items, {
          section = 'Recent vaults',
          name = vim.fs.basename(root),
          action = function()
            -- 'exrc' ran only the files above the startup directory.
            -- After (v)iew, keep this menu: pick the vault again once the file is trusted.
            if require('config.project').source(root) then return end
            vim.cmd.cd(vim.fn.fnameescape(root))
            -- `MiniStarter.config` was built once at startup, so `open()` would repeat the old menu.
            local config = require('config.starter').config(root)
            MiniStarter.config = vim.tbl_extend('force', MiniStarter.config, config)
            -- `tbl_extend` skips nil: without this, a footer of the previous vault stays.
            MiniStarter.config.footer = config.footer
            MiniStarter.open()
          end,
        })
      end
    end
    return items
  end
end

-- Return the 'mini.starter' config for the cwd vault, or `nil` outside a vault for the default
-- screen.
function M.starter_config()
  local root = find_root(vim.fn.getcwd())
  if not root then return nil end

  -- Each item contains { section, name, `:Obsidian` subcommand }.
  local rows = {
    { 'Daily', 'Today', 'today' },
    { 'Daily', 'Yesterday', 'yesterday' },
    { 'Daily', 'Dailies', 'dailies' },
    { 'Notes', 'New note', 'new' },
    { 'Notes', 'Templated note', 'new_from_template' },
    { 'Notes', 'Unique note', 'unique_note' },
    { 'Find', 'Switch note', 'quick_switch' },
    { 'Find', 'Search', 'search' },
    { 'Find', 'Tags', 'tags' },
    { 'Find', 'Properties', 'properties' },
    { 'Find', 'Bookmarks', 'bookmarks' },
    { 'Vault', 'Commands', '' },
  }
  local items = vim.tbl_map(function(row)
    return {
      section = row[1],
      name = row[2],
      action = function() M.command(root, row[3]) end,
    }
  end, rows)
  table.insert(items, {
    section = 'Vault',
    name = 'Files',
    action = function() MiniFiles.open(root) end,
  })

  local starter = require('mini.starter')
  table.insert(items, M.recent_vaults(3, root))
  table.insert(items, starter.sections.recent_files(5, true, false))
  table.insert(items, starter.sections.builtin_actions())
  return {
    header = 'Obsidian vault: '
      .. vim.fs.basename(root)
      .. '\n'
      .. vim.fn.fnamemodify(root, ':~'),
    items = items,
  }
end

return M
