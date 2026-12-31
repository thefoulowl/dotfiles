-- kanagawa dragon, brightened text, amber block cursor (matches the rice)
return {
  {
    "rebelot/kanagawa.nvim",
    priority = 1000,
    opts = { theme = "dragon" },
    config = function(_, opts)
      require("kanagawa").setup(opts)
      vim.cmd.colorscheme("kanagawa-dragon")
      local hl = vim.api.nvim_set_hl
      hl(0, "Normal", { fg = "#ece9e0", bg = "#121312" })
      hl(0, "NormalNC", { fg = "#ece9e0", bg = "#121312" })
      hl(0, "Comment", { fg = "#a3ada3", italic = true })
      hl(0, "Identifier", { fg = "#ecd9a8" })
      hl(0, "Function", { fg = "#b6d2e0" })
      hl(0, "Type", { fg = "#bad6d3" })
      hl(0, "Statement", { fg = "#b4bfd6" })
      hl(0, "Constant", { fg = "#e2b8a0" })
      hl(0, "String", { fg = "#b8cba4" })
      hl(0, "Number", { fg = "#d2bed3" })
      hl(0, "PreProc", { fg = "#f0a39d" })
      hl(0, "Cursor", { fg = "#0b0c0e", bg = "#e0a030" })
      hl(0, "lCursor", { fg = "#0b0c0e", bg = "#e0a030" })
      vim.opt.guicursor = "n-v-c:block-Cursor/lCursor,i-ci-ve:ver25-Cursor/lCursor,r-cr:hor20-Cursor/lCursor"
    end,
  },
}
