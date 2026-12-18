# nvim

A Neovim config rebuilt from scratch, one step at a time, to learn Lua and
Neovim internals instead of copying a prebuilt setup. Tracked in
[#13](https://github.com/sebkaul/dotfiles/issues/13).

Built as `nvim-new` next to the old config, then swapped in on 2026-12-15
(cutover, step 14). The old config (josean's setup with lazy.nvim) is kept in
`../nvim-old` and still runs with `NVIM_APPNAME=nvim-old nvim` (also tagged
`old-nvim-config`).

## New machine

```bash
cd ~/dotfiles && git pull
./install.sh        # stows every package, nvim and clang-format included
grep -Ev '^\s*(#|$)' nvim/packages.txt | sudo pacman -S --needed -
ya pkg install      # yazi plugins
nvim                # first start downloads the plugins and builds parsers; restart once
```

The `nv` alias comes with the stowed `.zshrc`. (A separate `nvim/install.sh`
existed for a few days; dropped in #31, the root `install.sh` lists these steps.)

## Dependencies

All programs the config calls (Neovim, git, fzf, ripgrep, every language
server, ...) are listed in `packages.txt`, official Arch repos only. On a new
machine, or after adding a server:

```bash
grep -Ev '^\s*(#|$)' ~/dotfiles/nvim/packages.txt | sudo pacman -S --needed -
```

`--needed` skips what's already installed; `-` makes pacman read the package
names from the pipe. Servers that aren't installed are skipped quietly at
startup (`lua/config/lsp.lua` checks `vim.fn.executable`).

## Running it

```bash
nvim          # or nv (alias for nvim)
```

Config in `~/.config/nvim`; plugins, the todo list, undo history and state in
`~/.local/share/nvim` and `~/.local/state/nvim`.

This folder is a Stow package: `stow nvim` links `.config/nvim` to
`~/.config/nvim`. This README, `CLAUDE.md`, `docs/` and `packages.txt` are not linked (`.stow-local-ignore`).

## Goals

- IDE-like workflow: working go-to-definition and references (LSP was never
  actually started in the old config), completion, diagnostics, formatting.
- A floating file explorer and fast fuzzy file jumping.
- Fast movement between Neovim splits (`<C-h/j/k/l>`); tmux panes keep
  their own keys (prefix + o, prefix + q + number).
- Only built-in machinery where it is good enough: `vim.pack` (Neovim 0.12)
  as plugin manager, `vim.lsp.config` for LSP. No lazy.nvim, no mason, no
  nvim-lspconfig unless there is a reason.
- Languages: Python, JS/TS/HTML/CSS, Lua; C later.

## Layout

```
.config/nvim/
├── init.lua               entry point; only require()s modules, in order
├── .stylua.toml        stylua: 4 spaces, short functions may stay on one line
├── nvim-pack-lock.json    lockfile: exact plugin revisions (never edit by hand)
├── lsp/                   one file per language server (17: lua_ls.lua, pyright.lua, ...)
└── lua/
    ├── config/
    │   ├── options.lua    editor options (vim.o / vim.opt)
    │   ├── keymaps.lua    leader key and general keymaps
    │   ├── autocmds.lua   autocommands (highlight on yank, ...)
    │   ├── lsp.lua        vim.lsp.enable, diagnostics, LspAttach keymaps
    │   ├── float.lua      module: centered floats (M.window, M.open for programs)
    │   ├── todo.lua       personal todo list in a float, <leader>T
    │   ├── statusline.lua our own statusline: mode pill, branch, file, off-flags, counts (theme colors)
    │   └── run.lua        <leader>r: save + run the file in a bottom terminal
    └── plugins/           one file per plugin: vim.pack.add + setup + its keys
        ├── init.lua       require()s the files below, in order
        ├── colorscheme.lua  tokyonight (first, so the rest uses it)
        ├── treesitter.lua
        ├── fzf.lua        fzf-lua + <leader>f… keys
        ├── files.lua      <leader>ee = yazi in a float (oil, mini.files kept commented out)
        ├── animate.lua    mini.animate (scroll only)
        ├── pairs.lua      mini.pairs
        ├── whichkey.lua   which-key: key hints popup, <leader> group names
        ├── format.lua     conform.nvim: format on save, <leader>cf, <leader>of toggle
        ├── git.lua        gitsigns (]h/[h, <leader>g…), lazygit float on <leader>gg
        ├── undotree.lua   built-in undotree (:packadd), <leader>u
        ├── markdown.lua   render-markdown: Markdown drawn in the buffer, <leader>om
        ├── latex.lua      VimTeX: build on save, zathura, \ll \lv \le
        ├── snacks.lua     snacks.nvim: image (pictures in Ghostty), dashboard
        └── database.lua   vim-dadbod + UI: SQL in nv, <leader>D
```

Next to it: `CLAUDE.md` (working notes and current status, for Claude
sessions) and `docs/` (topic guides, e.g. `clipboard-and-registers.md`).

`require("config.options")` finds `lua/config/options.lua`: Neovim searches
the `lua/` folder of every directory on `runtimepath`, and dots in the name
become slashes. `require("plugins")` with no file name loads the folder's
`init.lua` (`lua/plugins/init.lua`); `require` has no wildcards, so that file
lists each plugin file by name. A new plugin = a new file + one line there.
which-key reads every map's `desc`, so good descriptions pay off;
`wk.add({ { "<leader>f", group = "find" } })` names a prefix (a list of
small tables, one per entry).

## Steps

Each step is a sub-issue of #13, done in order, all on the branch
`feat/13-nvim-from-scratch`. Every step has its own commit, `(#N)` in the
message.

| Step | Issue                                                | Topic                                | Status                         |
| ---- | ---------------------------------------------------- | ------------------------------------ | ------------------------------ |
| 0    | [#14](https://github.com/sebkaul/dotfiles/issues/14) | Setup + Lua primer                   | ✅                             |
| 1    | [#15](https://github.com/sebkaul/dotfiles/issues/15) | Options                              | ✅                             |
| 2    | [#16](https://github.com/sebkaul/dotfiles/issues/16) | Keymaps + autocommands               | ✅                             |
| 3    | [#17](https://github.com/sebkaul/dotfiles/issues/17) | Plugins via `vim.pack` + colorscheme | ✅                             |
| 4    | [#18](https://github.com/sebkaul/dotfiles/issues/18) | Treesitter                           | ✅                             |
| 5    | [#19](https://github.com/sebkaul/dotfiles/issues/19) | Fuzzy finder                         | ✅                             |
| 6    | [#20](https://github.com/sebkaul/dotfiles/issues/20) | Floating file explorer               | ✅                             |
| 7    | [#21](https://github.com/sebkaul/dotfiles/issues/21) | Moving between files + tmux          | ✅                             |
| 8    | [#22](https://github.com/sebkaul/dotfiles/issues/22) | LSP                                  | ✅                             |
| 9    | [#23](https://github.com/sebkaul/dotfiles/issues/23) | Completion + snippets                | ✅ names only (LSP), Tab       |
| 10   | [#24](https://github.com/sebkaul/dotfiles/issues/24) | Diagnostics, formatting, linting     | ✅                             |
| 11   | [#25](https://github.com/sebkaul/dotfiles/issues/25) | Git integration                      | ✅ gitsigns, lazygit + yazi floats |
| 12   | [#26](https://github.com/sebkaul/dotfiles/issues/26) | UI polish + extras review            | ✅ statusline colors, start page |
| 13   | [#27](https://github.com/sebkaul/dotfiles/issues/27) | C support                            | ✅ clangd, run/build keys; dap → wishlist |
| 14   | [#28](https://github.com/sebkaul/dotfiles/issues/28) | Cutover: replace the old config      | ✅ 2026-12-15, old → `nvim-old` |

### Wishlist (after the core steps, no issues yet)

Collected 2026-11-17. Order and scope still open; each becomes its own step
and issue when we get there.

| Idea                      | Likely tool                                         | Notes                                                                                                           |
| ------------------------- | --------------------------------------------------- | --------------------------------------------------------------------------------------------------------------- |
| ~~Key hints popup~~ ✅    | which-key.nvim (2026-11-20)                         | Shows the next possible keys after `<leader>`, `g`, `z`, `"`, ...                                               |
| Theme rework              | `:FzfLua colorschemes` to preview candidates        | Goes with step 12; maybe match Ghostty / tmux (nord)                                                            |
| Debugger (DAP)            | nvim-dap + gdb (C) / debugpy (Python)               | Breakpoints, step, inspect variables. Moved out of #27 (2026-12-10); set up when actually needed, Python first |
| ~~LaTeX live preview~~ ✅ | VimTeX + zathura (2026-12-04)                       | `\ll` build on save, `\lv` forward search, Ctrl+click in zathura jumps back. Tune when leaving Overleaf |
| ~~Images in Neovim~~ ✅ | snacks.nvim `image` (2026-12-07) | Pictures in Ghostty; tmux needs `allow-passthrough on` (in tmux.conf). GIFs show as a still frame |
| ~~Databases~~ ✅ | vim-dadbod + vim-dadbod-ui (2026-12-07) | `<leader>D` sidebar; connections saved in `~/.local/share/db_ui` (outside git) |
| ~~Undo history tree~~ ✅  | built-in `nvim.undotree` (2026-12-02)               | `<leader>u`. `:packadd` loads an optional package that ships with Neovim (`pack/dist/opt/`)                      |
| ~~Markdown rendering~~ ✅ | render-markdown.nvim (2026-12-04)                   | `<leader>om` toggles. Also renders the todo list's checkboxes |
| ~~Real statusline~~ ✅   | built-in `statusline` (2026-12-03)                  | `lua/config/statusline.lua`: git branch, file, `[diagnostics off]` / `[format off]`, counts. Colors from theme groups (2026-12-15) |

### Before merging

- ~~Delete `lua/plugins/plugins.lua`~~ ✅ (done 2026-12-09).
- One PR for #13 with `Closes #14` … `Closes #28`, merged with **"Create a
  merge commit"**, not squash, so every day's commits stay on the GitHub graph.

## Lua and Neovim notes, by step

**0 – Setup.** Neovim runs `init.lua` from the config folder at startup.
`local` makes a variable private to its file or block. Tables (`{}`) are
Lua's only data structure, serving as both lists and maps. A module is a
file that returns a table; `require` runs it once and caches the result.
Use `:lua <code>` to try things, `:messages` to see earlier output, `:help <topic>` for everything.

**1 – Options.** `vim.o.x = v` is `:set x=v` with plain values. `vim.opt.x`
returns an Option object with methods such as `:get()`, `:append()` and
`:remove()`, and accepts Lua tables for list and map options. `vim.wo` and
`vim.bo` are window-local and buffer-local only. `obj:method(arg)` is shorthand for
`obj.method(obj, arg)`. To find out who set an option last, use `:verbose set <name>?`.

**2 – Keymaps + autocommands.** `vim.keymap.set(mode, lhs, rhs, opts)`, where
`rhs` is either a key string or a Lua function. Functions are values: they
can be stored in variables and passed as arguments, and `function() ... end`
without a name is an anonymous function, used as a callback. Autocommands
run a callback on an event (`:help events`); putting them in an augroup with
`clear = true` keeps them from piling up when the file is re-sourced.
The system clipboard is not the default register (no `unnamedplus`): copy
with `"+y`, paste with `"+p` (see `docs/clipboard-and-registers.md`).

**3 – Plugins.** A plugin is a Git repo of Lua code. `vim.pack.add({ urls })`
clones missing ones into `~/.local/share/nvim/site/pack/core/opt/` and
puts them on the runtimepath, which is why `require("tokyonight")` then works.
Most plugins are configured with `require("name").setup({ options })`.
`vim.cmd.colorscheme("x")` runs `:colorscheme x`. The lockfile pins each
plugin to a commit; update with `:lua vim.pack.update()` (review, then
`:write` to accept).

**4 – Treesitter.** A parser per language turns the file into a syntax tree,
which gives exact highlighting (and later: text objects, folds). nvim-treesitter
only downloads and compiles parsers (`install({...})`, `:TSUpdate`); Neovim
itself does the highlighting via `vim.treesitter.start()`, which a `FileType`
autocmd calls for every buffer. `pcall(f, arg)` calls `f(arg)` but catches
errors instead of showing them (filetypes without a parser). Look around with
`:Inspect`, `:InspectTree`, `:checkhealth nvim-treesitter`.

**5 – Fuzzy finder.** fzf-lua drives the `fzf` binary (plus `fd` and `rg`).
`local fzf = require("fzf-lua")` keeps the module in a variable; mappings pass
its functions as rhs _without_ `()` so they run on keypress, not at startup.
Plugin keymaps live next to the plugin: `keymaps.lua` runs before the plugins
are loaded, so `require` of a plugin there would fail. (A `"<cmd>FzfLua
files<CR>"` string would work, since it is only looked up on keypress.)

**6 – File explorer.** mini.files: yazi-style columns, `h`/`l` to move out/in,
and each column is a buffer you edit with normal Vim commands (`o` new file,
rename by typing, `dd` delete, `yy`/`p` copy), then apply with `=`. Options go
into nested tables (`windows = { ... }`, `options = { ... }`); a key in the
wrong group is silently ignored. `if not files.close() then files.open(...) end`
is a toggle. Removing a plugin: drop its URL, restart, `vim.pack.del({ "name" })`.
Watch out for `␣` (non-breaking space, AltGr+Space on the Norwegian layout):
Lua treats it as a name, not whitespace.
*Later (2026-11-30):* replaced by **yazi in a floating terminal** (step 11),
for real yazi with its openers and git status; mini.files and oil stay
commented out in `files.lua`, so going back means removing the `--`.

**7a – Splits.** `<C-w>` is Vim's window-command key (`<C-w>h` = go to the
left window), so `map("n", "<C-h>", "<C-w>h")` makes it a single key. Load
order matters: the plugin files run after `keymaps.lua`, so a plugin that maps
the same keys silently overrides yours (`:verbose map <C-h>` shows who won).
In mini.files, `mappings = { go_in_plus = "<CR>" }` makes Enter open a file
and close the explorer.

**7b – Moving between files.** Mostly built-in: buffers (`]b`/`[b`, `:bd`),
the alternate file (`<C-^>`, mapped to `<leader><leader>`), the jumplist
(`<C-o>` back, `<C-i>` forward), and marks: lowercase `ma`/`'a` within a file,
UPPERCASE `mA`/`'A` across files and restarts (a built-in harpoon). fzf-lua
adds searchable lists: `<leader>fm` marks, `<leader>fj` jumps.

**8 – LSP.** A language server is a separate program (from pacman) that
understands a whole project; Neovim's built-in client talks to it. Each
`lsp/<name>.lua` returns a table: `cmd` (program to start), `filetypes`,
`root_markers` (how to find the project root), `settings` (server-specific).
`vim.lsp.enable({ names })` switches them on. `LspAttach` fires when a server
connects; `{ buffer = args.buf }` makes a keymap exist only in that buffer.
Defaults: `K`, `grr`, `grn`, `gra`, `gri`, `gO`, `]d`/`[d`. Without a server,
`K` falls back to `man` and `gd` is Vim's plain "find local declaration".

**9 – Autopairs and completion.** mini.pairs closes `( [ { " '`
as you type, steps over a closing bracket you type yourself, and Enter between
a pair puts the cursor on an indented empty line. Insert mode has its own
events: `CursorMoved` fires only in normal mode, `CursorMovedI` in insert
mode; an autocmd can listen to both with `{ "CursorMoved", "CursorMovedI" }`.
`for _, name in ipairs(list) do ... end` loops over a list. In Lua only
`false` and `nil` are false, so `vim.fn.executable(...)` (returns 0/1) needs
`== 1`.
*Completion (2026-12-02):* built-in `vim.lsp.completion.enable(true, client.id,
buf, { autotrigger = true })` in `LspAttach`, names from the server only. It
opens on the server's `triggerCharacters`, so the letters are added to that
list (`("abc..."):gmatch(".")` loops over characters); prose servers
(marksman, texlab, tinymist) are skipped via a set table (`prose[name]`).
`client:supports_method(...)`: the colon passes `client` itself (a method).
`<Tab>` is an **expr mapping** (`{ expr = true }`): the function *returns keys*
(`"<C-y>"`), which Neovim then types. `completeopt = menuone,noselect,popup`.

**10 – Formatting and linting.** A formatter is a program per language
(stylua, ruff, prettier, shfmt); conform.nvim runs it on `BufWritePre`, and
falls back to the language server (`lsp_format = "fallback"`) for C, Rust, Go,
TOML. `format_on_save` can be a *function*: returning nothing skips that save,
which is how `<leader>of` works (`vim.g.disable_autoformat`, a global variable).
Settings for one tool live in its own file (`.stylua.toml`). Ignore comments
are per tool (`-- stylua: ignore`, `# fmt: skip`, `# noqa: F401`). Linting needs
no plugin: `ruff server` is just one more `lsp/` file. In `LspAttach`,
`vim.lsp.get_client_by_id(args.data.client_id)` gives the server object;
`client and client.name` guards against `nil`. `vim.diagnostic.config` sets
how problems are shown; the statusline flag is `%{% expr %}` with
`v:lua.` calling Lua from Vimscript. lua_ls warns about unknown *globals*,
not about misspelled *fields* (`vim.fn.x`): use `K` on new names.

*Python diagnostics tuned (2026-12-16):* pyright's type checking is off
(`settings.python.analysis.typeCheckingMode = "off"` in `lsp/pyright.lua`):
sympy/scipy ship imprecise types, which gave wrong errors (`.cross` on a
Matrix, `val, err = dblquad(...)`). Off still warns about unresolved imports
and undefined names; a project can turn it back on with `[tool.pyright]` in its
`pyproject.toml`. The "x is not accessed" hints stay: name a parameter you don't
need `_` or `_x` (Python's "unused on purpose") and the hint goes away. conform
runs `ruff_organize_imports` before `ruff_format`, so imports get sorted on save.

*Todo list (2026-12-02):* `lua/config/todo.lua`, about 50 lines, no plugin.
A file-level `local win` remembers the window between key presses;
`bufadd` + `bufload` open a file without showing it in the current window;
Lua patterns need `%` before `- [ ]` (`%- %[x%]`); `vim.deep_equal` avoids
rewriting an unchanged buffer. The list lives in `stdpath("data")`
(`~/.local/share/nvim/todo.md`), outside the repo.

*Statusline (2026-12-03):* `statusline = "%!v:lua.require'config.statusline'.render()"`.
`%!` = evaluate this and show the result, on every redraw. `render()` builds
a list with `table.insert` and joins it with `table.concat` (the usual way
to build a string in pieces); `%`-codes in the result still work (`%f`,
`%=`, `%#Group#…%*`). `%!` runs in the current window, so
`vim.g.statusline_winid` says which window is being drawn. `vim.b[buf]`
reads another buffer's variables (gitsigns' `gitsigns_head`). `"\u{e725}"`
is a Unicode escape (LuaJIT supports it). Gotcha met: `T#` instead of `%#`
prints the color code as text.

*Statusline colors (2026-12-15):* every color comes from a theme group via
`nvim_get_hl(0, { name = ..., link = false }).fg`, so any theme fits. Own
groups (`StatusMode<Group>`, `StatusBranch`, ...) because `%#Function#`
alone has no background and would leave a hole in the bar: theme fg +
`StatusLine` bg. They are rebuilt in a `ColorScheme` autocmd. The mode pill:
`nvim_get_mode().mode:sub(1, 1)` looks up label + color in a table (`"\22"`
= Ctrl-V, visual block); `\u{e0b6}` / `\u{e0b4}` are the rounded Nerd Font ends.
Inactive windows get no `%#...#` at all (`active and x or ""`). `showmode`
is off since the pill shows the mode; a `ModeChanged` autocmd runs
`:redrawstatus` so the pill switches color at once.

*render-markdown (2026-12-04):* the file is never changed. Treesitter
(the `markdown` parsers ship with Neovim) finds headings, tables, checkboxes;
**extmarks** draw on top and *conceal* the raw characters. The plugin
attaches when the filetype is set and draws into windows showing the
buffer, so the todo float must open *before* `bufload` (otherwise it
stayed raw). Headless tests: `-c` commands run before `VimEnter`, so
plugins that start on `VimEnter` need a `vim.defer_fn` test script.

*VimTeX (2026-12-04):* a Vimscript plugin, so no `setup()`: it reads
`vim.g.vimtex_*` variables (`g:` in Vimscript) when it starts, so they are
set before `vim.pack.add`. `<localleader>` (`\`) is the prefix for keys that
exist only in one filetype. latexmk reruns pdflatex as often as needed;
SyncTeX links PDF positions to source lines (forward/inverse search).

*Images (2026-12-07):* Ghostty speaks the **kitty graphics protocol**: image
bytes inside an escape sequence, drawn as pixels over a block of cells.
snacks.nvim is a bundle of ~30 modules, all off until `enabled = true`;
only `image` is on. ImageMagick converts other formats to PNG. tmux
drops unknown escape sequences unless `allow-passthrough` is on.

*Start page (2026-12-14):* the snacks `dashboard` module. `sections` can be a
function: snacks calls `page(self)` on every resize, and it builds the page
for `self._size.height` (the cat is left out when it doesn't fit, a gap pins
the keys to the bottom). The GIF is a `terminal` section running chafa, which
draws frames with colored half blocks; nv's terminal ignores "restore cursor",
so `sed` rewrites it to "cursor home". The fading lines are one highlight group
per column, each a mix (`blend`) of a theme color and the theme background,
recomputed on `ColorScheme`. Lua: `pairs` walks a `name = value` table,
`ipairs` a list; `#s` counts bytes, so `vim.fn.split(s, "\\zs")` is used to
get characters; `x and a or b` is an if-else expression.

*dadbod (2026-12-07):* runs SQL through the normal CLI client and shows the
result in a split. Two plugins in one `vim.pack.add`. Vimscript again, so
settings are `vim.g` variables set first. `List` only *opens* the query
unless `db_ui_auto_execute_table_helpers = 1`; saving a query buffer runs it.
A `FileType dbui` autocmd adds a buffer-local `o` that feeds the plugin's
`<Plug>(DBUI_SelectLine)` (a named plugin action) with `nvim_feedkeys(..., "x")`
(run now) and then returns to the sidebar window.

**13 – C support.** clangd was already there (step 8). Formatting: clangd
uses clang-format, default 2 spaces; `--fallback-style` only takes named
styles, so a `~/.clang-format` (own stow package) sets 4. The nearest
`.clang-format` up the folder tree wins. `compile_flags.txt` (one flag per
line) tells clangd the flags; CMake projects generate `compile_commands.json`.
`<leader>r` (`lua/config/run.lua`): a table filetype -> command; strings use
`%s` + `template:format(file)`, C is a *function* (`type(x) == "function"`)
that reads `compile_flags.txt` via `vim.fs.find(name, { upward = true })`, so
gcc and clangd agree. Output in `botright 12new` + `jobstart(cmd, { term = true })`.
*Project root (2026-12-09):* first a `BufEnter` autocmd that `cd`'d
automatically; too loose (`gd` into a plugin's source cd'd into that plugin's
git clone), so now only on keys: `<leader>cp` = `vim.fs.root(resolve(file),
markers)` (markers in priority order, `.git` first), `<leader>c.` = `%:p:h`.
Statusline shows `fnamemodify(getcwd(), ":t")`.
*Build (2026-12-10):* `<leader>m` = `silent make! | cwindow`. `makeprg` (buffer
option) is gcc with `-fdiagnostics-plain-output` unless the cwd has a Makefile;
`%` there is expanded by `:make`, not Lua. The **quickfix list** (file, line,
message) is filled by `:make`, grep, fzf-lua; `]q`/`[q` walk it, `:cwindow`
opens it only when it has entries and closes it when a build is clean.
A `FileType` autocmd with `pattern = { "qf", "help" }` maps a buffer-local `q`
to `<cmd>close<CR>`; `q` elsewhere still records macros.

*Theme (2026-12-12):* five themes installed to compare (`<leader>ft` =
`:FzfLua colorschemes`, live). `vim.pack.add` takes `{ src = url, name = ... }`
when a repo has a bad folder name (`catppuccin/nvim`). Transparency for every
theme: a `ColorScheme` autocmd copies each group (`nvim_get_hl`), drops `bg`,
writes it back (`nvim_set_hl(0, name, {})` would wipe the text color too);
linked groups are skipped. Tweaks live in that autocmd so theme switches keep
them. Set it up *before* the `colorscheme` line. Live system-wide switching is
issue #30; until then no hardcoded hex colors in our own UI. Gotchas met: `"BuffEnter"`
(invalid event) and `map` used in autocmds.lua (a `local` exists only in its
own file) each aborted `init.lua`, so nothing after that line loaded.

**11 – Git and floating terminals.** gitsigns marks hunks (blocks of changed
lines) in the sign column. A function with arguments as a keymap needs a
wrapper: `function() gs.nav_hunk("next") end`, or it runs once at startup.
lazygit and yazi run in a **terminal buffer** (`jobstart(cmd, { term = true })`)
inside a **floating window** (`nvim_open_win` with `relative = "editor"`);
`on_exit` closes it. Both share `lua/config/float.lua`, a **module**:
`local M = {}`, functions as `M.open`, `return M` at the end, and
`require("config.float")` hands back `M`. yazi runs in chooser mode
(`--chooser-file`): nv reads the chosen path, asks `file --mime-type` what it
is, and opens PDFs/images with `vim.system({ app, path }, { detach = true })`.
`<leader>ec` (2026-12-09) calls `yazi(stdpath("config"))`: an optional
parameter with `dir or <default>`, and a `function() ... end` wrapper so the
argument is passed on each key press, not once at startup.
In chooser mode yazi's Enter *chooses* a folder too, and `:edit folder` opened
netrw; now a chosen folder reopens yazi inside it (`isdirectory`, and the
function calls itself: `local function f` makes `f` visible in its own body).
`mime:match("^(%w+)/")` is a Lua pattern (`%w` letter/digit, `%W` the opposite).

*Cutover (2026-12-15, #28):* `git mv nvim-new nvim` and
`git mv nvim/.config/nvim-new nvim/.config/nvim`. Gotcha met: `git rm -r nvim`
left two ignored `*.bak` files, so the folder survived and `git mv nvim-new nvim`
moved it *into* `nvim/` (a move onto an existing folder goes inside it).
The old config came back as `nvim-old` with
`git archive old-nvim-config:nvim/.config/nvim | tar -x -C ...` (a folder as it
was at a tag, without touching the working tree). The data folders were
renamed too (`~/.local/{share,state}/nvim-new` → `nvim`, the old ones →
`nvim-old`), which is exactly where `NVIM_APPNAME=nvim-old` looks.
Second gotcha (found 2026-12-18): nvim-treesitter links each language's
queries with an *absolute* path (`site/queries/bash -> ~/.local/share/nvim-new/...`),
so renaming the data folder broke them: the parser loaded but nothing was
colored (Python, JS/TS, HTML, CSS, bash, JSON; Lua/C/Markdown ship with Neovim
and were fine). Fixed by repointing the links. On a machine with the same
problem: `rm -rf ~/.local/share/nvim/site/{parser,queries}` and restart nvim
(it reinstalls them). `find DIR -xtype l` lists broken links.
`install.sh`: `set -euo pipefail` (stop on errors / unset variables / failed
pipe parts), `$(...)` command output, `a || b` (b only if a failed), `>>` appends.

## Checking things

```vim
:checkhealth            " general health, per-plugin checks later
:verbose set tabstop?   " current value and which file set it
:verbose map <leader>sv " which file defined a keymap
:lua =vim.o.tabstop     " '=' prints the value of a Lua expression
```
