local json = require "json.json"

local Map = {}

function Map:draw()
  love.graphics.draw(self.texture, 0, 0)
end

function Map:new(obj)
  setmetatable(obj, self)
  self.__index = self
  return obj
end

function Map.load(path)
  local f = assert(io.open(path, "r"))
  local content = f:read("*a")
  f:close()

  local obj = json.decode(content)

  obj.texture = love.graphics.newImage(obj.texturePath)

  return Map:new(obj)
end

return Map
