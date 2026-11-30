-- A program in a centered floating terminal. q closes the window.
-- Used by <leader>gg (lazygit), and <leader>ee (yazi)
local M = {}

-- cmd: the program and its arguments, e.g. { "lazygit" }
-- on_exit: optional function, run after the window has closed
function M.open(cmd, on_exit)
    local buf = vim.api.nvim_create_buf(false, true)
    vim.bo[buf].bufhidden = "wipe"

    local width = math.floor(vim.o.columns * 0.9)
    local height = math.floor(vim.o.lines * 0.9)
    local win = vim.api.nvim_open_win(buf, true, {
        relative = "editor",
        width = width,
        height = height,
        col = math.floor((vim.o.columns - width) / 2),
        row = math.floor((vim.o.lines - height) / 2),
    })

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
