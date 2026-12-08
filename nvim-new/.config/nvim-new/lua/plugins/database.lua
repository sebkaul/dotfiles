-- Databases ----------------------------------------------------------------------------------
-- vim-dadbod runs SQL through the normal CLI client (sqlite3, mariadb, psql).
-- vim-dadbod-ui adds a sidebar: connections -> tables -> query buffers.
-- Connections (with passwords) are saved in ~/.local/share/db_ui, not in git.
vim.g.db_ui_use_nerd_fonts = 1 -- icons in the sidebar (VimScript plugin: settings first)
vim.g.db_ui_auto_execute_table_helpers = 1 -- "List" etc. run at once instead of only opening the query

vim.pack.add({
    "https://github.com/tpope/vim-dadbod",
    "https://github.com/kristijanhusak/vim-dadbod-ui",
})

vim.keymap.set("n", "<leader>D", "<cmd>DBUIToggle<CR>", { desc = "Database UI" })

-- In the sidebar: o opens but keeps the cursor here (step through with j/k + o);
-- Enter still opens and jumps to the results.
vim.api.nvim_create_autocmd("FileType", {
    pattern = "dbui",
    callback = function(args)
        vim.keymap.set("n", "o", function()
            local sidebar = vim.api.nvim_get_current_win()
            vim.api.nvim_feedkeys(vim.keycode("<Plug>(DBUI_SelectLine)"), "x", false)
            vim.api.nvim_set_current_win(sidebar)
        end, { buffer = args.buf, desc = "Open, stay in sidebar" })
    end,
})
