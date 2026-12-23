-- machan: a minimal colorscheme for Neovim, using the palette of https://machan.codes
local M = {}

M.config = {
  dim_inactive = true, -- inactive windows get a slightly different background
  mode_cursor  = true, -- cursor colour follows the mode (normal, insert, visual...)
  yank_flash   = true, -- briefly highlight yanked text
  transparent  = false, -- leave the editor background to the terminal
  terminal_colors = true, -- set the colours of :terminal buffers
  -- Extra attributes (italic, bold, underline...) for a few syntax groups.
  styles = {
    comments  = { italic = true },
    keywords  = {},
    functions = { bold = true },
  },
  on_colors     = nil, -- function(colors): change the palette before it is used
  on_highlights = nil, -- function(hl, colors): change or add highlight groups
}

function M.setup(opts)
  M.config = vim.tbl_deep_extend("force", M.config, opts or {})
end

-- bg, fg, muted, line, accent and card come straight from the site's CSS.
-- The hues below share one brightness and a muted saturation so none of them
-- outshouts the orange accent.
M.palettes = {
  dark = {
    bg      = "#0c0a09", -- --bg
    bg_alt  = "#1c1917", -- --card
    bg_sel  = "#292524", -- --line
    line    = "#292524", -- --line
    nr      = "#44403c",
    fg      = "#f5f5f4", -- --fg
    muted   = "#a8a29e", -- --muted
    comment = "#fde68a",
    accent  = "#fb923c", -- --accent
    accent2 = "#ea580c",

    red     = "#eea099",
    rose    = "#ec9eaf",
    pink    = "#e49fc5",
    fuchsia = "#d4a3dc",
    purple  = "#c2a9ea",
    violet  = "#b3aef2",
    indigo  = "#a2b4f5",
    blue    = "#8fbaf4",
    sky     = "#79c1ec",
    cyan    = "#67c8db",
    teal    = "#67cbc3",
    emerald = "#7ccba6",
    green   = "#91c892",
    lime    = "#a9c27f",
    yellow  = "#c5b970",
    amber   = "#d9b070",
    orange  = "#fb923c",
    stone   = "#a8a29e",
    sand    = "#d6c8b6",
    ash     = "#8c857f",
    squiggle = "#ff3b3b", -- bright red for error/warning undercurls
  },
  light = {
    bg      = "#fafaf9", -- --bg
    bg_alt  = "#f5f5f4",
    bg_sel  = "#e7e5e4", -- --line
    line    = "#e7e5e4", -- --line
    nr      = "#d6d3d1",
    fg      = "#1c1917", -- --fg
    muted   = "#78716c", -- --muted
    comment = "#f59e0b",
    accent  = "#ea580c", -- --accent
    accent2 = "#fb923c",

    red     = "#ac5853",
    rose    = "#a9576c",
    pink    = "#a15883",
    fuchsia = "#925d9b",
    purple  = "#8164aa",
    violet  = "#7169b1",
    indigo  = "#5e6fb5",
    blue    = "#4776b4",
    sky     = "#1f7dac",
    cyan    = "#098395",
    teal    = "#08867f",
    emerald = "#218862",
    green   = "#47854a",
    lime    = "#667f30",
    yellow  = "#847514",
    amber   = "#976b15",
    orange  = "#ea580c",
    stone   = "#57534e",
    sand    = "#93846f",
    ash     = "#5a544f",
    squiggle = "#e11d1d", -- bright red for error/warning undercurls
  },
}

-- Mix `fg` into `bg`; alpha 0 gives bg, 1 gives fg. Used for tinted backgrounds.
function M.blend(fg, bg, alpha)
  local function ch(hex, i) return tonumber(hex:sub(i, i + 1), 16) end
  local out = "#"
  for _, i in ipairs({ 2, 4, 6 }) do
    out = out .. string.format("%02x", math.floor(ch(fg, i) * alpha + ch(bg, i) * (1 - alpha) + 0.5))
  end
  return out
end
local blend = M.blend

-- The palette for the current background, after the user's on_colors.
function M.colors()
  local c = vim.deepcopy(M.palettes[vim.o.background] or M.palettes.dark)
  if M.config.on_colors then
    M.config.on_colors(c)
  end
  return c
end

local function highlights(c)
  local tint = function(color, a) return blend(color, c.bg, a or 0.14) end
  local style = function(name, base) return vim.tbl_extend("force", base, M.config.styles[name] or {}) end

  return {
    -- Editor
    Normal       = { fg = c.fg, bg = c.bg },
    NormalNC     = M.config.dim_inactive and { fg = c.fg, bg = blend(c.bg_alt, c.bg, 0.55) } or { link = "Normal" },
    NormalFloat  = { fg = c.fg, bg = c.bg_alt },
    FloatBorder  = { fg = c.line, bg = c.bg_alt },
    FloatTitle   = { fg = c.accent, bg = c.bg_alt, bold = true },
    ColorColumn  = { bg = c.bg_alt },
    Cursor       = { fg = c.bg, bg = c.accent },
    CursorLine   = { bg = c.bg_alt },
    CursorColumn = { bg = c.bg_alt },
    CursorLineNr = { fg = c.accent, bold = true },
    LineNr       = { fg = c.nr },
    SignColumn   = { bg = c.bg },
    VertSplit    = { fg = c.line },
    WinSeparator = { fg = c.line },
    StatusLine   = { fg = c.fg, bg = c.bg_sel },
    StatusLineNC = { fg = c.muted, bg = c.bg_alt },
    TabLine      = { fg = c.muted, bg = c.bg_alt },
    TabLineSel   = { fg = c.accent, bg = c.bg },
    TabLineFill  = { bg = c.bg_alt },
    WinBar       = { fg = c.muted },
    WinBarNC     = { fg = c.nr },
    Pmenu        = { fg = c.fg, bg = c.bg_alt },
    PmenuSel     = { fg = c.fg, bg = c.bg_sel },
    PmenuSbar    = { bg = c.bg_alt },
    PmenuThumb   = { bg = c.nr },
    Visual       = { bg = c.bg_sel },
    Search       = { fg = c.bg, bg = c.accent },
    IncSearch    = { fg = c.bg, bg = c.accent2 },
    CurSearch    = { link = "IncSearch" },
    Substitute   = { fg = c.bg, bg = c.red },
    MatchParen   = { fg = c.accent, bold = true },
    NonText      = { fg = c.nr },
    Whitespace   = { fg = c.line },
    SpecialKey   = { fg = c.nr },
    EndOfBuffer  = { fg = c.bg },
    Folded       = { fg = c.muted, bg = c.bg_alt },
    FoldColumn   = { fg = c.nr },
    Directory    = { fg = c.accent },
    Title        = { fg = c.fg, bold = true },
    ErrorMsg     = { fg = c.red },
    WarningMsg   = { fg = c.amber },
    ModeMsg      = { fg = c.muted },
    MoreMsg      = { fg = c.accent },
    Question     = { fg = c.accent },
    QuickFixLine = { bg = c.bg_sel },
    SpellBad     = { undercurl = true, sp = c.red },
    SpellCap     = { undercurl = true, sp = c.amber },
    SpellLocal   = { undercurl = true, sp = c.sky },
    SpellRare    = { undercurl = true, sp = c.purple },

    -- Syntax. Every language's highlighting links back to these groups, so
    -- each colour means the same thing everywhere: orange strings, yellow
    -- comments, bold function names, grey keywords, and one soft hue per
    -- remaining category.
    Comment        = style("comments", { fg = c.comment }),
    SpecialComment = { link = "Comment" },
    Todo           = { fg = c.bg, bg = c.accent, bold = true },

    String       = { fg = c.accent },
    Character    = { link = "String" },
    SpecialChar  = { fg = c.amber },          -- escapes, format specifiers
    Special      = { fg = c.amber },

    Constant     = { fg = c.violet },         -- constants, enum members
    Number       = { fg = c.violet },
    Float        = { link = "Number" },
    Boolean      = { fg = c.violet, bold = true },

    Identifier   = { fg = c.fg },
    Function     = style("functions", { fg = c.fg }),

    Statement    = style("keywords", { fg = c.muted }),
    Conditional  = style("keywords", { fg = c.muted }),
    Repeat       = style("keywords", { fg = c.muted }),
    Label        = { fg = c.rose },
    Operator     = { fg = c.muted },
    Keyword      = style("keywords", { fg = c.muted }),
    Exception    = style("keywords", { fg = c.muted }),

    PreProc      = { fg = c.fuchsia },        -- #include, #define, pragmas
    Include      = { fg = c.muted },          -- import, use, require
    Define       = { fg = c.fuchsia },
    Macro        = { fg = c.fuchsia },
    PreCondit    = { fg = c.fuchsia },

    Type         = { fg = c.teal },           -- classes, structs, interfaces
    StorageClass = { fg = c.muted },          -- static, const, mut
    Structure    = { fg = c.teal },
    Typedef      = { fg = c.teal },

    Tag          = { fg = c.rose },
    Delimiter    = { fg = c.muted },
    Debug        = { fg = c.red },
    Underlined   = { underline = true },
    Ignore       = { fg = c.nr },
    Error        = { fg = c.red },

    -- Treesitter (only where it should differ from the groups above)
    ["@string.documentation"]  = { link = "Comment" },
    ["@string.escape"]         = { link = "SpecialChar" },
    ["@string.regexp"]         = { fg = c.amber },
    ["@string.special.url"]    = { fg = c.sky, underline = true },
    ["@string.special.symbol"] = { fg = c.violet },
    ["@character.special"]     = { link = "SpecialChar" },

    ["@variable"]           = { fg = c.fg },
    ["@variable.builtin"]   = { fg = c.muted, italic = true }, -- self, this
    ["@variable.parameter"] = { fg = c.fg, italic = true },
    ["@variable.member"]    = { fg = c.fg },
    ["@property"]           = { fg = c.fg },
    ["@property.json"]      = { fg = c.blue },                  -- keys carry JSON
    ["@property.jsonc"]     = { link = "@property.json" },
    ["@constant.builtin"]   = { fg = c.violet, italic = true }, -- nil, None, null
    ["@constant.macro"]     = { link = "Macro" },
    ["@module"]             = { fg = c.indigo },                -- packages, namespaces
    ["@module.builtin"]     = { fg = c.indigo, italic = true },
    ["@label"]              = { link = "Label" },

    ["@function.builtin"]   = { fg = c.sky },
    ["@function.macro"]     = { link = "Macro" },
    ["@constructor"]        = { fg = c.teal },

    ["@type.builtin"]       = { fg = c.teal, italic = true },
    ["@attribute"]          = { fg = c.pink },                  -- decorators, annotations
    ["@attribute.builtin"]  = { fg = c.pink, italic = true },

    ["@keyword.directive"]  = { link = "PreProc" },
    ["@punctuation"]        = { fg = c.muted },

    ["@tag"]                = { fg = c.rose },
    ["@tag.builtin"]        = { fg = c.rose },
    ["@tag.attribute"]      = { fg = c.sand },
    ["@tag.delimiter"]      = { fg = c.muted },

    -- Markdown and other markup
    ["@markup.heading"]   = { link = "Title" },
    ["@markup.heading.1"] = { fg = c.orange, bold = true },
    ["@markup.heading.2"] = { fg = c.amber, bold = true },
    ["@markup.heading.3"] = { fg = c.green, bold = true },
    ["@markup.heading.4"] = { fg = c.sky, bold = true },
    ["@markup.heading.5"] = { fg = c.violet, bold = true },
    ["@markup.heading.6"] = { fg = c.pink, bold = true },
    ["@markup.strong"]        = { bold = true },
    ["@markup.italic"]        = { italic = true },
    ["@markup.strikethrough"] = { strikethrough = true },
    ["@markup.underline"]     = { underline = true },
    ["@markup.quote"]         = { fg = c.muted, italic = true },
    ["@markup.math"]          = { fg = c.violet },
    ["@markup.link"]          = { fg = c.blue },
    ["@markup.link.label"]    = { fg = c.blue },
    ["@markup.link.url"]      = { fg = c.sky, underline = true },
    ["@markup.raw"]           = { fg = c.green },
    ["@markup.list"]          = { fg = c.accent },
    ["@markup.list.checked"]  = { fg = c.green },
    ["@markup.list.unchecked"] = { fg = c.muted },

    ["@diff.plus"]  = { link = "Added" },
    ["@diff.minus"] = { link = "Removed" },
    ["@diff.delta"] = { link = "Changed" },

    -- LSP semantic tokens: point the ones Neovim leaves unlinked at the
    -- treesitter groups above so LSP and treesitter colours agree.
    ["@lsp.type.namespace"]     = { link = "@module" },
    ["@lsp.type.enumMember"]    = { link = "Constant" },
    ["@lsp.type.interface"]     = { link = "Type" },
    ["@lsp.type.typeParameter"] = { link = "Type" },
    ["@lsp.type.decorator"]     = { link = "@attribute" },
    ["@lsp.type.macro"]         = { link = "Macro" },
    ["@lsp.type.builtinType"]   = { link = "@type.builtin" },
    ["@lsp.type.selfKeyword"]   = { link = "@variable.builtin" },
    ["@lsp.type.lifetime"]      = { link = "Label" },
    ["@lsp.mod.deprecated"]     = { strikethrough = true },
    ["@lsp.typemod.function.defaultLibrary"] = { link = "@function.builtin" },
    ["@lsp.typemod.variable.defaultLibrary"] = { link = "@variable.builtin" },

    LspReferenceText  = { bg = c.bg_sel },
    LspReferenceRead  = { bg = c.bg_sel },
    LspReferenceWrite = { bg = c.bg_sel, underline = true },
    LspInlayHint      = { fg = c.ash, bg = c.bg_alt, italic = true },
    LspSignatureActiveParameter = { fg = c.accent, bold = true },
    LspCodeLens       = { fg = c.ash },

    -- Diagnostics
    DiagnosticError = { fg = c.red },
    DiagnosticWarn  = { fg = c.amber },
    DiagnosticInfo  = { fg = c.sky },
    DiagnosticHint  = { fg = c.teal },
    DiagnosticOk    = { fg = c.green },
    DiagnosticVirtualTextError = { fg = c.red, bg = tint(c.red, 0.1) },
    DiagnosticVirtualTextWarn  = { fg = c.amber, bg = tint(c.amber, 0.1) },
    DiagnosticVirtualTextInfo  = { fg = c.sky, bg = tint(c.sky, 0.1) },
    DiagnosticVirtualTextHint  = { fg = c.teal, bg = tint(c.teal, 0.1) },
    DiagnosticUnderlineError = { undercurl = true, sp = c.squiggle },
    DiagnosticUnderlineWarn  = { undercurl = true, sp = c.squiggle },
    DiagnosticUnderlineInfo  = { undercurl = true, sp = c.sky },
    DiagnosticUnderlineHint  = { undercurl = true, sp = c.teal },
    DiagnosticUnnecessary    = { fg = c.ash },
    DiagnosticDeprecated     = { strikethrough = true },

    -- XML without a tree-sitter parser: the regex syntax links tags to
    -- Function/Identifier, which are plain fg here, so match @tag instead.
    xmlTag         = { link = "@tag.delimiter" },
    xmlTagName     = { link = "@tag" },
    xmlEndTag      = { link = "@tag" },
    xmlAttrib      = { link = "@tag.attribute" },
    xmlAttribPunct = { link = "@tag.delimiter" },

    -- .gitignore without a tree-sitter parser: patterns have no group of
    -- their own, so colour them as paths (strings) like tree-sitter does.
    gitignorePattern = { link = "String" },

    -- Config and data files: keys share JSON's blue and bare values read as
    -- strings, so a YAML, TOML, INI or .env file looks like its JSON twin.
    ["@property.toml"]    = { link = "@property.json" },
    ["@property.yaml"]    = { link = "@property.json" },
    yamlBlockMappingKey   = { link = "@property.json" },
    yamlFlowMappingKey    = { link = "@property.json" },
    yamlPlainScalar       = { link = "String" },
    dosiniLabel           = { link = "@property.json" },
    editorconfigProperty  = { link = "@property.json" },
    jpropertiesIdentifier = { link = "@property.json" },
    envField              = { link = "@property.json" },
    gitconfigSection      = { link = "Special" },  -- like [section] in INI
    gitconfigVariable     = { link = "@property.json" },
    gitconfigAssignment   = { link = "String" },
    makeIdent             = { link = "@property.json" },
    dockerfileFrom        = { link = "@module" },  -- the base image

    -- Diff / git
    DiffAdd      = { bg = tint(c.green) },
    DiffChange   = { bg = tint(c.blue, 0.1) },
    DiffDelete   = { fg = c.red, bg = tint(c.red) },
    DiffText     = { bg = tint(c.blue, 0.28) },
    Added        = { fg = c.green },
    Changed      = { fg = c.blue },
    Removed      = { fg = c.red },
    GitSignsAdd    = { link = "Added" },
    GitSignsChange = { link = "Changed" },
    GitSignsDelete = { link = "Removed" },

    -- nvim-cmp: completion item kinds use the same colours as the code itself
    CmpItemAbbr           = { fg = c.fg },
    CmpItemAbbrMatch      = { fg = c.accent, bold = true },
    CmpItemAbbrMatchFuzzy = { fg = c.accent },
    CmpItemAbbrDeprecated = { fg = c.ash, strikethrough = true },
    CmpItemMenu           = { fg = c.muted },
    CmpItemKind           = { fg = c.muted },
    CmpItemKindText          = { fg = c.muted },
    CmpItemKindMethod        = { fg = c.blue },
    CmpItemKindFunction      = { fg = c.blue },
    CmpItemKindConstructor   = { fg = c.teal },
    CmpItemKindField         = { fg = c.sand },
    CmpItemKindVariable      = { fg = c.fg },
    CmpItemKindClass         = { fg = c.teal },
    CmpItemKindInterface     = { fg = c.teal },
    CmpItemKindModule        = { fg = c.indigo },
    CmpItemKindProperty      = { fg = c.sand },
    CmpItemKindUnit          = { fg = c.violet },
    CmpItemKindValue         = { fg = c.violet },
    CmpItemKindEnum          = { fg = c.teal },
    CmpItemKindKeyword       = { fg = c.muted },
    CmpItemKindSnippet       = { fg = c.pink },
    CmpItemKindColor         = { fg = c.fuchsia },
    CmpItemKindFile          = { fg = c.stone },
    CmpItemKindReference     = { fg = c.rose },
    CmpItemKindFolder        = { fg = c.accent },
    CmpItemKindEnumMember    = { fg = c.violet },
    CmpItemKindConstant      = { fg = c.violet },
    CmpItemKindStruct        = { fg = c.teal },
    CmpItemKindEvent         = { fg = c.amber },
    CmpItemKindOperator      = { fg = c.muted },
    CmpItemKindTypeParameter = { fg = c.teal },
    CmpItemKindCopilot       = { fg = c.emerald },

    -- Telescope
    TelescopeNormal         = { link = "NormalFloat" },
    TelescopeBorder         = { link = "FloatBorder" },
    TelescopeTitle          = { link = "FloatTitle" },
    TelescopePromptPrefix   = { fg = c.accent },
    TelescopeSelection      = { bg = c.bg_sel },
    TelescopeSelectionCaret = { fg = c.accent, bg = c.bg_sel },
    TelescopeMatching       = { fg = c.accent, bold = true },
    TelescopeMultiSelection = { fg = c.violet },

    -- nvim-tree
    NvimTreeNormal        = { fg = c.fg, bg = c.bg },
    NvimTreeRootFolder    = { fg = c.accent, bold = true },
    NvimTreeFolderName    = { fg = c.fg },
    NvimTreeOpenedFolderName = { fg = c.fg, bold = true },
    NvimTreeFolderIcon    = { fg = c.accent },
    NvimTreeIndentMarker  = { fg = c.nr },
    NvimTreeSpecialFile   = { fg = c.pink },
    NvimTreeExecFile      = { fg = c.green },
    NvimTreeSymlink       = { fg = c.sky },
    NvimTreeImageFile     = { fg = c.fuchsia },
    NvimTreeGitDirty      = { fg = c.amber },
    NvimTreeGitStaged     = { fg = c.green },
    NvimTreeGitNew        = { fg = c.green },
    NvimTreeGitDeleted    = { fg = c.red },
    NvimTreeGitRenamed    = { fg = c.blue },
    NvimTreeGitIgnored    = { fg = c.ash },
    NvimTreeWinSeparator  = { link = "WinSeparator" },

    -- which-key
    WhichKey          = { fg = c.accent },
    WhichKeyGroup     = { fg = c.blue },
    WhichKeyDesc      = { fg = c.fg },
    WhichKeySeparator = { fg = c.muted },
    WhichKeyNormal    = { link = "NormalFloat" },

    -- indent-blankline: the guide around the cursor's block is a soft accent
    IblIndent = { fg = c.line },
    IblScope  = { fg = blend(c.accent, c.bg, 0.45) },

    -- rainbow-delimiters: nested brackets cycle through the palette
    RainbowDelimiterRed    = { fg = c.red },
    RainbowDelimiterYellow = { fg = c.yellow },
    RainbowDelimiterBlue   = { fg = c.blue },
    RainbowDelimiterOrange = { fg = c.amber },
    RainbowDelimiterGreen  = { fg = c.green },
    RainbowDelimiterViolet = { fg = c.violet },
    RainbowDelimiterCyan   = { fg = c.cyan },

    -- Yank flash and per-mode cursor colours (see M.config)
    MachanYank          = { fg = c.bg, bg = c.accent },
    MachanCursorNormal  = { fg = c.bg, bg = c.accent },
    MachanCursorInsert  = { fg = c.bg, bg = c.green },
    MachanCursorVisual  = { fg = c.bg, bg = c.violet },
    MachanCursorReplace = { fg = c.bg, bg = c.red },
    MachanCursorCommand = { fg = c.bg, bg = c.amber },

    -- dap
    DapBreakpoint = { fg = c.red },
    DapStopped    = { fg = c.green },
    DapUIScope    = { fg = c.sky },
    DapUIType     = { fg = c.teal },
    DapUIValue    = { fg = c.fg },
    DapUIModifiedValue = { fg = c.amber, bold = true },
  }
end

local function terminal_colors(c)
  local colors = {
    c.bg_sel, c.red, c.green, c.amber, c.blue, c.purple, c.cyan, c.muted,
    c.nr, c.rose, c.lime, c.yellow, c.sky, c.pink, c.teal, c.fg,
  }
  for i, color in ipairs(colors) do
    vim.g["terminal_color_" .. (i - 1)] = color
  end
end

local mode_guicursor = table.concat({
  "n-o:block-MachanCursorNormal",
  "i-ci-ve:ver25-MachanCursorInsert",
  "v:block-MachanCursorVisual",
  "r-cr:hor20-MachanCursorReplace",
  "c:block-MachanCursorCommand",
  "sm:block-MachanCursorNormal",
}, ",")

-- The yank flash and mode cursor change editor behaviour, so they live in an
-- augroup and are undone as soon as another colorscheme is loaded.
local function setup_behaviour()
  local group = vim.api.nvim_create_augroup("machan", { clear = true })

  if M.config.mode_cursor then
    if vim.g.machan_saved_guicursor == nil then
      vim.g.machan_saved_guicursor = vim.o.guicursor
    end
    vim.o.guicursor = mode_guicursor
  end

  if M.config.yank_flash then
    vim.api.nvim_create_autocmd("TextYankPost", {
      group = group,
      callback = function()
        -- hl_op replaced on_yank in Neovim 0.13
        local flash = vim.hl.hl_op or vim.hl.on_yank
        flash({ higroup = "MachanYank", timeout = 180 })
      end,
    })
  end

  vim.api.nvim_create_autocmd("ColorSchemePre", {
    group = group,
    callback = function()
      vim.api.nvim_create_augroup("machan", { clear = true })
      if vim.g.machan_saved_guicursor ~= nil then
        vim.o.guicursor = vim.g.machan_saved_guicursor
        vim.g.machan_saved_guicursor = nil
      end
    end,
  })
end

function M.load()
  vim.cmd("hi clear")
  if vim.fn.exists("syntax_on") == 1 then
    vim.cmd("syntax reset")
  end
  vim.o.termguicolors = true
  vim.g.colors_name = "machan"

  local palette = M.colors()
  local hl = highlights(palette)
  if M.config.transparent then
    hl.Normal.bg = nil
    hl.NormalNC = { link = "Normal" }
    hl.SignColumn.bg = nil
    hl.NvimTreeNormal.bg = nil
  end
  if M.config.on_highlights then
    M.config.on_highlights(hl, palette)
  end

  for group, opts in pairs(hl) do
    vim.api.nvim_set_hl(0, group, opts)
  end
  if M.config.terminal_colors then
    terminal_colors(palette)
  end
  setup_behaviour()
end

return M
