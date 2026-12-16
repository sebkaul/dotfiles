-- Python language server (type checking, definitions, hover).
return {
    cmd = { "pyright-langserver", "--stdio" },
    filetypes = { "python" },
    root_markers = { "pyproject.toml", "setup.py", "requirements.txt", ".git" },
    -- Language server settings. Pyright reads them when it starts.
    settings = {
        python = {
            analysis = {
                -- No type checkings: sympy/scipy have imprecise types.
                -- Ruff still catches undefined names and unused imports.
                typeCheckingMode = "off",
            },
        },
        pyright = {
            -- No "x is not accessed" hints (e.g. lambda paramters scipy requires)
            -- disableTaggedhints = true,
        },
    },
}
