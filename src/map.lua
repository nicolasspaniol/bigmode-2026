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

return Map
