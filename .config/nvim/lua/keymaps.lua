local map = vim.keymap.set

-- Clear search highlight
map("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })

-- Window navigation and resizing
map("n", "<C-h>", "<C-w>h", { desc = "Focus left window" })
map("n", "<C-j>", "<C-w>j", { desc = "Focus lower window" })
map("n", "<C-k>", "<C-w>k", { desc = "Focus upper window" })
map("n", "<C-l>", "<C-w>l", { desc = "Focus right window" })
map("n", "<C-Up>", "<cmd>resize +2<CR>", { desc = "Increase window height" })
map("n", "<C-Down>", "<cmd>resize -2<CR>", { desc = "Decrease window height" })
map("n", "<C-Left>", "<cmd>vertical resize -2<CR>", { desc = "Decrease window width" })
map("n", "<C-Right>", "<cmd>vertical resize +2<CR>", { desc = "Increase window width" })

-- Keep cursor centered during vertical jumps
map("n", "<C-d>", "<C-d>zz", { desc = "Half-page down centered" })
map("n", "<C-u>", "<C-u>zz", { desc = "Half-page up centered" })
map("n", "n", "nzzzv", { desc = "Next search match centered" })
map("n", "N", "Nzzzv", { desc = "Previous search match centered" })

-- Better visual indenting and paste without overwriting register
map("v", "<", "<gv", { desc = "Indent left and keep selection" })
map("v", ">", ">gv", { desc = "Indent right and keep selection" })
map("x", "<leader>p", '"_dP', { desc = "Paste without yanking selection" })

-- Buffers and files
map({ "n", "i" }, "<C-s>", "<cmd>write<CR>", { desc = "Save buffer" })
map("n", "<leader>bb", "<C-^>", { desc = "Toggle alternate buffer" })
map("n", "<leader>bd", "<cmd>bdelete<CR>", { desc = "Delete buffer" })

-- Builds and quickfix
map("n", "<leader>cm", "<cmd>make<CR>", { desc = "Run filetype makeprg" })
map("n", "<leader>xo", "<cmd>copen<CR>", { desc = "Open quickfix list" })
map("n", "<leader>xc", "<cmd>cclose<CR>", { desc = "Close quickfix list" })

-- Built-in Undotree and plugin updates
map("n", "<leader>u", "<cmd>Undotree<CR>", { desc = "Toggle built-in Undotree" })
map("n", "<leader>pu", function()
  vim.pack.update()
end, { desc = "Update vim.pack plugins" })

-- Diagnostics
map("n", "<leader>xd", vim.diagnostic.open_float, { desc = "Line diagnostic float" })
map("n", "<leader>xq", vim.diagnostic.setqflist, { desc = "Diagnostics to quickfix" })

-- Lightweight bottom terminal toggle
local term_buf, term_win
map({ "n", "t" }, "<C-\\>", function()
  if term_win and vim.api.nvim_win_is_valid(term_win) then
    vim.api.nvim_win_close(term_win, true)
    term_win = nil
    return
  end
  vim.cmd("botright 14split")
  term_win = vim.api.nvim_get_current_win()
  if term_buf and vim.api.nvim_buf_is_valid(term_buf) then
    vim.api.nvim_win_set_buf(term_win, term_buf)
  else
    vim.cmd.terminal()
    term_buf = vim.api.nvim_get_current_buf()
    vim.bo[term_buf].buflisted = false
  end
  vim.cmd.startinsert()
end, { desc = "Toggle bottom terminal" })
map("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })
