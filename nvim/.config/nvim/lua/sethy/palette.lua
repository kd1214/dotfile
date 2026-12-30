-- GENERATED from theme/palettes/ — reads ~/.local/state/theme/current dynamically.
local state_file = vim.fn.expand("~/.local/state/theme/current")
local mode = "dark"
local f = io.open(state_file, "r")
if f then
  local val = f:read("*l")
  f:close()
  if val == "light" then
    mode = "light"
  end
end
package.loaded["sethy.palette_dark"] = nil
package.loaded["sethy.palette_light"] = nil
return require("sethy.palette_" .. mode)
