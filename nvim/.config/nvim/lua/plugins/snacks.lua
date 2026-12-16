vim.pack.add({
    "https://github.com/folke/snacks.nvim",
})

-- Fading lines for the start page ---------------------------------------------------------
-- A terminal can't make text see-through. So instead every character of a line gets its
-- own color: the theme's accent color (Title) in the middle, blending step by step into
-- the theme's background color at the edges. That looks like the line fades away.
local width = 60 -- the start page is 60 columns wide (snacks default)
local half = width / 2

-- Mix two colors. Colors are numbers like 0xRRGGBB; t = 0 gives `from`, t = 1 gives `to`.
local function blend(from, to, t)
    local out = 0
    for _, shift in ipairs({ 65536, 256, 1 }) do -- red, green, blue (each 256 values)
        local a = math.floor(from / shift) % 256
        local b = math.floor(to / shift) % 256
        out = out + math.floor(a + (b - a) * t + 0.5) * shift
    end
    return out
end

-- Every color a line fades into, e.g. { Title = true }. fade_line() adds to it.
local accents = {}

-- One highlight group per accent and distance from the edge:
-- DashboardFadeTitle1 (edge) .. DashboardFadeTitle30 (middle), same for other accents.
local function fade_colors()
    local bg = vim.g.theme_bg or 0x000000 -- saved in colorscheme.lua before it's cleared
    for accent in pairs(accents) do -- pairs: like ipairs, but for name = value tables
        local color = vim.api.nvim_get_hl(0, { name = accent, link = false }).fg or 0xffffff
        for i = 1, half do
            local t = i / half
            t = t * t * (3 - 2 * t) -- "smoothstep": starts and ends gently instead of a straight ramp
            vim.api.nvim_set_hl(0, "DashboardFade" .. accent .. i, { fg = blend(bg, color, t) })
        end
    end
end
-- Compute them when the page opens (snacks creates its own groups, like
-- SnacksDashboardFile, only then), and again when the theme changes.
vim.api.nvim_create_autocmd("User", { pattern = "SnacksDashboardOpened", callback = fade_colors })
vim.api.nvim_create_autocmd("ColorScheme", { callback = fade_colors })

-- A full-width line made of `char`, each character colored by its distance from the edge.
-- accent = the highlight group whose color it fades into (default Title).
-- padding = empty lines below it (optional).
local function fade_line(char, accent, padding)
    accent = accent or "Title"
    accents[accent] = true
    local text = {}
    for col = 1, width do
        local dist = math.min(col, width - col + 1) -- 1 at both edges, 30 in the middle
        table.insert(text, { char, hl = "DashboardFade" .. accent .. dist })
    end
    return { text = text, padding = padding }
end

-- Start page keys --------------------------------------------------------------------------
-- key = what to press on the start page. action ":..." runs a command;
-- anything else is typed for you (<Space> = leader).
-- hidden = true: the key works, but snacks doesn't draw its own (tall) row for it.
local keys = {
    { key = "f", desc = "Find", action = ":FzfLua files", hidden = true },
    { key = "r", desc = "Recent", action = ":FzfLua oldfiles", hidden = true },
    { key = "s", desc = "Search", action = ":FzfLua live_grep", hidden = true },
    { key = "e", desc = "Explorer", action = "<Space>ee", hidden = true },
    { key = "n", desc = "New", action = ":ene | startinsert", hidden = true },
    { key = "t", desc = "Todo", action = "<Space>T", hidden = true },
    { key = "c", desc = "Config", action = "<Space>ec", hidden = true },
    { key = "q", desc = "Quit", action = ":qa", hidden = true },
}

-- Instead, draw them compactly: `per_row` keys per line, "f Find   r Recent   ...".
local function key_rows(per_row)
    -- Every name padded to the longest one, so the columns line up between rows.
    local longest = 0
    for _, k in ipairs(keys) do
        longest = math.max(longest, #k.desc) -- #text = its length
    end
    local rows = {}
    for i, k in ipairs(keys) do
        local row = math.ceil(i / per_row) -- keys 1-4 -> row 1, keys 5-8 -> row 2
        rows[row] = rows[row] or { align = "center", text = {} }
        local text = rows[row].text
        if #text > 0 then -- not the first key on this row: some space before it
            table.insert(text, { "   " })
        end
        table.insert(text, { k.key, hl = "SnacksDashboardKey" })
        -- %-8s = the text, filled up with spaces to 8 characters (the - = text on the left)
        table.insert(text, { (" %-" .. longest .. "s"):format(k.desc), hl = "SnacksDashboardDesc" })
    end
    return rows
end

-- Start page layout ------------------------------------------------------------------------
-- The animated cat (chafa draws the GIF with colored characters).
local cat = {
    section = "terminal",
    -- Animated GIF as colored characters (chafa). It lives in the config folder,
    -- so it's in the dotfiles and on every machine.
    -- --probe off:      don't ask the terminal what it supports (nv's
    --                   terminal never fully answers, so chafa froze on frame 1)
    -- --symbols vhalf:  only half blocks (▀): 2 clean "pixels" per cell
    -- --colors full:    true colors (nv tells jobs it has only 256)
    -- --animate on:     keep animating, even though the output goes into a pipe
    -- --duration inf:   loop forever (into a pipe, chafa plays it once)
    -- | sed ...:         chafa jumps back to the top for every frame with
    --                   "restore cursor" (ESC[u), which nv's terminal ignores; sed
    --                   swaps it for "cursor to top-left" (ESC[H). -u = no buffering.
    cmd = "chafa --probe off --animate on --duration inf --format symbols --symbols vhalf --colors full --size 44x22 "
        .. vim.fn.shellescape(vim.fn.stdpath("config") .. "/assets/dashboard.gif")
        .. [[ | sed -u 's/\x1b\[u/\x1b[H/g']],
    height = 22, -- rows the page reserves for it (same as --size)
    width = 44,
    indent = 8, -- center it: the page is 60 wide (snacks default), (60 - 44) / 2
    ttl = 0, -- no cache: a cached GIF would be one frozen frame
}

-- "NEOVIM" in big letters (the "ANSI Shadow" font, like the old NV header): a terminal
-- can't change the font size, so the letters are drawn with characters. Solid blocks (█)
-- are the letters, the thin lines (╗ ║ ╚ ═) are their shadow.
local header = {
    "███╗   ██╗███████╗ ██████╗ ██╗   ██╗██╗███╗   ███╗",
    "████╗  ██║██╔════╝██╔═══██╗██║   ██║██║████╗ ████║",
    "██╔██╗ ██║█████╗  ██║   ██║██║   ██║██║██╔████╔██║",
    "██║╚██╗██║██╔══╝  ██║   ██║╚██╗ ██╔╝██║██║╚██╔╝██║",
    "██║ ╚████║███████╗╚██████╔╝ ╚████╔╝ ██║██║ ╚═╝ ██║",
    -- The font's last row (only shadow) is left out to save a line:
    -- "╚═╝  ╚═══╝╚══════╝ ╚═════╝   ╚═══╝  ╚═╝╚═╝     ╚═╝",
}

-- The header fades from top to bottom: the top row in the file names' color (like the
-- thick line above it), the bottom row in Title's color (like the lines below it).
-- Each row also gets a shadow color: its own color, halfway mixed into the background.
local function header_colors()
    local top = vim.api.nvim_get_hl(0, { name = "SnacksDashboardFile", link = false }).fg or 0xffffff
    local bottom = vim.api.nvim_get_hl(0, { name = "Title", link = false }).fg or 0xffffff
    local bg = vim.g.theme_bg or 0x000000
    for row = 1, #header do
        local t = (row - 1) / (#header - 1) -- 0 for the first row, 1 for the last
        local color = blend(top, bottom, t)
        vim.api.nvim_set_hl(0, "DashboardHeader" .. row, { fg = color })
        vim.api.nvim_set_hl(0, "DashboardHeaderShadow" .. row, { fg = blend(color, bg, 0.5) })
    end
end
vim.api.nvim_create_autocmd("User", { pattern = "SnacksDashboardOpened", callback = header_colors })
vim.api.nvim_create_autocmd("ColorScheme", { callback = header_colors })

-- One header row as colored pieces: runs of █ in the row's color, everything else in
-- its shadow color. "██╗" -> { "██", hl = DashboardHeader1 }, { "╗", hl = DashboardHeaderShadow1 }
local function header_row(row)
    local text = {}
    for _, char in ipairs(vim.fn.split(header[row], "\\zs")) do -- single characters
        local hl = (char == "█" and "DashboardHeader" or "DashboardHeaderShadow") .. row
        local last = text[#text]
        if last and last.hl == hl then
            last[1] = last[1] .. char -- same color as the piece before: make that piece longer
        else
            table.insert(text, { char, hl = hl }) -- color changes: start a new piece
        end
    end
    return { align = "center", text = text }
end

-- Build the page for the current window size (snacks calls this, `self` = the dashboard).
-- The keys stay at the bottom: an empty gap above them takes up all the space left over.
-- If even the cat doesn't fit, it's left out (a cut-off GIF looks broken).
local function page(self)
    local dashboard = require("snacks").dashboard
    -- Count the lines of every part. (x > 0 and 1 or 0) = 1 if there is a title, else 0.
    local cat_lines = cat.height + 1 -- the GIF and the thick line under it
    local header_lines = #header -- the big letters
    local key_lines = 4 -- line, two rows of keys, line

    -- Free lines left when each list shows at most `limit` entries.
    -- (The same functions snacks uses below, so the counts match what it draws.)
    local function free_lines(limit)
        local files = #dashboard.sections.recent_files({ limit = limit })()
        local projects = #dashboard.sections.projects({ limit = limit })
        local list_lines = (1 + (files > 0 and 1 or 0) + files + 1) -- line, title, files, empty line
            + (1 + (projects > 0 and 1 or 0) + projects + 1)
        return self._size.height - header_lines - list_lines - key_lines
    end

    -- Keep the cat as long as possible: in a shorter window (e.g. not fullscreen,
    -- waybar visible) first shorten the lists 5 -> 4 -> 3 -> 2. Only below that, drop the cat.
    local limit = 5
    while limit > 2 and free_lines(limit) < cat_lines do
        limit = limit - 1
    end
    local free = free_lines(limit)
    local show_cat = free >= cat_lines
    if not show_cat then
        limit = 5 -- no cat: room for the full lists again
        free = free_lines(limit)
    else
        free = free - cat_lines
    end

    -- No top margin: the GIF's own first row is empty anyway.
    -- local sections = { { text = "" } } -- top margin: one empty line
    local sections = {}
    if show_cat then
        table.insert(sections, cat)
        -- A thick line under the cat, fading in the file names' color.
        -- padding 0: NEOVIM sits right under it (was 1 = an empty line between)
        table.insert(sections, fade_line("━", "SnacksDashboardFile", 0))
    end
    for row = 1, #header do
        table.insert(sections, header_row(row))
    end
    -- Thinner dashed lines split the lists, each list with an icon in its title.
    table.insert(sections, fade_line("╌"))
    table.insert(sections, { icon = " ", title = "Recent files" })
    table.insert(sections, { section = "recent_files", limit = limit, indent = 2, padding = 1 })
    table.insert(sections, fade_line("╌"))
    table.insert(sections, { icon = " ", title = "Projects" })
    table.insert(sections, { section = "projects", limit = limit, indent = 2, padding = 1 })
    if free > 0 then -- the gap: one empty line + (free - 1) lines of padding
        table.insert(sections, { text = "", padding = free - 1 })
    end
    -- The keys: assigned by `keys` (hidden), drawn by key_rows, between two lines.
    table.insert(sections, { section = "keys" })
    table.insert(sections, fade_line("─"))
    for _, row in ipairs(key_rows(4)) do
        table.insert(sections, row)
    end
    table.insert(sections, fade_line("─"))
    return sections
end

-- When the window shrinks, the old (taller) page scrolls down before the new one is drawn,
-- and the view would stay scrolled. After every update: back to the first line.
vim.api.nvim_create_autocmd("User", {
    pattern = "SnacksDashboardUpdatePost",
    callback = function()
        for _, win in ipairs(vim.api.nvim_list_wins()) do
            if vim.bo[vim.api.nvim_win_get_buf(win)].filetype == "snacks_dashboard" then
                vim.api.nvim_win_call(win, function()
                    vim.fn.winrestview({ topline = 1 })
                end)
            end
        end
    end,
})

-- Images ------------------------------------------------------------------------------------
-- snacks.nvim is a collection of small modules; each is off until enabled.
-- image: real pictures in Ghostty, for image files
-- and ![](x.png) in Markdown. Converts formats with ImageMagick (`magick`).
require("snacks").setup({
    image = { enabled = true },
    -- dashboard: the start page when nv opens without a file.
    dashboard = {
        enabled = true,
        preset = {
            --             header = [[
            -- ███╗   ██╗██╗   ██╗
            -- ████╗  ██║██║   ██║
            -- ██╔██╗ ██║██║   ██║
            -- ██║╚██╗██║╚██╗ ██╔╝
            -- ██║ ╚████║ ╚████╔╝
            -- ╚═╝  ╚═══╝  ╚═══╝
            -- Sebastian Edition
            -- ]],
            keys = keys, -- the table above (snacks assigns the keys from here)
        },
        -- What the page shows: page() builds it, every time the window size changes.
        sections = { page },
    },
})
