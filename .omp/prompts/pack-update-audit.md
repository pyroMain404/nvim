---
description: Audit plugin updates after vim.pack.update() and report what the config must change
---
# Task

The user ran `vim.pack.update()`. Audit the update against this config. Report findings. Do not edit files unless the user asks.

Input: the lockfile diff. `$ARGUMENTS` may add focus or a pasted update report.

# Procedure
1. Read the `AGENTS.md` rules. Use English and ASD-STE100 in the report text, unless the user writes in another language.
2. Read `git diff nvim-pack-lock.json`. Each changed `rev` gives one plugin with revision before (`-`) and after (`+`). This is the list of updated plugins.
   - If the lockfile has no diff, the update is already committed. Use `git log -p -3 -- nvim-pack-lock.json` to find the last change.
   - A pasted update report replaces this step.
3. List every `HACK:` marker with `grep 'HACK:'`. Each HACK ends with a revision and a lock date. This is the retest set.
4. Confirm the plugin clones are at the "after" revision. Use `git -C <nvim-data>/site/pack/core/opt/<name> log --oneline -1`. Get the pending commits with `git -C <dir> log --oneline <before>..<after>`.
5. Spawn one read-only `scout` task for each updated plugin. Put all tasks in one `tasks[]` batch.
6. Give each scout the shared context and its own slice (see "Scout slices"). Do not give it a plan for other slices.
7. Wait for all scouts. Do not poll.
8. Check each claim that would lead to a config change. Read the config lines and the upstream diff yourself. Scouts are often wrong about HACKs.
9. Write the final report (see "Report").

# Shared context for each scout

- Goal: find breaking changes, fixes to apply, upstream patches that resolve a HACK, and useful new features.
- Plugin path: `<nvim-data>/site/pack/core/opt/<name>`. Use `git -C <dir> log/diff/show <before>..<after>`.
- List the HACK locations in this config.
- Read-only. Cite `file:line` and the upstream commit hash.
- Report only findings with evidence. List "no impact" in one line. Maximum 40 lines.

# Scout slices

| Slice | Compare against |
|---|---|
| mini.nvim | `plugin/30_mini.lua`, `lua/config/git/*`, pick and keymap HACKs, new `config.mappings.*`, doc changes |
| nvim-treesitter and friendly-snippets | `lua/config/toolchain.lua` parsers, `after/queries/**`, `after/snippets/**` |
| nvim-lspconfig | `after/lsp/*.lua`, servers enabled in `toolchain.lua`, HACKs in `lua/config/lsp.lua` and `after/lsp/ts_ls.lua` |
| render-markdown.nvim | `lua/config/markdown.lua` HACKs, setup in `plugin/40_plugins.lua`, table history in `CHANGELOG.md` |
| obsidian.nvim (upstream) | `lua/config/obsidian.lua` HACKs, setup in `plugin/40_plugins.lua`, `<Leader>lr`, plugin `CHANGELOG.md` |

Add or remove slices to match the plugins in the report.

# Report

Use these sections in this order:

1. Breaking changes that affect this config. Say "none" if none.
2. HACK status in a table: location, resolved or kept, evidence. A HACK is resolved only when upstream code shows it.
3. Fixes to apply. Mark each as required or optional.
4. Useful new features. Give the option name, the commit, and the cost (changed muscle memory needs a `CHANGELOG.md` entry).
5. Last lines: what you did not run, and the risk.

# Rules

- Never trust a scout claim about a HACK without reading the upstream diff. A documentation change is not a code fix.
- Retest before you delete a HACK. After a retest, update the revision and date in the HACK comment.
- Do not apply a change in this prompt. Wait for the user.
- Follow the `nvim-config-testing` skill for any later verification. One commit does one thing.
