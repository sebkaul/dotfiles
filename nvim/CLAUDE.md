# nvim — context for Claude

Read `README.md` in this folder first: it has the goals, the step table and
the Lua notes per step. This file is the part the README doesn't say: how we
work and where we left off.

## How we work

- **The user is learning, not just collecting a config.** Claude has written
  almost all of the code so far, so every change comes with an explanation: what
  it does, the Lua or Neovim idea behind it, and how to check it (`:verbose
  map`, `:lua =...`, `:help ...`). Keep the teaching comments in the files.
  They are deliberate, so don't strip them as clutter.
- **The user wants to be hands-on from step 2 onward** (asked 2026-11-16).
  They can't read keymap/Lua syntax well yet. So: explain a concept and its
  syntax first, let the user write or type the lines, then review. Don't
  write a whole step yourself unless asked. Decode syntax piece by piece
  (what `"x"`, `<cmd>...<CR>`, `{ desc = ... }` mean) rather than assuming it.
- Prefer the built-in machinery (`vim.pack`, `vim.lsp.config`) over plugins and
  wrappers unless there's a concrete reason (see README Goals).
- One step = one sub-issue of #13 = one commit on `feat/13-nvim-from-scratch`,
  message `feat(nvim-new): <topic> (#N)`. One PR for the whole rebuild, opened
  later. No PR exists yet.
- **Merge that PR with "Create a merge commit", NOT squash** (overrides the
  global squash habit). The user wants the per-day commits (13, 15, 16 Nov
  2026, ...) to show on their GitHub contribution graph, and squashing
  collapses them into one commit dated on the merge day.
- After each step, update the README: the step table status, the Layout tree,
  and a "Lua and Neovim notes" paragraph for that step.
- Run it with `nvim` (`nv` is an alias for it). Quick check that it loads
  with no errors: `nvim --headless -c 'qa'`
- The old config lives in `../nvim-old` (stowed to `~/.config/nvim-old`),
  runs with `NVIM_APPNAME=nvim-old nvim`. Archive only; don't change it.
- Commits after the cutover use the scope `feat(nvim): ...`.
- This file and the README are kept out of `~` by `.stow-local-ignore`.

## Where we are

Update this section at the end of every session.

- **Done:** steps 0–7 (#14 setup, #15 options, #16 keymaps + autocmds,
  #17 vim.pack + tokyonight, #18 treesitter, #19 fzf-lua, #20 mini.files,
  #21 split + file movement). Clipboard: option 2 (no
  `unnamedplus`, explicit `"+y`/`"+p`).
- Treesitter notes: nvim-treesitter `main` branch (the rewrite); not done yet
  (maybe later): folds, indentexpr (experimental), a `PackChanged` autocmd
  that runs `:TSUpdate` automatically. Until then, after `vim.pack.update()`,
  run `:TSUpdate`. The user hit "one error" while setting it up (2026-11-16)
  but didn't paste it, and Claude couldn't reproduce it (health all green). If
  it comes back, ask for the `:messages` output.
- Step 5 done (#19): fzf-lua, keymaps `<leader>f{f,r,s,c,b,h,k}` in
  the plugin file. The user decided plugin keymaps stay next to the plugin, not
  in keymaps.lua. Split done 2026-11-20 (user did it): `lua/plugins/<name>.lua`,
  each with its own `vim.pack.add` + setup + keys, loaded in order by
  `lua/plugins/init.lua`. A new plugin = new file + one line in that list.
  (`plugins.lua`, the old combined file, was deleted by the user 2026-12-09.)
  The old combined file sat at `lua/plugins/plugins.lua`, unused (not in the
  init.lua list); the user may delete it.
- Step 6 done (#20): mini.files replaced oil (oil removed with
  `vim.pack.del`; the user keeps the commented-out oil block, their call).
  Gotcha met: a non-breaking space (AltGr+Space, Norwegian layout) broke Lua.
  The user does NOT want `nbsp:none` in Hyprland; don't bring it up again.
- Step 7 done (#21): `<C-h/j/k/l>` for nvim splits only (no tmux crossing;
  tmux panes stay on prefix+o / prefix+q+number, vim-tmux-navigator dropped),
  Enter = `go_in_plus` in mini.files, `<leader><leader>` alternate file,
  `<leader>fm`/`<leader>fj`. Harpoon: try UPPERCASE marks first, add harpoon2
  only if the user misses it.
- **Practice feedback (2026-11-17):** little practice yet, but everything
  tried worked. Favourites: `<leader><leader>`, marks (incl. the default
  ones), `<C-o>`/`<C-i>`. Ready for step 8 (LSP), not started yet.
- **Wishlist** (README "Wishlist" table): theme rework, LaTeX live preview
  (VimTeX + zathura), images (snacks.image, Ghostty), databases (dadbod),
  which-key/mini.clue, undotree, markdown rendering. The user asked about
  these on 2026-11-17; no issues created yet. Suggest key hints early.
- The user wants **at least one commit per day** they work on this (for the
  contribution graph). Make sure each session ends with a commit.
- **Step 8 (#22), LSP: done.** 16 servers in `lsp/` (Lua, Python, JS/TS,
  HTML, CSS, JSON, bash, C/C++, Rust, Go, YAML, TOML, Markdown, LaTeX, Typst,
  Docker); Claude wrote the 9 added on 2026-11-20 (boilerplate). Not in the
  Arch repos, so left out: Java (jdtls, AUR), SQL, PHP, Nix, ... `lsp.lua`
  enables only servers whose `cmd[1]` is executable. Diagnostics pickers
  `<leader>fd` / `<leader>fD`. Gotchas met: `K`/`gd` before attach give
  non-LSP fallbacks; a second map on the same keys silently wins (`fj`).
- **`packages.txt`** (stow-ignored) lists every pacman dependency. Keep it in
  sync with every new server/tool. Install line is in the README.
- **Step 9 (#23) is re-scoped by the user:** autopairs + Enter between
  brackets (mini.pairs) done 2026-11-20; **no completion popup yet** ("for
  later"). Scroll-left autocmd now also on `CursorMovedI` (o / Enter).
- **which-key done 2026-11-20** (`lua/plugins/whichkey.lua`, preset helix,
  groups f/s/t/e/o). New `<leader>` prefixes need a `group` entry there.
- **Step 10 (#24) formatting done 2026-11-21:** conform.nvim, format on save
  (500 ms), stylua/ruff_format/prettier/shfmt(-i 4), LSP fallback for
  C/Rust/Go/TOML, `<leader>cf`, `.stylua.toml` (4 spaces). Whole config
  reformatted once in its own commit. `:noautocmd w` = save without formatting.
- **#24 linting done 2026-11-24:** no lint plugin; `ruff server` as a 17th
  LSP (`lsp/ruff.lua`), ruff's hover disabled in LspAttach so `K` shows only
  pyright. Diagnostics: severity_sort, float with source, `<leader>cd`.
  Other languages lint through their servers (shellcheck via bashls, ...).
  Step 10 / #24 complete.
- **2026-11-25:** `<leader>of` toggles format on save (`vim.g.disable_autoformat`,
  `format_on_save` as a function). `.stylua.toml` has
  `collapse_simple_statement = "FunctionOnly"` (user wants one-line
  `function() x() end` maps). Explained ignore comments per tool.
- **#25 git, part 1 done 2026-11-25:** gitsigns (`lua/plugins/git.lua`),
  `]h`/`[h`, `<leader>g{p,r,s,b,d}`.
- **#25 part 2 done 2026-11-27:** lazygit in a floating terminal on
  `<leader>gg` (no plugin; jobstart term=true, on_exit closes + checktime).
  `<leader>ox` toggles diagnostics, `[diagnostics off]` prepended to the
  default statusline. `DiagnosticUnnecessary` cleared (whole unused function
  was dimmed while writing; user found it very annoying).
- The user turned `collapse_simple_statement` back OFF themselves (commit
  89ded38, their own commit message). Its comment there ("Turn off
  autoformatting on each save") is inaccurate; mentioned to the user.
- **For #26 (statusline/theme):** the user noticed the inconsistency that
  `[diagnostics off]` is persistent but format-off only notifies. Build a
  proper statusline then (both indicators, maybe git branch).
- **Explorer switched to yazi 2026-11-30:** `<leader>ee` runs yazi in
  `--chooser-file` mode through the shared `lua/config/float.lua` module
  (also used by lazygit). Chosen file: PDF → zathura, image → imv (via
  `file --mime-type`; xdg default for PDF is brave, so not vim.ui.open),
  else `:edit`. mini.files kept commented out (user wants to be able to go
  back). Lesson: lua_ls flags undefined *globals* but not typo'd *fields*
  (`vim.fn.fnameescaoe`); use `K` on new names.
- **Git status in yazi done 2026-12-02** (in `../yazi`): git.yazi via
  `package.toml` + `init.lua` + two prepend_fetchers. `plugins/` is
  gitignored; `ya pkg install` restores it. #25 (git) is complete.
- **#23 done 2026-12-02:** built-in LSP completion, names only, letters
  added to triggerCharacters (not for marksman/texlab/tinymist),
  completeopt menuone,noselect,popup. `<Tab>` expr map: accept (first item if
  none selected) / snippet jump / Tab. No plugin, no buffer words.
- **Undotree done 2026-12-02:** `:packadd nvim.undotree`, `<leader>u`.
  The user pressed `o` in yazi expecting "create" (mini.files habit); in yazi
  `a` creates, `o` opens. Kept yazi's keys.
- **Todo list done 2026-12-02:** `lua/config/todo.lua` (no plugin), `<leader>T`,
  file in `~/.local/share/nvim/todo.md` (not in git; could move to the
  private repo if the user wants it synced). `float.lua` now has
  `M.window(buf, size)`. The `row = lines - width` bug came back once when
  retyping; watch for it.
- **#26 part 1, statusline done 2026-12-03:** `lua/config/statusline.lua`
  (`%!` + `render()`), branch, file, both off-flags, diagnostic counts,
  line:col. `<leader>of` no longer notifies. The user wants **more colors**
  in it (branch, bold file, maybe a mode block): do that with the theme.
- **#26 part 3, render-markdown done 2026-12-04** (`lua/plugins/markdown.lua`,
  `<leader>om`). Todo float now opens before `bufload` so it renders.
  The todo file stays local (outside the repo); user is fine with that.
- **Theme (part 2), user's wishes:** rework the theme, more statusline
  colors, and maybe switch themes *dynamically* (time of day, system
  dark/light, per project/filetype). Ask which conditions.
- **LaTeX done 2026-12-04:** VimTeX + zathura (`lua/plugins/latex.lua`),
  defaults only; everything worked incl. Ctrl+click. The user will tune it
  when they move off Overleaf. latexmk came with `texlive-binextra`.
- **Images done 2026-12-07:** `lua/plugins/snacks.lua` (was image.lua; snacks.nvim, only
  `image` enabled) + `allow-passthrough on` in `tmux/.config/tmux/tmux.conf`.
- **dadbod done 2026-12-07** (`lua/plugins/database.lua`, `<leader>D`,
  auto-execute table helpers). Part 3 / wishlist complete. `o` in the
  sidebar opens but keeps the cursor there (FileType `dbui` autocmd,
  feeds `<Plug>(DBUI_SelectLine)`); Enter still jumps. Done 2026-12-08.
- **#27 C, 2026-12-09:** `~/.clang-format` package (LLVM, 4 spaces),
  `~/c-test` playground (hello.c + compile_flags.txt, not in git),
  `<leader>r` run key (`lua/config/run.lua`, C flags from compile_flags.txt),
  `<leader>ec` yazi in config folder. The user knows no C; keep C itself light.
  Yazi Enter on a folder now browses into it (was netrw). cwd changes only
  on `<leader>cp` (project root) / `<leader>c.` (file's folder); the
  automatic BufEnter version was too loose (user's call). Statusline shows it.
  `<leader>m` build -> quickfix, `q` closes qf/help, done 2026-12-10.
  nvim-dap moved to the README wishlist (user's call). **#27 complete.**
- **#26 part 2, theme (2026-12-10):** candidates installed for a live
  comparison (`<leader>ft`), transparency via a `ColorScheme` autocmd for every
  theme. Dynamic switching moved OUT to **issue #30** (system-wide live theming,
  own branch `feat/30-system-theming`, not started; don't work on it here).
  Rule meanwhile: no hardcoded hex colors in our UI; link to theme groups.
- **Start page done 2026-12-14** (snacks dashboard in `lua/plugins/snacks.lua`):
  cat GIF (`assets/dashboard.gif`: 120 px, full frames, transparent background,
  `dispose=Background`), thick fading line, "NEOVIM" in ANSI Shadow (top row
  cyan -> bottom row blue, shadow chars darker), recent files + projects (5
  each) between dashed fading lines, keys as 2 compact rows pinned to the
  bottom (`hidden = true` items + `key_rows`). `sections = { page }`: page()
  computes the layout from the window height; when the cat doesn't fit, the
  lists shrink 5 -> 2 first (2026-12-16, Ghostty not fullscreen ~45 lines), the
  cat is left out below ~43 lines. Fades blend theme groups toward
  `vim.g.theme_bg` (saved in colorscheme.lua before transparency clears it).
  chafa gotchas: `--probe off` (froze), `--animate on --duration inf` (pipe =
  plays once), `| sed` ESC[u -> ESC[H (nv's terminal ignores restore cursor).
  Real pixels can't animate: snacks.image only shows frame `[0]` of a GIF.
  The user liked it ("pretty good"). Start page colors noted on #30.
- **Plan (user, 2026-12-14): cutover (#28) next**, i.e. make nvim-new the
  default nvim. The user mostly opens nv now just to commit something.
- **Statusline colors done 2026-12-15 (#26 leftover):** mode pill (color per
  mode, rounded ends) left, position pill right, project/branch/bold file/`[+]`
  colored, all from theme groups (own `Status*` groups, rebuilt on
  ColorScheme). Inactive windows plain. `showmode` off. #26 complete.
- **Cutover (#28) done and committed 2026-12-15** (needed today so the
  other PC can pull it).
  Done: `nvim-new/` → `nvim/`, old config → `nvim-old/` (via
  `git archive old-nvim-config:...`, tag pushed), data folders renamed,
  `nvim/install.sh` (user wrote it; deleted again 2026-12-18, #31: root
  `install.sh` checklist step 5 has the packages + yazi lines),
  `nv` = `nvim`. Next: open the PR for #13 (merge commit!), then port to the
  other PC (done 2026-12-15). Main merged into the branch 2026-12-17
  (yazi foliate conflict); PR planned for 2026-12-19.
- **Python diagnostics 2026-12-16:** pyright typeCheckingMode off (wrong
  errors from sympy/scipy types), tagged hints kept on purpose (user wants to
  see unused variables; `_` prefix silences intentional ones; the
  `disableTaggedhints` line is commented out, the user's choice). Imports sorted
  on save (`ruff_organize_imports`). Note: commit 3710d7a accidentally included
  the user's half-typed pyright/format edits (Claude ran `git add nvim`); stage
  specific paths when the user is mid-edit.
- **Non-breaking spaces keep appearing, most likely when the user pastes code
  from Claude's output.** Fix: a `BufWritePre` autocmd replacing U+00A0 with
  spaces. Prefer giving code the user can paste anyway, but don't rely on it.
- Also done 2026-11-20: mini.animate scroll-only (80 ms), `<C-d>`/`<C-u>` =
  `12jzz`/`12kzz` (not `<C-d>zz`, which wobbled near the top). The user
  loves `cgn` + `.` for replacing.
- **The user prefers small, spelled-out tasks:** say exactly which file and
  which lines, and explain every line. No puzzles.

## Open questions / flagged by the user

- **Clipboard and registers.** The user wants to use registers and the system
  clipboard well, both inside and outside Neovim. Guide:
  `docs/clipboard-and-registers.md`. Decided 2026-11-16: option 2 (no
  `unnamedplus`, explicit `"+`).
- tmux has no clipboard/copy-mode config yet (`tmux/.config/tmux/tmux.conf`).
  It belongs with step 7 (#21, tmux), or earlier if the clipboard work needs it.

- **Theme customization deferred.** The user likes tokyonight "night" for
  now but wants to iterate on it later (colors, maybe transparency, maybe
  another theme). Do it in step 12 (#26, UI polish) or whenever they ask.
- The user's files are indented with spaces, Claude's with tabs. A formatter
  (stylua, step 10) will make that consistent; no need to fix by hand.

## Environment facts

- Neovim 0.12.6, Arch, Hyprland (Wayland), Ghostty, tmux.
- Clipboard provider: `wl-copy`/`wl-paste` (wl-clipboard). No xclip.
