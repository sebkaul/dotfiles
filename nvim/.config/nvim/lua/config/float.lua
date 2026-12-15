-- Centered floating windows: M.window (any buffer) and M.open (a program in a
-- terminal; quitting it closes the window).
-- Used by <leader>gg (lazygit), <leader>ee (yazi), <leader>T (todo list).
local M = {}

-- A centered floating window showing buf. size: share of the screen (0.9 = 90%, the default).
-- Returns the window id.
function M.window(buf, size)
    size = size or 0.9
    local width = math.floor(vim.o.columns * size)
    local height = math.floor(vim.o.lines * size)
    return vim.api.nvim_open_win(buf, true, {
        relative = "editor",
        width = width,
        height = height,
        col = math.floor((vim.o.columns - width) / 2),
        row = math.floor((vim.o.lines - height) / 2),
    })
end

-- cmd: the program and its arguments, e.g. { "lazygit" }
-- on_exit: optional function, run after the window has closed
function M.open(cmd, on_exit)
    local buf = vim.api.nvim_create_buf(false, true)
    vim.bo[buf].bufhidden = "wipe"

    local win = M.window(buf)

    vim.fn.jobstart(cmd, {
        term = true,
        on_exit = function()
            if vim.api.nvim_win_is_valid(win) then
                vim.api.nvim_win_close(win, true)
            end
            if on_exit then
                on_exit()
            end
        end,
    })
    vim.cmd.startinsert()
end

return M
