local Vector = require "vector.vector"

local Camera = {}


function Camera:new(o)
  o = o or {}

  -- Valores padrão
  o.focus = o.focus or Vector()
  o.pos = o.focus
  o.zoom = o.zoom or 0

  setmetatable(o, self)
  self.__index = self
  return o
end


function Camera:load()
  local w, h = love.window.getMode()
  self.halfWindowSize = Vector(w, h) / 2
end


function Camera:track(point)
  local dv = point - self.focus
  self.focus = point
  self.pos = self.focus + 20 * dv
end


function Camera:update(dt)
  if love.keyboard.isDown("z") then
    self.zoom = self.zoom + .5 * dt
  end
  if love.keyboard.isDown("x") then
    self.zoom = self.zoom - .5 * dt
  end
end


function Camera:applyTransforms()
  love.graphics.translate(self.halfWindowSize.x, self.halfWindowSize.y)
  love.graphics.scale(math.exp(self.zoom))
  love.graphics.translate(-self.pos.x, -self.pos.y)
end


return Camera
