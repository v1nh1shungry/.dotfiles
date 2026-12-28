local map = Dotfiles.map

vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

-- https://github.com/nvim-mini/mini.operators {{{
do
  ---@param lhs string[]
  ---@param mode? string|string[]
  local function remove_lsp_mappings(lhs, mode)
    local modes = type(mode) == "table" and mode or { mode or "n" }
    ---@cast modes string[]
    for _, m in ipairs(modes) do
      local to_del = vim
        .iter(lhs)
        :filter(function(key)
          local map_desc = vim.fn.maparg(key, m, false, true).desc
          return map_desc and string.find(map_desc, "vim%.lsp") ~= nil
        end)
        :totable()
      if #to_del > 0 then
        vim.keymap.del(m, to_del)
      end
    end
  end

  remove_lsp_mappings({ "grn", "grr", "gri", "grt", "grx", "gO" })
  remove_lsp_mappings({ "gra" }, { "n", "x" })
end
-- }}}

map({ "<C-q>", "<Cmd>bd<CR>", desc = ":bdelete" })
map({ "<Leader>qq", "<Cmd>qa!<CR>", desc = "Quit" })

map({ "<C-s>", "<Cmd>w<CR><Esc>", desc = ":write", mode = { "i", "x", "n", "s" } })

-- Modified from https://github.com/LazyVim/LazyVim {{{
map({ "<", "<gv", mode = "v", desc = "Indent Left" })
map({ ">", ">gv", mode = "v", desc = "Indent Right" })

map({ ",", ",<C-g>u", mode = "i" })
map({ ".", ".<C-g>u", mode = "i" })
map({ ";", ";<C-g>u", mode = "i" })

map({ "j", "v:count == 0 ? 'gj' : 'j'", expr = true, desc = "Down", mode = { "n", "x" } })
map({ "k", "v:count == 0 ? 'gk' : 'k'", expr = true, desc = "Up", mode = { "n", "x" } })
map({ "<Down>", "v:count == 0 ? 'gj' : 'j'", expr = true, desc = "Down", mode = { "n", "x" } })
map({ "<Up>", "v:count == 0 ? 'gk' : 'k'", expr = true, desc = "Up", mode = { "n", "x" } })

map({ "<C-j>", "<cmd>execute 'move .+' . v:count1<cr>==", desc = "Move Down" })
map({ "<C-k>", "<cmd>execute 'move .-' . (v:count1 + 1)<cr>==", desc = "Move Up" })
map({ "<C-j>", ":<C-u>execute \"'<,'>move '>+\" . v:count1<cr>gv=gv", mode = "v", desc = "Move Down" })
map({ "<C-k>", ":<C-u>execute \"'<,'>move '<-\" . (v:count1 + 1)<cr>gv=gv", mode = "v", desc = "Move Up" })

map({
  "<Esc>",
  function()
    vim.cmd("noh")
    vim.snippet.stop()
    return "<Esc>"
  end,
  expr = true,
  mode = { "i", "n", "s" },
  desc = "Escape and Clear Highlight",
})

map({ "n", "'Nn'[v:searchforward].'zv'", expr = true, desc = "Next Search" })
map({ "n", "'Nn'[v:searchforward]", mode = { "x", "o" }, expr = true, desc = "Next Search" })
map({ "N", "'nN'[v:searchforward].'zv'", expr = true, desc = "Previous Search" })
map({ "N", "'nN'[v:searchforward]", mode = { "x", "o" }, expr = true, desc = "Previous Search" })

map({
  "<Leader>xl",
  function() pcall(vim.fn.getloclist(0, { winid = 0 }).winid ~= 0 and vim.cmd.lclose or vim.cmd.lopen) end,
  desc = "Toggle Location List",
})
map({
  "<Leader>xq",
  function() pcall(vim.fn.getqflist({ winid = 0 }).winid ~= 0 and vim.cmd.cclose or vim.cmd.copen) end,
  desc = "Toggle Quickfix List",
})
-- }}}

map({ "gV", '"`[" . strpart(getregtype(), 0, 1) . "`]"', expr = true, desc = "Select Changed Text" })

map({ "<Leader><Tab>q", "<Cmd>tabclose<CR>", desc = ":tabclose" })
map({ "<Leader><Tab><Tab>", "<Cmd>tabnew<CR>", desc = ":tabnew" })
map({ "[<S-Tab>", "<Cmd>tabfirst<CR>", desc = ":tabfirst" })
map({ "]<S-Tab>", "<Cmd>tablast<CR>", desc = ":tablast" })
map({ "]<Tab>", function() vim.cmd("+" .. vim.v.count1 .. "tabnext") end, desc = "Next Tab" })
map({ "[<Tab>", function() vim.cmd("-" .. vim.v.count1 .. "tabnext") end, desc = "Previous Tab" })

map({ "<Leader>bn", "<Cmd>enew<CR>", desc = ":enew" })

map({
  "<Leader>fc",
  function() vim.cmd("edit " .. vim.fs.joinpath(vim.fn.stdpath("data"), "nvim.user")) end,
  desc = "Edit User Configuration",
})

map({ "<Leader>pl", "<Cmd>Lazy home<CR>", desc = "Lazy" })

map({ "$", "g_", mode = "x", desc = "End of Line" })

map({ "<Leader>ui", "<Cmd>Inspect<CR>", desc = ":Inspect" })
map({ "<Leader>uI", "<Cmd>InspectTree<CR>", desc = ":InspectTree" })

do
  ---@param severity string
  ---@param next? boolean
  ---@param ending? boolean
  local function goto_diagnostic(severity, next, ending)
    return function()
      vim.diagnostic.jump({
        count = (next and 1 or -1) * (ending and vim._maxint or vim.v.count1),
        severity = vim.diagnostic.severity[severity],
        wrap = not ending,
      })
    end
  end

  map({ "]w", goto_diagnostic("WARN", true), desc = "Next Warning" })
  map({ "[w", goto_diagnostic("WARN"), desc = "Previous Warning" })
  map({ "]W", goto_diagnostic("WARN", true, true), desc = "Last Warning" })
  map({ "[W", goto_diagnostic("WARN", false, true), desc = "First Warning" })
  map({ "]e", goto_diagnostic("ERROR", true), desc = "Next Error" })
  map({ "[e", goto_diagnostic("ERROR"), desc = "Previous Error" })
  map({ "]E", goto_diagnostic("ERROR", true, true), desc = "Last Error" })
  map({ "[E", goto_diagnostic("ERROR", false, true), desc = "First Error" })
end

map({ "<Leader>xx", vim.diagnostic.setloclist, desc = "Document Diagnostics" })
map({ "<Leader>xX", vim.diagnostic.setqflist, desc = "Workspace Diagnostics" })

map({ "<BS>", "<C-o>s", mode = "s" })

map({
  "dm",
  function()
    local input = vim.fn.getcharstr()
    if not input:match("^%a$") then
      Snacks.notify.error("Invalid mark: operation cancelled")
      return
    end
    if input:match("^%u$") then
      vim.api.nvim_del_mark(input)
    else
      vim.api.nvim_buf_del_mark(0, input)
    end
    vim.cmd("redraw!")
  end,
  desc = "Delete Mark",
})
map({
  "dm-",
  function()
    local cur_ln = vim.api.nvim_win_get_cursor(0)

    for _, mark in ipairs(vim.fn.getmarklist(vim.api.nvim_get_current_buf())) do
      local name = mark.mark:sub(2, 2)
      if cur_ln[1] == mark.pos[2] and name:match("^%l$") then
        vim.api.nvim_buf_del_mark(0, name)
      end
    end

    vim.cmd("redraw!")
  end,
  desc = "Delete Mark in Current Line",
})
map({ "dm<Space>", "<Cmd>delm!<Bar>redraw!<CR>", desc = "Delete All Marks" })

-- https://github.com/chrisgrieser/nvim-origami/blob/main/lua/origami/fold-keymaps.lua {{{
do
  local function normal(expr) return vim.cmd("normal! " .. expr) end

  map({
    "h",
    function()
      local count = vim.v.count1
      for _ = 1, count do
        if vim.api.nvim_win_get_cursor(0)[2] == 0 then
          local ok = pcall(normal, "zc")
          if not ok then
            normal("h")
          end
        else
          normal("h")
        end
      end
    end,
    desc = "Left",
  })

  map({
    "l",
    function()
      local count = vim.v.count1
      for _ = 1, count do
        pcall(normal, vim.fn.foldclosed(".") > -1 and "zo" or "l")
      end
    end,
    desc = "Right",
  })
end
-- }}}

map({ "g/", "<Esc>/\\%V", mode = "x", silent = false, desc = "Search Selection" })

vim.keymap.del("n", "<C-w><C-d>")

-- Modified from https://github.com/chrisgrieser/nvim-recorder {{{
map({
  "q",
  function()
    if vim.fn.reg_recording() == "" then
      Snacks.notify("Starting recording...")
      return "qa"
    end

    Snacks.notify("Recording completed")
    return "q"
  end,
  expr = true,
  desc = "Record Macro",
})
-- }}}

map({ "<C-f>", "<Right>", desc = "Forward", mode = "!" })
map({ "<C-b>", "<Left>", desc = "Backward", mode = "!" })
map({ "<C-a>", "<Home>", desc = "Begin of Line", mode = "!" })
map({ "<C-e>", "<End>", desc = "End of Line", mode = "!" })

map({ "<Leader>qr", "<Cmd>restart<CR>", desc = "Restart" })
