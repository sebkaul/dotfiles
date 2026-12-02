-- LSP: servers are defined in ../../lsp/<name>.lua, switched on here.
-- See `:help lsp`.

-- vim.lsp.enable({ "lua_ls", "pyright", "ts_ls", "html", "cssls", "jsonls", "bashls" })
local servers = {
    "lua_ls",
    "pyright",
    "ruff",
    "ts_ls",
    "html",
    "cssls",
    "jsonls",
    "bashls",
    "clangd",
    "rust_analyzer",
    "gopls",
    "yamlls",
    "taplo",
    "marksman",
    "texlab",
    "tinymist",
    "dockerls",
}

-- Enable only servers whose program is installed (see packages.txt),
-- so a machine missing some of them starts without errors
for _, name in ipairs(servers) do
    local config = vim.lsp.config[name]
    if config and vim.fn.executable(config.cmd[1]) == 1 then
        vim.lsp.enable(name)
    end
end

-- Show errors/warnings at the end of the line (off by default since 0.11).
vim.diagnostic.config({
    virtual_text = true, -- message at the end of the line (off by default since 0.11)
    severity_sort = true, -- two problems on one line: show the error, not the hint
    float = { source = true }, -- popup names who complained: "ruff", "Pyright", ...
})

-- The message at the end of the line gets cut off by the window edge.
-- This opens the full text in a popup (built-in: Ctrl+w d does the same).
vim.keymap.set("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Show diagnostic in popup" })

-- Hide/show all diagnostics, e.g. While writing something half-finished.
vim.keymap.set("n", "<leader>ox", function()
    vim.diagnostic.enable(not vim.diagnostic.is_enabled())
    vim.cmd.redrawstatus() -- redraw the statusline now, not on the next cursor move
end, { desc = "Toggle diagnostics" })

-- Statusline: "[diagnostics off]" at the start while they're hidden.
-- Keeps Neovim's default statusline and only puts one piece in front of it.
vim.o.statusline = "%{%v:lua.vim.diagnostic.is_enabled() ? '' : '%#DiagnosticWarn#[diagnostics off]%* '%}"
    .. vim.o.statusline

-- Keymaps that only make sense when a server is running in this buffer.
vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("lsp", { clear = true }),
    desc = "LSP keymaps",
    callback = function(args)
        vim.keymap.set("n", "gd", vim.lsp.buf.definition, { buffer = args.buf, desc = "Go to definition" })
        -- pyright and ruff both answer K in Python files. Keep pyright's.
        local client = vim.lsp.get_client_by_id(args.data.client_id)
        if client and client.name == "ruff" then
            client.server_capabilities.hoverProvider = false
        end
        -- Completion popup: names from the language server, never plain words.
        -- Servers only open it after their own trigger characters ("." ":");
        -- adding the letters makes it open while typing a name.
        local prose = { marksman = true, texlab = true, tinymist = true }
        if client and client:supports_method("textDocument/completion") then
            if not prose[client.name] then
                local provider = client.server_capabilities.completionProvider
                local triggers = provider.triggerCharacters or {}
                for char in ("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ_"):gmatch(".") do
                    table.insert(triggers, char)
                end
                provider.triggerCharacters = triggers
            end
            vim.lsp.completion.enable(true, client.id, args.buf, { autotrigger = true })
        end
    end,
})

-- Tab: accept the completion (first name if none is highlighted),
-- else: jump to the next field of an inserted function
-- else: a normal Tab.
-- Replaces Neovim's default Tab (which only did the snippet jump).
vim.keymap.set("i", "<Tab>", function()
    if vim.fn.pumvisible() == 1 then
        if vim.fn.complete_info({ "selected" }).selected == -1 then
            return "<C-n><C-y>" -- nothing highlighted yet: take the first
        end
        return "<C-y>"
    end
    if vim.snippet.active({ direction = 1 }) then
        return "<Cmd>lua vim.snippet.jump(1)<CR>"
    end
    return "<Tab>"
end, { expr = true, desc = "Accept completion / next field / Tab" })
