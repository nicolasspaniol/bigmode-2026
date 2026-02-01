local vector = require "vector.vector"

local Car = {}
Car.type = "car"

function Car:new(world, x, y, radius, restitutionValue, mass, linearDumping)
  restitutionValue = restitutionValue or 1
  mass = mass or 10
  linearDumping = linearDumping or 0.2

  local object = {}
  setmetatable(object, self)
  self.__index = self

  object.body = love.physics.newBody(world, x, y/0.7, "dynamic")
  object.body:setMass(mass)
  object.body:setLinearDamping(linearDumping)
  object.shape = love.physics.newCircleShape(radius)
  object.fixture = love.physics.newFixture(object.body, object.shape)
  object.fixture:setRestitution(restitutionValue)

  return object
end

function Car:applyForce(x, y)
  self.body:applyForce(x, y)
end

function Car:applyImpulse(x,y)
  self.body:applyLinearImpulse(x, y)
end

function Car:draw(lineThickness)
  love.graphics.circle("line", self.body:getX(), self.body:getY()*0.7, self.shape:getRadius(), lineThickness or 20)
end

return Car
