return {
  {
    "RRethy/nvim-treesitter-endwise",
    config = function()
      local lang = vim.treesitter.language.get_lang(vim.bo.filetype)
      if require("nvim-treesitter-endwise").is_supported(lang) then
        require("nvim-treesitter.endwise").attach(0)
      end
    end,
    dependencies = "nvim-treesitter/nvim-treesitter",
    event = "InsertEnter",
  },
}
