-- C flags: the project's compile_flags.txt (the file clangd reads),
-- so the editor and the compiler agree. Without one: sensible defaults.
local function c_flags()
    local dir = vim.fn.expand("%:p:h") -- the current file's folder
    local found = vim.fs.find("compile_flags.txt", { upward = true, path = dir })[1]
    if found then
        return table.concat(vim.fn.readfile(found), " ") -- one flag per line -> one line
    end
    return "-Wall -Wextra -std=c17"
end

-- <leader>r: save and run the current file in the terminal split at the bottom.
-- How to run each filetype is in the table below; %s becomes the file name.
local runners = {
    python = "uv run %s",
    c = function(file)
        return "gcc " .. c_flags() .. " " .. file .. " -o /tmp/nv-run && /tmp/nv-run"
    end,
    lua = "nvim -l %s",
    sh = "bash %s",
}

local function run()
    local template = runners[vim.bo.filetype]
    if not template then
        vim.notify("No runner for filetype: " .. vim.bo.filetype, vim.log.levels.WARN)
        return
    end
    vim.cmd.write()
    local file = vim.fn.shellescape(vim.fn.expand("%:p"))
    vim.cmd("botright 12new") -- empty window, full width at the bottom, 12 lines
    local cmd = type(template) == "function" and template(file) or template:format(file)
    vim.fn.jobstart(cmd, { term = true })
    vim.keymap.set("n", "q", "<cmd>close<CR>", { buffer = true, desc = "Close output" })
end

vim.keymap.set("n", "<leader>r", run, { desc = "Run current file" })
