-- kanagawa dragon: dark ink-grey; a few syntax colours dimmed one notch
return {
  {
    "rebelot/kanagawa.nvim",
    priority = 1000,
    opts = { theme = "dragon" },
    config = function(_, opts)
      require("kanagawa").setup(opts)
      vim.cmd.colorscheme("kanagawa-dragon")
      local hl = vim.api.nvim_set_hl
      hl(0, "Normal", { fg = "#b3b7b3" })
      hl(0, "Identifier", { fg = "#a89773" })
      hl(0, "Function", { fg = "#6f8894" })
      hl(0, "Type", { fg = "#6f8785" })
      hl(0, "Statement", { fg = "#6f7a92" })
      hl(0, "Constant", { fg = "#a07e66" })
      hl(0, "String", { fg = "#788766" })
      hl(0, "Number", { fg = "#8a7b8b" })
    end,
  },
}
