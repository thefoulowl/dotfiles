-- conform: format the file on save. Needs the `prettier` package.
return {
  "stevearc/conform.nvim",
  event = "BufWritePre",
  opts = {
    formatters_by_ft = {
      markdown = { "prettier" },
    },
    format_on_save = { timeout_ms = 1000 },
  },
}
