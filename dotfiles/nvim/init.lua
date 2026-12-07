-- Set leader key
vim.g.mapleader = " "

-- Set basic options
vim.opt.termguicolors = true
-- 'background' is not set here: Neovim detects light/dark from kitty
vim.opt.clipboard = "unnamedplus"
vim.opt.number = true
vim.opt.relativenumber = true

-- Tabs & Indentation
vim.opt.expandtab = true -- Use spaces instead of tabs
vim.opt.shiftwidth = 2 -- Size of an indent
vim.opt.tabstop = 4 -- How wide a real tab character is shown (Go, Makefiles)
vim.opt.softtabstop = 2 -- Number of spaces inserted when pressing Tab
vim.opt.wrap = true
vim.opt.linebreak = true

-- Fonts
vim.opt.guifont = "JetBrainsMono:h16"

-- Colors
vim.opt.termguicolors = true
highlight = { enable = true }

vim.opt.backupcopy = "yes"

-- Bootstrap lazy.nvim if not installed
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-- Standard LSP keymaps for handling Harper (and other LSPs)
vim.keymap.set("n", "<leader>f", vim.lsp.buf.code_action, { desc = "Spelling Suggestions" })
vim.keymap.set("n", "]d", vim.diagnostic.goto_next, { desc = "Next Typo/Error" })
vim.keymap.set("n", "[d", vim.diagnostic.goto_prev, { desc = "Prev Typo/Error" })
vim.keymap.set("n", "<leader>d", vim.diagnostic.open_float, { desc = "Show Error Detail" })

require("lazy").setup("plugins", { lockfile = vim.fn.stdpath("data") .. "/lazy-lock.json" })
