-- auto-close brackets/quotes, and /* -> */ in C
return {
  {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    config = function()
      local ok, Rule = pcall(require, "nvim-autopairs.rule")
      local npairs = require("nvim-autopairs")
      npairs.setup({ check_ts = true, enable_check_bracket_line = false })
      if ok then
        npairs.add_rules({
          Rule("/*", "*/", { "c", "cpp" }),
        })
      end
    end,
  },
}
