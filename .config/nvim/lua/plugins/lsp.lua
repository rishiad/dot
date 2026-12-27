local map = vim.keymap.set

-- Diagnostics display
vim.diagnostic.config({
  severity_sort = true,
  underline = true,
  update_in_insert = false,
  virtual_text = {
    spacing = 2,
    source = "if_many",
  },
  float = {
    border = "rounded",
    source = "if_many",
  },
})

-- Share blink.cmp capabilities with all native LSP servers
vim.lsp.config("*", {
  capabilities = require("blink.cmp").get_lsp_capabilities(),
  root_markers = { ".jj", ".git" },
})

-- Buffer-local LSP keymaps (supplements Neovim 0.12 defaults: grn, gra, grr, gri, grt, gO, K)
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("lsp_attach_maps", { clear = true }),
  callback = function(ev)
    local buf = ev.buf
    local client = vim.lsp.get_client_by_id(ev.data.client_id)

    map("n", "gd", vim.lsp.buf.definition, { buffer = buf, desc = "Go to definition" })
    map("n", "gD", vim.lsp.buf.declaration, { buffer = buf, desc = "Go to declaration" })
    map("n", "<leader>ci", function()
      local enabled = vim.lsp.inlay_hint.is_enabled({ bufnr = buf })
      vim.lsp.inlay_hint.enable(not enabled, { bufnr = buf })
    end, { buffer = buf, desc = "Toggle inlay hints" })

    if client and client.name == "clangd" then
      map("n", "<leader>ch", "<cmd>LspClangdSwitchSourceHeader<CR>", {
        buffer = buf,
        desc = "Switch C/C++ header/source",
      })
    end

    if client and client.name == "ruff" then
      client.server_capabilities.hoverProvider = false
    end
  end,
})

-- rustaceanvim manages rust-analyzer (do not call vim.lsp.enable("rust_analyzer"))
vim.g.rustaceanvim = {
  server = {
    on_attach = function(_, bufnr)
      map("n", "K", function()
        vim.cmd.RustLsp({ "hover", "actions" })
      end, { buffer = bufnr, desc = "Rust hover actions" })
      map("n", "<leader>rm", function()
        vim.cmd.RustLsp("expandMacro")
      end, { buffer = bufnr, desc = "Rust expand macro" })
      map("n", "<leader>rr", function()
        vim.cmd.RustLsp("runnables")
      end, { buffer = bufnr, desc = "Rust runnables" })
      map("n", "<leader>rd", function()
        vim.cmd.RustLsp("debuggables")
      end, { buffer = bufnr, desc = "Rust debuggables" })
      map("n", "<leader>re", function()
        vim.cmd.RustLsp("explainError")
      end, { buffer = bufnr, desc = "Rust explain error" })
      map("n", "<leader>rc", function()
        vim.cmd.RustLsp("openCargo")
      end, { buffer = bufnr, desc = "Rust open Cargo.toml" })
    end,
    default_settings = {
      ["rust-analyzer"] = {
        cargo = {
          allFeatures = true,
        },
        check = {
          command = "clippy",
        },
        procMacro = {
          enable = true,
        },
      },
    },
  },
}

-- Enable primary language servers
vim.lsp.enable({
  "clangd",
  "gopls",
  "ty",
  "ruff",
  "tsc",
})

-- Enable optional misc servers when installed
local optional_servers = {
  lua_ls = "lua-language-server",
  bashls = "bash-language-server",
  jsonls = "vscode-json-language-server",
  yamlls = "yaml-language-server",
  taplo = "taplo",
  marksman = "marksman",
}
for server, bin in pairs(optional_servers) do
  if vim.fn.executable(bin) == 1 then
    vim.lsp.enable(server)
  end
end

-- conform.nvim: async formatting with LSP fallback
local conform = require("conform")
conform.setup({
  formatters_by_ft = {
    go = { "goimports", "gofmt" },
    rust = { "rustfmt", lsp_format = "fallback" },
    c = { "clang-format" },
    cpp = { "clang-format" },
    python = { "ruff_fix", "ruff_format" },
    javascript = { "biome", "prettier", stop_after_first = true },
    javascriptreact = { "biome", "prettier", stop_after_first = true },
    typescript = { "biome", "prettier", stop_after_first = true },
    typescriptreact = { "biome", "prettier", stop_after_first = true },
    json = { "biome", "prettier", stop_after_first = true },
    jsonc = { "biome", "prettier", stop_after_first = true },
    css = { "biome", "prettier", stop_after_first = true },
    lua = { "stylua" },
  },
  format_on_save = {
    timeout_ms = 500,
    lsp_format = "fallback",
  },
})

map({ "n", "v" }, "<leader>cf", function()
  conform.format({ async = true, lsp_format = "fallback" })
end, { desc = "Format buffer or range" })
