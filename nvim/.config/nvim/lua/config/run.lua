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

-- <leader>m: build only. Errors and warnings go into the quickfix list
-- (]q / [q jump between them, Enter in the list jumps to one).
-- A Makefile in the cwd is used as is;
-- otherwise C files get gcc with the same flags as <leader>r.
local function make()
    vim.cmd.write()
    if vim.bo.filetype == "c" and vim.fn.filereadable("Makefile") == 0 then
        vim.bo.makeprg = "gcc -fdiagnostics-plain-output " .. c_flags() .. " % -o /tmp/nv-run"
    end
    vim.cmd("silent make! | cwindow")
end

vim.keymap.set("n", "<leader>m", make, { desc = "Build (errors to quickfix)" })
