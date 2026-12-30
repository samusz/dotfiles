-- File:        nvim/lua/config/keymaps.lua
-- Last update: 2026-12-30
-- Author:      smuszlak
-- License:     CC-BY-NC-4.0 (https://creativecommons.org/licenses/by-nc/4.0/)
-- Changes:     Added Azerty adaptations and French keyboard QoL keys.

-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

local map = vim.keymap.set

-- Easier command mode entry for Azerty (where ; and : are on the same key but shifted)
map({ "n", "x" }, ";", ":", { desc = "Enter command mode (Azerty ; to :)" })

-- Map the French Azerty '²' key to something useful, like toggling a terminal or Neotree
map({ "n", "t", "i", "v" }, "²", "<cmd>ToggleTerm<cr>", { desc = "Toggle Terminal" })

-- Keeps visual selection when indenting
map("v", "<", "<gv", { desc = "Indent left" })
map("v", ">", ">gv", { desc = "Indent right" })
