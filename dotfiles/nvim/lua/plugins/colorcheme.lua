-- 3024 Night / 3024 Day, matching kitty. Neovim (0.11+) sets 'background' by
-- itself from the terminal, including when macOS switches appearance, and the
-- autocmd below repaints with the matching palette.
local palettes = {
  dark = {
    base00 = "#000000", -- background (pitch black, like kitty)
    base01 = "#141110", -- cursor line, status line
    base02 = "#3a3432", -- selection
    base03 = "#5c5855", -- comments
    base04 = "#807d7c",
    base05 = "#a5a2a2", -- text
    base06 = "#d6d5d4",
    base07 = "#f7f7f7",
    base08 = "#db2d20", -- red
    base09 = "#e8bbd0", -- pink
    base0A = "#fded02", -- yellow
    base0B = "#01a252", -- green
    base0C = "#b5e4f4", -- cyan
    base0D = "#01a0e4", -- blue
    base0E = "#a16a94", -- purple
    base0F = "#cdab53", -- brown
  },
  light = {
    base00 = "#f7f7f7",
    base01 = "#e8e6e5",
    base02 = "#d6d5d4",
    base03 = "#8a8786",
    base04 = "#5c5855",
    base05 = "#4a4543",
    base06 = "#3a3432",
    base07 = "#090300",
    base08 = "#c0281d",
    base09 = "#b5487a",
    base0A = "#a68b00",
    base0B = "#00863f",
    base0C = "#1b8a99",
    base0D = "#0186c0",
    base0E = "#8a4f7d",
    base0F = "#9a7a2a",
  },
}

return {
  "nvim-mini/mini.base16",
  version = false,
  lazy = false,
  priority = 1000,
  config = function()
    local function apply()
      require("mini.base16").setup({
        palette = palettes[vim.o.background] or palettes.dark,
      })
      vim.g.colors_name = "3024"
    end
    apply()
    vim.api.nvim_create_autocmd("OptionSet", { pattern = "background", callback = apply })
  end,
}
