vim.pack.add({
    "https://github.com/MeanderingProgrammer/render-markdown.nvim",
})

-- Markdown rendering ---------------------------------------------------------------------------
-- Draws headings, checkboxes, tables and code blocks in Markdown buffers.
-- The file itself is untouched; the cursor line (and insert mode) shows raw text.
require("render-markdown").setup({})

-- Raw text everywhere, e.g. to check a table's exact characters.
vim.keymap.set("n", "<leader>om", "<cmd>RenderMarkdown toggle<CR>", { desc = "Toggle Markdown rendering" })
