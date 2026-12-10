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

vim.opt.backupcopy = "yes"

-- No remote plugins use the language providers, so turn them off
-- (skips the startup probing and the :checkhealth warnings)
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0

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

require("lazy").setup("plugins", {
  lockfile = vim.fn.stdpath("data") .. "/lazy-lock.json",
  rocks = { enabled = false }, -- no plugin needs luarocks
})

-- === Document language (Typst and LaTeX) ===
-- Each .typ/.tex file is checked in one language, taken from (first match wins):
--   1. a magic comment near the top:  % LTeX: language=nb-NO   or   // LTeX: language=en-GB
--      (use this in \input / #include sub-files, which have no preamble)
--   2. what the document declares: Typst  #set text(lang: "nb"),
--      babel  \usepackage[norsk]{babel},  polyglossia  \setmainlanguage{norsk}
--   3. nothing declared: English
-- English: Harper checks spelling and grammar, as before.
-- Norwegian: Harper is turned off for that buffer and Neovim's own spellchecker
-- runs instead (]s [s jump, z= suggestions, zg add word). The dictionary is
-- downloaded the first time Neovim asks.
do
  local langmap = {
    en = "en", nb = "nb", no = "nb", nn = "nn",
    ["en-GB"] = "en", ["en-US"] = "en", ["nb-NO"] = "nb", ["no-NO"] = "nb", ["nn-NO"] = "nn",
    english = "en", british = "en", UKenglish = "en", american = "en", USenglish = "en",
    norsk = "nb", norwegian = "nb", nynorsk = "nn",
  }

  local function detect_lang(buf)
    local lines = vim.api.nvim_buf_get_lines(buf, 0, 100, false)
    for _, l in ipairs(lines) do
      local m = l:match("^%s*[%%/]+%s*LTeX:%s*language=([%a%-]+)")
      if m and langmap[m] then return langmap[m] end
    end
    for _, l in ipairs(lines) do
      if not l:match("^%s*//") and not l:match("^%s*%%") then
        local t = l:match('lang:%s*"([%a%-]+)"')
        if t and langmap[t] then return langmap[t] end
        local p = l:match("\\setmainlanguage%s*{(%a+)}") or l:match("\\setdefaultlanguage%s*{(%a+)}")
        if p and langmap[p] then return langmap[p] end
        local opts = l:match("\\usepackage%s*%[(.-)%]%s*{babel}")
        if opts then
          local last
          for o in opts:gmatch("[^,%s]+") do last = langmap[o] or last end
          if last then return last end
        end
      end
    end
    return "en"
  end

  local function norwegian(lang) return lang == "nb" or lang == "nn" end

  -- lazy.nvim trims the runtimepath; keep the writable data dir on it so the
  -- downloaded dictionary and zg word lists are found (~/.config/nvim is read-only)
  local site = vim.fn.stdpath("data") .. "/site"
  if not vim.tbl_contains(vim.opt.rtp:get(), site) then vim.opt.rtp:append(site) end
  vim.fn.mkdir(site .. "/spell", "p")

  local function detach_harper(buf)
    for _, c in ipairs(vim.lsp.get_clients({ bufnr = buf, name = "harper_ls" })) do
      vim.lsp.buf_detach_client(buf, c.id)
    end
  end

  local function apply(buf)
    local old = vim.b[buf].doc_lang
    local lang = detect_lang(buf)
    vim.b[buf].doc_lang = lang
    if norwegian(lang) then
      vim.bo[buf].spelllang = lang
      vim.bo[buf].spellfile = site .. "/spell/" .. lang .. ".utf-8.add"
      vim.opt_local.spell = true
      detach_harper(buf)
    else
      vim.opt_local.spell = false
      if old and norwegian(old) then
        -- switched back to English: reload so Harper attaches again
        vim.schedule(function() vim.cmd("edit") end)
      end
    end
  end

  local group = vim.api.nvim_create_augroup("doc_lang", { clear = true })
  vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = { "typst", "tex", "plaintex" },
    callback = function(ev) apply(ev.buf) end,
  })
  vim.api.nvim_create_autocmd("BufWritePost", {
    group = group,
    pattern = { "*.typ", "*.tex" },
    callback = function(ev) apply(ev.buf) end,
  })
  vim.api.nvim_create_autocmd("LspAttach", {
    group = group,
    callback = function(ev)
      local client = vim.lsp.get_client_by_id(ev.data.client_id)
      if client and client.name == "harper_ls" and norwegian(vim.b[ev.buf].doc_lang or detect_lang(ev.buf)) then
        local ft = vim.bo[ev.buf].filetype
        if ft == "typst" or ft == "tex" or ft == "plaintex" then
          vim.schedule(function() detach_harper(ev.buf) end)
        end
      end
    end,
  })
end
