return {
  "Nickvandyke/opencode.nvim",
  version = "*",
  dependencies = {
    { "folke/snacks.nvim", optional = true, opts = { input = {}, picker = {}, terminal = {} } },
    { "folke/which-key.nvim", opts = { spec = { { "<leader>a", mode = { "n", "x" }, group = "OpenCode" } } } },
  },
  config = function()
    vim.g.opencode_opts = {}
    vim.o.autoread = true
    -- Example keymaps
    vim.keymap.set({ "n", "x" }, "<leader>ai", function()
      require("opencode").ask("@this: ", { submit = true })
    end, { desc = "Ask" })
    vim.keymap.set({ "n", "x" }, "<leader>aa", function()
      require("opencode").toggle()
    end, { desc = "Toggle" })
  end,
}
