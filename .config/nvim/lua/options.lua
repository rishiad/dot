local o = vim.opt

-- Line numbers and sign column
o.number = true
o.relativenumber = true
o.signcolumn = "yes"
o.cursorline = true
o.scrolloff = 8
o.sidescrolloff = 8
o.wrap = false

-- Indentation
o.expandtab = true
o.shiftwidth = 4
o.tabstop = 4
o.softtabstop = 4
o.smartindent = true

-- Search
o.ignorecase = true
o.smartcase = true
o.inccommand = "split"

-- Splits
o.splitright = true
o.splitbelow = true

-- Files, undo, and timings
o.undofile = true
o.swapfile = false
o.updatetime = 200
o.timeoutlen = 300
o.confirm = true

-- System clipboard and mouse
o.clipboard = "unnamedplus"
o.mouse = "a"

-- Appearance and UI
o.termguicolors = true
o.winborder = "rounded"
o.laststatus = 3
o.showmode = false
o.completeopt = { "menu", "menuone", "noselect" }
o.list = true
o.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

-- Folding (treesitter foldexpr enabled on FileType)
o.foldlevel = 99
o.foldlevelstart = 99
o.foldenable = true

-- Fast grep integration
if vim.fn.executable("rg") == 1 then
  o.grepprg = "rg --vimgrep --smart-case --hidden --glob '!.git' --glob '!.jj'"
  o.grepformat = "%f:%l:%c:%m"
end
