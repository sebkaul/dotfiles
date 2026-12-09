-- Our own statusline. Neovim calls M.render() on every redraw and shows the string it returns;
-- %-codes inside it still work (:help 'statusline')
local M = {}

function M.render()
    -- %! runs in the *current* window, but every window has a statusline.
    -- statusline_winid says which window we're drawing right now.
    local buf = vim.api.nvim_win_get_buf(vim.g.statusline_winid)
    local parts = {}

    -- Project = the folder nv searches from (:pwd). Changed with <leader>cp.
    table.insert(parts, "\u{f024b} " .. vim.fn.fnamemodify(vim.fn.getcwd(), ":t"))

    -- Git branch. gitsigns stores it per buffer (nil outside a repo).
    local branch = vim.b[buf].gitsigns_head
    if branch then
        table.insert(parts, "\u{e725} " .. branch)
    end

    -- %< cut from here if too narrow, %f file, %h [Help], %m [+], %r [RO]
    table.insert(parts, "%<%f %h%m%r")
    table.insert(parts, "%=") -- everything after this sits on the right

    -- the "off" flags, in warning color (%#Group# ... %* = color on/off)
    if not vim.diagnostic.is_enabled() then
        table.insert(parts, "%#DiagnosticWarn#[diagnostics off]%*")
    end
    if vim.g.disable_autoformat then
        table.insert(parts, "%#DiagnosticWarn#[format off]%*")
    end

    -- Error/warning counts like the default statusline ("" when none)
    local diag = vim.diagnostic.status(buf)
    if diag ~= "" then
        table.insert(parts, diag)
    end

    table.insert(parts, "%l:%c %P") -- line:column, and Top/Bot/45%
    return " " .. table.concat(parts, " ") .. " "
end

vim.o.statusline = "%!v:lua.require'config.statusline'.render()"

return M
