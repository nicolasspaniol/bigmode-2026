local util = require "src.util"

local Map = {}


function Map:new(o)
  o = o or {}

  o.clearColor = { util.hexToRgb(o.clearColor) }

  setmetatable(o, self)
  self.__index = self
  return o
end


function Map:draw()
  love.graphics.clear(self.clearColor)
  love.graphics.draw(self.texture, 0, 0)
end


function Map:drawOverlay()
  love.graphics.draw(self.overlayTexture, 0, 0)
end


return Map
