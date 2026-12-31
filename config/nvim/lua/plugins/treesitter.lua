-- semantic highlighting for C: parser + queries
return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "master",
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter.configs").setup({
        highlight = { enable = true },
        indent = { enable = false } -- master-branch indent query returns 0 here; use cindent,
      })
    end,
  },
}
