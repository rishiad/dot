local map = vim.keymap.set

-- fzf-lua: files, grep, buffers, LSP, and diagnostics
local fzf = require("fzf-lua")
fzf.setup({
  "default-title",
  winopts = {
    height = 0.85,
    width = 0.85,
    preview = {
      layout = "horizontal",
      horizontal = "right:55%",
    },
  },
  files = {
    fd_opts = [[--color=never --type f --hidden --follow --exclude .git --exclude .jj --exclude node_modules --exclude target]],
  },
  grep = {
    rg_opts = [[--column --line-number --no-heading --color=always --smart-case --max-columns=4096 --hidden --glob '!.git' --glob '!.jj' --glob '!node_modules' --glob '!target' -e]],
  },
})
fzf.register_ui_select()

map("n", "<leader><leader>", fzf.files, { desc = "Find files" })
map("n", "<leader>/", fzf.live_grep, { desc = "Live grep" })
map("n", "<leader>,", fzf.buffers, { desc = "Switch buffers" })
map("n", "<leader>.", fzf.resume, { desc = "Resume last picker" })
map("n", "<leader>bs", fzf.lgrep_curbuf, { desc = "Buffer search" })
map("n", "<leader>ds", fzf.lsp_document_symbols, { desc = "Document symbols" })
map("n", "<leader>ws", fzf.lsp_live_workspace_symbols, { desc = "Workspace symbols" })
map("n", "<leader>sw", fzf.grep_cword, { desc = "Search word under cursor" })
map("x", "<leader>sw", fzf.grep_visual, { desc = "Search visual selection" })
map("n", "<leader>so", fzf.oldfiles, { desc = "Search recent files" })
map("n", "<leader>sh", fzf.help_tags, { desc = "Search help tags" })
map("n", "<leader>xw", fzf.diagnostics_workspace, { desc = "Workspace diagnostics" })

-- flash.nvim: two-char jumps and Treesitter selections
local flash = require("flash")
flash.setup({
  modes = {
    search = { enabled = false },
    char = { jump_labels = true },
  },
})

map({ "n", "x", "o" }, "s", function()
  flash.jump()
end, { desc = "Flash jump" })
map({ "n", "x", "o" }, "S", function()
  flash.treesitter()
end, { desc = "Flash Treesitter" })
map("o", "r", function()
  flash.remote()
end, { desc = "Remote Flash" })
map({ "o", "x" }, "R", function()
  flash.treesitter_search()
end, { desc = "Treesitter search" })

-- oil.nvim: edit filesystem as a buffer
require("oil").setup({
  default_file_explorer = true,
  delete_to_trash = true,
  skip_confirm_for_simple_edits = true,
  view_options = {
    show_hidden = true,
  },
})
map("n", "-", "<cmd>Oil<CR>", { desc = "Open parent directory" })

-- grapple.nvim: pin active working-set files per project
local grapple = require("grapple")
grapple.setup({
  scope = "git_branch",
})

map("n", "<leader>m", grapple.toggle, { desc = "Pin/unpin file in Grapple" })
map("n", "<leader>M", grapple.toggle_tags, { desc = "Open Grapple menu" })
for i = 1, 5 do
  map("n", "<leader>" .. i, function()
    grapple.select({ index = i })
  end, { desc = "Jump to Grapple slot " .. i })
end

-- grug-far.nvim: workspace find-and-replace
local grug = require("grug-far")
grug.setup({})

map("n", "<leader>sr", function()
  grug.open({ prefills = { search = vim.fn.expand("<cword>") } })
end, { desc = "Search and replace word" })
map("x", "<leader>sr", function()
  grug.with_visual_selection()
end, { desc = "Search and replace selection" })
map("n", "<leader>sR", function()
  grug.open()
end, { desc = "Search and replace" })
