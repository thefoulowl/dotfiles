-- kanagawa dragon: dark bg, default (bright) syntax colours; darker chutney-green cursor
return {
  {
    "rebelot/kanagawa.nvim",
    priority = 1000,
    opts = { theme = "dragon" },
    config = function(_, opts)
      require("kanagawa").setup(opts)
      vim.cmd.colorscheme("kanagawa-dragon")
      local hl = vim.api.nvim_set_hl
      hl(0, "Normal", { fg = "#c5c9c5", bg = "#121312" })
      hl(0, "NormalNC", { fg = "#c5c9c5", bg = "#121312" })
      hl(0, "Cursor", { fg = "#0b0c0e", bg = "#4f7a2f" })
      hl(0, "lCursor", { fg = "#0b0c0e", bg = "#4f7a2f" })
      vim.opt.guicursor = "n-v-c:block-Cursor/lCursor,i-ci-ve:ver25-Cursor/lCursor,r-cr:hor20-Cursor/lCursor"
    end,
  },
}
