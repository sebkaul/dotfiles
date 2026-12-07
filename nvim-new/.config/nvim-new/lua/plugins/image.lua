vim.pack.add({
    "https://github.com/folke/snacks.nvim",
})

-- Images ------------------------------------------------------------------------------------
-- snacks.nvim is a collection of small modules; each is off until enabled.
-- image: real pictures in Ghostty, for image files
-- and ![](x.png) in Markdown. Converts formats with ImageMagick (`magick`).
require("snacks").setup({
    image = { enabled = true },
})
