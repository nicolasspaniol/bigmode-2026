local vector = require "vector.vector"
local Controller = require "src.controller"

local BotController = Controller:new()

function BotController:new()
  local object = {}
  setmetatable(object, self)
  self.__index = self

  object.active = false
  object.car = {}
  object.lastDirection = nil
  object.cooldownTime = 1 -- how many time to wait between movements (in average)
  object.cooldownElapsedTime = 0 -- will track the amount of time elapsed since last cooldown
  object.randomTimeNoise = 0.5 - math.random() -- a random noise to create diversity
  return object
end

function BotController:setCar(car)
  self.car = car
end

function BotController:getCar()
  return self.car
end

-- function Controller:moveCar(direction, strengthPercentage)
--   local strength = self.minimumForce + strengthPercentage*(self.maximumForce - self.minimumForce)
--   direction:setmag(strengthPercentage)
--   self.car:applyForce(direction:unpack())
-- end

function BotController:setActiveState(isActive)
  self.active = isActive
end

-- this function will cast a ray going from the bot car center
-- towards the direction given by the vector, looking for contact
-- with the fixture "main" body
local function castRay(self, fixtures, rayVector)

  local cx, cy = self.car:getPosition()

  local ex, ey = cx + rayVector.x, cy + rayVector.y
  local maxFactor = 20000

  local closestHit = {0, 0, 1e16}

  for j=1,#fixtures do
    local fixture = fixtures[j]
    local trackShape = fixture:getShape()
    local childCount = trackShape:getChildCount()
    for i=1,childCount do
      local childEdge = trackShape:getChildEdge(i)
      local xn, yn, fraction = fixture:rayCast(cx, cy/0.7, ex, ey/0.7, maxFactor, i)
      if fraction and fraction <= closestHit[3] then
        closestHit = {xn, yn*0.7, fraction}
      end
    end
  end

  return closestHit
end

-- rayCount is used to decide how many directions the bot will
-- test for when choosing the best one to move the car towards
local function decideBestDirection(self, fixtures, rayCount, direction)
  local rayCount = rayCount or 16
  -- remember that the track shape must be a ChainShape
  local rayLength = 1 -- setting as variable just for the sake of mantainability

  local angleStep = 2*math.pi / rayCount
  local farthestRay = {}
  local currentHighestFactor = 0
  local startAngle = 0


 if direction then
    angleStep = 1*math.pi / rayCount
    startAngle = direction:heading() - 0.5*math.pi
  end
  print(1, startAngle, startAngle + 0.5*math.pi, startAngle + math.pi, direction)
  for i=1,rayCount do
    local currentAngle = startAngle + angleStep * (i - 1)

    local rayVector = rayLength*vector.fromAngle(currentAngle)
    local rayCastValues = castRay(self, fixtures, rayVector)
    if rayCastValues[3] >= currentHighestFactor then
      farthestRay = rayVector:clone()
      currentHighestFactor = rayCastValues[3]
    end
  end
  --print(farthestRay, direction)
  return farthestRay:clone()
end

function BotController:update(dt, fixtures, rayCount, direction)
  if not self.active then return end

  self.cooldownElapsedTime = self.cooldownElapsedTime + dt
  if self.cooldownElapsedTime < self.cooldownTime + self.randomTimeNoise then return end
  self.cooldownElapsedTime = 0
  self.randomTimeNoise = 0.5 - math.random()

  local directionVector = decideBestDirection(self, fixtures, rayCount, direction)
  self.lastDirection = direction
  --self.abababa = direction

  local randomStrength = math.random()
  self:moveCar(directionVector, randomStrength)
end

function BotController:draw()
  -- local cx, cy = self.car:getPosition()
  -- local ex, ey = (self.lastDirection or vector(0, 0)):unpack()
  -- love.graphics.line(cx, cy, cx + ex*30, cy + ey*30)
  -- local angle = (self.lastDirection or vector(0, 0)):heading()
  -- local a = vector.fromAngle(angle)
  -- love.graphics.line(cx, cy, cx + a.x*30, cy + a.y*30)
end

return BotController
