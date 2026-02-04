local vector = require "vector.vector"

local Car = {}

function Car:new(world, x, y, restitutionValue, mass, linearDumping, radius)
  restitutionValue = restitutionValue or 1
  mass = mass or 10
  linearDumping = linearDumping or 0.2

  local object = {}
  setmetatable(object, self)
  self.__index = self

  object.image = love.graphics.newImage("assets/car.png")
  if radius == nil then
    w, h = object.image:getDimensions()
    radius = w/3
  end

  object.radius = radius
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

function Car:draw(drawHitbox, lineThickness)
  local cx, cy = self.body:getX(), self.body:getY()*0.7
  local w, h = self.image:getDimensions()
  local sx, sy = (3*self.radius)/w, (3*self.radius)/w

  if drawHitbox then
    love.graphics.circle("line", self.body:getX(), self.body:getY()*0.7, self.shape:getRadius(), lineThickness or 20)
  end
  love.graphics.draw(self.image, cx - 1.5*self.radius, cy - 2*self.radius, 0, sx, sy)
end

function Car:getPosition()
  local x, y = self.body:getPosition()
  return x, y * 0.7
end

function Car:getLinearVelocity()
  local x, y = self.body:getLinearVelocity()
  return x, y * 0.7
end

return Car
