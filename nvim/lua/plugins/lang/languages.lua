return {
  -- Clojure
  { import = "lazyvim.plugins.extras.lang.clojure" },
  -- Python (Pyright setup)
  { import = "lazyvim.plugins.extras.lang.python" },
  -- Markdown (Marksman & TOC)
  { import = "lazyvim.plugins.extras.lang.markdown" },
  -- LaTeX
  { import = "lazyvim.plugins.extras.lang.tex" },
  -- Elixir
  { import = "lazyvim.plugins.extras.lang.elixir" },
  -- JSON
  { import = "lazyvim.plugins.extras.lang.json" },
  
  -- Treesitter additional parsers (Julia, R, Erlang, Org)
  {
    "nvim-treesitter/nvim-treesitter",
    opts = function(_, opts)
      if type(opts.ensure_installed) == "table" then
        vim.list_extend(opts.ensure_installed, {
          "julia",
          "r",
          "erlang",
          "org",
        })
      end
    end,
  },

  -- LSP Servers for missing LazyVim extras
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        julials = {}, -- Julia
        r_language_server = {}, -- R
        erlangls = {}, -- Erlang
      },
    },
  },

  -- Org mode for Neovim
  {
    "nvim-orgmode/orgmode",
    event = "VeryLazy",
    ft = { "org" },
    config = function()
      require("orgmode").setup({
        org_agenda_files = "~/org/**/*",
        org_default_notes_file = "~/org/refile.org",
      })
    end,
  },
}
