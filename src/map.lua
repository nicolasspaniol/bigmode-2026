local util = require "src.util"

local Map = {}


function Map:new(o)
  o = o or {}

  o.clearColor = { util.hexToRgb(o.clearColor) }
  o.objects = o.objects or {}

  setmetatable(o, self)
  self.__index = self
  return o
end


function Map:draw()
  love.graphics.clear(self.clearColor)
  love.graphics.draw(self.texture, 0, 0)

  for _, obj in ipairs(self.objects) do
    obj:draw()
  end
end


function Map:drawCollision()
  local l = #self.collision
  if l >= 2 then
    love.graphics.line(self.collision)
    -- Completa o polígono
    love.graphics.line(
      self.collision[l-1], self.collision[l-2],
      self.collision[1], self.collision[2]
    )
  end
end


function Map:drawTrack()
  self.track:draw()
end


function Map:drawOverlay()
  love.graphics.draw(self.overlayTexture, 0, 0)
end


return Map
