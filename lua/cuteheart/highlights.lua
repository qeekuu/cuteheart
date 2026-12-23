local M = {}

-- Rule for the pink backgrounds: on `ribbon` and `diff_text` the letters are
-- always `text`, because several other colors are too weak there.

local function editor(p)
  local selected = { fg = p.text, bg = p.ribbon }
  return {
    Normal = { fg = p.text, bg = p.powder },
    NormalFloat = { fg = p.text, bg = p.blush },
    FloatBorder = { fg = p.raspberry, bg = p.blush },
    FloatTitle = { fg = p.raspberry, bg = p.blush, bold = true },
    FloatFooter = { fg = p.ash, bg = p.blush },
    WinSeparator = { fg = p.raspberry },

    Cursor = { fg = p.powder, bg = p.raspberry },
    lCursor = { link = "Cursor" },
    TermCursor = { link = "Cursor" },
    CursorLine = { bg = p.blush },
    CursorColumn = { bg = p.blush },
    ColorColumn = { bg = p.blush },
    CursorLineNr = { fg = p.raspberry, bg = p.blush, bold = true },
    CursorLineSign = { bg = p.blush },
    CursorLineFold = { fg = p.ash, bg = p.blush },
    LineNr = { fg = p.ash },
    SignColumn = { fg = p.ash },
    FoldColumn = { fg = p.ash },
    Folded = { fg = p.ash, bg = p.blush, italic = true },

    NonText = { fg = p.ash },
    Whitespace = { fg = p.ribbon },
    SpecialKey = { fg = p.ash },
    Conceal = { fg = p.ash },
    EndOfBuffer = { fg = p.powder }, -- hides the "~" after the last line

    Visual = { bg = p.rose },
    Search = selected,
    CurSearch = { fg = p.powder, bg = p.raspberry, bold = true },
    IncSearch = { link = "CurSearch" },
    Substitute = { link = "CurSearch" },
    MatchParen = { fg = p.text, bg = p.ribbon, bold = true },
    QuickFixLine = selected,
    SnippetTabstop = { bg = p.rose },

    Pmenu = { fg = p.text, bg = p.blush },
    PmenuSel = selected,
    PmenuKind = { fg = p.violet, bg = p.blush },
    PmenuKindSel = selected,
    PmenuExtra = { fg = p.ash, bg = p.blush },
    PmenuExtraSel = selected,
    PmenuMatch = { fg = p.raspberry, bg = p.blush, bold = true },
    PmenuMatchSel = { fg = p.text, bg = p.ribbon, bold = true, underline = true },
    PmenuSbar = { bg = p.rose },
    PmenuThumb = { bg = p.raspberry },
    PmenuBorder = { link = "FloatBorder" },
    ComplMatchIns = { fg = p.ash },
    WildMenu = selected,

    StatusLine = { fg = p.text, bg = p.rose },
    StatusLineNC = { fg = p.ash, bg = p.blush },
    WinBar = { fg = p.text, bg = p.rose, bold = true },
    WinBarNC = { fg = p.ash, bg = p.blush },
    TabLine = { fg = p.ash, bg = p.blush },
    TabLineFill = { bg = p.blush },
    TabLineSel = { fg = p.text, bg = p.rose, bold = true },

    Title = { fg = p.raspberry, bold = true },
    Directory = { fg = p.raspberry },
    MsgArea = { fg = p.text },
    ModeMsg = { fg = p.text, bold = true },
    MoreMsg = { fg = p.mint },
    OkMsg = { fg = p.mint },
    Question = { fg = p.mint },
    WarningMsg = { fg = p.warning },
    ErrorMsg = { fg = p.error },
    StdoutMsg = { fg = p.text },
    NvimInternalError = { fg = p.powder, bg = p.error },

    SpellBad = { sp = p.error, undercurl = true },
    SpellCap = { sp = p.warning, undercurl = true },
    SpellLocal = { sp = p.info, undercurl = true },
    SpellRare = { sp = p.violet, undercurl = true },

    Added = { fg = p.mint },
    Changed = { fg = p.coral },
    Removed = { fg = p.error },
    DiffAdd = { bg = p.diff_add },
    DiffChange = { bg = p.diff_change },
    DiffDelete = { fg = p.ash, bg = p.diff_delete },
    DiffText = { fg = p.text, bg = p.diff_text, bold = true },
  }
end

-- Regular syntax groups. Languages without a Treesitter parser use only these,
-- together with the LSP tokens below.
local function syntax(p)
  local keyword = { fg = p.raspberry, bold = true }
  return {
    Comment = { fg = p.ash, italic = true },
    SpecialComment = { fg = p.ash, italic = true, bold = true },
    Todo = { fg = p.raspberry, bold = true },

    Statement = keyword,
    PreProc = keyword,
    StorageClass = keyword,
    Structure = keyword,
    Typedef = keyword,
    Boolean = keyword,
    Tag = { fg = p.raspberry },

    Function = { fg = p.violet },
    Macro = { fg = p.violet },
    Special = { fg = p.violet },

    Type = { fg = p.mint },
    Number = { fg = p.mint },
    Constant = { fg = p.mint },

    String = { fg = p.coral },
    Character = { fg = p.coral },

    Identifier = { fg = p.text },
    Operator = { fg = p.text },
    Delimiter = { fg = p.text },

    Error = { fg = p.error },
    Underlined = { fg = p.info, underline = true },
  }
end

local function treesitter(p)
  local plain = { fg = p.text }
  local link = { fg = p.info, underline = true }
  return {
    ["@variable"] = plain,
    ["@variable.builtin"] = { fg = p.raspberry }, -- self, this
    ["@variable.parameter.builtin"] = { fg = p.raspberry },
    ["@property"] = plain,
    ["@module"] = plain,
    ["@module.builtin"] = plain,
    ["@constructor"] = { fg = p.mint },
    ["@constructor.lua"] = plain, -- the braces of a table
    ["@constant.builtin"] = { link = "Boolean" }, -- nil, null
    ["@function.builtin"] = { link = "Function" },
    ["@type.builtin"] = { link = "Type" },
    ["@type.qualifier"] = { link = "Keyword" },
    ["@keyword.operator"] = { link = "Keyword" },
    ["@attribute"] = { fg = p.violet },
    ["@attribute.builtin"] = { fg = p.violet },
    ["@string.special.url"] = link,

    ["@tag"] = { fg = p.raspberry },
    ["@tag.builtin"] = { fg = p.raspberry },
    ["@tag.attribute"] = { fg = p.violet },
    ["@tag.delimiter"] = { fg = p.ash },

    ["@comment.todo"] = { fg = p.raspberry, bold = true },
    ["@comment.note"] = { fg = p.mint, bold = true },
    ["@comment.warning"] = { fg = p.warning, bold = true },
    ["@comment.error"] = { fg = p.error, bold = true },

    ["@markup"] = plain,
    ["@markup.heading"] = { link = "Title" },
    ["@markup.strong"] = { bold = true },
    ["@markup.italic"] = { italic = true },
    ["@markup.strikethrough"] = { strikethrough = true },
    ["@markup.underline"] = { underline = true },
    ["@markup.quote"] = { fg = p.ash, italic = true },
    ["@markup.raw"] = { fg = p.coral },
    ["@markup.math"] = { fg = p.mint },
    ["@markup.link"] = link,
    ["@markup.list"] = { fg = p.raspberry },
  }
end

local function lsp(p)
  local groups = {
    -- Empty on purpose: here Treesitter knows more than the server
    ["@lsp.type.variable"] = {},
    ["@lsp.type.comment"] = {},
    ["@lsp.type.namespace"] = {}, -- rust-analyzer also uses it for u32 and other built-in types
    ["@lsp.type.macro"] = { link = "Macro" },

    LspReferenceText = { bg = p.rose },
    LspSignatureActiveParameter = { fg = p.text, bg = p.ribbon, bold = true },
    LspInlayHint = { fg = p.ash, italic = true },
    LspCodeLens = { fg = p.ash, italic = true },

    DiagnosticDeprecated = { sp = p.ash, strikethrough = true },
  }
  local severities = { Error = p.error, Warn = p.warning, Info = p.info, Hint = p.violet, Ok = p.mint }
  for name, color in pairs(severities) do
    groups["Diagnostic" .. name] = { fg = color }
    groups["DiagnosticUnderline" .. name] = { sp = color, undercurl = true }
  end
  return groups
end

local function plugins(p)
  local selected = { fg = p.text, bg = p.ribbon }
  local match = { fg = p.raspberry, bold = true }
  local label = { fg = p.powder, bg = p.raspberry, bold = true }
  local groups = {
    -- nvim-tree
    NvimTreeNormal = { link = "NormalFloat" },
    NvimTreeEndOfBuffer = { fg = p.blush },
    NvimTreeWinSeparator = { link = "WinSeparator" },
    NvimTreeCursorLine = { fg = p.text, bg = p.ribbon, bold = true },
    NvimTreeRootFolder = { link = "Title" },
    NvimTreeFolderIcon = { fg = p.raspberry },
    NvimTreeFolderName = { fg = p.text },
    NvimTreeOpenedFolderName = { fg = p.text },
    NvimTreeEmptyFolderName = { fg = p.text },
    NvimTreeSymlinkFolderName = { fg = p.info },
    NvimTreeFolderArrowClosed = { fg = p.ash },
    NvimTreeFolderArrowOpen = { fg = p.ash },
    NvimTreeIndentMarker = { fg = p.ash },
    NvimTreeOpenedHL = { bold = true },
    NvimTreeSymlink = { fg = p.info },
    NvimTreeSpecialFile = { fg = p.text },
    NvimTreeImageFile = { fg = p.text },
    NvimTreeExecFile = { fg = p.text },
    NvimTreeModifiedIcon = { fg = p.raspberry },
    NvimTreeGitNewIcon = { link = "Added" },
    NvimTreeGitStagedIcon = { link = "Added" },
    NvimTreeGitDirtyIcon = { link = "Changed" },
    NvimTreeGitRenamedIcon = { link = "Changed" },
    NvimTreeGitDeletedIcon = { link = "Removed" },
    NvimTreeGitMergeIcon = { fg = p.warning },
    NvimTreeGitIgnoredIcon = { fg = p.ash },
    NvimTreeWindowPicker = label,

    -- telescope
    TelescopeNormal = { link = "NormalFloat" },
    TelescopeBorder = { link = "FloatBorder" },
    TelescopeTitle = { link = "FloatTitle" },
    TelescopeSelection = selected,
    TelescopeSelectionCaret = { fg = p.raspberry, bg = p.ribbon },
    TelescopeMultiSelection = { fg = p.raspberry },
    TelescopeMultiIcon = { fg = p.raspberry },
    TelescopeMatching = match,
    TelescopePromptPrefix = { fg = p.raspberry },
    TelescopePromptCounter = { fg = p.ash },
    TelescopePreviewLine = { bg = p.rose },
    TelescopePreviewMatch = { link = "CurSearch" },
    TelescopePreviewDirectory = { fg = p.raspberry, bold = true }, -- the columns of the file browser
    TelescopePreviewRead = { fg = p.coral },
    TelescopePreviewWrite = { fg = p.raspberry },
    TelescopePreviewExecute = { fg = p.mint },
    TelescopePreviewHyphen = { fg = p.ash },
    TelescopePreviewSize = { fg = p.coral },
    TelescopePreviewDate = { fg = p.ash },
    TelescopeResultsNumber = { fg = p.ash },
    TelescopeResultsComment = { fg = p.ash },
    TelescopeResultsMethod = { link = "Function" },
    TelescopeResultsStruct = { link = "Type" },
    TelescopeResultsDiffAdd = { link = "Added" },
    TelescopeResultsDiffChange = { link = "Changed" },
    TelescopeResultsDiffDelete = { link = "Removed" },

    -- nvim-cmp
    CmpItemAbbr = { fg = p.text },
    CmpItemAbbrDeprecated = { fg = p.ash, strikethrough = true },
    CmpItemAbbrMatch = match,
    CmpItemAbbrMatchFuzzy = match,
    CmpItemKind = { fg = p.violet },
    CmpItemMenu = { fg = p.ash },

    -- trouble. Its own groups link to the regular ones, only the count is special
    TroubleCount = { fg = p.text, bg = p.ribbon, bold = true },
    TroubleFilename = { fg = p.text, bold = true },
    TroubleText = { fg = p.text },
    TroubleCode = { fg = p.ash },
    TroubleIconFile = { fg = p.text },

    -- lazygit.nvim
    LazyGitFloat = { link = "Normal" },
    LazyGitBorder = { fg = p.raspberry, bg = p.powder },

    -- lazy.nvim
    LazyH1 = label,
    LazyH2 = { fg = p.text, bold = true },
    LazyButton = { fg = p.text, bg = p.rose },
    LazyButtonActive = { fg = p.text, bg = p.ribbon, bold = true },
    LazySpecial = { fg = p.raspberry },

    -- mason.nvim
    MasonHeader = label,
    MasonHeaderSecondary = label,
    MasonHighlight = { fg = p.mint },
    MasonHighlightBlock = label,
    MasonHighlightBlockBold = label,
    MasonHighlightSecondary = { fg = p.violet },
    MasonHighlightBlockSecondary = label,
    MasonHighlightBlockBoldSecondary = label,
    MasonMuted = { fg = p.ash },
    MasonMutedBlock = { fg = p.text, bg = p.rose },
    MasonMutedBlockBold = { fg = p.text, bg = p.rose, bold = true },

    -- gitsigns
    GitSignsAdd = { link = "Added" },
    GitSignsChange = { link = "Changed" },
    GitSignsDelete = { link = "Removed" },
    GitSignsDiffStaged = { fg = p.ash },
    GitSignsCurrentLineBlame = { fg = p.ash, italic = true },

    -- undotree
    UndotreeSeq = { fg = p.text },
    UndotreeCurrent = { fg = p.text, bold = true },
    UndotreeTimeStamp = { fg = p.ash },
    UndotreeSaved = { fg = p.mint, bold = true },
    UndotreeBranch = { fg = p.ash },
    UndotreeDiffLine = { fg = p.violet },
    UndotreeDiffAdded = { link = "Added" },
    UndotreeDiffRemoved = { link = "Removed" },

    -- which-key
    WhichKey = { fg = p.raspberry, bold = true },
    WhichKeyGroup = { fg = p.violet },
    WhichKeyDesc = { fg = p.text },
    WhichKeySeparator = { fg = p.ash },
    WhichKeyIcon = { fg = p.raspberry },

    -- copilot. It looks like a comment, never like real code
    CopilotSuggestion = { fg = p.ash, italic = true },
  }
  -- Bars of the lines that are already in `git add`
  for _, change in ipairs({ "Add", "Change", "Delete", "Changedelete", "Topdelete", "Untracked" }) do
    for _, place in ipairs({ "", "Nr", "Cul" }) do
      groups["GitSignsStaged" .. change .. place] = { fg = p.ash }
    end
  end
  -- todo-comments
  local tags = {
    TODO = p.raspberry, NOTE = p.mint, FIX = p.error, HACK = p.coral,
    PERF = p.violet, WARN = p.warning, TEST = p.info,
  }
  for tag, color in pairs(tags) do
    groups["TodoBg" .. tag] = { fg = p.powder, bg = color, bold = true }
    groups["TodoFg" .. tag] = { fg = color }
    groups["TodoSign" .. tag] = { fg = color }
  end
  return groups
end

-- Our own groups: the error window, the statusline and the start screen
local function cuteheart(p)
  return {
    CuteheartPanelTitle = { fg = p.raspberry, bg = p.blush, bold = true },
    CuteheartUndoHeart = { fg = p.raspberry },
    CuteheartPanelSelected = { bg = p.ribbon },
    CuteheartBackdrop = { bg = p.powder },
    CuteheartUnderline = { underline = true },
    CuteheartSelected = { fg = p.text },
    CuteheartYank = { fg = p.text, bg = p.ribbon },
    CuteheartSaveHeart = { fg = p.raspberry },
    CuteheartSaveHeartFading = { fg = p.ribbon },
    CuteheartErrorBorder = { fg = p.error, bg = p.blush },
    CuteheartErrorTitle = { fg = p.error, bg = p.blush, bold = true },
    CuteheartFloatMuted = { fg = p.ash, bg = p.blush },

    CuteheartName = { fg = p.text, bg = p.rose, bold = true },
    CuteheartHeart = { fg = p.raspberry, bg = p.rose },
    CuteheartMuted = { fg = p.ash, bg = p.rose },
    CuteheartAdded = { fg = p.statusline_mint, bg = p.rose, bold = true },
    CuteheartChanged = { fg = p.statusline_coral, bg = p.rose, bold = true },
    CuteheartRemoved = { fg = p.statusline_red, bg = p.rose, bold = true },
    CuteheartWarning = { fg = p.warning, bg = p.rose, bold = true },

    CuteheartStartText = { fg = p.text },
    CuteheartStartNote = { fg = p.text, bold = true },
    CuteheartStartMuted = { fg = p.ash },
    CuteheartStartKey = { fg = p.raspberry, bold = true },
    CuteheartStartFrame = { fg = p.raspberry },
    CuteheartStartButton = { fg = p.powder, bg = p.raspberry, bold = true },
    CuteheartStartSelected = { fg = p.text, bg = p.rose, bold = true },
    CuteheartStartSelectedKey = { fg = p.raspberry, bg = p.rose, bold = true },
    CuteheartStartCursor = { blend = 100, nocombine = true }, -- invisible, see :help tui-cursor-shape
  }
end

-- Lazygit and shell output in the built-in terminal depend on these
local function terminal(p)
  local dark = p.background == "dark"
  local accents = { p.error, p.mint, p.warning, p.info, p.raspberry, p.violet }
  vim.g.terminal_color_0 = dark and p.rose or p.text
  vim.g.terminal_color_7 = dark and p.text or p.ash
  vim.g.terminal_color_8 = p.ash
  vim.g.terminal_color_15 = p.text
  for i, color in ipairs(accents) do
    vim.g["terminal_color_" .. i] = color
    vim.g["terminal_color_" .. i + 8] = color
  end
end

---@return "kiss"|"cherry"
function M.variant()
  return vim.o.background == "light" and "kiss" or "cherry"
end

---@param variant "kiss"|"cherry"
---@param name string value for g:colors_name
function M.load(variant, name)
  local p = require("cuteheart.palette")[variant]

  -- Without a name, changing 'background' does not load the color scheme again
  vim.g.colors_name = nil
  if vim.o.background ~= p.background then
    vim.o.background = p.background
  end
  vim.cmd("highlight clear")
  vim.g.colors_name = name

  local set = require("cuteheart.highlight").set
  for _, section in ipairs({ editor, syntax, treesitter, lsp, plugins, cuteheart }) do
    for group, style in pairs(section(p)) do
      set(group, style)
    end
  end
  terminal(p)
end

return M
