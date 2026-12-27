vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Built-in Neovim 0.12 optional packages
vim.cmd.packadd("nvim.undotree")
vim.cmd.packadd("nvim.difftool")
vim.cmd.packadd("cfilter")
vim.cmd.packadd("nohlsearch")

-- Enable Neovim 0.12 experimental message/cmdline UI if present
pcall(function()
  require("vim._core.ui2").enable({})
end)

require("options")
require("keymaps")
require("autocmds")
require("statusline")

-- Register pack hooks before the first vim.pack.add() call
vim.api.nvim_create_autocmd("PackChanged", {
  group = vim.api.nvim_create_augroup("pack_hooks", { clear = true }),
  callback = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if name == "nvim-treesitter" and (kind == "install" or kind == "update") then
      if not ev.data.active then
        vim.cmd.packadd("nvim-treesitter")
      end
      pcall(vim.cmd, "TSUpdate")
    end
  end,
})

vim.pack.add({
  "https://github.com/folke/tokyonight.nvim",
  "https://github.com/folke/which-key.nvim",
  "https://github.com/nvim-mini/mini.nvim",
  "https://github.com/ibhagwan/fzf-lua",
  "https://github.com/folke/flash.nvim",
  "https://github.com/stevearc/oil.nvim",
  "https://github.com/cbochs/grapple.nvim",
  "https://github.com/MagicDuck/grug-far.nvim",
  { src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },
  { src = "https://github.com/nvim-treesitter/nvim-treesitter-textobjects", version = "main" },
  { src = "https://github.com/saghen/blink.cmp", version = vim.version.range("1.*") },
  "https://github.com/rafamadriz/friendly-snippets",
  "https://github.com/neovim/nvim-lspconfig",
  "https://github.com/stevearc/conform.nvim",
  { src = "https://github.com/mrcjkb/rustaceanvim", version = vim.version.range("^9") },
  "https://github.com/bnrobinson93/jj-signs.nvim",
}, {
  confirm = #vim.api.nvim_list_uis() > 0,
})

require("plugins.ui")
require("plugins.which-key")
require("plugins.nav")
require("plugins.edit")
require("plugins.lsp")
require("plugins.vcs")
