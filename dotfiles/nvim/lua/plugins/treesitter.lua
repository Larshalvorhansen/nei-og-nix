-- nvim-treesitter `main` branch (the rewrite; `master` is frozen).
-- It has no ensure_installed/highlight/indent options any more:
-- parsers are installed with .install(), and highlighting is started per
-- buffer with vim.treesitter.start(). Parsers go to stdpath("data")/site.
-- Needs tree-sitter-cli and a C compiler (both on PATH via Nix/Xcode CLT).
local parsers = {
  -- Neovim itself
  "lua", "vim", "vimdoc", "query", "regex", -- regex: noice cmdline
  -- writing
  "markdown", "markdown_inline", "latex", "bibtex", "typst",
  -- feed.nvim
  "xml", "html",
  -- code
  "bash", "python", "json", "css", "javascript", "typescript", "tsx",
  "rust", "go", "gomod", "nix", "toml", "yaml",
}

-- VimTeX does its own LaTeX highlighting (math zones, conceal); treesitter
-- highlighting would replace it, so the latex parser is only used for
-- injections (e.g. math in markdown).
local no_highlight = { tex = true, plaintex = true }

return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  lazy = false, -- the main branch does not support lazy-loading
  build = ":TSUpdate",
  config = function()
    local ts = require("nvim-treesitter")
    ts.install(parsers) -- no-op for parsers already installed

    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("treesitter_start", { clear = true }),
      callback = function(ev)
        if no_highlight[ev.match] then return end
        local lang = vim.treesitter.language.get_lang(ev.match)
        if not lang or not pcall(vim.treesitter.start, ev.buf, lang) then return end
        if vim.treesitter.query.get(lang, "indents") then
          vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
      end,
    })
  end,
}
