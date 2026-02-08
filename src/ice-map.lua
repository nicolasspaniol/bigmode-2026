local Ice = {}

function Ice:new(o)
  setmetatable(o, self)
  self.__index = self
  o.image = love.graphics.newImage("assets/ice.png")

  return o
end

function Ice:draw()
  love.graphics.draw(self.image, self.x, self.y)
end

return Ice
