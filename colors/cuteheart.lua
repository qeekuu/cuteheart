-- Kiss or Cherry, depending on 'background'
local variant = vim.o.background == "light" and "kiss" or "cherry"
require("cuteheart.highlights").load(variant, "cuteheart")
