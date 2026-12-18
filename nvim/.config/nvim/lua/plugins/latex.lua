-- LaTeX ---------------------------------------------------------------------------------------
-- VimTeX: build with latexmk on save, view in zathura, jump between the two.
-- Its keys start with <localleader> (\) and exist only in .tex files.
-- VimTeX reads these vim.g settings when it starts, so they come first.
vim.g.vimtex_view_method = "zathura" -- PDF viewer, with Ctrl+click back to nv
vim.g.vimtex_quickfix_open_on_warning = 0 -- error list pops up for errors only

vim.pack.add({
    "https://github.com/lervag/vimtex",
})
