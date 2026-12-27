local map = vim.keymap.set

-- nvim-treesitter (main branch: parser installation only; highlighting starts in autocmds.lua)
local core_parsers = {
  "bash",
  "c",
  "cmake",
  "cpp",
  "css",
  "diff",
  "dockerfile",
  "go",
  "gomod",
  "gosum",
  "html",
  "javascript",
  "json",
  "lua",
  "luadoc",
  "markdown",
  "markdown_inline",
  "python",
  "query",
  "regex",
  "rust",
  "toml",
  "tsx",
  "typescript",
  "vim",
  "vimdoc",
  "yaml",
}

local ts = require("nvim-treesitter")
ts.setup({})

vim.api.nvim_create_user_command("TSInstallCore", function()
  if vim.fn.executable("tree-sitter") == 0 then
    vim.notify("Install tree-sitter-cli first: brew install tree-sitter-cli", vim.log.levels.WARN)
    return
  end
  ts.install(core_parsers)
end, { desc = "Install core Treesitter parsers" })

-- nvim-treesitter-textobjects (main branch)
local ts_to = require("nvim-treesitter-textobjects")
local ts_select = require("nvim-treesitter-textobjects.select")
local ts_move = require("nvim-treesitter-textobjects.move")

ts_to.setup({
  select = {
    lookahead = true,
    selection_modes = {
      ["@parameter.outer"] = "v",
      ["@function.outer"] = "V",
      ["@class.outer"] = "V",
    },
  },
  move = {
    set_jumps = true,
  },
})

local select_maps = {
  ["af"] = "@function.outer",
  ["if"] = "@function.inner",
  ["ac"] = "@class.outer",
  ["ic"] = "@class.inner",
  ["aa"] = "@parameter.outer",
  ["ia"] = "@parameter.inner",
}
for lhs, query in pairs(select_maps) do
  map({ "x", "o" }, lhs, function()
    ts_select.select_textobject(query, "textobjects")
  end, { desc = "Select " .. query })
end

map({ "n", "x", "o" }, "]f", function()
  ts_move.goto_next_start("@function.outer", "textobjects")
end, { desc = "Next function start" })
map({ "n", "x", "o" }, "[f", function()
  ts_move.goto_previous_start("@function.outer", "textobjects")
end, { desc = "Previous function start" })
map({ "n", "x", "o" }, "]F", function()
  ts_move.goto_next_end("@function.outer", "textobjects")
end, { desc = "Next function end" })
map({ "n", "x", "o" }, "[F", function()
  ts_move.goto_previous_end("@function.outer", "textobjects")
end, { desc = "Previous function end" })
map({ "n", "x", "o" }, "]a", function()
  ts_move.goto_next_start("@parameter.inner", "textobjects")
end, { desc = "Next parameter" })
map({ "n", "x", "o" }, "[a", function()
  ts_move.goto_previous_start("@parameter.inner", "textobjects")
end, { desc = "Previous parameter" })

-- mini.ai, mini.surround, and mini.pairs
require("mini.ai").setup({ n_lines = 500 })
require("mini.surround").setup()
require("mini.pairs").setup()

-- blink.cmp: fast Rust fuzzy completion and signature help
require("blink.cmp").setup({
  keymap = {
    preset = "default",
    ["<CR>"] = { "accept", "fallback" },
    ["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
    ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
  },
  appearance = {
    nerd_font_variant = "mono",
  },
  completion = {
    documentation = {
      auto_show = true,
      auto_show_delay_ms = 200,
    },
    list = {
      selection = { preselect = true, auto_insert = false },
    },
  },
  signature = { enabled = true },
  sources = {
    default = { "lsp", "path", "snippets", "buffer" },
  },
  fuzzy = {
    implementation = "prefer_rust_with_warning",
  },
})
