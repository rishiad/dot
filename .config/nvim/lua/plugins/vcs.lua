local map = vim.keymap.set
local jj_signs = require("jj-signs")

jj_signs.setup({})

map("n", "]h", function()
  if vim.wo.diff then
    vim.cmd.normal({ "]c", bang = true })
  else
    jj_signs.nav_hunk("next")
  end
end, { desc = "Next jj hunk" })

map("n", "[h", function()
  if vim.wo.diff then
    vim.cmd.normal({ "[c", bang = true })
  else
    jj_signs.nav_hunk("prev")
  end
end, { desc = "Previous jj hunk" })

map("n", "<leader>jp", jj_signs.preview_hunk, { desc = "Preview jj hunk" })
map("n", "<leader>ji", jj_signs.preview_hunk_inline, { desc = "Preview jj hunk inline" })
map("n", "<leader>jr", jj_signs.restore_hunk, { desc = "Restore jj hunk" })
map("n", "<leader>jb", jj_signs.blame_line, { desc = "Blame line (jj)" })
map("n", "<leader>jd", jj_signs.diffthis, { desc = "Diff buffer (jj)" })
