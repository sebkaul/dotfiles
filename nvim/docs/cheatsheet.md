# nv cheat sheet

Everything below works in the current config. Leader = **Space**.
Forgot something? Press **`Space`** (or `g`, `z`, `"`) and **wait**: a popup
shows every key that can follow (`Backspace` = up a level, `Esc` = close).
Or **`<leader>fk`** and type a word: it searches every keymap by its description.

Tip: open this file in `nv` and set **`mC`** on it. From then on, **`'C`**
brings you here from anywhere.

---

## Tier 1: learn these first (week 1)

The daily loop: find a file, move around, edit, copy, switch, repeat.

| Keys | What it does |
|---|---|
| `<leader>ff` | Find a file by name |
| `<leader>fs` | Search text in the whole project |
| `nv` (no file) | Start page: `f` find, `r` recent, `s` search, `e` explorer, `n` new, `t` todo, `c` config, `q` quit |
| `<leader>ee` | File explorer: yazi in a float. **Enter** opens the file (PDF → zathura, image → imv), `q` quits |
| `<leader>ec` | Same, but starts in nv's config folder (to add or edit config files from anywhere) |
| `<leader><leader>` | Jump to the previous file, and back again |
| `Ctrl+o` / `Ctrl+i` | Back / forward through where you've been |
| `Ctrl+d` / `Ctrl+u` | 12 lines down / up, cursor stays centered (`zz`) |
| `Ctrl+h/j/k/l` | Move between splits |
| `<leader>sv` / `<leader>sx` | Split vertically / close the split |
| `"+y` / `"+p` | Copy to / paste from the system clipboard |
| `u` / `Ctrl+r` | Undo / redo |
| `jk` | Leave insert mode |
| `Esc` | Also clears search highlighting |

## Tier 2: once Tier 1 feels automatic

| Keys | What it does |
|---|---|
| `<leader>fr` | Recent files |
| `<leader>fb` | Open buffers (files already loaded) |
| `<leader>fc` | Search the word under the cursor in the project |
| `mA` … `mZ` then `'A` … `'Z` | Pin a file to a letter, jump to it from anywhere |
| `<leader>fm` | List all marks |
| `]b` / `[b` | Next / previous buffer |
| `"0p` | Paste the last *yank*, even after deleting things |
| `"_d…` | Delete without touching any register |
| `J` / `K` (visual) | Move the selected lines down / up |
| `<` / `>` (visual) | Indent and keep the selection |

## Tier 3: nice to have

| Keys | What it does |
|---|---|
| `<leader>sh` / `<leader>se` | Split horizontally / make splits equal |
| `<leader>to` `tx` `tn` `tp` `tf` | Tab: new, close, next, previous, current file in new tab |
| `<leader>fh` | Search Neovim's help |
| `<leader>ft` | Themes: live preview while moving, Enter keeps one (this session), Esc goes back |
| `<leader>fj` | Searchable jumplist |
| `<leader>ow` | Toggle line wrap (Markdown, text, commit messages wrap automatically) |
| `<leader>om` | Markdown: rendered (headings, checkboxes, tables) / raw text. Cursor line is always raw |
| `gj` / `gk` | Down / up one *screen* line inside a wrapped line |
| `zz` / `zt` / `zb` | Put the cursor line in the middle / top / bottom of the screen |
| `<leader>+` / `<leader>-` | Increment / decrement the number under the cursor |
| `<C-r>0` (insert/`:`) | Insert the last yank while typing |
| `:reg` | Show what's in every register |
| `<leader>T` | Your todo list (Enter = done/undone, done moves down, `o` = new item, `q` = save + close) |
| `<leader>u` | Undo tree: `j`/`k` in it moves the file through every past state, branches too |
| `g-` / `g+` | Step back / forward through *all* undo states, even branches `Ctrl+r` can't reach |
| `:earlier 5m` / `:later 5m` | The file as it was 5 minutes ago / back again (`10s`, `1h`, `1f` = one save) |

## Git (gitsigns)

A *hunk* = one block of changed lines, marked in the sign column.

| Keys | What it does |
|---|---|
| `]h` / `[h` | Next / previous change |
| `<leader>gp` | Preview the change (old vs new) |
| `<leader>gr` | Reset the change to the last commit |
| `<leader>gs` | Stage / unstage the change |
| `<leader>gb` | Who wrote this line, when, which commit |
| `<leader>gd` | Diff the whole file against the last commit |
| `<leader>gg` | Lazygit in a floating window (`q` closes it) |

## Completion (insert mode, code only)

The menu opens by itself while typing a name (never in Markdown/LaTeX text).

| Keys | What it does |
|---|---|
| `Tab` | Accept (the first name if none is highlighted); in an inserted function: next field; else a normal Tab |
| `Shift+Tab` | Previous field of an inserted function |
| `Ctrl+n` / `Ctrl+p` | Next / previous name |
| `Ctrl+y` | Accept the highlighted name |
| `Ctrl+e` | Close the menu (then `Tab` is a real Tab) |

## LaTeX (VimTeX, only in .tex files, `\` = localleader)

| Keys | What it does |
|---|---|
| `\ll` | Start/stop building on every save (zathura opens) |
| `\lv` | Show the cursor's spot in zathura. Ctrl+click in zathura jumps back |
| `\le` | Error list |
| `\lt` | Table of contents |
| `\lc` | Delete build leftovers (`.aux`, `.log`, ...) |
| `cie` / `dse` | Change inside / delete surrounding environment (`\begin...\end`) |

## Databases (`<leader>D`, dadbod-ui sidebar)

| Keys | What it does |
|---|---|
| `<leader>D` | Open / close the sidebar |
| `A` | Add a connection (`sqlite:/path/file.db`, `mysql://user:pass@host/db`) |
| `o` | Expand, or open a table helper (`List` runs `SELECT *` right away); cursor **stays** in the sidebar |
| `Enter` | Same, but the cursor jumps to the result |
| `:w` in a query buffer | Run the query; result opens in a split below |
| `d` / `r` | Delete / rename the item under the cursor |

## Search and replace

| Keys | What it does |
|---|---|
| `/17` Enter, `cgn15` Esc, then `.` `.` | Replace matches one by one: `.` = next match + same change, `n` = skip one |
| `*` | Search the word under the cursor (whole word only) |
| `:%s//15/gc` | Replace the last search everywhere, asking `y`/`n` for each (empty pattern = last search) |
| `:%s/17/15/g` | Replace everywhere without asking (live preview while typing) |

## Code (LSP + formatting)

Only works once a server is attached (a few seconds after opening the file).
Check with `:checkhealth vim.lsp`. If `K` says "No manual entry", the server
isn't attached yet: that's Vim's fallback (`man`).

| Keys | What it does |
|---|---|
| `gd` | Go to definition (back with `Ctrl+o`) |
| `K` | Docs / type of the thing under the cursor (`K` again to enter, `q` to leave) |
| `grr` | All references |
| `grn` | Rename everywhere |
| `gra` | Code actions ("fix this") |
| `gri` | Go to implementation |
| `gO` | Outline of this file |
| `]d` / `[d` | Next / previous error or warning |
| `<leader>ox` | Hide / show all diagnostics (statusline says `[diagnostics off]`) |
| `<leader>cd` or `Ctrl+w d` | Full diagnostic text in a popup, with its source (ruff, Pyright, ...) |
| `Ctrl+s` (insert) | Show function parameters while typing a call |
| `<leader>r` | Save and run the file in a split below (Python `uv run`, C gcc + run, Lua, sh). `q` closes, `i` to type input |
| `<leader>m` | Build only (C: gcc, or `make` if the cwd has a Makefile). Warnings/errors go to the quickfix list, which opens only if there are any |
| `]q` / `[q` | Next / previous quickfix entry (Enter in the list jumps too) |
| `q` (in the list) / `:ccl` (anywhere) | Close the quickfix list (`:copen` reopens it). `q` also closes help windows |
| `<leader>cf` | Format the file (or the selection). Happens on every `:w` anyway |
| `:noautocmd w` | Save once *without* formatting (skips all save autocmds) |
| `<leader>of` | Toggle format on save (until restart; statusline says `[format off]`) |
| `-- stylua: ignore` | Above a statement: stylua leaves it alone. Ruff: `# fmt: skip`, prettier: `// prettier-ignore` |
| `:ConformInfo` | Which formatter runs for this file, and is it installed |

## Files: create, save, rename

| Command | What it does |
|---|---|
| `nv notes.md` (shell) | Open a file; if it doesn't exist, it's created on the first `:w` |
| `:e notes.md` | Same, from inside Neovim (**e**dit) |
| `:e %:h/notes.md` | New file next to the current file (`%:h` = current file's folder) |
| `:w` | Save |
| `:w notes.md` | Unnamed buffer: save it under that name. Named buffer: writes a *copy*, you stay in the original |
| `:w ++p sub/dir/notes.md` | Same, and create missing folders (`++p` = parents) |
| `:sav notes.md` | Save as: write under the new name *and* continue editing that one |
| `:wq` or `:x` | Save and quit (`:x` only writes if something changed) |
| `:q!` | Quit and throw away changes |
| `:e!` | Reload the file from disk, discarding changes |
| `:enew` | New empty, unnamed buffer |
| `<leader>ee` then `a`, name, Enter, Enter | Create a file in yazi, then open it (`name/` = folder; `o` *opens*, it doesn't create) |
| `<Tab>` after `:e ` | Complete file and folder names |

`%` stands for the current file name in any `:` command (`:!python %` runs it).

## Inside the explorer (`<leader>ee`, yazi)

Normal yazi keys: `h`/`l` out/in, `a` create (`name/` = folder), `r` rename,
`d` trash, `y`/`x`/`p` copy/cut/paste, `/` search, `~` or `F1` all keys.
**Enter** on a file closes yazi and opens it in nv (PDF/image in their app).
**Enter** on a folder goes into it (same as `l`).

## Switching projects

nv's working folder (`:pwd`, shown first in the statusline as `󰉋 name`) is where
`<leader>ff`/`fs` search. It changes **only** with these keys:

| Keys | What it does |
|---|---|
| `<leader>cp` | cd to the file's project root (nearest `.git`, `compile_flags.txt`, `Makefile`, `pyproject.toml`, `package.json`, ...) |
| `<leader>c.` | cd to the folder the file is in |

Switch files with `<leader><leader>`, `<leader>fr`, marks (`'C`), `<leader>ec`, then
`<leader>cp`. Quitting nv leaves your shell where it was.

## Inside the fuzzy finder popup

`Ctrl+j` / `Ctrl+k` move · Enter opens · `Ctrl+v` / `Ctrl+s` open in a split ·
`Esc` closes · `F1` all keys

## When something is off

| Command | Use |
|---|---|
| `:messages` | Show recent errors and messages (paste these to Claude) |
| `:verbose map <keys>` | Which file defined a keymap last |
| `:verbose set <option>?` | Current value of an option and who set it |
| `:checkhealth` | Health of Neovim and its plugins |
| `␣` in the text | A non-breaking space (AltGr+Space): Lua breaks on it |
