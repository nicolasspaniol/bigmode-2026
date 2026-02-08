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
  for _, obj in ipairs(self.ices) do
    obj:draw()
  end
end


function Map:drawCollision()
  for _, wall in ipairs(self.collision) do
    local l = #wall
    if l >= 4 then
      love.graphics.setColor(0,0,1)
      love.graphics.line(wall)
      -- Completa o polígono
      -- love.graphics.line(
      --   wall[l], wall[l-1],
      --   wall[1], wall[2]
      -- )
      love.graphics.setColor(1,1,1)
    end
  end
end


function Map:drawTrack()
  self.track:draw()
end


function Map:drawOverlay()
  love.graphics.draw(self.overlayTexture, 0, 0)
end


return Map
