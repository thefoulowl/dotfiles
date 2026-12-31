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
      hl(0, "Normal", { fg = "#d6d3c9", bg = "#121312" })
      hl(0, "NormalNC", { fg = "#d6d3c9", bg = "#121312" })
      hl(0, "Comment", { fg = "#8a938a", italic = true })
      hl(0, "Identifier", { fg = "#d8c79c" })
      hl(0, "Function", { fg = "#9db8c6" })
      hl(0, "Type", { fg = "#a2bcba" })
      hl(0, "Statement", { fg = "#9da7bd" })
      hl(0, "Constant", { fg = "#cba691" })
      hl(0, "String", { fg = "#a1b28f" })
      hl(0, "Number", { fg = "#baa8bb" })
      hl(0, "PreProc", { fg = "#d98a85" })
      hl(0, "Pmenu", { fg = "#e6e3da", bg = "#1c1e1c" })
      hl(0, "PmenuSel", { fg = "#0b0c0e", bg = "#e0a030" })
      hl(0, "PmenuKind", { fg = "#a3ada3", bg = "#1c1e1c" })
      hl(0, "PmenuKindSel", { fg = "#0b0c0e", bg = "#e0a030" })
      hl(0, "BlinkCmpMenu", { fg = "#e6e3da", bg = "#1c1e1c" })
      hl(0, "BlinkCmpMenuBorder", { fg = "#6b5a2a", bg = "#1c1e1c" })
      hl(0, "BlinkCmpMenuSelection", { fg = "#0b0c0e", bg = "#e0a030" })
      hl(0, "Cursor", { fg = "#0b0c0e", bg = "#e0a030" })
      hl(0, "lCursor", { fg = "#0b0c0e", bg = "#e0a030" })
      vim.opt.guicursor = "n-v-c:block-Cursor/lCursor,i-ci-ve:ver25-Cursor/lCursor,r-cr:hor20-Cursor/lCursor"
    end,
  },
}
