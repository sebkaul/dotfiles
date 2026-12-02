-- Editor options.  See `:help options` and `:help lua-guide-options`.
--
-- Three ways to set an option from Lua:
--   vim.o.number = true        -- like `:set number`. Plain Lua values in and out.
--   vim.opt.number = true      -- same, but reading it gives an Option *object*
--                              -- with methods (:get(), :append(), :remove(), ...).
--   vim.wo / vim.bo            -- window-local / buffer-local only (`:setlocal`).
--
-- Rule of thumb used here: vim.o for simple values, vim.opt when the method
-- calls or table syntax for list/map options make it cleaner.

local o = vim.o
local opt = vim.opt

-- Line numbers ---------------------------------------------------------------
o.number = true -- show the absolute number on the cursor line...
o.relativenumber = true -- ...and relative numbers everywhere else (5j, 12k)
o.signcolumn = "yes" -- always reserve the sign column so text never shifts
o.cursorline = true -- highlight the cursor line

-- Indentation ----------------------------------------------------------------
o.tabstop = 4 -- a <Tab> character is displayed 4 columns wide
o.shiftwidth = 4 -- >>, << and auto-indent move by 4 columns
o.expandtab = true -- pressing <Tab> inserts spaces
o.smartindent = true -- add indent after `{` etc. (treesitter/LSP refine this later)
o.breakindent = true -- wrapped lines keep their indentation

-- Display --------------------------------------------------------------------
o.wrap = false -- long lines run off screen instead of wrapping
-- o.linebreak = true -- ...and break between words, not in the middle of one
o.list = true -- show invisible characters, using the table below
opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" } -- table -> "tab:» ,trail:·,nbsp:␣"
o.winborder = "rounded" -- default border for floating windows (0.11+)

-- Scrolling (personal preference carried over from the old config) ----------
o.scrolloff = 8 -- keep 8 lines visible above/below the cursor
o.mousescroll = "ver:1,hor:1" -- mouse wheel scrolls one line at a time
-- The old `scroll = 1` is now a keymap (keymaps.lua): Neovim resets the
-- 'scroll' option whenever a window is resized.

-- Search ---------------------------------------------------------------------
o.ignorecase = true -- /foo matches Foo...
o.smartcase = true -- ...unless the pattern itself contains a capital
o.inccommand = "split" -- live preview of :s/// in a split window

-- Splits ---------------------------------------------------------------------
o.splitright = true -- :vsplit opens to the right
o.splitbelow = true -- :split opens below

-- Files & history ------------------------------------------------------------
o.swapfile = false -- no .swp files
o.undofile = true -- persistent undo: u still works after closing a file
o.confirm = true -- ask to save instead of failing on :q with changes

-- Timing ---------------------------------------------------------------------
o.updatetime = 250 -- ms of idle before CursorHold fires / swap is written (default 4000)
o.timeoutlen = 400 -- ms to wait for the rest of a key sequence (default 1000)

-- Clipboard ------------------------------------------------------------------
-- Deliberately NOT set: `clipboard = "unnamedplus"`. Yank/delete stay in
-- Neovim's own registers; the system clipboard (register +, via
-- wl-copy/wl-paste) changes only when asked: "+y to copy, "+p to paste.
-- See nvim-new/docs/clipboard-and-registers.md.

-- Dropped from the old config, because they are already the default in
-- Neovim 0.10+ (check any of them with `:set <name>?` or `:verbose set <name>?`):
--   autoindent = true, backspace = "indent,eol,start",
--   termguicolors = true (auto-detected), background = "dark" (auto-detected)
-- Also dropped: `g:netrw_liststyle` - netrw is replaced by the file explorer (#20).

-- Completion menu -------------------------------------------------------------
-- menuone:  show the menu even when only one name fits
-- noselect: don't pick anything until you do (Enter stays a plain new line)
-- popup:    show the docs of the highlighted name next to the menu
opt.completeopt = { "menuone", "noselect", "popup" }
