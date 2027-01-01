vim.g.mapleader = ","

vim.o.autowriteall = true
vim.o.swapfile = false
vim.o.undofile = true
vim.o.showmode = false
vim.o.termguicolors = true

vim.o.number = true
vim.o.signcolumn = "yes"
vim.o.cursorline = true
vim.o.colorcolumn = "81"
vim.o.wrap = false
vim.o.list = true
vim.opt.listchars = { trail = "·", precedes = "«", extends = "»", tab = "▸ " }

vim.o.expandtab = true
vim.o.tabstop = 4
vim.o.shiftwidth = 4
vim.o.softtabstop = 4
vim.o.copyindent = true

vim.o.ignorecase = true
vim.o.smartcase = true

vim.o.foldmethod = "marker"
vim.o.foldlevelstart = 99

vim.opt.tags:append("build/tags")
vim.opt.wildignore:append({
  "*.o", "*.lo", "*.obj", "*.exe", "*.pyc", "*.pyo",
  "*.bak", "*.jpg", "*.gif", "*.png",
  "*/.git/*", "*/.hg/*", "*/.svn/*",
})

-- Tomorrow Night, which Ghostty's default colors are based on.
require("mini.base16").setup({
  palette = {
    base00 = "#1d1f21", base01 = "#282a2e", base02 = "#373b41", base03 = "#969896",
    base04 = "#b4b7b4", base05 = "#c5c8c6", base06 = "#e0e0e0", base07 = "#ffffff",
    base08 = "#cc6666", base09 = "#de935f", base0A = "#f0c674", base0B = "#b5bd68",
    base0C = "#8abeb7", base0D = "#81a2be", base0E = "#b294bb", base0F = "#a3685a",
  },
})
vim.g.colors_name = "tomorrow-night"

require("mini.icons").setup()
require("mini.statusline").setup()
require("mini.tabline").setup()
require("mini.pairs").setup()
require("mini.files").setup()
require("gitsigns").setup()

-- No other file type is formatted on save.
vim.g.d2_fmt_autosave = 0

local fzf = require("fzf-lua")
fzf.setup({ winopts = { preview = { default = "builtin" } } })
fzf.register_ui_select()

local clue = require("mini.clue")
clue.setup({
  triggers = {
    { mode = "n", keys = "<Leader>" },
    { mode = "n", keys = "g" },
    { mode = "x", keys = "g" },
    { mode = "n", keys = "[" },
    { mode = "n", keys = "]" },
    { mode = "n", keys = "z" },
    { mode = "n", keys = "<C-w>" },
  },
  clues = {
    clue.gen_clues.g(),
    clue.gen_clues.square_brackets(),
    clue.gen_clues.windows(),
    clue.gen_clues.z(),
  },
})

vim.api.nvim_create_autocmd("FileType", {
  callback = function(event)
    -- Fails for file types without a grammar, which keep the regex highlighting.
    pcall(vim.treesitter.start, event.buf)
  end,
})

vim.o.autocomplete = true
vim.o.complete = ".,w,b"
vim.o.completeopt = "menuone,noselect,popup"
vim.diagnostic.config({ virtual_text = true })

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(event)
    local client = assert(vim.lsp.get_client_by_id(event.data.client_id))
    if client:supports_method("textDocument/completion") then
      vim.lsp.completion.enable(true, client.id, event.buf)
      vim.bo[event.buf].complete = "o,.,w,b"
    end
  end,
})

vim.lsp.enable({ "bashls", "nixd", "pyright", "ruff", "rust_analyzer" })
-- Comes from the device, such as Apple's command line tools.
if vim.fn.executable("clangd") == 1 then
  vim.lsp.enable("clangd")
end

local function map(keys, action, desc)
  vim.keymap.set("n", keys, action, { desc = desc })
end

map("<F2>", function()
  if not MiniFiles.close() then
    local file = vim.api.nvim_buf_get_name(0)
    MiniFiles.open(vim.uv.fs_stat(file) and file or nil)
  end
end, "Browse files")
map("<F3>", function()
  local clients = vim.lsp.get_clients({ bufnr = 0, method = "textDocument/documentSymbol" })
  if #clients > 0 then
    fzf.lsp_document_symbols()
  else
    fzf.treesitter()
  end
end, "Symbols in this file")

map("<leader>f", fzf.files, "Find file")
map("<leader>b", fzf.buffers, "Find buffer")
map("<leader>g", fzf.live_grep, "Search in files")
map("<C-Tab>", "<Cmd>bnext<CR>", "Next buffer")
map("<C-S-Tab>", "<Cmd>bprevious<CR>", "Previous buffer")

map("<Esc>", "<Cmd>nohlsearch<CR>", "Clear search highlights")
map("<leader>wt", [[<Cmd>%s/\t/    /ge<CR>]], "Replace tabs with spaces")
map("<leader>ws", [[<Cmd>%s/\s\+$//e<CR>]], "Remove trailing whitespace")
map("<leader>i", function()
  vim.api.nvim_put({ os.date("%Y-%m-%d %I:%M:%S") }, "c", true, true)
end, "Insert timestamp")

map("<leader>mm", "<Cmd>make! -C build<CR>", "Make")
map("<leader>mc", "<Cmd>make! -C build ctags cscope<CR>", "Make tags")

map("<leader>h", "<C-w>h", "Window left")
map("<leader>j", "<C-w>j", "Window below")
map("<leader>k", "<C-w>k", "Window above")
map("<leader>l", "<C-w>l", "Window right")

map("<leader>tn", "<C-t>", "Back from definition")
map("<leader>tp", "<C-]>", "Go to definition")
