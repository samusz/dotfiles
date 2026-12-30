return {
  -- Nerd Font Config for LazyVim (enable standard icons)
  {
    "LazyVim/LazyVim",
    opts = {
      -- Enables proper web-dev icons and UI glyphs
      icons = {
        misc = {
          dots = "󰇘",
        },
      },
    },
  },
  
  -- Zen mode for presentations/focus (similar to Doom's zen)
  {
    "folke/zen-mode.nvim",
    cmd = "ZenMode",
    opts = {
      window = {
        backdrop = 0.95,
        width = 120, -- width of the Zen window
        options = {
          signcolumn = "no",
          number = false,
          relativenumber = false,
          cursorline = false,
          cursorcolumn = false,
          foldcolumn = "0",
          list = false,
        },
      },
      plugins = {
        gitsigns = { enabled = false },
        tmux = { enabled = false },
      },
    },
    keys = { { "<leader>z", "<cmd>ZenMode<cr>", desc = "Zen Mode" } },
  },

  -- Twilight (dims inactive code portions)
  {
    "folke/twilight.nvim",
    cmd = "Twilight",
    keys = { { "<leader>T", "<cmd>Twilight<cr>", desc = "Twilight" } },
  },
}
