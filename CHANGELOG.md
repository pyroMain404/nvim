## 2026-12-25

- A project start screen ends with the builtin actions of 'mini.starter' ('Edit new buffer', 'Quit Neovim'). Remove the copies of these items from the `start` contract of '.nvim.lua'.

- In an Obsidian vault, a note in the templates folder of the `obsidian` contract does not format on save: the formatter breaks its `{{…}}` placeholders. Remove the `format_on_save` contracts that only excluded this folder.

- The config targets Neovim 0.13. The current-line diagnostic text shows after 200 ms of rest (`'updatetime'`). Undo and redo messages no longer show. `Q` adds a multicursor (`:h multicursor`) and no longer replays the last macro: this is the new Neovim default.

- On Neovim 0.13, a vault whose '.obsidian' is a symlink or a junction is still a vault, and a linked '.venv' or 'venv' still supplies the Python interpreter.

- Format on save is off until further notice: `vim.g.format_on_save = false` in 'plugin/10_options.lua' is the main switch. Set it to `true` to use the buffer, project, vault and language rules again. `<Leader>lF` and `<Leader>lf` still format on request.

- In an Obsidian vault, a Markdown note formats on save with `oxfmt` instead of Prettier. The output is the same, and the save takes about 40 ms instead of 200 ms. Install it with `mise use -g aqua:oxc-project/oxc/oxfmt@latest`.

## 2026-12-22

- In an Obsidian vault, a Markdown note ends with one empty line after Prettier formats it.

## 2026-12-21

- In a '.base' file of an Obsidian vault, `]x` and `[x` move to the next and previous link of the table, and `[X` and `]X` to the first and last link. `]x` and `[x` wrap around at the table ends, like `<Tab>` and `<S-Tab>`.

- Format on save is off by default. In an Obsidian vault, a Markdown note formats with Prettier on save: blank lines around headings, aligned tables. Turn it on or off for one buffer with `vim.b.format_on_save`, for a project with `set('format_on_save', { 'markdown' })` in '.nvim.lua', or for a language with `format_on_save = true` in 'lua/config/toolchain.lua'.

- `:checkhealth config` advises `mise use -g npm:prettier@3.9.10`, the version that the kit pins, instead of `latest`.

- In an Obsidian vault note, `[X` and `]X` jump to the first and last wikilink of the note. Like `[x` and `]x`, they replace the 'mini.bracketed' conflict keys there. The key labels are now "Wikilink first", "Wikilink backward", "Wikilink forward" and "Wikilink last".

- In an Obsidian vault note, `]x` and `[x` on a `![[x.base#view]]` line first select the links of the embedded table, one at a time, with a highlight. `<CR>` opens the selected link. With no link selected, `<CR>` opens the embedded view in a float over the note; `q` closes it.

- Marker highlighting is now on by default in Obsidian vault notes too. `\m` still turns it off in one buffer.

## 2026-12-20

- `FIXME`/`HACK`/`TODO`/`NOTE` count as markers only as the first word of a line, after comment leaders, bullets and spaces. `<Leader>ft`, `<Leader>fT` and the highlighting no longer list or color the same word inside a sentence.

- In an Obsidian vault note, `[[` opens the note completion popup again, and `#` opens the tag popup. Plain words still get no popup. `\a` now turns all completion off in that buffer.

- In an Obsidian vault note, `[[` also completes links in frontmatter properties (`direttori: "[[...]]"`).

- In Markdown, a bare URL such as `https://example.com/a-b` is not spell checked.

- A project `start` contract in '.nvim.lua' accepts a `footer` string. It replaces the 'mini.starter' usage hints at the bottom of the start screen.

## 2026-12-19

- In an Obsidian vault, a link in a '.base' table has its color on the full name. Before, the color stopped early after the first column or an accented letter, and `<Tab>`, `c` and the sort key missed their cells.

## 2026-12-18

- In an Obsidian vault, a '.base' file opens as a table through 'bases.nvim'. `v` selects the view, `c` edits a cell, and `E` edits the source.

- In an Obsidian vault, the menu of `:Obsidian` commands moves from `<Space>ej` to `<Space>ev` ("Esplora vault").

- In an Obsidian vault, `<Space>oc` toggles the checkbox of the line, or of each selected line in Visual mode. A plain line becomes `- [ ]`, and the toggle switches only between `[ ]` and `[x]`.

- In Markdown, the checkbox states `[~]`, `[!]` and `[>]` show icons.

- In an Obsidian vault, `gf` on a link to a missing note creates the note and keeps the link as written.

- In an Obsidian vault, a note that embeds missing notes (`![[folder/note#heading]]`) opens and changes state at once. Before, each missing note scanned the vault (about 400 ms on Google Drive).

- In Markdown, a wiki link with an alias (`[[note#heading|alias]]`) no longer shows a `§` over the first letter of the alias.

## 2026-12-16

- A vault picked from the start screen runs its trusted '.nvim.lua': its `start` items show in the new menu, and the vault settings apply before the first note opens.

- Spell checking also checks Spanish ('spelllang' is `en,it,es`); `3zg` keeps a word in 'spell/es.utf-8.add'.

- In an Obsidian vault, embedded notes (`![[note#heading]]`) hide in source (`<Space>om`). The link line shows only the heading, except under the cursor in live, and the content below shows tables as grids and headings in heading colors.

## 2026-12-04

- 'obsidian.nvim' comes from 'obsidian-nvim/obsidian.nvim' again. A rename no longer syncs the `title` and the first heading.

- Inlay hints are on for every language server; `\I` toggles them.

- jdtls shows reference lenses, null analysis diagnostics, and guessed method arguments with first-letter case matching. In Java buffers `\R` toggles the reference lenses and `\A` the completion tuning; `\d` hides the null analysis with the other diagnostics.

- `<Space>lo` organizes the imports of the file.

- The workspace symbol search (`<Space>fs`) sends the query 300 ms after the last keystroke.

- The 'jdtls' workspace symbol search finds methods of project source files, not only types. Restart 'jdtls' to apply the setting.

- LSP workspace symbols (`<Space>fs`) show the symbol first and its location after it. A class from a jar shows the jar name, not its `jdt://` URI.

## 2026-11-25

- Turn off 'mini.completion' by default in Obsidian vault notes. `\a` turns it on for one buffer.

- Add `\m` to toggle the FIXME/HACK/TODO/NOTE highlight for the current buffer. The highlight is off by default in Obsidian vaults.

- Draw a separator between the body rows of markdown tables with the `grid` option of 'render-markdown.nvim'.

- Breaking mapping change: enable `mappings.search` of 'mini.basics'. It adds search keys that open folds and clear the search highlight. Read `:h MiniBasics.config` for the list.

## 2026-11-17

- Show a "Recent vaults" section (maximum three) in the start menu. Select a vault to change the cwd and open its menu.

## 2026-11-16

- Disable PowerShell ANSI color codes in shell-command output so `:!` errors remain readable.

- Warn when a Rust file has no parent 'Cargo.toml'. Explain that Cargo and Clippy checks require a Cargo project.

- Show warnings, not only errors, as virtual text on the current line. Clippy lints and other warnings were visible only as a sign.

- Show the errors and warnings of `:make`, `:lmake`, `:Make` and `:LMake` as diagnostics in the buffer, not only in the quickfix list. The next run replaces them.

## 2026-11-13

- Breaking change: replace '.obsidian/nvim.json' with the `obsidian` contract of 'lua/config/project.lua'. The '.nvim.lua' at the vault root calls `require('config.project').set('obsidian', { templates = ..., daily_notes = ..., ... })` with any obsidian.nvim option, functions included (for example template `substitutions`). When the vault is outside the startup directory, the config runs that '.nvim.lua' on the first visit, after `:trust`. An invalid table gives a warning and the vault uses no overrides.

- Breaking mapping change: move “Close review” from `<Leader>rr` to `<Leader>rq`. `<Leader>rr` now runs “Resume”.

- Resume opens the last review successfully closed with `<Leader>rq` in the current Neovim session.
  It keeps the file list, label, and diff reference without a new Git query.
  Resume skips files that no longer exist and asks before opening a large review.

- Move “Commit files” from `<Leader>rp` to `<Leader>rc`.

- Move the menu of `:Obsidian` commands in a vault note from `<Leader>j` to `<Leader>ej`, under the other `<Leader>e` mappings.

- Rewrite the comments of the whole config, 'compiler/', 'ftdetect/', 'after/' and the skill assets in `.omp/skills/` in ASD-STE100 Issue 9 English, with shorter sentences and paragraphs. Only comments change, no code. Three review passes against the original text restored reasons and conditions that the first rewrite dropped. They also corrected claims that were false against the code (for example which file draws the `§` icon, which file holds the Markdown state machine, and the order in which `vim.filetype.add()` tries patterns and extensions), and gave every `HACK` the closing `(<name> <rev>, locked <date>, not retested)`. Where the original `HACK` had no lock date, the date of the original commit (2026-11-11) stands in.

## 2026-11-10

- Add `\a` to toggle 'mini.completion' for the current buffer. It sits with the 'mini.basics' toggles and shows in the `\` clue window.

## 2026-11-09

- Update 'obsidian.nvim' to the fork branch merged with upstream `main`, which now has the element rename of `<Leader>lr` (obsidian-nvim/obsidian.nvim#1009). The branch still carries `frontmatter.sync_title`, `note.sync_heading` and `note.sync_filename`, so the `HACK` in 'lua/config/obsidian.lua' stays until those are upstream.

- Replace `vim.g.run_command` with the `run` contract of 'lua/config/project.lua': a project's '.nvim.lua' calls `require('config.project').set('run', <list | function>)`, with the same meaning as before (a list gets the arguments of the call appended, a function answers like a resolver, `nil, nil` leaves it to the language). Every '.nvim.lua' that assigned `vim.g.run_command` has to be rewritten and trusted again, or `:Run` falls back to the language default; `vim.b.run_command` is unchanged. As for `start`, the nearest '.nvim.lua' wins instead of the last one read, and a second `set()` of the same contract in one file warns.

- Add per-project start screens: a project's '.nvim.lua' calls `require('config.project').set('start', { items = { { name = ..., action = <Ex command or function> } }, ... })`, with optional `section`, `header` and `strategy`. `substitute` (default) replaces the start screen, `merge` adds to and overrides the vault menu. It rides on `:trust` and `:h 'exrc'` like the rest of '.nvim.lua' (the nearest file wins) and is read once at startup. 'lua/config/project.lua' owns the contracts, 'lua/config/starter.lua' applies `start`.

- Add `<Leader>es` to open the start screen at any time (`MiniStarter.open()`).

- Add a start screen for Obsidian vaults: opening Neovim with no file in a directory inside a vault (a parent holds `.obsidian`) shows daily notes, new notes, find and `:Obsidian` commands instead of the default screen. Elsewhere the default screen stays; 'lua/config/starter.lua' picks the menu, once at startup.

## 2026-11-06

- Fix a console window flashing on every yank to the `+` register: the `win32yank.exe` bundled with Nvim (neovim/neovim#25928) is replaced by the OSC 52 provider, which starts no process. Copying works as before; `"+p` pastes what Nvim last copied, not the Windows clipboard, which comes in with the terminal's `<C-S-v>`.

- Add `gp`, `gP` (Normal and Visual) and `gr`, `grr`, Visual `gr` of 'mini.operators' reading the system clipboard instead of the unnamed register; `"+p` pastes from it too, through `win32yank.exe -o`. This replaces what the entry above says about `"+p` pasting what Nvim last copied. Yank and delete commands still write to the unnamed register only, and no `g` mapping copies.

## 2026-11-04

- Add Python support: `basedpyright` (types, completion, rename) and `ruff` (lint) as language servers, `ruff_format` in `<Leader>lf`, the `python` parser, `:Run [args]` to run the script and a `Python` section in `:checkhealth config`, all declared in `lua/config/toolchain.lua`. The interpreter is the one inside the nearest `.venv` or `venv` above the file, else the `python` on PATH (`lua/config/python.lua`), the same for the server and `:Run`; a venv created after the server started needs `:lsp restart basedpyright`. REPL and Jupyter are deferred, see `.omp/skills/nvim-language-support/references/python.md`.

## 2026-11-01

- Fix `gF` on a `file://` link of a Go hover (`...dir.go#114,6`) opening the file at the top: gopls writes `#<line>,<col>`, which the hover-window `gF` did not parse. It now goes to the line and the column.

- Fix `gf` on a Markdown link in a hover window (`jdt://` or `file://`) opening the file inside the floating window, and `gF` ignoring the `#<line>` of a `jdt://` link: both close the window and open the target in the window the hover started from, `gF` at the line. Add `<C-o>` and `<C-i>` in a hover window: they walk back and forward through the hovers opened with `K`, which replace one another and so leave the jump list nothing to go back to.

- Fix a Markdown link that fits the window once its destination is hidden leaving an empty row after it in a floating window (the `See Also` links of a Java hover): Neovim sizes a wrapped line from its raw text, so such a window is now shown without 'wrap' and fitted to its lines; the text of the buffer is not touched.

- Fix spell checking underlining words in the hover opened by `K` and in other floating Markdown windows: 'spell' is now off there.

- Fix `j` not leaving a line in Markdown `reading` state when the line is long and mostly concealed (the `See Also` links of a Java hover): `gj` counts the cells of concealed text and stepped into screen rows that are never drawn, where the cursor was pulled back; `j` now goes to the next line when `gj` lands in one.

- Fix go to definition on a class of the JDK or a jar opening nothing (jdtls answers an empty list): `jdtls` is told it can serve `java/classFileContents` and a `BufReadCmd` on `jdt://*` opens the class source as a read-only `java` buffer with jdtls attached, so `gd`, `K` and `K` in a hover window work inside it.

- Fix `K` in a hover window not resolving a type the document does not mention (`PrintStream` in `System.out.println`): when the word is not in the document nor known by name to the server, it is looked up in the document that declares what the window is about, and a `workspace/symbol` hit placed at the top of its file is replaced by the first declaration found in the text.

- Fix typing in a Java buffer filling the screen with `jdtls: Validate documents` and `jdtls: Publish Diagnostics` notifications: 'mini.notify' no longer shows those two progress reports, which jdtls opens on every document change, while importing and building still show; they stay in the history of `<Leader>en`.

- Add `K` inside an LSP hover window: it replaces the window with the hover of the word under the cursor (`os` or `DirEntry` in `var entries []os.DirEntry`), focused, so `K` goes on from there; the word is looked up in the code of the document the window came from (comments and strings are skipped, through tree-sitter) and, failing that, or when that document has no parser, with `workspace/symbol`, then as the bare word without its qualifier (`println` for `PrintStream.println`), and `q` closes the window.

- Add `:Run` for a C, C++ or Rust file in no project: it compiles the file with `clang`, `clang++` or `rustc --edition 2024` into `stdpath('cache')/run` and runs the result in the terminal split, compiler errors included; arguments go to the program, and a project (`Cargo.toml`, `CMakeLists.txt`, `Makefile`) behaves as before.

- Fix the Markdown shown by `K` (LSP hover) opening in `live` state: any Markdown buffer in a floating window now starts in `reading`, the nonmodifiable state, while `b:markdown_om_start` still overrides it.

- Fix `<Tab>` and `<S-Tab>` doing nothing in a snippet session: they now jump to the next and previous tabstop of a 'mini.snippets' session (LSP snippets included) and fall back to the completion popup and to a literal tab as before; `<C-l>` and `<C-h>` keep working.

- Add Go support: parsers `go`, `gomod` and `gowork`, `gopls` with the staticcheck analyzers, `gofmt` on `<Leader>lf`, `compiler/go.lua` so `:make build|vet|test ./...` fills the quickfix list (test failures and panic frames included), `:Run` for `go run`, and a `:checkhealth config` section; a tool whose version command is not `--version` names it in `toolchain.lua`.

- Split `plugin/` into wiring and modules: `plugin/` files now only wire, and the behavior lives in `lua/config/` (`git/`, `format`, `review`, `winbar`, `make`, `lsp`, `markers`, `markdown`, `obsidian`, `ft`, `toolchain`), with the modules needed at startup switched on from the new `plugin/50_features.lua`; `plugin/41_git.lua`, `plugin/42_format.lua` and `plugin/43_review.lua` are gone.

- Remove the `Config.git`, `Config.format`, `Config.review`, `Config.winbar`, `Config.pristine_path`, `Config.confirm`, `Config.report`, `Config.on_event` and `Config.on_filetype` globals: modules are required by name (`require('config.git')`), the global value of 'path' lives in `lua/config/path.lua`, and `Config` keeps `new_autocmd`, `on_packchanged`, `now`, `later` and `now_if_args`.

- Declare each language once in `lua/config/toolchain.lua`: the tree-sitter parsers, the servers passed to `vim.lsp.enable()`, the `formatters_by_ft` of 'conform.nvim' and the checks of `:checkhealth config` are all read from it, so adding a language no longer means editing four files that can disagree.

- Add `Config.mise.newest()` (`lua/config/mise.lua`), used by `after/lsp/ts_ls.lua` and `after/lsp/jdtls.lua` in place of two hand-written loops over the newest installed tool.

- Cut comments to a purpose line with a help tag, constraints and markers: the MiniMax tutorial text, example lists, the honorable-mentions block and private project names are gone, and the `lua_ls` machine quirk is now a `NOTE` instead of a `HACK`.

- Fix the Git workflow: the `git ls-tree` cache of the diff reference is cleared on every reference change, the blame handler returns early when blame is off and closes its timer, the three drifted `git diff --quiet` probes are one `has_changes()`, and the statusline reads the diff label without loading the Git modules.

- Fix the markdown ftplugin leaving reading-mode mappings, autocommands and the buffer-local 'mini.hipatterns' and 'mini.pairs' settings behind when the filetype of a buffer changes: `b:undo_ftplugin` now ends with `detach()` of `lua/config/markdown.lua`.

- Drop a buffer's breadcrumb from the `winbar` cache on `BufDelete` and `BufWipeout`, so the cache no longer keeps entries of deleted buffers.

- Register the nested comments autocommand after 'mini.misc' is set up, delete the commented-out MINI modules and the unused devicons mock, and stop creating the 'spell/' directory on every start, since it is committed.

- Describe the mappings that had none: `(` and `)` are `Swap arg left` and `Swap arg right`, and `n`, `N`, `*` and `#` are `Next match`, `Previous match`, `Star` and `Hash`, all in `plugin/20_keymaps.lua`.

## 2026-10-30

- Show the diff in the statusline, in front of the diff counts: which revision they are read against, at which scope, and whether the overlay is on. `@HEAD~` is a revision referenced in every buffer (`<Leader>gr`), `@HEAD~ (buf)` one referenced in the current buffer only (`<Leader>gR`), `@index (buf)` a buffer restored to the Git index while a revision is still referenced elsewhere, `@index` the overlay on over the index (`<Leader>go`), and `(off)` after any of them a reference whose overlay is hidden. Nothing is shown while the reference is the index and the overlay is off. The label is `Config.git.diff_ref_label()` in `plugin/41_git.lua`; the wrapper of `MiniStatusline.section_diff()` that prints it is in `plugin/30_mini.lua`, so the default statusline content and its truncation stay untouched.

- Make every command that picks a commit read the commit when nothing has changed since it. On a clean tree the commit at `HEAD` gave `No change to show` for `<Leader>gs` / `<Leader>gS` and `<Leader>rs`, and an empty overlay for `<Leader>gr` / `<Leader>gR`; they now show what that commit changed (its patch, the files it touched, or the overlay against its parent) and say so. A tree with changes is read as before, and `<Leader>gp` / `<Leader>rp` are unchanged.

- Drop 'shiki.nvim' from `plugin/40_plugins.lua`: its `src` was a local working tree (`W:/repos/shiki.nvim`) that does not exist on a fresh machine, so `vim.pack.add()` failed at the first start with `does not appear to be a git repository`.

## 2026-10-24

- Set `note.sync_filename` for 'obsidian.nvim', so that `<Leader>lr` on the first heading of a note, when it equals the file name, also renames the file, with its backlinks, `id` and (through `frontmatter.sync_title`) `title`, in the same edit. Like the two options below it, it exists only on the fork branch `feat/frontmatter-sync-title`.

- Move the buffer of a renamed note along with its file on Windows (`HACK` around `vim.lsp.util.rename()` in `plugin/10_options.lua`). Neovim 0.12.5 splits the backslash path from `fs_realpath()` on `/`, so it never finds the buffer: the old note was written back at its old path when 'obsidian.nvim' updated the front matter, for `<Leader>lr` and `:Obsidian rename` alike.

- Fix `markdown_om_original` window ids in `after/ftplugin/markdown.lua` and in the `clear` hook of 'render-markdown.nvim' (`plugin/40_plugins.lua`): a table keyed by window id was stored in `b:` as a sparse list, so changing the filetype of a note (which a rename does) raised an error.

- Set `note.sync_heading` for 'obsidian.nvim', so that the first heading of a note equal to its `id` is renamed with the note, and the links naming it are rewritten in the same edit. Like `frontmatter.sync_title`, the option exists only on the fork branch `feat/frontmatter-sync-title`.

- Set `frontmatter.sync_title` for 'obsidian.nvim', so that a `title` equal to the `id` follows it when a note is renamed. The option exists only in the fork branch `feat/frontmatter-sync-title`, which the plugin is now installed from (the rename branch of the entry below, with this on top).

- Install 'obsidian.nvim' from the `feat/lsp-rename-elements` branch of a fork (`plugin/40_plugins.lua`, marked `HACK`, `nvim-pack-lock.json` updated by `vim.pack`) so that `<Leader>lr` renames the element under the cursor in a vault note: a block id, heading, footnote, tag or attachment, besides a note link. Upstream renames the whole note from anywhere that is not a link, so `^blk-1` renamed the file and left the id alone. `:Obsidian rename` still renames the note of the buffer. Go back to the upstream repository once obsidian-nvim/obsidian.nvim#1007 is merged (pull request #1009).

## 2026-10-23

- Draw the `#` of a heading link (`[[Note#Heading]]`, `[[#Heading]]`) as `§` in the color of the link icon, through a buffer-local 'mini.hipatterns' highlighter with an `overlay` virtual text in `after/ftplugin/markdown.lua`. A link to a heading of the same note, `[[#Heading]]`, also loses its icon through `link.custom` in `plugin/40_plugins.lua`, so it reads `§Heading`. The sign is laid over the character instead of replacing the link text with the `wiki.body` option of 'render-markdown.nvim', which would hide the whole link and keep the cursor out of it. The highlighter does not know the renderer: the `§` also shows in `source`, in code and on the cursor line of `live`, and only the first `#` of a link is drawn.

- Draw a Markdown footnote (`[^name]`) as `(†name)` in plain letters (`link.footnote = { superscript = false, icon = '', prefix = '(†', suffix = ')' }` in `plugin/40_plugins.lua`): a superscript name is made of tiny Unicode glyphs that the terminal draws in a whole cell each, which looked small and widely spaced, and every name renders in plain letters, including those with a letter that has no superscript form. The dagger is in `prefix` because the plugin puts `icon` before it, outside the parenthesis.

- Let the cursor land on a footnote reference in the `reading` state, drawn at the start of the mark (`skip_hidden()`, `anchor_footnotes()` and `clear_footnotes()` in `lua/config/mdlink.lua`, called from the `on.render` and `on.clear` hooks in `plugin/40_plugins.lua`). The renderer hides all of `[^name]` and draws the mark and the name as inline virtual text anchored at its start, so there was no character to stop on, and a cursor on the hidden source was drawn after the mark and seemed to jump over it. The first byte of such a range now stays reachable and the virtual text is anchored at the end of the range, so the cursor sits on the mark; links, headings, checkboxes and callouts move as before.

- Draw spelling errors, diagnostics and 'mini.jump' targets with a straight underline instead of a wavy one, keeping each group's color (`plugin/40_plugins.lua`): the wavy line looked broken up on one word.

- Underline `[label](url)` and `[[note]]` but not a bare `[text]`, in the color of 'Underlined' (`after/queries/markdown_inline/highlights.scm` and the `@markup.link.*` groups in `plugin/40_plugins.lua`): the scheme underlined everything the parser calls a link, including the brackets of `[text]`. The `@markup.underline` group of Neovim lacks the underline color, so a group linked to 'Underlined' is used instead.

- Let the cursor skip the `#` marker of a heading, and the space after it, in the `reading` state (`skip_hidden()` in `lua/config/mdlink.lua`): the renderer draws an icon over it but conceals nothing, so the cursor could stop on a character that is not visible.

- Stop auto-closing brackets and quotes in the command line and in Markdown buffers: 'mini.pairs' is set up for Insert mode only (drops `modes = { command = true }` in `plugin/30_mini.lua`) and `after/ftplugin/markdown.lua` sets `b:minipairs_disable`. Code buffers keep their pairs.

- Show the block id of a Markdown note (`^blk-1`, at the end of a line or alone on one) as a comment, through a buffer-local 'mini.hipatterns' highlighter in `after/ftplugin/markdown.lua`. Tags and `==highlight==` are left as they are: the parser has no node for tags, and 'render-markdown.nvim' already colors `==highlight==`.

- Open Markdown buffers in `live` instead of `reading`, make `<Leader>om` switch only between `source` and `live`, and add `<Leader>oM` to toggle `reading` (it and `<Leader>om` both leave `reading` for `live`), in `after/ftplugin/markdown.lua`. The glance popup still opens in `reading`, through `b:markdown_om_start` set in `lua/config/glance.lua`, so it stays nonmodifiable. The earlier entry about opening in `reading` is superseded.

- Show the path and the first line after the frontmatter in the rows of the picker 'obsidian.nvim' opens for an ambiguous link (a patched `make_display()` in `plugin/40_plugins.lua`, marked `HACK`): every row read `---`, the frontmatter, so two notes with the same name could not be told apart.

- Add `{{first_word}}` as a template substitution of 'obsidian.nvim' (`templates.substitutions` in `plugin/40_plugins.lua`): the first word of the note title, for a template that aliases a person by first name. It only exists in Neovim; the Obsidian app leaves it unresolved.

- Follow an Obsidian link with `gf` in a vault note, headings and `[[#heading]]` included, jump between links with `]x` / `[x`, and stop 'obsidian.nvim' from taking `<CR>`, `]o` and `[o` (`vim.g.obsidian_default_keymap = false` and the `enter_note` callback in `plugin/40_plugins.lua`): `gf` through 'includeexpr' could not land on a heading nor follow `[[#heading]]`, so on a link it now runs `:Obsidian follow_link`. `]x` / `[x` shadow the 'mini.bracketed' conflict-marker mappings in a vault note only.

- Open the menu of `:Obsidian` commands with `<Leader>j` in a vault note (also in Visual mode, where it lists the commands that take a selection), and remove `<Leader>on` / `<Leader>op`. Settings of one vault, like where daily notes go, are read from '.obsidian/nvim.json' in that vault and merged over the ones in `plugin/40_plugins.lua` (see the comment above `vault_overrides()`).

- Show a Markdown note in the glance popup (`<Leader>eg`) as it looks when opened, rendered in the `reading` state by the ftplugin and 'render-markdown.nvim' (`lua/config/glance.lua`).

- Highlight the frontmatter of a Markdown note as YAML (keys and values in their own colors) by installing the `yaml` tree-sitter parser, which the injection of the 'markdown' parser needs; before, the whole `---` block was one color. `:checkhealth config` checks it next to `markdown`.

- Make `<Leader>eg` (glance) ask 'includeexpr' when `<cfile>` names nothing, as `gf` does, so it follows a link whose name has spaces, like `[[Peppe Di Gennaro]]` (`lua/config/glance.lua`).

## 2026-10-21

- Let 'render-markdown.nvim' wrap the cells of a Markdown table wider than the window again, in `live` and `reading` (removes `pipe_table.wrap = false` from `plugin/40_plugins.lua`). Without it Neovim split the overflowing rows and the tail of each row landed misaligned on the next line. Cost: Visual mode does not highlight wrapped rows and the cursor row is shown as source.

- Stop reading-state cursor motions from stepping through hidden code fences and other renderer-concealed Markdown, while preserving visible UTF-8 character boundaries and source/live editing (`lua/config/mdlink.lua`).

- Stop 'render-markdown.nvim' from wrapping the cells of a Markdown table wider than the window (`pipe_table.wrap = false` in `plugin/40_plugins.lua`). A wrapped row is drawn as virtual lines, which the cursor cannot enter and Visual mode cannot highlight, so moving through and selecting such rows was broken; with real text every row can be navigated and selected. The `live` state still shows the source of the row under the cursor.

- Make the cursor skip every concealed run of the line in the `reading` state, not only the `](target)` of a link: the backticks and `*` of inline markup and the `[` of links too, read from the `(#set! conceal "")` captures of the 'markdown_inline' `highlights` query in `skip_hidden()` ('lua/config/mdlink.lua'). Before, the cursor looked stuck while it crossed them.

- Keep the pipes and delimiter row of a Markdown table drawn on the cursor line in the `live` state, with `anti_conceal.ignore.table_border` in `plugin/40_plugins.lua`.

- Stop the cursor from landing on the concealed `](target)` of a Markdown link in the `reading` state, through a `CursorMoved` autocmd in `after/ftplugin/markdown.lua` backed by `skip_hidden()` in 'lua/config/mdlink.lua'.

- Check Italian next to English when 'spell' is on ('spelllang' is `en,it`), and keep the words added with `zg` and `2zg` in 'spell/en.utf-8.add' and 'spell/it.utf-8.add' inside the config instead of the data directory. The compiled 'spell/*.spl' files are ignored.

- Add `<Leader>eg`, "glance": show the file or directory under the cursor in a floating popup with `vim.lsp.util.open_floating_preview()`, the window `vim.diagnostic.open_float()` uses, without opening a buffer. The name is found through 'path', like `gf`; when nothing on disk matches, the `:h` tag of the word is shown instead. Closes on cursor move; a second press enters it.

- Set 'path' to `.;,,` in `plugin/10_options.lua`, so `gf`, `gF`, `<C-w>f` and `:find` look in the directory of the file and every directory above it, and a document naming `extensions/x.ts` of its own plugin finds it. `Config.pristine_path`, the snapshot the C ftplugin and the Git patch buffers extend, is refreshed with it, so they keep the upward search. The Markdown-only `gf`/`gF` overrides are gone.

- Make `gf`, `gF` and `<C-w>f` follow a Markdown `[label](target)` link from its label as well as its target, and ignore the `#anchor` of the target, through a buffer-local 'includeexpr' in `after/ftplugin/markdown.lua` backed by 'lua/config/mdlink.lua'. The lookup itself stays with 'path', so it agrees with every other filetype.

- Open Markdown buffers in the `reading` state of `<Leader>om` (rendered, nonmodifiable) instead of `source`, from `after/ftplugin/markdown.lua`. Without 'render-markdown.nvim' the buffer still starts in `source`, so it stays editable.

## 2026-10-16

- Add `<Leader>oy` in `plugin/20_keymaps.lua` to copy the current file's full absolute path to the system clipboard for pasting into Windows applications.

## 2026-09-28

- Shorten the directories of paths shown in 'mini.pick' (`:h pathshorten()`), except the last two, through a global `source.show` in `plugin/30_mini.lua`, so the file name and grep match of deep paths stay visible in every picker that lists files without losing where the file is. Only the display changes; choosing and preview get the full path.

## 2026-09-23

- Try 'shiki.nvim' (own plugin, local working tree at `W:/repos/shiki.nvim`, not yet pushed to a remote) for note-taking: adds it to `plugin/40_plugins.lua` via `vim.pack.add` with a local `src` path, deferred with `later()`. Provides `:ShikiNew`/`:ShikiList`/`:ShikiSearch`/`:ShikiTasks`, all shelling out to the `shiki` CLI's `--json` output and opening the resulting note files with plain `:edit`.
- Fix the obsidian.nvim vault gate in `plugin/40_plugins.lua`: replace `MiniMisc.find_root()` (accepted a `.obsidian` file as a vault marker, and shared its per-directory cache with `MiniMisc.setup_auto_root()`'s unrelated marker list) with a local `vim.fs.find()` search restricted to `type = 'directory'` and its own cache; drop the one-shot single-workspace limit so a second vault opened in the same session is registered instead of staying silently inert; sweep already-loaded buffers once at startup so a note opened via `-c`/a session (missed by `now_if_args`'s `argc(-1)` check) still gets picked up; drop the dead `*.base` pattern (obsidian.nvim never attaches to it). Also fix `check_markdown()` in `lua/config/health.lua` to report the lazily-loaded, not-yet-installed obsidian.nvim as `info`, not `warn`, when it is present in the lockfile.

## 2026-09-22

- Detach from 'MiniMax': flatten `configs/nvim-0.12` into the repository root, delete the `nvim-0.10`/`nvim-0.11`/`nvim-0.13` reference configs and `setup.lua`, remove the `minimax` remote, and drop `Config.git.update_config()` (`<Leader>ou`) along with it. This repository is now this config, standalone; see `AGENTS.md` for what that changes about the workflow and where entries below `# Fork changes` stand now.

## 2026-07-24

- Stop explicitly enabling filetype plugins and syntax support because they are enabled by default on all supported Neovim versions.

## 2026-06-23

- Start using 'mini.input'.

## 2026-06-01

- Move `Config.on_packchanged` definition before the first `vim.pack.add()` call to make it easier to define installation hooks for plugins outside of the basic MiniMax config.

## 2026-04-07

- Update `Config.on_packchanged` helper to pass plugin data to the callback. This makes it easier to use more universal callbacks in `vim.pack` hooks.

- Improve session (`<Leader>s` prefix) mappings:

    - Use `vim.ui.input()` when creating new session with `<Leader>sn`.

    - Add `<leader>sR` to restart Neovim while preserving current session. Uses `MiniSessions.restart()`, requires Neovim>=0.12.

## 2026-04-02

- Add a note in `nvim-0.11` config about Neovim 0.11 not being the latest stable release.

## 2026-03-31

- Remove the note from `nvim-0.12` config about unstable status of Neovim 0.12.

- Add new reference config `nvim-0.13` for Neovim>=0.13 (currently under development).

## 2026-03-27

- Add a `<Leader>ll` mapping for running codelens.

## 2026-02-17

- Update 'mini.files' setup to use `now_if_args` instead of `later`. Otherwise it doesn't override `netrw` as the default explorer when starting Neovim like `nvim .`.

## 2026-02-15

- Update 'nvim-treesitter/nvim-treesitter-textobjects' plugin to not explicitly use `main` branch as it is now the default.

- Add new reference configs:
    - `nvim-0.10` - for Neovim>=0.10
    - `nvim-0.12` - for Neovim>=0.12.

## 2026-02-10

- Update using global variable for config as just `Config` and not `_G.Config`. This is more concise and makes it more consistent with how `MiniXxx` variables are used.

## 2026-01-29

- Update 'mini.completion' setup to use `now_if_args` instead of `later`. Otherwise it doesn't set proper omnifunc for files opened during startup (because necessary `LspAttach` events are already triggered).

- Move setting up 'mini.nvim' modules that need `now_if_args` in a separate "Step one or two" section.

## 2026-01-13

- Improve 'stevearc/conform.nvim' setup:
    - Setup plugin to allow formatting from LSP server if no dedicated formatter is available. This provides more versatile behavior. Previously it was forced in `<Leader>lf` mapping.
    - Use plain `require('conform').format()` in `<Leader>lf` keymaps.

## 2026-01-08

- Improve keymaps for exploring quickfix list (make implementation shorter and more robust) and location list (add it as `<Leader>eQ` to compliment `<Leader>eq` for quickfix).

## 2026-01-03

- Improve 'mini.clue' setup:
    - Use array `mode` where possible for a more concise setup.
    - Use `gen_clues.square_brackets()` to show more built-in clues.
    - Use `s` as a trigger. Currently only for 'mini.surround' actions, but will be more useful in the future.

## 2025-12-20

- Start using 'mini.cmdline'.

## 2025-12-16

- Update 'nvim-treesitter/nvim-treesitter' plugin to not explicitly use `main` branch as it is now the default.

- Update 'mason-org/mason.nvim' example to use `now_if_args` instead of `later`. Otherwise LSP server installed via Mason will not yet be available if Neovim is started as `nvim -- path/to/file`.

## 2025-11-22

- Update `<Leader>fs` mapping to use `"workspace_symbol_live"` scope for `:Pick lsp` instead of `"workspace_symbol"`

## 2025-10-16

- Move `now_if_args` startup helper to 'init.lua' as `Config.now_if_args` to be directly usable from other config files.

- Enable 'mini.misc' behind `now_if_args` instead of `now`. Otherwise `setup_auto_root()` and `setup_restore_cursor()` don't work on initial file(s) if Neovim is started as `nvim -- path/to/file`.

## 2025-10-13

- Initial release.

# Fork changes

Entries of this fork, newest first. They are kept below upstream's log because
upstream always adds at the top of the file: keeping the two apart is what makes
a merge from 'minimax' conflict-free.

## 2026-09-22

- Load `Shatur/neovim-ayu`'s `ayu-mirage` variant (`:colorscheme ayu-mirage`),
  instead of `purplehue`, this config's own scheme generated by `mini.colors`.
  `colors/purplehue.lua` is deleted along with every reference to it in
  `AGENTS.md`; `ayu-mirage` needs no regeneration step when a color changes.

- Ponytail-audit cleanup pass across `configs/nvim-0.12`: collapsed the six
  hand-written async Git runners and four duplicated commit pickers in
  `plugin/41_git.lua`/`plugin/43_review.lua` into `Config.git.run`/`.fail`/
  `.pick_commit`; removed a speculative Ant `build.xml` resolver from
  `lua/config/run.lua` (no Ant project exists in either workspace this config
  serves) and the matching dead wiring in `after/ftplugin/java.lua` and
  `xml.lua`; removed a 25-line, 2-blocking-call rediscovery of a Java version
  minimum in `lua/config/health.lua` that was already hardcoded as its own
  fallback; deleted several commented-out design essays (an unimplemented
  `'winbar'`, an unimplemented async `:make`, a Termdebug tutorial) in favor of
  one-line `TODO`/`NOTE` pointers; shrunk keymap-group comments that restated
  `plugin/41_git.lua`/`plugin/43_review.lua`'s own file headers. No mapping,
  `:Run`/`:make` contract, or user-visible behavior changed except the
  colorscheme swap above. Findings and rationale recorded in
  `docs/ENGINE_AUDIT.md` (P1-P26).

- Use PowerShell 7 (`pwsh`), not the Windows default `cmd.exe`, as Neovim's
  `'shell'` for `:!`, `:make`, `system()` and the terminal. Fixes
  `v:shell_error` being unusable after `:make`: `cmd.exe`'s
  `2>&1| tee %s` always reported `tee`'s own exit code (always 0), while
  `pwsh`'s `$LastExitCode` correctly survives `Tee-Object`.

- Implement the config's own three remaining actionable `TODO`s: `:GodotTree`
  in the new `after/ftplugin/gdresource.lua` renders a `.tscn`/`.tres`'s node
  tree as a scratch buffer (parsed with the `godot_resource` tree-sitter
  grammar), with `<CR>` jumping to a node's section in the source file;
  `'winbar'` now shows a tree-sitter container breadcrumb (function/class/
  struct/etc.) under the cursor, cached on `CursorMoved` rather than
  recomputed every redraw; `:Make`/`:LMake` in `plugin/10_options.lua` are
  async, `vim.system()`-backed equivalents of `:make`/`:lmake`, reusing the
  existing `QuickFixCmdPost` report; `:HipatternsLoc`/`:HipatternsGrep`
  (`<Leader>ft`/`<Leader>fT`) collect the same `FIXME`/`HACK`/`TODO`/`NOTE`
  markers `mini.hipatterns` highlights into a location list (current buffer)
  or quickfix list (whole project via `rg`), built from one shared word table
  so the highlighters and the search pattern cannot drift apart. The three
  remaining `TODO`s (Godot test/export tasks, a Gradle `:compiler` plugin, a
  GDExtension build-system health advisory) stay as-is: each names a real
  project on this machine as its own first step, and none exists yet.

## 2026-09-21

- Fix `ts_ls` failing outright, instead of degrading, on a `.ts` file that is
  not part of any Node project (no `node_modules/typescript`): it now passes
  `initializationOptions.tsserver.fallbackPath`, pointed at the newest
  `npm:typescript` `mise` installs globally, so the server falls back to it
  when a project has no `typescript` of its own. Additive: a project pinning
  its own version (an Angular checkout, resolved by `angularls` and `ts_ls`
  through its own `node_modules`) is unaffected.

- Fix that same `ts_ls` fallback picking a `npm:typescript` install with no
  `tsserver.js` at all: TypeScript 7 replaced it with `tsc.js`, and an
  unpinned 7.0.2 install sitting next to the pinned 5.9.3 one made the newest
  loop iteration "exists" check pass on a directory the server still could not
  use. The fallback now requires `tsserver.js` itself, and keeps walking to an
  older install when it is missing.

- Fix `angularls` crashing with exit code 1 on any plain `.ts` file outside
  an Angular project: `root_markers` finds no `angular.json`/`nx.json`, and
  Neovim still started it with `root_dir = nil`, whose `cmd` then probed
  `vim.fn.getcwd()` for `typescript` and found none. `after/lsp/angularls.lua`
  now sets `workspace_required = true`, so it does not start at all without a
  real Angular project root; a `.ts` file inside one is unaffected.

## 2026-09-17

- Add a Markdown-only `<Leader>om` cycle for source, live and reading views.
  The live view renders Markdown while revealing source at the cursor or Visual
  selection; reading keeps the rendering concealed and makes the buffer
  nonmodifiable and readonly. It uses 'render-markdown.nvim', which is enabled
  per buffer, so opening a Markdown file still starts in the existing source
  view.

- Make `j` / `k` cross visual rows of wrapped Markdown lines in source, live
  and reading modes. They previously replayed logical-line `j` / `k`, leaving
  wrapped rows unreachable without typing `gj` / `gk`.

- Enable 'obsidian.nvim' only after a Markdown buffer resolves an ancestor
  '.obsidian/' directory, so opening an ordinary Markdown file does not load a
  vault workflow. The first vault note opened at startup or later establishes
  the plugin workspace without embedding a machine-specific vault path.

- Keep 'mini.bracketed' on `[o` / `]o` in an Obsidian note. `<Space>on` and
  `<Space>op` instead move to the next and previous valid link in that note.

- Follow Markdown links from the Obsidian help without a Lua parse error while
  Neovim reloads the Markdown ftplugin. Its `b:undo_ftplugin` now makes the
  trailing `:lua` cleanup the final Ex command, instead of passing later
  cleanup text to Lua as source.

## 2026-09-16
- Notify the outcome of `:make`/`:lmake` through `vim.notify()`: an error
  count at `ERROR` level, otherwise success with a warning count if any.
  Both were run synchronously and left the result to be read off the
  (location) list, silent the moment the command returned. Deliberately not
  `v:shell_error`: measured on this machine, `'shellpipe' = 2>&1| tee %s`
  under `cmd.exe` masks the compiler's real exit code behind `tee`'s
  (always 0).

- Make `:Run` and `:make clean install` work when `pom.xml` itself is the
  open buffer, not only from a `.java` file of the same project. Neovim
  detects the manifest as plain `xml`, so it never loaded
  `after/ftplugin/java.lua` - the file that defined both - and `:Run` from
  that buffer raised `E492`. New `after/ftplugin/xml.lua` registers them,
  gated on the exact basename `pom.xml`, reusing the same Maven/Ant
  resolver `java.lua` now shares through `lua/config/run.lua`'s
  `java_builds` rather than duplicating it.

- Open `:Run`'s terminal split with `:new` instead of `:vertical new`. A
  terminal buffer wraps its own output at the split's width, and halving it
  hard-wrapped anything a running program printed past roughly half the
  editor's columns.

- Run `:Run` from the root its resolver found, rather than Neovim's own
  directory. A nested npm/CMake/Godot/Java/Rust project now gives both the
  terminal and detached branches its manifest/build root, including when a
  `.nvim.lua` overrides its command; previously `npm run start` opened the
  config repository's missing `package.json`.

- Run `:make` from the project root for Angular and Maven/Ant checkouts, not
  only for Godot. `ngc`/`mvn`/`ant` print paths relative to the project while
  Neovim resolved quickfix `%f` entries against its own directory, which
  `setup_auto_root()` keeps at the repository root rather than a nested
  project's own directory - the failure mode already fixed once for GDScript
  (`]q` opening an empty buffer with a plausible name). The chdir pair is now
  shared as `require('config.run').make_root()`.

- Stop `'path'` from growing without bound in a Git patch buffer and across
  C/C++ projects opened in the same session. Neovim 0.12.5 promotes the
  FIRST write to a never-locally-set global-local string option, from any
  buffer, into the global slot too - so reading `'path'` back to prepend to
  it a second time reads what the first write already corrupted it to. Both
  sites now build from a snapshot taken once at startup, before any buffer
  can touch the option.

- Give `.c` files everything `.cpp` already had: `:compiler`, folds by
  function/class, project `'path'` entries and `:Run`. A `.c` buffer is
  Neovim's own fallback filetype for a header-less file, and the ftplugin
  that set all of this existed only for `cpp` - while `clangd`,
  `clang-format`, the `c` parser and the health check all claim C is
  supported. The shared body now lives in `after/ftplugin/c.lua`.

## 2026-09-15

- Resolve the "to be measured" callout on the Godot cursor-line offset in
  `godot-project-setup`'s SKILL.md and in `docs/analisi_funzionale_godot.md`:
  both pointed at an open question that `nvim-language-support/references/godot.md`
  `capabilities.md` "Navigazione della codebase" had already closed (godotengine/godot#118228 — `p_line` is already
  1-based, `cursor({line},{col})` without `+1` is correct). Replaced the open
  callout with a link to that conclusion instead of duplicating it. Also added
  the missing Godot entry to `nvim-project-environment/references/projects.md`
  for `W:/repos/godot-sandbox`.

- Report a program that `:Run` started detached and that died on the spot. The
  branch has no window to show output in, so a start that failed was
  indistinguishable from one that worked: measured on a Godot project without
  `run/main_scene`, `:Run` said nothing at all, while `godot --path .` on the
  command line printed `Can't run project: no main scene defined in the project`
  and exited 1. A non-zero exit now arrives as an error naming the program and
  the last line it wrote — from stderr, or from stdout, which is where Godot
  writes that message (measured: 65 bytes there, 0 on stderr). A program that
  is still running is reported by nothing, and what is kept of its output is
  bounded, so a game running for hours cannot grow Neovim's memory.

- Open the file a `res://` reference points at as a buffer that behaves like
  one. The `BufReadCmd` resolving the scheme was not `nested`, and an
  autocommand does not trigger other autocommands by default
  (`:h autocmd-nested`): the `:edit` it performs ran with them blocked, so the
  resolved buffer got its text and nothing else. Measured on the same `gf` and
  the same fixture, against a baseline of the previous configuration:
  `filetype` empty, cursor at (1, 0), no language server client attached and no
  `.gd` ftplugin command, against `gdscript` with the highlighting of the
  parser, the position `MiniMisc.setup_restore_cursor()` remembers, one
  `gdscript` client, and `:make` / `:Run` / `:GodotDoc` present. The same
  redirect also stops aborting with `Vim:E325` when another Neovim instance
  holds the target file open.
- Let `gf` reach the real file of a `preload('res://...')` or `load(...)`
  reference. `includeexpr` cannot do this: `findfile()` treats anything
  containing `"://"` as URL-like and never reports it missing, so the
  transform `:h 'includeexpr'` promises for `gf` never runs - true of any
  `scheme://` reference in any language, not only GDScript. The fix is a
  `BufReadCmd` on `res://*` in 'plugin/40_plugins.lua', the same shape
  `nvim-jdtls` uses for `jdt://`: it resolves the project root, opens the
  real path, and drops the placeholder buffer `gf` left behind. `isfname`
  gains `:` so the whole reference is one word regardless of where the
  cursor lands inside it.
- Reach the two Godot commands from a key, inside a Godot project and nowhere
  else: `<Leader>og` opens the documentation of the word under the cursor and
  `<Leader>oG` reattaches the language server after the editor was restarted.
  Both are buffer-local, so they cost nothing in any other buffer and only show
  up in 'mini.clue' where they exist. They sit in the *Other* group and not in
  *Language*, because one of the two exists precisely for when the language
  server is not answering. `:Run` keeps no mapping, as in every other language.
- Read the rest of a Godot project, not only its scripts. The `gdshader` and
  `godot_resource` parsers join `gdscript`, so a shader and a '.tscn' are
  parsed rather than left to a syntax file, and 'ftdetect/godot.lua' gives a
  filetype to the two extensions Neovim does not know: '.gdshaderinc', which
  the `gdshader` parser already declared and could never reach, and
  '.gdextension', which is an INI and now reads as `dosini`.
- Give `:Run` a detached branch, and with it a `:Run` for Godot. The contract
  captured in a terminal split and nothing else, which is right for a program
  that writes to stdout and wrong for one that draws its own window: a game
  invoked that way leaves the split empty and puts its output on the stdout of
  Neovim itself, the screen the interface is drawn on. `require('config.run')
  .command(resolve, { detach = true })` starts it as its own process instead -
  no window in the editor, and a game that outlives `:qa`, which for something
  with a window of its own is the right way round. Every other language keeps
  the captured form unchanged.
- Parse GDScript with tree-sitter. The parser is tier 3 in 'nvim-treesitter' -
  no declared maintainer - which is why the '$VIMRUNTIME/syntax/gdscript.vim'
  underneath is a fallback worth keeping rather than a leftover. The parsers of
  the rest of the ecosystem stay out until they are needed: `gdshader` (which
  covers both '.gdshader' and '.gdshaderinc') and `godot_resource` (the
  `gdresource` of '.tscn' and '.tres') both work today and are one line each.
- Attach the Godot language server to GDScript buffers. It is the one server
  here that Neovim does not start: it lives inside the Godot editor, which has
  to be open on the project, and 'nvim-lspconfig' connects to it over TCP on
  the port of `GDScript_Port` or 6005. No client at all is a legitimate state
  and not a failure - with the editor closed, editing, tree-sitter, `gdformat`
  and `:make` all keep working and only the semantics are gone.
  'after/lsp/gdscript.lua' sets `root_markers` and nothing else, to drop the
  '.git' the default carries: with it, any loose '.gd' file in any repository
  attaches to whatever Godot happens to be running and answers with the
  completion, diagnostics and definitions of a DIFFERENT game, silently.
  Nothing else is written there because the inherited `cmd` is a function - the
  TCP connection itself - and a function is replaced rather than merged.
- Format GDScript with `gdformat` of GDScript Toolkit. Declaring it is what
  gives `<Leader>lf` something to call at all: the Godot server does not
  implement formatting, so the `lsp_format` fallback reached a server with
  nothing to answer.
- Correct the GDScript snippets, which were not missing but wrong: 25 of them
  were already active from 'friendly-snippets', and five expanded to Godot 3.
  `class`, `export`, `onready` and `var` now produce `RefCounted`, `@export`,
  `@onready` and a `get:` / `set(value):` block instead of `Reference`,
  `export(type)`, `onready` and `setget`, and `inpute` - whose `_input_event`
  signature changed in Godot 4 - is removed rather than left to expand into
  code the engine rejects.
- Give a GDScript buffer what talks to the engine. `:make` asks Godot whether
  the current script parses, through a 'compiler/godot.lua' written here, and a
  parse error lands in the quickfix list with its line. It answers a smaller
  question than the other compiler plugins, and deliberately: `--check-only`
  needs a script, so "does this project build" is not a question the engine
  answers from the command line, and a semantic error - a method that does not
  exist - produces no output and exit code 0, which leaves type checking to the
  language server alone. `:make` also runs from the project root, because the
  file names the engine prints are relative to it while Neovim resolves
  quickfix names against its own directory: without that, `:make` from
  'scripts/' produced entries pointing at 'scripts/scripts/…' and `]q` opened
  an empty buffer with a plausible name. `:Run` starts the game, detached,
  defaulting to the main scene the project declares - a project that declares
  none refuses loudly instead of starting the wrong thing. `:GodotDoc` opens
  the documentation of the word under the cursor, which the LSP hover also
  gives but only with the editor open, that is not while reading code. And
  `:GodotReconnect` reattaches the server after Godot has been restarted, which
  otherwise leaves every open buffer without a client and nothing to say so.
- Report the Godot toolchain in `:checkhealth config`, but only inside a Godot
  project, because the whole toolchain is a game's rather than the machine's.
  Presence and version of the engine are two checks and not one: a `mise` shim
  is on PATH whatever version it does or does not resolve, so a directory that
  declares none answers `No version is set for shim` while `executable()` keeps
  saying everything is installed. The port is reported and never tested -
  connecting would turn a closed editor, which is a choice, into a failure.
- Parse C, C++, CMake and makefiles with tree-sitter: highlighting, structural
  folds and the textobjects of 'nvim-treesitter-textobjects' stop falling back
  to the legacy syntax files. The `cpp` parser requires `c`, which ships with
  Neovim but is named in the list anyway, because that list is also what the
  health check reads.
- Attach `clangd` to C and C++ buffers, with `--background-index` so that
  references and rename answer about files that were never opened,
  `--clang-tidy` so that no separate linter is needed, and
  `--header-insertion=never` so that accepting a completion does not edit the
  top of the file. Which C++ standard a buffer is checked against is read per
  translation unit from the project's compilation database, so a C++14 project
  and a C++20 project opened in the same session each get their own; nothing is
  written here. 'after/lsp/clangd.lua' holds `cmd` and nothing else, because the
  `on_attach` of 'nvim-lspconfig' is what defines
  `:LspClangdSwitchSourceHeader`, the header/source jump, and a function
  written there would replace it silently.
- Format C and C++ with `clang-format`, which comes with the same LLVM release
  as the server, so `<Leader>lf` and the command line agree by construction. It
  reads the project's '.clang-format', which the server would not; without that
  file it falls back to the LLVM style, at the two spaces this config already
  sets.
- Give a C++ buffer the four things the runtime leaves out. `:make` builds the
  project, through a 'compiler/cmake.lua' written here because the runtime
  ships no compiler plugin for CMake - it inherits the 'errorformat' of `gcc`,
  which already reads the diagnostics of clang, adds the two failures CMake
  reports about itself, and discards the progress lines of Ninja. A plain
  makefile takes `:compiler gcc` instead, whose default `make` is already the
  right command. Folds follow functions and classes instead of indentation.
  'path' gains the directories of the project, so `gf` on an `#include` reaches
  a header that is not a sibling of the file - and gains only those, because
  system include paths in a shared config are wrong by construction. And `:Run`
  starts what the build produced, looked for under 'build/' and at the root:
  with several programs it names them and refuses, with none it says to run
  `:make` first.
- Report the C++ toolchain in `:checkhealth config`: `clangd`, `clang++`,
  `clang-format` and `clang-tidy` - one LLVM release, hence one piece of advice
  for the four - plus `cmake`, `ninja` and the parsers. The check that matters
  most is the last: whether the project the reader came from has a compilation
  database at all, and which standard it names. Without one clangd does not
  fail, it guesses - it assumes `clang <file>` at the newest standard, reports
  errors on perfectly valid includes and accepts code the build rejects - and
  that is the most common failure of C++ in an editor, indistinguishable from a
  broken config while nobody names it.

## 2026-09-14

- Run the project from the editor with `:Run`, one command with one meaning in
  every language that has something to run: Java, Rust, TypeScript and Angular
  templates. `:make` answers a question that ends - does it compile, do the
  tests pass - and is synchronous; an application is a process that lives and
  writes until it is stopped, so the two do not share a command. The name is
  deliberately not the one each ecosystem uses (`:Crun`, an `:NpmStart`): what
  is worth remembering when opening an unfamiliar repository is a single key.

  With no argument the command is read off the project, never fixed: the goal
  its POM implies (`spring-boot:run` with the Spring Boot plugin, `exec:java`
  otherwise), `ant run`, `cargo run` - which cargo resolves from the manifest
  and which refuses loudly, listing the binaries, in a workspace - or the start
  script of a 'package.json' (`start`, then `dev`, then `serve`). Arguments
  replace that default: `:Run --bin server`, `:Run e2e`, `:Run test -DskipTests`.
  Outside any project, a lone '.java' file runs through `java` on itself.

  A project has the last word over all of it: `vim.g.run_command` in its
  '.nvim.lua' - a list, to which the arguments of the call are appended, or a
  function of those arguments that can also refuse, saying why. Unlike an option
  this needs no autocommand, because the command asks when it is invoked rather
  than when the ftplugin loads.

  The contract, the terminal split it opens and the order the two happen in live
  in 'lua/config/run.lua'; each 'after/ftplugin' only says which command answers
  for its language. Lua is the one that defines nothing, and not by omission:
  the program is the editor reading it, and `:source %` already runs it.

## 2026-09-10

- Read a commit in two ways instead of one, and say in the key which of the two
  is being asked. `<Leader>gp` / `<Leader>gP` show the patch of the picked
  commit alone (all/buffer) - what it changed against the commit before it,
  with nothing that happened afterwards in it - next to `<Leader>gs` /
  `<Leader>gS`, which keep showing everything changed *since* it. `<Leader>rp`
  opens the files of that same commit as a review, read against its parent, the
  way `<Leader>rs` opens the ones changed since the picked commit.

  The commit is named `<rev>^!` rather than `<rev>~..<rev>`, which is what makes
  the first commit of a repository readable too: it has no parent for the range
  to name, and Git refuses it as an unknown revision.

- Move the patch of a commit off `h` and onto the two keys that say what they
  do: `<Leader>gh` / `<Leader>gH` / `<Leader>rh` are now `<Leader>gs` /
  `<Leader>gS` / `<Leader>rs` ("since"), and `MiniGit.show_at_cursor()` moves
  from `<Leader>gs` to `<Leader>gi` ("info at cursor"). The uppercase key keeps
  meaning "this buffer only" everywhere in the group.

## 2026-09-09

- Skip `MiniMisc.setup_termbg_sync()` on Windows, where it could only ever
  fail. The synchronization begins by asking the terminal emulator for its
  background color with an OSC 11 query, and on Windows every emulator is
  reached through ConPTY, which answers the DA1 query itself and never relays
  that one. After a second of waiting the module warned that it had got no
  proper response - the first thing on screen in a session as short lived as
  the editor Git opens to reword a commit.

- Check a Java project against the class library it is really compiled with, and
  say so out loud when that is not possible. `jdtls` runs on the JDK that
  started it - 21 at least, it refuses to start on less - and compiled every
  project with that one too, so on a build targeting another release the
  compliance level read from 'pom.xml' was right and the class library was not:
  a method that release does not have was completed and accepted in the buffer,
  then rejected by the real build.

  Every JDK `mise` has installed is now declared to the server as an execution
  environment, derived from `mise ls java --json` rather than listed by hand -
  the list by hand had to be edited in two files at once, and forgetting it is
  silent. The server itself starts on the newest installed release through
  `MISE_JAVA_VERSION`, so the day it raises its minimum is an installation and
  not an edit, and `:checkhealth config` reads that minimum out of the launcher
  instead of restating it.

  What no list can cover is the JDK that is not installed at all. For that the
  config asks the server, once the project has been imported, which release it
  compiles against, and warns when no declared runtime answers for it. It also
  warns when nothing was imported: with a failed build import `jdtls` keeps
  answering from a bare JDK at its own release, which made that case
  indistinguishable from a healthy one.

- Reach the config through its real path from the `'c` bookmark of the file
  explorer, as `<Leader>ei` and the other `<Leader>e` mappings already do. It
  pointed at the junction Neovim starts from, where no root marker is reachable,
  so a file opened that way got a second `lua_ls` with no root at all - single
  file mode, in which it publishes no diagnostic.

- Format a file Git does not track yet with `<Leader>lf`, instead of answering
  "No changed lines to format". 'mini.diff' attaches to such a file as well, so
  the check for "no reference here" never fired: it looked at whether there was
  any data, where the state that matters is having a reference text. Everything
  in a file that new is changed, and the whole buffer is what gets formatted.

- Stop `lua-language-server` from reading the three reference configs. They
  define the same `Config` helpers as the one in use, so `gd` on one of them
  offered a choice between 'configs/nvim-0.12/init.lua' and
  'configs/nvim-0.13/init.lua', and the file in use carried six "Duplicate
  field" warnings it had done nothing to earn. A '.luarc.json' at the root of
  the repository now keeps them out of the workspace.

- Fold a file opened with `<CR>` from a hunk the way the same file folds when
  opened by hand. The fold options inherited from the patch were dropped after
  the file was loaded, and `<` reads the global value back, so the drop also
  undid what the ftplugin of that file had just set: a Lua buffer reached this
  way folded by indentation, while opening it normally folds it by tree-sitter.
  They are dropped before the file is loaded now, which leaves its own ftplugin
  the last word.

- Keep the fold settings of a Git patch, and the alignment of `<Leader>gb`,
  inside the windows they were meant for. Written with `vim.wo`, they moved the
  global value too, so one `:Git diff` left every window opened afterwards
  folding by `MiniGit.diff_foldexpr()` at 'foldlevel' 3, and one blame bound
  every later window to scroll with the others. It also took with it the
  restore in `show_at_cursor()`, which reads the global back: the file opened
  with `<CR>` from a hunk kept the fold settings of the patch instead of
  dropping them.

## 2026-09-08

- Keep the fold settings of a Java buffer and of an Angular template inside the
  buffer they were meant for. They were written with `vim.wo`, which for an
  option of sole window scope writes like `:set` and moves the global value
  too, so after the first Java file every window opened afterwards started with
  `foldmethod=expr` and the tree-sitter 'foldexpr' - on a buffer whose parser
  may not even be installed. `after/ftplugin/markdown.lua` was already right,
  going through `:setlocal`.

- Turn 'list' off where its indicators mark nothing worth marking: the quickfix
  and location list windows, which share the `qf` filetype and are what
  `<Leader>eq` and `<Leader>eQ` open, and the plain text buffers of a '*.txt'
  file. A quickfix entry is a line rendered from a position and a message, so
  'listchars' describes that rendering rather than the code it points at; prose
  has no tab-among-spaces to give away. Everywhere else 'list' stays on, as
  'plugin/10_options.lua' sets it. A '*.txt' file inside a 'doc/' directory is
  `help` and is not affected.

- Reference the commit `<Leader>rh` reviews, so that the files it opens are read
  against it. The revision picked from the Git log becomes the 'mini.diff'
  reference text as the review is opened, which is what pressing `<Leader>gr`
  and finding the same commit a second time did by hand: hunk navigation, the
  hunk textobject and the overlay then work on the change every file of the
  review received since then. `<Leader>rc` puts back the reference that was
  there before, unless it was changed by hand while the review was open - that
  is a decision about what to read against, and closing a tabpage does not undo
  it. A review named from the command line references its revision too, ranges
  such as `main...` excepted: they name a set of commits and not a state, so
  every file falls back to the Git index. `Config.review.unstaged()` and
  `Config.review.staged()` set no reference, the index being what they are read
  against already.

- Say why a patch is not shown in `<Leader>gd`, `<Leader>ga`, `<Leader>gh` and
  their buffer scoped counterparts, which now go through
  `Config.git.diff_unstaged(buf_id)`, `Config.git.diff_staged(buf_id)` and
  `Config.git.diff_commit(buf_id, rev)` instead of running `:Git diff`
  themselves. Two cases had no answer: on a working tree with nothing changed
  'mini.git' opens no window and says nothing, which reads as a mapping that
  does not work, and outside a repository it answers with the whole usage
  message of `git diff --no-index`, over two hundred lines of it. Both are now
  the single line the `<Leader>r` group already gave - `No change to show not
  staged`, `No change to show since abc1234 -- 41_git.lua`, `Not inside a Git
  repository` - and a Git which fails for any other reason is reported as it is,
  naming the command as it was run. What it costs is a second run of Git, with
  `--quiet` so that it stops at the first difference instead of formatting
  a patch nobody asked for yet.

- Add `<Leader>rd` and `<Leader>ra` to the review group, the two sets Git names
  without a revision: the files changed and not staged yet, and the ones already
  staged. They are the counterparts of `<Leader>gd` and `<Leader>ga`, which show
  the same two sets as a patch. Neither picks anything: both are read while the
  change is being written, and open right away.

- Rename `<Leader>rg` to `<Leader>rh`, so that the second key of a review is
  always the one its patch has in `<Leader>g`: `<Leader>rd` reads what
  `<Leader>gd` shows, `<Leader>ra` what `<Leader>ga` shows, and `<Leader>rh`
  what `<Leader>gh` shows - the files changed since a commit picked from the Git
  log. Reading a change as a patch and reading it in its files are then the same
  two keys with the first one changed. The rule the group was added with - the
  second key names the source - held only while Git was the single source of
  one review, and would have made three Git reviews share the key `g`; a source
  which is not Git still gets a key named after itself. `<Leader>rg` is gone
  rather than kept as an alias, an alias being the second thing to remember that
  the rename exists to remove.

- Add `Config.review.unstaged(pathspec)` and `Config.review.staged(pathspec)`
  next to `Config.review.git(rev, pathspec)`, which is what the two mappings
  call. They take the same pathspec argument, so a review can be narrowed to
  a part of the tree from the command line: `:lua Config.review.staged('*.md')`.
  What asks Git now takes the arguments which select the files rather than
  a revision, and the label the review is named by rather than deriving it: the
  three sources say `since abc1234`, `not staged` and `staged` in every message
  they print, and the error still names the command as Git was given it.

- Add `<Leader>r`, a review group of its own, and `<Leader>rg` as the Git way
  into it: the files changed since a commit picked from the Git log are loaded
  into the argument list of a new tabpage and opened as buffers, so a change is
  read next to the code that stayed and not only as a patch. `:next` /
  `:previous` walk it, `:argdo` runs over all of it, and the global argument
  list is left alone. It is a group rather than one more `<Leader>g` mapping
  because what its entries share is how the files are opened, not what named
  them: the second key names the source, and Git is only the first one.
  `<Leader>rc` ends the review, closing the tabpage and dropping the buffers it
  opened while leaving alone the ones that were already there - `:tabclose` does
  only the first half, and 'mini.tabline' shows every buffer left listed.

- Add `Config.review` in the new 'plugin/43_review.lua', which is what that
  group calls. `Config.review.open(paths, label)` takes any list of paths - the
  whole contract a source has to meet - and `Config.review.close()` undoes it,
  dropping the buffers the review opened and no others. `Config.review.git(rev,
  pathspec)` is the Git source: it skips the picker and takes any revision
  expression Git understands, so a branch against its merge base is
  `:lua Config.review.git('main...')` and a single commit is
  `:lua Config.review.git('abc1234~..abc1234')`. The second argument narrows the
  review to a Git pathspec - a directory, a glob, or a list of them, read from
  the root of the repository - which no mapping passes and the command line
  reaches: `:lua Config.review.git('main', 'configs/')`. `Config.git.root()`
  joins the Git API so that the two files agree on where a repository begins.

- Take the buffer to act on as a `buf_id` in `Config.git.log()`,
  `Config.git.diff_commit()` and `Config.git.toggle_diff_ref()`, in place of the
  `'buf'` scope string, and put it first as `:h nvim_buf_get_name()` and every
  other buffer function of Neovim does. `nil` is the whole repository, `0` the
  current buffer, and a number any other buffer - which the scope string could
  not name at all. `Config.git.set_diff_ref()` swaps its two arguments to match,
  and the buffer scoped log no longer passes `-- %:p`: it writes out the path of
  the buffer it was given.

- Pick the commit to review from the Git log in `<Leader>gh` / `<Leader>gH`,
  instead of counting commits back from `HEAD`. The patch now covers everything
  changed since the picked commit, and the list of `<Leader>gH` holds only the
  commits which touched the current file. `3<Leader>gh` is gone, as is the
  `[count]` of `<Leader>gr` / `<Leader>gR`: a revision is chosen by subject
  everywhere, and named by hash through the `rev` argument the two functions now
  take (`:lua Config.git.toggle_diff_ref(nil, 'HEAD~3')`).

- Rename `Config.git.diff_head()` to `Config.git.diff_commit()`, which is what
  it does now that the commit is picked rather than reached by distance.

- Name the enclosing function in the hunk headers of a Lua diff, through the
  built-in driver asked for in '.gitattributes'. Without it Git walks back to
  the first line starting in column 0 - the mapping which happens to sit above
  the change, truncated at 80 characters - and every patch of this config,
  `<Leader>gd` included, was headed by something unrelated to what it shows.

## 2026-09-06

- Advise pinning `ngserver` in the project it belongs to. The server loads the
  Angular language service from the project's 'node_modules', so its major is a
  property of the checkout and not of the machine: `:checkhealth config` now
  gives the `mise use` line to run in the project root, and treats the global
  install as the fallback for a project that pins nothing.

- Load `purplehue`, this config's own color scheme, instead of `catppuccin`. The
  scheme is generated into 'colors/purplehue.lua' and documented as the one this
  fork ships, but 'plugin/40_plugins.lua' asked for `catppuccin` by name while
  the plugin providing it stayed commented out - so Neovim quietly loaded the
  copy bundled in its own runtime. The visible cost was `ColorColumn`, drawn at
  a contrast of 1.07:1 against `Normal`, which made the 85 column ruler
  effectively invisible; under `purplehue` the same ruler sits at about 2.16:1.

## 2026-09-05

- Read a '*.component.html' inside an Angular project as an Angular template
  and not as a web page. Neovim recognises the `htmlangular` filetype only by
  reading the file for `@if` or `*ngIf`, so a template made of `{{ }}` bindings
  alone stayed `html` - with the wrong parser and the wrong server.

- Highlight Angular templates with tree-sitter, wherever they are written.
  The `angular` parser knows `{{ }}`, `*ngIf`, `(click)` and `[prop]`;
  `typescript`, `html`, `css`, `scss` and `json` cover the other files a
  component is made of. A template written inline in the `@Component`
  decorator is parsed too, through an injection into the backtick string,
  and so are inline `styles`.

- Attach `angularls` and `ts_ls` to Angular buffers. The first is the only
  one that type checks a template against its component class; the second
  is what makes a '.ts' file behave like TypeScript at all. `ngserver` has
  to be the same major as the project's Angular, and `:checkhealth config`
  now says which one that is.

- Make `:make` compile an Angular project and fill the quickfix list, in a
  TypeScript buffer and in a template alike, through the new `ngc` compiler
  plugin. `tsc`, the one Neovim ships, does not read templates and reports
  nothing for an error inside one; the Angular compiler reports it at its
  line and column in the '.html' file, and `]q` now jumps there.

- Format the files of an Angular project with `prettier` on `<Leader>lf`,
  which is what such a project already runs in CI and the only one that
  reads its '.prettierrc'. Without it the mapping fell back to whichever
  server answered first, and to its own rules.

- Report the Angular toolchain in `:checkhealth config`: Node, `ngserver`,
  `typescript-language-server`, `prettier`, the parsers, whether the
  project's 'node_modules' is there at all, and the Angular major the
  language server has to match.
- Parse Java with tree-sitter, and the 'pom.xml' of a Maven project with the
  `xml` parser: highlighting, folds and textobjects stop falling back to the
  legacy syntax files.

- Attach `jdtls` to Java buffers, with the settings whose default leaves them
  off: the build configuration reread without asking, the sources of a
  dependency downloaded so that `<Leader>ls` lands in real code instead of a
  decompiled stub, and the signature help 'mini.completion' shows while typing
  a call. The server is installed with `mise`; `:checkhealth config` has the
  command.

- Build and test Java from the editor: `:make` in a Java buffer now runs the
  build tool of the project - `maven` under a 'pom.xml', `ant` under a
  'build.xml', `javac` for a file that belongs to no build - so compilation
  errors arrive in the quickfix list with their file, line and column, and
  `]q` walks them. Java buffers also indent by four, as the language does, and
  fold by class and method.

- Report the Java toolchain in `:checkhealth config`: which JDK this session
  sees and from where, whether it is recent enough for the server, `javac`,
  `mvn`, the language server with the `mise` line that installs it, the Python
  its launcher needs, and whether the two parsers are installed.

- Show the full first line of a version in `:checkhealth config`. A program
  printing several CRLF lines left a carriage return in the middle of the
  report and broke the entry in two.

## 2026-09-04

- Attach `lua_ls` to Lua buffers: the server was configured in
  'after/lsp/lua_ls.lua' but never listed in `vim.lsp.enable()`, so every
  `<Leader>l` mapping either did nothing or reported that no server supports the
  method. Its settings now know about this config: Neovim's API and 'mini.nvim'
  in `workspace.library`, `Config` among the declared globals, and the module
  path Neovim itself uses to resolve a `require()`.

- Format Lua with `stylua` on `<Leader>lf`. It reads the '.stylua.toml' at the
  root, so the editor and the check required before a commit apply the same
  rules; the LSP fallback used neither.

- Report the Lua toolchain in `:checkhealth config`: the language server with
  its version, and whether the tree-sitter parser is installed.

- Format only the lines that changed, in every language: `<Leader>lf` now runs
  the formatter over the hunks 'mini.diff' reports against its reference
  instead of over the whole buffer, so a one line fix stops arriving as a
  reformatted file. `<Leader>lF` formats everything when that is the intent,
  and a Visual `<Leader>lf` still formats the selection. The rule lives in
  'plugin/42_format.lua', behind `Config.format`.

- Open the config from its real path in every `<Leader>e` mapping. Through the
  junction that `:h stdpath()` reports, no root marker is reachable, so a second
  `lua_ls` was starting with no root - in single file mode, where it publishes
  no diagnostics at all.

- Set 'textwidth' to 85 in Lua buffers, the `column_width` of '.stylua.toml',
  so 'colorcolumn' draws the limit that `stylua --check` enforces and `gq`
  reflows comments to it.

## 2026-09-03

- Make the Git workflow a part of its own, 'plugin/41_git.lua', reachable
  through a single `Config.git` API: the revision toggles of `<Leader>gr` and
  `<Leader>gR`, the log of `<Leader>gl`, the `HEAD~N` patch of `<Leader>gh`,
  the blame of `<Leader>gb`, the 'lazygit' window of `<Leader>tl` and the
  upstream merge of `<Leader>ou`. They used to be locals of the file that
  happened to define them, split between 'plugin/31_git.lua' (now gone) and
  'plugin/20_keymaps.lua', where mappings now carry no logic at all.

- Configure 'mini.diff' and 'mini.git' in 'plugin/30_mini.lua' again, with
  every other MINI module. Their `setup()` had followed the Git integration
  out of that file, which made the one place to look for a module setup two.

- Open a file from a patch (`<CR>` or `gF`) below the file opened before it,
  instead of giving each of them a column of its own at the far right. Only
  the first one takes that column; the ones after it share it, one under the
  other, so that no file ends up too narrow for the code it shows.

- Read a file opened at some commit (`<CR>` or `gF` inside a patch) as the
  change that commit made to it: the state right before it becomes the
  'mini.diff' reference of that buffer alone, so `[h` / `]h`, `gh` and the
  overlay work there. Until now 'mini.diff' was not even enabled in those
  buffers - they hold a copy, not a file - and `]h` answered with an error.

- Put the cursor on the line asked for when a patch entry is opened with
  `<CR>` or `gF`. The window is moved and resized before it is ever drawn, so
  Neovim pulled the cursor back into the lines its height could show: the
  first file of a patch looked right and every file after it landed on the
  last visible line.

- Open the references a Rust code lens counts. 'nvim-lspconfig' tells
  rust-analyzer that the client implements `rust-analyzer.showReferences` and
  then registers only `runSingle`, so running an "N implementations" or
  "N references" lens answered that the server does not support the command.
  The locations the server already sent now go to the quickfix list, or
  straight to the place when there is only one.

## 2026-09-02

- Ask language servers for code lens and show them above the code they belong
  to. `<Leader>ll` existed but had nothing to run, because Neovim never
  requested any: the reference and run counts a server offers were simply not
  there. Enabled once for every server and every buffer, not per language.

- Highlight as SQL the query inside the `sqlx` macros, which the crate checks
  against the database while compiling and the editor showed as a grey string.
  It covers `query!`, `query_as!` and their file and unchecked variants,
  written either as `sqlx::query!` or bare, and it needs the `sql` parser,
  which is now installed for this alone.

- Format Rust with `rustfmt` on `<Leader>lf` instead of through the language
  server: same program, same version and same 'rustfmt.toml' as the command
  line and CI. It is the first entry of `formatters_by_ft`, which was empty.

- Stop 'mini.pairs' from closing a single quote in Rust buffers, where `'`
  opens a lifetime rather than a string: typing `&'` used to give `&''` and the
  extra quote had to be removed in every `&'a str` and `<'a, T>`. Double quotes
  keep pairing, and a character literal is typed in full.

- Add `:checkhealth config`, which answers what the config assumes about the
  machine it runs on: whether Git, ripgrep, lazygit, StyLua and the
  `tree-sitter` CLI are reachable and at which version, which Rust toolchain
  answers in this session, the versions of `rustc`, `cargo`, `rust-analyzer`
  and clippy, and whether the `rust` and `toml` parsers are installed rather
  than merely available. Every warning carries the command that fixes it.

- Enable tree-sitter for `rust` and `toml`: structural highlighting, folds by
  structure, and the textobjects of 'nvim-treesitter-textobjects' now work in
  Rust buffers and in `Cargo.toml`, which in a Rust project is read as often as
  the code. Building a parser needs the `tree-sitter` CLI, installed with
  `mise use -g tree-sitter@latest`; without it 'nvim-treesitter' reports that it
  cannot run `tree-sitter` and the parser stays missing.

- Attach `rust-analyzer` to Rust buffers, configured in
  'after/lsp/rust_analyzer.lua'. It reports `clippy` lints while typing instead
  of only in CI, expands procedural macros so that the code inside
  `#[tokio::main]` stops being reported as errors, and leaves off the "Debug"
  code lens, which 'nvim-lspconfig' announces without a handler behind it.
  Install the server with `rustup component add rust-analyzer rust-src`; until
  then nothing changes. This is also the first entry in `vim.lsp.enable()`,
  which was empty.

- Group the Git state and functions of the config under `Config.git`:
  `Config.git.diff_ref`, `Config.git.set_diff_ref()`, `Config.git.blame` and
  `Config.git.toggle_blame()`. They used to sit next to the loading helpers in
  the global context, where nothing told them apart from the rest of it.

- Move 'mini.diff', 'mini.git' and the Git integration built on them out of
  'plugin/30_mini.lua' and into 'plugin/31_git.lua'. Reading the repository had
  grown to a third of the file for two modules out of thirty three, and to
  almost every line by which that file differs from upstream: keeping it apart
  makes both files shorter to read and a merge from 'minimax' smaller.

- Write who last changed the current line at the end of that line, instead of
  reading it in the window of `:Git blame`: the annotation follows the cursor
  and disappears while the buffer has unsaved changes, as `git blame` counts the
  lines as they are on disk. It starts off and `<Leader>gb` turns it on and off,
  while blaming the whole file at once stays `:vertical Git blame -- %:p`.

- Place what `<CR>` opens inside a Git patch by what it is: a commit goes full
  width below the log it was read from, while a file goes into a full height
  column at the far right, pushing the files opened before it to the left. Both
  used to open as a vertical split of the window they were read from, which left
  the log squeezed between them. The column holding the Git output is 85 columns
  wide, the width the config files themselves are written to, so that what is
  left of the screen goes to the file instead of to half a screen of blanks.

- Run `<CR>` and `gF` of a Git patch from the root of the repository, as the
  paths written in a patch are relative to it while 'mini.git' resolves them
  against the current directory. Below the root - where `setup_auto_root()`
  leaves it inside this config - opening an entry of a patch against the working
  tree failed with `E484: Can't open file`.

- Pass the absolute path (`-- %:p`) to the buffer scoped Git commands
  (`<Leader>gA`, `<Leader>gb`, `<Leader>gD`, `<Leader>gH`, `<Leader>gL`), which
  answered with an empty output whenever Neovim was started below the root of
  the repository: `:Git` runs from that root, while `%` expands relative to the
  current directory.

- Turn `<Leader>gr` and `<Leader>gR` into toggles of the 'mini.diff' reference
  text, the first for every buffer and the second for the current one only, so
  that the uppercase key narrows the scope as it does everywhere else. Restoring
  the Git index no longer has a mapping of its own: pressing the same key again
  does it. The reference in use is readable in `Config.diff_ref` and
  `vim.b.diff_ref`, and settable with `Config.set_diff_ref()`.

- Pick the referenced revision from the Git log when `<Leader>gr` / `<Leader>gR`
  are pressed without a `[count]`, so that a commit can be referenced by hash and
  not only by distance from `HEAD`. `1<Leader>gr` is the previous behavior.

- Fail with an error when applying a hunk (`gh`) while a revision is referenced,
  instead of silently staging it against the Git index.

- Add `<Leader>ou`, which fetches the `minimax` upstream remote, asks before
  merging it into the local branch and reports the outcome, so keeping the fork
  current no longer needs a shell session.

- Set `'smoothscroll'`, so that scrolling past a wrapped line moves by screen
  line instead of skipping all of its screen lines at once.

- Add `'nvim-pack-lock.json'` as the first root marker of `setup_auto_root()`, so
  that the working directory becomes the config in use rather than the whole
  fork, keeping the other `configs/` directories out of searches and pickers.

## 2026-08-31

- Add the `nvim-language-support` skill under '.claude/skills/': the procedure for
  adding support for a language, platform or format, with a catalogue of what
  Neovim can be made to do for a language and a reference for Rust. (Skills now
  live under '.omp/skills/'; this entry records where they were added at the
  time, unedited.)

- Adopt `mise` as the way external dependencies (language servers, formatters,
  linters, language runtimes) are declared and installed.