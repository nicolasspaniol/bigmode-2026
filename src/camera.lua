local Vector = require "vector.vector"
local Lerp = require "src.lerp"

local Camera = {}


function Camera:new(o)
  o = o or {}

  o.startingPos = o.startingPos or Vector()
  o.pos = Lerp:new{default=o.startingPos, speed=2, f=Lerp.easeOut}
  o.zoom = o.zoom or 0

  setmetatable(o, self)
  self.__index = self
  return o
end


function Camera:load()
  local w, h = love.window.getMode()
  self.halfWindowSize = Vector(w, h) / 2
end


function Camera:track(point, direction)
  self.pos:goto(point + direction / 2)
end


function Camera:update(dt)
  if love.keyboard.isDown("z") then
    self.zoom = self.zoom + .5 * dt
  end
  if love.keyboard.isDown("x") then
    self.zoom = self.zoom - .5 * dt
  end

  self.pos:update(dt)

  -- self.pos = self.focus + 10000 * self.dv * dt
end


function Camera:applyTransforms()
  love.graphics.translate(self.halfWindowSize.x, self.halfWindowSize.y)
  love.graphics.scale(math.exp(self.zoom))
  local pos = self.pos()
  love.graphics.translate(-pos.x, -pos.y)
end


return Camera
