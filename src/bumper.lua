local Bumper = {}

Bumper.texture = love.graphics.newImage("assets/bumper.png")

function Bumper:new(o)
  o = o or {}
  setmetatable(o, self)
  self.__index = self
  return o
end

function Bumper:draw()
  love.graphics.draw(self.texture, self.x - 10, self.y - 10)
end

return Bumper
