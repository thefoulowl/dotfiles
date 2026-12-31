-- kanagawa "wave": muted ink-grey, teal/red/gold accents (less blue than tokyonight)
return {
  {
    "rebelot/kanagawa.nvim",
    priority = 1000,
    opts = { theme = "dragon" },
    config = function(_, opts)
      require("kanagawa").setup(opts)
      vim.cmd.colorscheme("kanagawa-dragon")
    end,
  },
}
