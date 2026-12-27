-- Monochrome carbonfox matching the Firefox userChrome (bg #0e0e0e, fg #cfcfcf)

local bg = "#0e0e0e"
local fg = "#cfcfcf"

local g = {
  bg1 = "#1d1d1d",
  bg2 = "#292929",
  bg3 = "#333333",
  bg4 = "#3a3a3a",
  dim = "#707070",
  mute = "#525252",
  str = "#a0a0a0",
  prop = "#b8b8b8",
  type = "#c4c4c4",
  num = "#d0d0d0",
  fn = "#e0e0e0",
  strong = "#ffffff",
  punct = "#808080",
  op = "#909090",
}

-- Transparent middle section for lualine (only used while carbonfox is active)
local function transparent_lualine()
  local theme = require("lualine.themes.nightfox")
  for _, mode in pairs(theme) do
    if type(mode) == "table" and mode.c then
      mode.c.bg = "NONE"
    end
  end
  return theme
end

return {
  {
    "EdenEast/nightfox.nvim",
    lazy = false,
    priority = 1000,
    opts = {
      options = {
        transparent = true,
        styles = {
          comments = "italic",
          keywords = "bold",
          types = "italic",
          functions = "NONE",
        },
      },
      palettes = {
        all = {
          bg0 = bg,
          bg1 = bg,
          bg2 = g.bg1,
          bg3 = g.bg2,
          bg4 = g.bg4,
          sel0 = g.bg2,
          sel1 = g.bg3,

          fg0 = g.strong,
          fg1 = fg,
          fg2 = g.str,
          fg3 = g.dim,
          comment = g.dim,

          black = g.dim,
          white = fg,
          red = fg, -- no pink: errors are styled below instead
          pink = fg,
          green = g.str,
          yellow = g.type,
          blue = g.strong,
          magenta = "#e8e8e8",
          cyan = g.prop,
          orange = g.num,
        },
      },
      groups = {
        all = {
          Normal = { fg = fg, bg = "NONE" },
          NormalNC = { fg = fg, bg = "NONE" },
          NormalFloat = { bg = "NONE" },
          FloatBorder = { fg = g.bg4, bg = "NONE" },
          SignColumn = { bg = "NONE" },
          CursorLine = { bg = g.bg1 },
          Visual = { bg = g.bg3 },
          Search = { fg = g.strong, bg = g.bg4 },
          CurSearch = { fg = bg, bg = fg },
          WinSeparator = { fg = g.bg2 },
          LineNr = { fg = g.mute },
          CursorLineNr = { fg = fg, style = "bold" },
          NonText = { fg = g.mute },
          Whitespace = { fg = g.bg2 },

          TabLineFill = { bg = "NONE" },
          TabLine = { bg = "NONE" },

          Directory = { fg = fg },
          MiniIconsAzure = { fg = fg },
          MiniIconsBlue = { fg = fg },
          MiniIconsCyan = { fg = g.prop },
          MiniIconsGreen = { fg = g.str },
          MiniIconsGrey = { fg = g.dim },
          MiniIconsOrange = { fg = g.num },
          MiniIconsPurple = { fg = g.prop },
          MiniIconsRed = { fg = fg },
          MiniIconsYellow = { fg = g.type },
          SnacksPickerInputBorder = { fg = g.bg4, bg = "NONE" },
          SnacksPickerBoxBorder = { fg = g.bg4, bg = "NONE" },
          -- Guesses for the blue "Explorer" title and ">" arrow; remove if they do nothing
          SnacksPickerTitle = { fg = fg },
          SnacksPickerBoxTitle = { fg = fg },
          SnacksPickerPrompt = { fg = fg },

          DiagnosticError = { fg = g.strong, style = "bold" },
          DiagnosticUnderlineError = { sp = g.strong, style = "undercurl" },

          Comment = { fg = g.dim, style = "italic" },
          ["@comment"] = { fg = g.dim, style = "italic" },

          Keyword = { fg = g.strong, style = "bold" },
          ["@keyword"] = { fg = g.strong, style = "bold" },
          ["@keyword.function"] = { fg = g.strong, style = "bold" },
          ["@keyword.return"] = { fg = g.strong, style = "bold" },
          Conditional = { fg = g.strong, style = "bold" },
          Repeat = { fg = g.strong, style = "bold" },
          Statement = { fg = g.strong, style = "bold" },

          Function = { fg = g.fn },
          ["@function"] = { fg = g.fn },
          ["@function.call"] = { fg = g.fn },
          ["@function.method"] = { fg = g.fn },
          ["@constructor"] = { fg = g.fn, style = "bold" },

          String = { fg = g.str },
          ["@string"] = { fg = g.str },
          ["@string.escape"] = { fg = g.num, style = "bold" },
          Number = { fg = g.num, style = "bold" },
          ["@number"] = { fg = g.num, style = "bold" },
          Boolean = { fg = g.num, style = "bold" },
          ["@boolean"] = { fg = g.num, style = "bold" },
          Constant = { fg = g.num, style = "bold" },
          ["@constant"] = { fg = g.num, style = "bold" },

          Type = { fg = g.type, style = "italic" },
          ["@type"] = { fg = g.type, style = "italic" },
          ["@type.builtin"] = { fg = g.type, style = "italic" },

          ["@variable"] = { fg = fg },
          ["@variable.parameter"] = { fg = g.prop, style = "italic" },
          ["@variable.builtin"] = { fg = "#e8e8e8", style = "italic" },
          ["@property"] = { fg = g.prop },
          ["@field"] = { fg = g.prop },

          Operator = { fg = g.op },
          ["@operator"] = { fg = g.op },
          Delimiter = { fg = g.punct },
          ["@punctuation"] = { fg = g.punct },
          ["@punctuation.bracket"] = { fg = g.punct },

          PreProc = { fg = g.prop, style = "bold" },
          Include = { fg = g.prop, style = "bold" },
          ["@module"] = { fg = g.prop },
          ["@tag"] = { fg = g.strong, style = "bold" },
          ["@tag.attribute"] = { fg = g.prop, style = "italic" },

          SnacksDashboardNormal = { fg = fg },
          SnacksDashboardHeader = { fg = g.strong },
          SnacksDashboardIcon = { fg = g.str },
          SnacksDashboardKey = { fg = g.strong, style = "bold" },
          SnacksDashboardDesc = { fg = fg },
          SnacksDashboardFooter = { fg = g.dim, style = "italic" },
          SnacksDashboardTitle = { fg = g.str },
          SnacksDashboardDir = { fg = g.dim },
          SnacksDashboardFile = { fg = fg },
          SnacksDashboardSpecial = { fg = g.str },
          SnacksDashboardTerminal = { fg = fg },

          SnacksIndentScope = { fg = g.bg4 },
          ["@punctuation.delimiter"] = { fg = g.punct },
          ["@keyword.modifier"] = { fg = g.strong, style = "bold" },
          ["@type.qualifier"] = { fg = g.strong, style = "bold" },
          ["@lsp.type.parameter"] = { fg = g.prop, style = "italic" },
          ["@constant.builtin"] = { fg = g.num, style = "bold" },
          ["@lsp.typemod.variable.defaultLibrary"] = { fg = g.fn },
          NoiceLspProgressClient = { fg = g.dim },
          NoiceLspProgressTitle = { fg = g.dim },
          ["@module.builtin"] = { fg = g.fn },
          ["@lsp.typemod.variable.global"] = { fg = g.fn },
        },
      },
    },
  },

  -- Change this one word to switch the permanent colorscheme (e.g. "gruvbox", "tokyonight")
  { "LazyVim/LazyVim", opts = { colorscheme = "carbonfox" } },

  -- Statusline: transparent middle section for carbonfox, normal "auto" theme for everything else
  {
    "nvim-lualine/lualine.nvim",
    opts = function(_, opts)
      opts.options = opts.options or {}
      local name = vim.g.colors_name
      opts.options.theme = (name == nil or name == "carbonfox") and transparent_lualine() or "auto"

      -- Re-apply the right theme when you switch colorschemes with <leader>uC
      vim.api.nvim_create_autocmd("ColorScheme", {
        group = vim.api.nvim_create_augroup("transparent_lualine", { clear = true }),
        callback = function()
          local ok, lualine = pcall(require, "lualine")
          if not ok then
            return
          end
          local theme = vim.g.colors_name == "carbonfox" and transparent_lualine() or "auto"
          local cfg = lualine.get_config()
          cfg.options.theme = theme
          lualine.setup(cfg)
        end,
      })
    end,
  },

  -- Optional: add other schemes here so <leader>uC can preview them
  -- { "ellisonleao/gruvbox.nvim", opts = { transparent_mode = true, contrast = "hard" } },
}
