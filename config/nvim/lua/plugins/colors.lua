-- warm dark theme to match the rice (graphite bg, bone text, amber accent)
return {
  {
    "ellisonleao/gruvbox.nvim",
    priority = 1000,
    opts = { contrast = "hard", transparent_mode = false },
    config = function(_, opts)
      require("gruvbox").setup(opts)
      vim.cmd.colorscheme("gruvbox")
    end,
  },
}
