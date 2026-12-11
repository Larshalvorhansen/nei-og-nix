return {
  "folke/noice.nvim",
  event = "VeryLazy",
  opts = {
    lsp = {
      -- override markdown rendering so they can use treesitter
      override = {
        ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
        ["vim.lsp.util.stylize_markdown"] = true,
        ["cmp.entry.get_documentation"] = true,
      },
    },
    -- Notifications and messages: small, unboxed, bottom-left (noice "mini" view)
    notify = { view = "mini" },
    messages = { view = "mini", view_warn = "mini", view_error = "mini" },
    views = {
      mini = {
        position = { row = -2, col = 0 }, -- just above the statusline, left edge
        align = "message-left",
        timeout = 3000,
      },
    },
    -- This section specifically handles the "view" of the cmdline
    presets = {
      bottom_search = false, -- use a classic bottom search bar
      command_palette = true, -- position the cmdline and popupmenu together in the center
      long_message_to_split = true, -- long messages will be sent to a split
      inc_rename = false, -- enables an input dialog for inc-rename.nvim
      lsp_doc_border = false, -- add a border to hover docs and signature help
    },
  },
  dependencies = {
    -- if you or a plugin requires
    "MunifTanjim/nui.nvim",
  },
}
