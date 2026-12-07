-- VimTeX: compile, view and navigate LaTeX. Keys start with \ (localleader).
--   \ll  start/stop continuous compiling (latexmk)
--   \lv  show the current line in Skim (forward search)
--   \le  list errors and warnings
--   \lt  table of contents
--   \lc  clean auxiliary files
-- In Skim, Cmd+Shift+click jumps back to the line in Neovim.
-- texlab (plugins/lsp.lua) handles completion and chktex diagnostics.
return {
  "lervag/vimtex",
  lazy = false, -- VimTeX must not be lazy-loaded
  init = function()
    vim.g.tex_flavor = "latex"
    vim.g.vimtex_view_method = "skim"
    vim.g.vimtex_view_skim_sync = 1 -- jump to the cursor after each build
    vim.g.vimtex_view_skim_activate = 0 -- keep focus in the terminal
    vim.g.vimtex_view_skim_reading_bar = 1
    vim.g.vimtex_quickfix_open_on_warning = 0 -- only pop up for real errors
    vim.g.vimtex_compiler_latexmk = {
      aux_dir = ".aux", -- keep .aux/.log/.fls out of the way
      options = {
        "-pdf",
        "-synctex=1",
        "-interaction=nonstopmode",
        "-file-line-error",
      },
    }
    -- texlab already provides completion and diagnostics
    vim.g.vimtex_complete_enabled = 0
    vim.g.vimtex_syntax_conceal_disable = 1
  end,
}
