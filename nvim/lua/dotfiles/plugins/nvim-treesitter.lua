return {
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    config = function(_, opts)
      vim.api.nvim_create_autocmd("User", {
        callback = function() require("nvim-treesitter").install(opts.ensure_installed) end,
        desc = "Install configured tree-sitter parsers",
        group = Dotfiles.augroup("plugins.nvim-treesitter.install"),
        once = true,
        pattern = "VeryLazy",
      })

      Dotfiles.treesitter.on_available(function(buf, win)
        vim.treesitter.start(buf)

        vim.bo[buf].indentexpr = require("nvim-treesitter").indentexpr

        if win and vim.api.nvim_win_is_valid(win) then
          vim.wo[win][0].foldexpr = vim.treesitter.foldexpr
          vim.wo[win][0].foldmethod = "expr"
        end
      end)
    end,
    lazy = false,
    opts = {
      ensure_installed = {
        "bash",
        "c",
        "cmake",
        "cpp",
        "css",
        "diff",
        "doxygen",
        "fish",
        "gitcommit",
        "html",
        "javascript",
        "jsdoc",
        "json",
        "just",
        "lua",
        "luadoc",
        "luap",
        "make",
        "markdown",
        "markdown_inline",
        "printf",
        "python",
        "query",
        "regex",
        "rust",
        "sql",
        "typescript",
        "vim",
        "vimdoc",
        "yaml",
      },
    },
  },
  {
    "mason-org/mason.nvim",
    opts = {
      ensure_installed = { "tree-sitter-cli" },
    },
  },
}
