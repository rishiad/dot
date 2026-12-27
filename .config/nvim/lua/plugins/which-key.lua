local wk = require("which-key")

wk.setup()

wk.add({
  { "<leader>b", group = "buffers" },
  { "<leader>c", group = "code" },
  { "<leader>d", group = "document" },
  { "<leader>j", group = "jj" },
  { "<leader>r", group = "Rust" },
  { "<leader>s", group = "search" },
  { "<leader>w", group = "workspace" },
  { "<leader>x", group = "diagnostics / quickfix" },
})
