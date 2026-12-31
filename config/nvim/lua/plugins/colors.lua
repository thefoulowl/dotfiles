-- kanagawa dragon, dimmed further; chutney-green block cursor
return {
  {
    "rebelot/kanagawa.nvim",
    priority = 1000,
    opts = { theme = "dragon" },
    config = function(_, opts)
      require("kanagawa").setup(opts)
      vim.cmd.colorscheme("kanagawa-dragon")
      local hl = vim.api.nvim_set_hl
      hl(0, "Normal", { fg = "#9aa09a", bg = "#121312" })
      hl(0, "NormalNC", { fg = "#9aa09a", bg = "#121312" })
      hl(0, "Comment", { fg = "#6b736b", italic = true })
      hl(0, "Identifier", { fg = "#8a7a58" })
      hl(0, "Function", { fg = "#556c78" })
      hl(0, "Type", { fg = "#556b69" })
      hl(0, "Statement", { fg = "#556076" })
      hl(0, "Constant", { fg = "#84654f" })
      hl(0, "String", { fg = "#5f6d50" })
      hl(0, "Number", { fg = "#6f626f" })
      hl(0, "PreProc", { fg = "#9a5a54" })
      hl(0, "Cursor", { fg = "#0b0c0e", bg = "#6f9b45" })
      hl(0, "lCursor", { fg = "#0b0c0e", bg = "#6f9b45" })
      vim.opt.guicursor = "n-v-c:block-Cursor/lCursor,i-ci-ve:ver25-Cursor/lCursor,r-cr:hor20-Cursor/lCursor"
    end,
  },
}
