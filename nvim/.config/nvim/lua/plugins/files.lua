vim.pack.add({
    -- "https://github.com/stevearc/oil.nvim",
    -- "https://github.com/nvim-mini/mini.files",
})

-- local map = vim.keymap.set

-- -- File Explorer Oil ------------------------------------------------------------
-- local oil = require("oil")
-- oil.setup({
--     view_options = {
--         max_width = 0.6, -- at most 60& of the screen wide...
--         max_height = 0.7, -- ... and 700% high
--     },
-- })
--
-- map("n", "<leader>ee", oil.toggle_float, { desc = "Toggle file explorer" })
-- map("n", "-", "<cmd>Oil<CR>", { desc = "Open parent directory" })
--
-- -- File Explorer mini.files --------------------------------------------------------
-- local files = require("mini.files")
-- files.setup({
--     windows = {
--         preview = true, -- show a preview column of the file/folder under the cursor
--         width_preview = 50, -- preview column width, in characters
--     },
--     options = {
--         permanent_delete = false, -- deleted files go to a trash folder instead
--     },
--     mappings = {
--         go_in_plus = "<CR>", -- Enter: open file and close the explorer (default: L)
--     },
-- })
--
-- map("n", "<leader>ee", function()
--     if not files.close() then
--         files.open(vim.api.nvim_buf_get_name(0))
--     end
-- end, { desc = "Toggle file explorer" })

-- File explorer: yazi in a floating window -----------------------------------------------------
-- Enter on a file: yazi writes its path into a temp file and quits (chooser mode).
-- Then PDFs/images go to their app (same as yazi.toml), all else to nv.
local float = require("config.float")

local apps = {
    ["application/pdf"] = "zathura",
    image = "imv", -- any image/... type
}

local function yazi(dir)
    local chosen = vim.fn.tempname() --a fresh, unused temp file path
    local start = dir or vim.api.nvim_buf_get_name(0) -- start in dir if given, else in the current file...
    if start == "" then
        start = vim.fn.getcwd() -- ...or the current folder in an unnamed buffer
    end

    float.open({ "yazi", "--chooser-file=" .. chosen, start }, function()
        if vim.fn.filereadable(chosen) == 0 then
            return -- quit with q: nothing chosen
        end
        local path = vim.fn.readfile(chosen)[1] -- first line = the chosen file
        vim.fn.delete(chosen)

        if vim.fn.isdirectory(path) == 1 then
            yazi(path) -- Enter on a folder: open yazi again inside it, keep browsing
            return
        end

        local mime = vim.trim(vim.fn.system({ "file", "-b", "--mime-type", path }))
        local app = apps[mime] or apps[mime:match("^(%w+)/")]
        if app then
            vim.system({ app, path }, { detach = true })
        else
            vim.cmd.edit(vim.fn.fnameescape(path))
        end
    end)
end

vim.keymap.set("n", "<leader>ee", yazi, { desc = "File explorer (yazi)" })

vim.keymap.set("n", "<leader>ec", function()
    yazi(vim.fn.stdpath("config"))
end, { desc = "Explorer in nv config" })
