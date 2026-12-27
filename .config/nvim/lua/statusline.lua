local modes = {
  n = "NORMAL",
  no = "OP",
  v = "VISUAL",
  V = "V-LINE",
  ["\22"] = "V-BLOCK",
  i = "INSERT",
  R = "REPLACE",
  c = "CMD",
  t = "TERM",
}

local function mode_label()
  local m = vim.api.nvim_get_mode().mode
  return " " .. (modes[m] or m:upper()) .. " "
end

local function diagnostics()
  local counts = vim.diagnostic.count(0)
  local e = counts[vim.diagnostic.severity.ERROR] or 0
  local w = counts[vim.diagnostic.severity.WARN] or 0
  local parts = {}
  if e > 0 then
    parts[#parts + 1] = "E:" .. e
  end
  if w > 0 then
    parts[#parts + 1] = "W:" .. w
  end
  return #parts > 0 and (" " .. table.concat(parts, " ")) or ""
end

local function lsp_names()
  local clients = vim.lsp.get_clients({ bufnr = 0 })
  if #clients == 0 then
    return ""
  end
  local names = {}
  for _, c in ipairs(clients) do
    names[#names + 1] = c.name
  end
  return " [" .. table.concat(names, ",") .. "]"
end

local function grapple_tag()
  local ok, grapple = pcall(require, "grapple")
  if not ok or not grapple.exists() then
    return ""
  end
  return " [" .. grapple.name_or_index() .. "]"
end

function _G.Statusline()
  return table.concat({
    "%#StatusLine#",
    mode_label(),
    " %f%m%r",
    grapple_tag(),
    diagnostics(),
    "%=",
    lsp_names(),
    " %y %l:%c %p%% ",
  })
end

vim.opt.statusline = "%!v:lua.Statusline()"
