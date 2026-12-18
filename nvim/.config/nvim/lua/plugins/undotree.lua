-- Undo history as a tree -----------------------------------------------------------------------
-- Ships with Neovim 0.12 as an *optional* package (in Neovim's own files under pack/dist/opt/):
-- installed, but not loaded until :packadd. No vim.pack needed.
vim.cmd.packadd("nvim.undotree")

vim.keymap.set("n", "<leader>u", "<cmd>Undotree<CR>", { desc = "Undo tree (toggle)" })
