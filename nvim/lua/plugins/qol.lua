-- File:        nvim/lua/plugins/qol.lua
-- Last update: 2026-12-23
-- Author:      smuszlak
-- License:     CC-BY-NC-4.0 (https://creativecommons.org/licenses/by-nc/4.0/)
-- Changes:     Add QoL tuning for snacks bigfile/notifier, which-key delay, and oil.nvim.

return {
  {
    "folke/snacks.nvim",
    opts = {
      bigfile = { enabled = true },
      notifier = { enabled = true, timeout = 3000 },
      indent = { enabled = true },
      words = { enabled = true },
    },
  },
  {
    "folke/which-key.nvim",
    opts = {
      delay = 250,
    },
  },
  {
    "stevearc/oil.nvim",
    cmd = "Oil",
    keys = {
      { "-", "<cmd>Oil<cr>", desc = "Open parent directory in Oil" },
    },
    opts = {
      view_options = { show_hidden = true },
    },
  },
}
