-- lualine theme for machan; picked up by `theme = "machan"` or `theme = "auto"`
local machan = require("machan")
local c = machan.colors()

-- Each mode colours the whole bar: a solid block on the left, a tinted
-- section next to it, then the rest of the bar with a faint tint.
local function mode(color)
  return {
    a = { fg = c.bg, bg = color, gui = "bold" },
    b = { fg = color, bg = machan.blend(color, c.bg_alt, 0.22) },
    c = { fg = c.fg, bg = machan.blend(color, c.bg_alt, 0.06) },
  }
end

return {
  normal   = mode(c.accent),
  insert   = mode(c.green),
  visual   = mode(c.violet),
  replace  = mode(c.red),
  command  = mode(c.amber),
  terminal = mode(c.teal),
  inactive = {
    a = { fg = c.muted, bg = c.bg_alt },
    b = { fg = c.muted, bg = c.bg_alt },
    c = { fg = c.ash, bg = c.bg_alt },
  },
}
