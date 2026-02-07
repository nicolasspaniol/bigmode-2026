local vector = require "vector.vector"

local Car = {}
local correctionFactor = 0.7


function Car:new(world, x, y, restitutionValue, mass, linearDumping, radius, spriteIndex, name, color)
  restitutionValue = restitutionValue or 1
  mass = mass or 10
  linearDumping = linearDumping or 0.2
  radius = radius or 8.4

  local object = {}
  setmetatable(object, self)
  self.__index = self

  object.name = name
  table.insert(color, 1)
  object.color = color
  object.image = love.graphics.newImage("assets/car.png")
  object.leftQuad = love.graphics.newQuad(24, 24 * spriteIndex, 24, 24, 48, 96)
  object.rightQuad = love.graphics.newQuad(0, 24 * spriteIndex, 24, 24, 48, 96)
  -- if radius == nil then
  --   w, h = object.image:getDimensions()
  --   radius = w/3
  -- end

  -- local w, h = object.image:getDimensions()
  -- radius = correctionFactor*math.min(w,h)/2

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
  self.body:applyForce(x, y/0.7)
end

function Car:applyImpulse(x,y)
  self.body:applyLinearImpulse(x, y)
end

function Car:draw(drawHitbox, lineThickness)
  local cx, cy = self.body:getX() + 24, self.body:getY()*0.7 + 72
  local w, h = self.image:getDimensions()
  --local sx, sy = (self.radius)/w, (self.radius)/w

  if drawHitbox then
    love.graphics.scale(1, 0.7)
    love.graphics.circle("line", self.body:getX(), self.body:getY(), self.shape:getRadius(), lineThickness or 20)
    love.graphics.scale(1, 1/0.7)
  end

  local xDir = self:getLinearVelocity()
  local quad
  if xDir >= 0 then quad = self.rightQuad else quad = self.leftQuad end
  local transform = love.math.newTransform(cx + self.radius/correctionFactor - w, cy + 0.7*self.radius - h, 0)
  love.graphics.draw(self.image, quad, transform)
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
