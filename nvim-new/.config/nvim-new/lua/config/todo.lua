-- Personal todo list in a floating window. <leader>T opens it, q or <leader>T saves and closes.
-- A Markdown file: "- [ ] open", "- [x] done".
-- Inside: Enter toggles the checkbox, o/O start a new item.
-- Done items move to the bottom (on toggle and on save).
local float = require("config.float")

local path = vim.fn.stdpath("data") .. "/todo.md" -- ~/.local/share/nvim-new/todo.md
local win = nil -- the open todo window, if any

-- Open items first, then done ones. Each group keeps its order.
local function sort_done_last(buf)
    local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
    local open, done = {}, {}
    for _, line in ipairs(lines) do
        if line:match("^%s*%- %[x%]") then
            table.insert(done, line)
        else
            table.insert(open, line)
        end
    end
    vim.list_extend(open, done) -- append done to the end of open
    if not vim.deep_equal(lines, open) then --only touch the buffer if something moved
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, open)
    end
end

-- [ ] -> [x] -> [ ]; a plain line becomes a todo.
local function toggle_item()
    local line = vim.api.nvim_get_current_line()
    if line:match("%- %[ %]") then
        line = line:gsub("%- %[ %]", "- [x]", 1)
    elseif line:match("%- %[x%]") then
        line = line:gsub("%- %[x%]", "- [ ]", 1)
    elseif line ~= "" then
        line = "- [ ] " .. line
    end
    vim.api.nvim_set_current_line(line)
    sort_done_last(0)
end

local function toggle_window()
    if win and vim.api.nvim_win_is_valid(win) then
        vim.cmd.write({ mods = { silent = true } })
        vim.api.nvim_win_close(win, true)
        return
    end
    local buf = vim.fn.bufadd(path) -- a buffer for the file (created on first save)
    win = float.window(buf, 0.6) -- show it first: render-markdown draws into visible windows
    vim.fn.bufload(buf) -- read the file into it
    vim.bo[buf].filetype = "markdown"

    -- Keys that only exist in this buffer.
    local opts = { buffer = buf }
    vim.keymap.set("n", "<CR>", toggle_item, opts)
    vim.keymap.set("n", "q", toggle_window, opts)
    vim.keymap.set("n", "o", "o- [ ] ", opts)
    vim.keymap.set("n", "O", "O- [ ] ", opts)
end

vim.api.nvim_create_autocmd("BufWritePre", {
    group = vim.api.nvim_create_augroup("todo", { clear = true }),
    pattern = path,
    desc = "Move done todos to the bottom",
    callback = function(args)
        sort_done_last(args.buf)
    end,
})

vim.keymap.set("n", "<leader>T", toggle_window, { desc = "Todo list" })
