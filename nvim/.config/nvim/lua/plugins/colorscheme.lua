-- -- Theme ------------------------------------------------------------
-- vim.pack.add({
--     "https://github.com/folke/tokyonight.nvim",
-- })
--
-- require("tokyonight").setup({
--     style = "night",
-- })
--
-- vim.cmd.colorscheme("tokyonight")
--
-- -- Unused code (e.g. a function not called yet) is dimmed as a whole block by default.
-- -- Too loud while writing; the hint at the line end is enough.
-- vim.api.nvim_set_hl(0, "DiagnosticUnnecessary", {})
--
--
-- OLD ^^^^ (kept for reference, not loaded)

-- Theme ------------------------------------------------------------------------------------
-- Several themes installed to compare; <leader>ft previews them live
-- The colorscheme line at the bottom is what nv starts with.
vim.pack.add({
    "https://github.com/folke/tokyonight.nvim",
    { src = "https://github.com/catppuccin/nvim", name = "catppuccin" },
    "https://github.com/rebelot/kanagawa.nvim",
    { src = "https://github.com/rose-pine/neovim", name = "rose-pine" },
    "https://github.com/EdenEast/nightfox.nvim",
})

-- Transparent background for EVERY theme: after any theme loads,
-- remove the background color from these groups, so Ghostty's see-through blue shows.
local transparent = {
    "Normal", -- the text area
    "NormalNC", -- the text area of windows you're not in
    "NormalFloat", -- floating windows (K docs, which-key, ...)
    "FloatBorder",
    "SignColumn", -- the column with git/diagnostic signs
    "LineNr", -- line numbers
    "EndOfBuffer", -- the ~ lines after the last line
    "FoldColumn",
}

vim.api.nvim_create_autocmd("ColorScheme", {
    group = vim.api.nvim_create_augroup("theme", { clear = true }),
    desc = "Transparent background + our tweaks, for every theme",
    callback = function()
        -- Remember the theme's own background color before we remove it: things that
        -- "fade out" (the start page lines) blend toward it.
        vim.g.theme_bg = vim.api.nvim_get_hl(0, { name = "Normal" }).bg
        for _, name in ipairs(transparent) do
            local hl = vim.api.nvim_get_hl(0, { name = name })
            if not hl.link then -- a linked group just follows its target
                hl.bg = nil
                vim.api.nvim_set_hl(0, name, hl)
            end
        end
        -- Unused code is dimmed as a whole block by default.
        -- Too loud while writing; the hint at the line end is enough.
        vim.api.nvim_set_hl(0, "DiagnosticUnnecessary", {})
    end,
})

vim.keymap.set("n", "<leader>ft", "<cmd>FzfLua colorschemes<CR>", { desc = "Themes (live preview)" })

vim.cmd.colorscheme("tokyonight-night")
