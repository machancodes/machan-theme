# machan

A minimal colorscheme for Neovim, using the palette of [machan.codes](https://machan.codes/):
warm stone greys with a single orange accent. Comes in dark and light variants.

![machan dark](images/dark.png)

![machan light](images/light.png)

## Requirements

Neovim 0.11 or newer, in a terminal with true colour support (the theme turns
on `termguicolors` itself).

## Install

[lazy.nvim](https://github.com/folke/lazy.nvim):

```lua
{
  "machancodes/machan",
  lazy = false,
  priority = 1000,
  config = function()
    vim.cmd.colorscheme("machan")
  end,
}
```

`vim.pack` (Neovim 0.12+):

```lua
vim.pack.add({ "https://github.com/machancodes/machan" })
vim.cmd.colorscheme("machan")
```

[packer.nvim](https://github.com/wbthomason/packer.nvim):

```lua
use({ "machancodes/machan", config = function() vim.cmd.colorscheme("machan") end })
```

The variant follows `background`: set `vim.o.background = "light"` before
loading for the light theme (dark is the default).

## Options

Call `setup` before `colorscheme` to change them. These are the defaults:

```lua
require("machan").setup({
  dim_inactive    = true,  -- inactive windows get a slightly different background
  mode_cursor     = true,  -- cursor colour follows the mode
  yank_flash      = true,  -- briefly highlight yanked text
  transparent     = false, -- leave the editor background to the terminal
  terminal_colors = true,  -- set the colours of :terminal buffers
  styles = {               -- extra attributes for a few syntax groups
    comments  = { italic = true },
    keywords  = {},
    functions = { bold = true },
  },
  on_colors     = nil, -- function(colors): change the palette
  on_highlights = nil, -- function(hl, colors): change or add highlight groups
})
vim.cmd.colorscheme("machan")
```

The mode cursor and yank flash are removed again when you switch to another
colorscheme, and your own `guicursor` is restored.

`transparent` clears the background of the editor, sign column and file tree.
Floating windows such as completion menus and telescope keep theirs so they
stay readable.

### Styles

Each entry takes any `nvim_set_hl` attribute (`italic`, `bold`, `underline`...)
and is added on top of the colour. Your table is merged with the default, so
to switch an attribute off, set it to `false` rather than leaving it out:

```lua
styles = {
  comments = { italic = false },
  keywords = { italic = true },
},
```

### Changing colours

`on_colors` gets the palette for the current background and can change any
entry. The change applies everywhere the colour is used, lualine included:

```lua
on_colors = function(c)
  c.accent   = "#f97316" -- cursor, search, strings, lualine normal mode
  c.squiggle = "#ff0000" -- error and warning underlines
end,
```

The names are those in `require("machan").palettes.dark` (and `.light`).
Check `vim.o.background` inside the function to change only one variant.

`on_highlights` runs last and gets every group the theme is about to set, so
you can change one or add your own:

```lua
on_highlights = function(hl, c)
  hl.Comment     = { fg = c.muted, italic = true }
  hl.CursorLine  = { bg = c.bg_sel }
  hl.MyPluginTag = { fg = c.rose }
end,
```

A group you set here replaces the theme's version entirely.

## Palette

![machan palette](images/palette.svg)

`bg`, `bg_alt`, `bg_sel`, `fg`, `muted` and `accent` come from the
[machan.codes](https://machan.codes/) stylesheet. The hues share one brightness
and a soft saturation so none of them outshouts the orange accent; the light
variant uses darker versions of the same hues so they stay readable on white.

| Name | Dark | Light | Role |
|---|---|---|---|
| `bg` | `#0c0a09` | `#fafaf9` | editor background |
| `bg_alt` | `#1c1917` | `#f5f5f4` | floats, cursor line, inactive windows |
| `bg_sel` | `#292524` | `#e7e5e4` | selection, status line, borders |
| `nr` | `#44403c` | `#d6d3d1` | line numbers, invisible characters |
| `fg` | `#f5f5f4` | `#1c1917` | text, variables |
| `muted` | `#a8a29e` | `#78716c` | keywords, operators, punctuation |
| `comment` | `#fde68a` | `#f59e0b` | comments |
| `accent` | `#fb923c` | `#ea580c` | strings, cursor, search, current line number |
| `squiggle` | `#ff3b3b` | `#e11d1d` | error and warning underlines |

The rest (`red`, `rose`, `pink`, `fuchsia`, `purple`, `violet`, `indigo`,
`blue`, `sky`, `cyan`, `teal`, `emerald`, `green`, `lime`, `yellow`, `amber`,
`orange`, `stone`, `sand`, `ash`) are shown above. Any of them can be changed
with [`on_colors`](#changing-colours).

## What gets coloured

Colours are tied to what the code means, so they are the same in every language:

| Colour | Used for |
|---|---|
| Orange | strings |
| Yellow, italic | comments, docstrings |
| Bold text colour | function names |
| Grey | keywords, operators, punctuation, imports |
| Violet | numbers, booleans, constants, `nil`/`None`/`null` |
| Teal | types, classes, structs, interfaces, constructors |
| Sky | built-in functions |
| Indigo | modules, packages, namespaces, Docker base images |
| Blue | keys in JSON, YAML, TOML, INI, `.env`, `.properties`, `.gitconfig`; Makefile variables |
| Sand | HTML and XML attributes |
| Pink | decorators, annotations, attributes |
| Fuchsia | preprocessor and macros |
| Rose | labels, HTML and XML tags |
| Amber | escapes like `\n`, regexes, `[sections]` in INI and `.gitconfig` |
| Bright red | squiggly underlines under errors and warnings |

Config files follow the same rules as code: keys are blue and values are
coloured by type, so unquoted YAML or `.gitignore` entries read as strings.
XML, YAML and `.gitignore` are coloured with or without a tree-sitter parser.

## Plugins

Colours are included for nvim-cmp, telescope, nvim-tree, which-key,
indent-blankline, gitsigns, rainbow-delimiters and nvim-dap. They are picked
up automatically.

### lualine

The statusline changes colour with the mode: orange in normal, green in
insert, violet in visual, red in replace, amber in command and teal in the
terminal.

```lua
require("lualine").setup({
  options = { theme = "auto" }, -- or "machan"
})
```

`"auto"` follows whichever colorscheme is active. With `"machan"` the bar
keeps these colours even after you switch to another colorscheme.

## License

MIT, see [LICENSE](LICENSE).
