-- Our own statusline. Neovim calls M.render() on every redraw and shows the string it returns;
-- %-codes inside it still work (:help 'statusline')
local M = {}

-- Colors ----------------------------------------------------------------------------------
-- Every color is *taken from a theme group* (no hex here), so any theme
-- (<leader>ft) gets a matching statusline.
--
-- Why our own groups instead of %#Function# directly? Function has only a
-- foreground; its background is "none", so that piece of the bar would punch a
-- hole into the StatusLine background. Our groups = theme fg + StatusLine bg.

-- Mode letter (first char of nvim_get_mode().mode) -> { label, theme group for its color }
-- "\22" is Ctrl-V (visual block), "\19" is Ctrl-S (select block).
local modes = {
    n = { "NORMAL", "Function" },
    i = { "INSERT", "String" },
    v = { "VISUAL", "Statement" },
    V = { "V-LINE", "Statement" },
    ["\22"] = { "V-BLOCK", "Statement" },
    s = { "SELECT", "Statement" },
    S = { "S-LINE", "Statement" },
    ["\19"] = { "S-BLOCK", "Statement" },
    R = { "REPLACE", "DiagnosticError" },
    c = { "COMMAND", "DiagnosticWarn" },
    t = { "TERMINAL", "Constant" },
}

-- The foreground color of a theme group (link = false follows links to the real color)
local function fg(name)
    return vim.api.nvim_get_hl(0, { name = name, link = false }).fg
end

local function colors()
    local bar = vim.api.nvim_get_hl(0, { name = "StatusLine", link = false })
    for _, mode in pairs(modes) do
        local group = mode[2]
        -- The block: dark text on the mode color. vim.g.theme_bg = the theme's own
        -- background (saved in colorscheme.lua before transparency removes it).
        vim.api.nvim_set_hl(0, "StatusMode" .. group, { fg = vim.g.theme_bg or bar.bg, bg = fg(group), bold = true })
        -- The rounded ends ( ): drawn in the mode color on the bar's background
        vim.api.nvim_set_hl(0, "StatusModeCap" .. group, { fg = fg(group), bg = bar.bg })
    end
    vim.api.nvim_set_hl(0, "StatusProject", { fg = fg("Directory"), bg = bar.bg })
    vim.api.nvim_set_hl(0, "StatusBranch", { fg = fg("Special"), bg = bar.bg })
    vim.api.nvim_set_hl(0, "StatusFile", { fg = bar.fg, bg = bar.bg, bold = true })
    vim.api.nvim_set_hl(0, "StatusModified", { fg = fg("DiagnosticWarn"), bg = bar.bg, bold = true })
end

colors() -- once now (the theme is already loaded: plugins come before us in init.lua)
vim.api.nvim_create_autocmd("ColorScheme", {
    group = vim.api.nvim_create_augroup("statusline", { clear = true }),
    desc = "Statusline colors from the new theme",
    callback = colors,
})

-- A pill: rounded end, TEXT, rounded end, all in the mode's color.
-- format() fills each %s with the next argument (%%#  = a literal %#).
local function block(text, group)
    return ("%%#StatusModeCap%s#\u{e0b6}%%#StatusMode%s#%s%%#StatusModeCap%s#\u{e0b4}%%*"):format(
        group,
        group,
        text,
        group
    )
end

-- Render ----------------------------------------------------------------------------------
function M.render()
    -- %! runs in the *current* window, but every window has a statusline.
    -- statusline_winid says which window we're drawing right now.
    local win = vim.g.statusline_winid
    local buf = vim.api.nvim_win_get_buf(win)
    -- Only the window you're in gets colors; the others stay plain (StatusLineNC)
    local active = win == vim.api.nvim_get_current_win()
    -- %#Group# switches color. For inactive windows every color is "" = no switch.
    local function hl(group)
        return active and ("%#" .. group .. "#") or ""
    end
    local parts = {}

    -- Mode block. Unknown modes (rare ones like "r" for the "Press ENTER" prompt) fall back to normal.
    local mode = modes[vim.api.nvim_get_mode().mode:sub(1, 1)] or modes.n
    if active then
        table.insert(parts, block(mode[1], mode[2]))
    end

    -- Project = the folder nv searches from (:pwd). Changed with <leader>cp.
    table.insert(parts, hl("StatusProject") .. "\u{f024b} " .. vim.fn.fnamemodify(vim.fn.getcwd(), ":t") .. "%*")

    -- Git branch. gitsigns stores it per buffer (nil outside a repo).
    local branch = vim.b[buf].gitsigns_head
    if branch then
        table.insert(parts, hl("StatusBranch") .. "\u{e725} " .. branch .. "%*")
    end

    -- %< cut from here if too narrow, %f file (bold), %h [Help], %m [+] (warning color), %r [RO]
    table.insert(parts, "%<" .. hl("StatusFile") .. "%f%* %h" .. hl("StatusModified") .. "%m%*%r")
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

    -- line:column, and Top/Bot/45%. A pill in the mode color, like the left side.
    if active then
        table.insert(parts, block("%l:%c %P", mode[2]))
    else
        table.insert(parts, "%l:%c %P")
    end
    return " " .. table.concat(parts, " ") .. " "
end

vim.o.statusline = "%!v:lua.require'config.statusline'.render()"

-- The mode block replaces "-- INSERT --" at the bottom
vim.o.showmode = false

-- Redraw when the mode changes, so the block switches color right away
-- (Neovim doesn't always redraw the statusline by itself, e.g. for operator-pending)
vim.api.nvim_create_autocmd("ModeChanged", {
    group = "statusline",
    desc = "Redraw the statusline on mode change",
    callback = function()
        vim.cmd.redrawstatus()
    end,
})

return M
