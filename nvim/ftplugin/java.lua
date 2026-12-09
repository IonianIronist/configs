-- Java buffers: start jdtls (see lua/config/jdtls.lua)
require("config.jdtls").start(0)

local ok, jdtls = pcall(require, "jdtls")
if not ok then return end
local function map(lhs, rhs, desc)
  vim.keymap.set("n", lhs, rhs, { buffer = true, desc = desc })
end
map("<Leader>jo", jdtls.organize_imports, "Java: organize imports")
map("<Leader>jt", function() jdtls.test_nearest_method() end, "Java: test nearest method")
map("<Leader>jT", function() jdtls.test_class() end, "Java: test class")
