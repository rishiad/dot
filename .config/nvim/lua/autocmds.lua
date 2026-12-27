local augroup = function(name)
  return vim.api.nvim_create_augroup("core_" .. name, { clear = true })
end

-- Highlight yanked text
vim.api.nvim_create_autocmd("TextYankPost", {
  group = augroup("yank_highlight"),
  callback = function()
    vim.hl.on_yank({ timeout = 150 })
  end,
})

-- Re-equalize splits on terminal resize
vim.api.nvim_create_autocmd("VimResized", {
  group = augroup("resize_splits"),
  callback = function()
    local tab = vim.fn.tabpagenr()
    vim.cmd("tabdo wincmd =")
    vim.cmd("tabnext " .. tab)
  end,
})

-- Return to last cursor position on file open
vim.api.nvim_create_autocmd("BufReadPost", {
  group = augroup("last_loc"),
  callback = function(ev)
    local exclude = { gitcommit = true, jjdescription = true }
    if exclude[vim.bo[ev.buf].filetype] then
      return
    end
    local mark = vim.api.nvim_buf_get_mark(ev.buf, '"')
    local lines = vim.api.nvim_buf_line_count(ev.buf)
    if mark[1] > 0 and mark[1] <= lines then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- Close utility buffers with q
vim.api.nvim_create_autocmd("FileType", {
  group = augroup("close_with_q"),
  pattern = { "help", "qf", "checkhealth", "lspinfo", "man", "nvim-undotree" },
  callback = function(ev)
    vim.bo[ev.buf].buflisted = false
    vim.keymap.set("n", "q", "<cmd>close<CR>", { buffer = ev.buf, silent = true, desc = "Close window" })
  end,
})

-- Language-specific indentation and :make commands
local ft_settings = {
  go = { expandtab = false, shiftwidth = 4, tabstop = 4, makeprg = "go test ./..." },
  rust = { expandtab = true, shiftwidth = 4, tabstop = 4, makeprg = "cargo check --message-format=short" },
  cpp = { expandtab = true, shiftwidth = 2, tabstop = 2, makeprg = "cmake --build build" },
  c = { expandtab = true, shiftwidth = 2, tabstop = 2, makeprg = "cmake --build build" },
  python = { expandtab = true, shiftwidth = 4, tabstop = 4, makeprg = "pytest -q" },
  typescript = { expandtab = true, shiftwidth = 2, tabstop = 2 },
  typescriptreact = { expandtab = true, shiftwidth = 2, tabstop = 2 },
  javascript = { expandtab = true, shiftwidth = 2, tabstop = 2 },
  javascriptreact = { expandtab = true, shiftwidth = 2, tabstop = 2 },
  lua = { expandtab = true, shiftwidth = 2, tabstop = 2 },
  json = { expandtab = true, shiftwidth = 2, tabstop = 2 },
  yaml = { expandtab = true, shiftwidth = 2, tabstop = 2 },
}

vim.api.nvim_create_autocmd("FileType", {
  group = augroup("ft_settings"),
  callback = function(ev)
    local cfg = ft_settings[ev.match]
    if not cfg then
      return
    end
    for k, v in pairs(cfg) do
      vim.bo[ev.buf][k] = v
    end
  end,
})

-- Start native Treesitter highlighting and folding whenever a parser exists
vim.api.nvim_create_autocmd("FileType", {
  group = augroup("treesitter_start"),
  callback = function(ev)
    if pcall(vim.treesitter.start, ev.buf) then
      vim.wo[0][0].foldmethod = "expr"
      vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
    end
  end,
})
