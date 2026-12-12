-- VimTeX: compile, view and navigate LaTeX. Keys start with \ (localleader).
--   \ll  start/stop continuous compiling (latexmk)
--   \lv  show the current line in Kvikk (forward search)
--   \le  list errors and warnings
--   \lt  table of contents
--   \lc  clean auxiliary files
-- Live preview: .tex buffers are saved when you leave insert mode, latexmk
-- rebuilds, Kvikk reloads and jumps to the cursor line.
-- In Kvikk, Cmd+Shift+click jumps back to the line in Neovim.
-- To go back to Skim: vimtex_view_method = "skim" and remove the autocmds.
-- texlab (plugins/lsp.lua) handles completion and chktex diagnostics.
return {
  "lervag/vimtex",
  lazy = false, -- VimTeX must not be lazy-loaded
  init = function()
    vim.g.tex_flavor = "latex"
    -- `kvikk` is a wrapper from home/darwin/kvikk.nix. It passes the request
    -- to the running Kvikk window (starting Kvikk if needed).
    vim.g.vimtex_view_method = "general"
    vim.g.vimtex_view_general_viewer = "kvikk"
    vim.g.vimtex_view_general_options = "--synctex-forward @line:@col:@tex @pdf"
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

    local group = vim.api.nvim_create_augroup("vimtex_kvikk", { clear = true })

    -- After each successful build, show the cursor line in Kvikk (what
    -- vimtex_view_skim_sync did for Skim).
    vim.api.nvim_create_autocmd("User", {
      group = group,
      pattern = "VimtexEventCompileSuccess",
      command = "VimtexView",
    })

    -- Save .tex files when leaving insert mode or after a normal-mode edit, so
    -- the preview follows without :w. noautocmd skips format-on-save (tex-fmt
    -- still runs on a real :w). Not on every keystroke: half-typed commands
    -- would only produce build errors.
    vim.api.nvim_create_autocmd({ "InsertLeave", "TextChanged" }, {
      group = group,
      pattern = { "*.tex", "*.bib" },
      callback = function(args)
        if vim.bo[args.buf].buftype == "" and vim.bo[args.buf].modified then
          vim.api.nvim_buf_call(args.buf, function()
            vim.cmd("silent! noautocmd update")
          end)
        end
      end,
    })
  end,
}
