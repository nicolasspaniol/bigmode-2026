local vector = require "vector.vector"

local Car = {}

function Car:new(world, x, y, radius, restitutionValue)
  restitutionValue = restitutionValue or 0.4

  local object = {}
  setmetatable(object, self)
  self.__index = self

  object.body = love.physics.newBody(world, x, y, "dynamic")
  object.shape = love.physics.newCircleShape(radius)
  object.fixture = love.physics.newFixture(object.body, object.shape)
  object.fixture:setRestitution(0.4)
end



function Car:draw(lineThickness)
  love.graphics.circle("line", self.body:getX(), self.body:getY(), self.shape:getRadius(), lineThickness or 20)
end

return mod
