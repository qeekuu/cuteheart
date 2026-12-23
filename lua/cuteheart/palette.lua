-- The only place with colors. Everything else asks this file for them.
return {
  -- Light variant, for the day
  kiss = {
    background = "light",

    powder = "#fff4f8", -- editor background
    blush = "#ffe6ef", -- side panel, floats, cursor line
    rose = "#fcd3e2", -- statusline, selection
    ribbon = "#f9c1d6", -- selected item, search

    text = "#4d1f36",
    raspberry = "#c2255c", -- keywords, frames
    coral = "#a8431c", -- strings, changed lines
    violet = "#7f45a8", -- functions
    mint = "#1f6e64", -- types, numbers, added lines
    ash = "#85596c", -- comments, line numbers

    error = "#b91c1c",
    warning = "#875600",
    info = "#2b659c",

    diff_add = "#dcefe9",
    diff_change = "#fbe8d8",
    diff_delete = "#fde2e2",
    diff_text = "#f7cfae",

    -- Darker shades, readable on the rose statusline
    statusline_mint = "#1b5f56",
    statusline_coral = "#93390f",
    statusline_red = "#a01616",
  },

  -- Dark variant, for the evening
  cherry = {
    background = "dark",

    powder = "#2e1624",
    blush = "#3c1f30",
    rose = "#55293f",
    ribbon = "#6f3452",

    text = "#ffe3ee",
    raspberry = "#ff86b3",
    coral = "#ffb08f",
    violet = "#d3a9f7",
    mint = "#8fd6c4",
    ash = "#bf93a6",

    error = "#ff8080",
    warning = "#f4c25a",
    info = "#94c5f2",

    diff_add = "#1f3b3a",
    diff_change = "#47301f",
    diff_delete = "#511c2c",
    diff_text = "#6b4524",

    statusline_mint = "#8fd6c4",
    statusline_coral = "#ffb08f",
    statusline_red = "#ff8080",
  },
}
