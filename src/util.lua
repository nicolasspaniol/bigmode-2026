local mod = {}


-- https://gist.github.com/jasonbradley/4357406
function mod.hexToRgb(hex)
  hex = hex:gsub("#", "")

  local r = tonumber("0x" .. hex:sub(1,2)) / 255
  local g = tonumber("0x" .. hex:sub(3,4)) / 255
  local b = tonumber("0x" .. hex:sub(5,6)) / 255

  return r, g, b
end


return mod
