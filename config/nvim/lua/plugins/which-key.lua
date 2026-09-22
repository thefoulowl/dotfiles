-- which-key: press a key and wait — it shows you what can follow.
-- Not part of the course, but it's the difference between "I forgot the
-- keybind" and "I'll just look". Press <space> in normal mode to see.
return {
  "folke/which-key.nvim",
  event = "VeryLazy",
  opts = {
    preset = "modern",
    delay = 400,          -- ms before the popup appears; matches timeoutlen
    icons = { mappings = false },   -- no icon clutter
    spec = {
      -- names for the groups you'll build up as the course goes on
      { "<leader>f", group = "find" },
      { "<leader>g", group = "git" },
      { "<leader>l", group = "lsp" },
    },
  },
  keys = {
    {
      "<leader>?",
      function() require("which-key").show({ global = false }) end,
      desc = "keymaps for this buffer",
    },
  },
}
