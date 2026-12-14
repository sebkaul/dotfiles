vim.pack.add({
    "https://github.com/folke/snacks.nvim",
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
            -- key = what to press on the start page. action ":..." runs a command;
            -- anything else is typed for you (<Space> = leader).
            keys = {
                { icon = " ", key = "f", desc = "Find file", action = ":FzfLua files" },
                { icon = " ", key = "r", desc = "Recent files", action = ":FzfLua oldfiles" },
                { icon = " ", key = "s", desc = "Search text", action = ":FzfLua live_grep" },
                { icon = " ", key = "e", desc = "Explorer (yazi)", action = "<Space>ee" },
                { icon = " ", key = "n", desc = "New file", action = ":ene | startinsert" },
                { icon = " ", key = "t", desc = "Todo list", action = "<Space>T" },
                { icon = " ", key = "c", desc = "Config", action = "<Space>ec" },
                { icon = " ", key = "q", desc = "Quit", action = ":qa" },
            },
        },
        -- What the page shows, top to bottom.
        sections = {
            {
                section = "terminal",
                -- Animated GIF as colored characters (chafa). It lives in the config folder,
                -- so it's in the dotfiles and on every machine.
                cmd = "chafa --format symbols --size 40x15 "
                    .. vim.fn.shellescape(vim.fn.stdpath("config") .. "/assets/dashboard.gif"),
                height = 15, -- rows the page reserves for it (same as --size)
                width = 40,
                ttl = 0, -- no cache: a cached GIF would be one frozen frame
                padding = 1,
            },
            { section = "header" },
            { section = "keys", gap = 1, padding = 1 },
            { section = "recent_files", title = "Recent files", indent = 2, padding = 1 },
            { section = "projects", title = "Projects", indent = 2, padding = 1 },
        },
    },
})
