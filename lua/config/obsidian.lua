-- ┌─────────────┐
-- │  obsidian   │
-- └─────────────┘
-- This module sets up obsidian.nvim lazily for multiple vaults and provides the vault start menu.

local M = {}

-- A vault is the nearest ancestor directory named '.obsidian'.
-- NOTE: `MiniMisc.find_root()` cannot match directories and shares its cache with
-- `setup_auto_root()`.
-- Call `vim.fs.find()` directly. `follow` keeps a '.obsidian' symlink or junction a match.
local find_root = function(dir)
  local marker = vim.fs.find(
    { '.obsidian' },
    { path = dir, upward = true, type = 'directory', follow = true }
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

-- HACK: obsidian.nvim c55524d draws note embeds as raw Markdown `virt_lines` on every note.
-- 'render-markdown.nvim' never renders virtual lines, so tables and headings stay raw.
-- Embeds hide in source and show headings in heading colors and tables as grids. An embedded
-- heading covers its link line instead of opening the virtual lines. The plugin looks embedded
-- notes up asynchronously and draws every embed again after each lookup.
-- Delete this when the plugin offers an embed render option (obsidian.nvim c55524d,
-- locked 2026-12-25, retested 2026-12-25).
local patch_embed = function()
  local embed = require('obsidian.embed')
  local ns = vim.api.nvim_create_namespace('obsidian-nvim-embeds')
  local title_ns = vim.api.nvim_create_namespace('config.obsidian.embed_title')
  -- A line that holds only `![[note#heading]]`.
  local embed_line = '^%s*!%[%[[^%]]-#[^%^%]][^%]]*%]%]%s*$'
  -- Per buffer, the chunks of each title extmark id: a heading, or the first line of a table.
  local titles = {}
  -- Per buffer, the embed count and the heading title ids of the last move. The plugin clears
  -- its namespace and draws every embed again, which reuses the ids: a handled embed is told
  -- apart by `invalidate`, which the plugin never sets.
  local moved = {}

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
  -- Each drawn base is an embed record of 'bases.inline': `]x`/`[x` select its links and `<CR>`
  -- follows the selected link or opens the view in a float.
  local base_ns = vim.api.nvim_create_namespace('bases_inline') -- the one of 'bases.inline.render'
  local base_line = '^%s*!%[%[([^%]#|]+%.base)#?([^%]|]*)%]%]%s*$'
  -- Per buffer, the number of the latest draw: the result of an older query is dropped.
  local base_draws = {}
  local draw_bases = function(buf)
    vim.api.nvim_buf_clear_namespace(buf, base_ns, 0, -1)
    local draw = (base_draws[buf] or 0) + 1
    base_draws[buf] = draw
    -- The plugin keeps this list and reads it live; each query result adds its record.
    -- A refresh from the plugin (a saved '.base') redraws the titles too.
    local embeds = {}
    require('bases.inline').set_embeds(buf, embeds, function(b) embed.refresh(b) end)
    -- The vault of this note, not the selected one: a hidden note can redraw too.
    local root = require('obsidian.workspace').dir(vim.api.nvim_buf_get_name(buf))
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
            local record = {
              type = 'file',
              line_start = row,
              line_end = row,
              virt_lines_from = 2,
              base_path = file,
              view_index = index,
              this_file = note,
              links = {},
              cells = {},
            }
            -- An error shows as the title only, in the words of `render.apply_error()`.
            local title = { { '  Error: ' .. tostring(err), 'ErrorMsg' } }
            if not err then
              local result = render.render_embed(data)
              record.data, record.links, record.cells =
                result, result.links, result.cells
              record.extmark_id = render.apply_virtual_lines(buf, record, result)
              title = render.build_virtual_lines(result)[1]
            end
            table.insert(embeds, record)
            table.sort(embeds, function(a, b) return a.line_start < b.line_start end)
            local link = vim.api.nvim_buf_get_lines(buf, row - 1, row, false)[1]
            local id = vim.api.nvim_buf_set_extmark(buf, title_ns, row - 1, 0, {
              end_col = #link,
              invalidate = true,
            })
            titles[buf][id] = title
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
    moved[buf] = nil
    pcall(vim.api.nvim_del_augroup_by_name, 'config.obsidian.embed.' .. buf)
    if vim.api.nvim_buf_is_valid(buf) then
      vim.api.nvim_buf_clear_namespace(buf, title_ns, 0, -1)
      vim.api.nvim_buf_clear_namespace(buf, base_ns, 0, -1)
    end
    base_draws[buf] = nil
    require('bases.inline').set_embeds(buf, nil)
  end

  -- The heading of `![[note#heading]]` leaves the virtual lines and covers the link, which stays
  -- a real line for the cursor.
  local move_headings = function(buf)
    if not titles[buf] or not vim.api.nvim_buf_is_valid(buf) then return end
    local marks = vim.api.nvim_buf_get_extmarks(buf, ns, 0, -1, { details = true })
    local seen = moved[buf]
    local drawn = seen
      and #marks == seen.count
      and vim.iter(marks):all(function(mark) return mark[4].invalidate end)
    if drawn then return end
    for id in pairs(seen and seen.titles or {}) do
      vim.api.nvim_buf_del_extmark(buf, title_ns, id)
      titles[buf][id] = nil
    end
    seen = { count = #marks, titles = {} }
    moved[buf] = seen
    for _, mark in ipairs(marks) do
      local row, virt = mark[2], mark[4].virt_lines
      local line = vim.api.nvim_buf_get_lines(buf, row, row + 1, false)[1]
      -- The first virtual line is the separator chunk plus the heading chunk.
      local title = virt and #virt[1] == 2 and virt[1][2]
      local heading = title
        and tostring(title[2]):find('^RenderMarkdownH%d$')
        and line:find(embed_line)
      local rest = virt
      if heading then rest = virt[2] and vim.list_slice(virt, 2) or nil end
      vim.api.nvim_buf_set_extmark(buf, ns, row, 0, {
        id = mark[1],
        virt_lines = rest,
        invalidate = true,
      })
      if heading then
        -- On the `#` the title draws over the `§` of 'lua/config/markdown.lua': on one column,
        -- overlays draw by priority. It conceals the rest, which would wrap below it.
        local hash = line:find('#', 1, true) - 1
        local id = vim.api.nvim_buf_set_extmark(buf, title_ns, row, hash, {
          end_col = #line,
          invalidate = true,
        })
        titles[buf][id] = { title }
        seen.titles[id] = true
      end
    end
    draw_titles(buf)
  end

  local refresh = embed.refresh
  embed.refresh = function(buf)
    refresh(buf)
    if not vim.api.nvim_buf_is_valid(buf) then return end
    vim.api.nvim_buf_clear_namespace(buf, title_ns, 0, -1)
    titles[buf], moved[buf] = {}, nil
    draw_bases(buf)
    move_headings(buf)
    local group =
      vim.api.nvim_create_augroup('config.obsidian.embed.' .. buf, { clear = true })
    if vim.b[buf].markdown_om == 'live' then
      local last_row
      local events = { 'CursorMoved', 'CursorMovedI', 'TextChanged', 'TextChangedI' }
      vim.api.nvim_create_autocmd(events, {
        group = group,
        buf = buf,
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

  -- A lookup ends in the callback of `resolve_note_async()`, where the plugin draws the embeds
  -- again: move the headings right after it, before the screen updates.
  local search = require('obsidian.search')
  local resolve_note_async = search.resolve_note_async
  search.resolve_note_async = function(query, callback, opts)
    return resolve_note_async(query, function(...)
      callback(...)
      for buf in pairs(titles) do
        move_headings(buf)
      end
    end, opts)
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

-- HACK: obsidian.nvim c55524d reads `[[x.base#view]]` as a heading link and warns that the
-- heading does not exist. The wrapper opens the base on that view, with the linking note as
-- `this`, as Obsidian does for an embedded view (obsidian.nvim c55524d, locked 2026-12-25,
-- retested 2026-12-25).
local patch_follow_base_link = function()
  local definition = require('obsidian.lsp.handlers._definition')
  local follow_link = definition.follow_link
  definition.follow_link = function(ref, callback, source_bufnr)
    local source = vim.fs.normalize(vim.api.nvim_buf_get_name(source_bufnr or 0))
    -- The vault of the linking note, not the first vault visited.
    local root = require('obsidian.workspace').dir(source)
    local base = ref.kind == 'wiki' and ref.target:match('%.base$') and ref.target
    local file = base and vim.fs.joinpath(root, base)
    if not (file and vim.uv.fs_stat(file)) then
      return follow_link(ref, callback, source_bufnr)
    end
    local buf = vim.fn.bufadd(file)
    vim.b[buf].bases_this_file = vim.fs.relpath(root, source)
    local yaml = table.concat(vim.fn.readfile(file), '\n')
    vim.b[buf].bases_view_index = base_view_index(yaml, ref.anchor or '')
    -- A loaded base buffer does not read its file again when it opens.
    if vim.api.nvim_buf_is_loaded(buf) then
      require('bases').refresh(buf, { silent = true })
    end
    local start = { line = 0, character = 0 }
    callback(nil, {
      {
        uri = vim.uri.from_fname(file),
        range = { start = start, ['end'] = start },
      },
    })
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
  -- Like `]x` / `[x`, `]X` / `[X` replace the conflict keys of 'mini.bracketed' in vault notes.
  -- On a '.base' embed line `]x` / `[x` first step through the table links; past either end the
  -- selection clears and the jump to the next note link follows.
  for key, direction in pairs({ [']x'] = 'next', ['[x'] = 'prev' }) do
    vim.keymap.set('n', key, function()
      local nav = require('bases.inline.navigation')
      local embed = nav.get_embed_context(note.bufnr)
      local count = embed and embed.links and #embed.links or 0
      if count > 0 then
        local step = direction == 'next' and 1 or -1
        local i = (embed.selected_link or (step == 1 and 0 or count + 1)) + step
        if i >= 1 and i <= count then
          return nav.select_link(note.bufnr, embed, i)
        end
        nav.select_link(note.bufnr, embed, nil)
      end
      require('obsidian.actions').nav_link(direction, true)
    end, {
      buf = note.bufnr,
      desc = 'Wikilink ' .. (direction == 'next' and 'forward' or 'backward'),
    })
  end
  -- `[X` / `]X` jump to the first / last link: a `next` jump from the note start, or a `prev`
  -- jump from the note end. Without links the view stays.
  for key, direction in pairs({ ['[X'] = 'next', [']X'] = 'prev' }) do
    vim.keymap.set('n', key, function()
      local view = vim.fn.winsaveview()
      vim.cmd("normal! m'")
      local last = vim.api.nvim_buf_line_count(0)
      vim.api.nvim_win_set_cursor(
        0,
        direction == 'next' and { 1, 0 } or { last, #vim.fn.getline(last) }
      )
      -- Normal mode clamps the column, so compare with the position it gives.
      local start = vim.api.nvim_win_get_cursor(0)
      -- A `next` jump skips a link that starts at the cursor.
      if direction == 'next' and require('obsidian.api').cursor_link() then
        return
      end
      require('obsidian.actions').nav_link(direction, true)
      if vim.deep_equal(vim.api.nvim_win_get_cursor(0), start) then
        vim.fn.winrestview(view)
      end
    end, {
      buf = note.bufnr,
      desc = 'Wikilink ' .. (direction == 'next' and 'first' or 'last'),
    })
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
    -- Its inline embeds ignore `#view` and `this`, so `patch_embed()` draws `.base` embeds and
    -- registers them with 'bases.inline'. Only its `<CR>` map stays on: it follows the link that
    -- `]x`/`[x` select, or opens the embedded view in a float. `<Tab>` stays unmapped in notes.
    require('bases').setup({
      vault_path = root,
      inline = {
        enabled = false,
        keymaps = {
          next_link = false,
          prev_link = false,
          edit_cell = false,
          edit_source = false,
          refresh = false,
        },
      },
    })
    -- A link in a table has the color of a wikilink in the note, without the underline.
    vim.api.nvim_set_hl(0, 'BasesLink', { link = 'RenderMarkdownWikiLink' })
    patch_follow_base_link()
    obsidian_loaded = true
  else
    local Workspace = require('obsidian.workspace')
    -- NOTE: obsidian.nvim has no call that adds a workspace after `setup()`; `list()` returns
    -- its live list.
    table.insert(
      Workspace.list(),
      Workspace.new({ name = root, path = root, overrides = vault_overrides(root) })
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
  local Workspace = require('obsidian.workspace')
  if Workspace.current().name ~= root then Workspace.set(root) end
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

  -- 'bases.nvim' renders a vault '.base' file as a table with filetype 'obsidian_base'. Its links
  -- get the wikilink keys of the notes. `]x` / `[x` wrap around, like the plugin's `<Tab>`.
  Config.new_autocmd('FileType', 'obsidian_base', function(ev)
    local nav = require('bases.navigation')
    local map = function(key, rhs, desc)
      vim.keymap.set('n', key, rhs, { buf = ev.buf, desc = desc })
    end
    map(']x', function() nav.next_link(ev.buf) end, 'Wikilink forward')
    map('[x', function() nav.prev_link(ev.buf) end, 'Wikilink backward')
    local before = function(a, b)
      return a.row < b.row or (a.row == b.row and a.col_start < b.col_start)
    end
    for key, first in pairs({ ['[X'] = true, [']X'] = false }) do
      map(key, function()
        local pick
        for _, link in ipairs(vim.b[ev.buf].bases_links or {}) do
          if not pick or before(link, pick) == first then pick = link end
        end
        if not pick then return end
        vim.cmd("normal! m'")
        vim.api.nvim_win_set_cursor(0, { pick.row, pick.col_start - 1 })
      end, 'Wikilink ' .. (first and 'first' or 'last'))
    end
  end, 'Wikilink keys in rendered bases')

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
