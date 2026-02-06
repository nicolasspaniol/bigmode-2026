local vector = require "vector.vector"

local Controller = {}

function Controller:new() end

function Controller:setCar() end

function Controller:setActiveState() end

function Controller:getCar() end

function Controller:update(dt) end

function Controller:draw() end

local PlayerController = {}

function PlayerController:new() end

function PlayerController:setCar() end

function PlayerController:getCar() end

function PlayerController:setActiveState() end

function PlayerController:update(dt) end

function PlayerController:draw() end

local BotController = {}

function BotController:new()
  local object = {}
  setmetatable(object, self)
  self.__index = self

  object.active = false
  object.car = {}
  object.lastDirection = nil
  object.previousPositions = {}
  object.previousProgresses = {}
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

function BotController:setActiveState(isActive)
  self.active = isActive
end

-- returns true if the firstPoint is closer to both edge vertices than the secondPoint
-- firstPoint and secondPoint must be vectors
local function compareDistancesToEdge(edge, firstPoint, secondPoint)
  local x1, y1, x2, y2 = edge:getPoints()
  local firstEdgePoint, secondEdgePoint = vector(x1, y1), vector(x2, y2)
  firstGreatestDistance = math.max((firstEdgePoint - firstPoint):getmag(), (secondEdgePoint - firstPoint):getmag())
  secondSmallestDistance = math.min((firstEdgePoint - secondPoint):getmag(), (secondEdgePoint - secondPoint):getmag())

  
  return false
end

-- this function will cast a ray going from the bot car center
-- towards the direction given by the vector, looking for contact
-- with the fixture "main" body
local function castRay(self, fixture, rayVector)
  local trackShape = fixture:getShape()
  local childCount = trackShape:getChildCount()
  local cx, cy = self.car:getPosition()

  local ex, ey = cx + rayVector.x, cy + rayVector.y
  local maxFactor = 20000

  local closestHit = {0, 0, 1e16}
  for i=1,childCount do
    local childEdge = trackShape:getChildEdge(i)
    local goingForward = false
    --print(i, childEdge:getPoints(), goingForward)
    if not goingForward then
      local xn, yn, fraction = fixture:rayCast(cx, cy/0.7, ex, ey/0.7, maxFactor, i)
      if fraction and fraction <= closestHit[3] then
        closestHit = {xn, yn, fraction}
      end
    end
  end

  return closestHit
end

-- rayCount is used to decide how many directions the bot will
-- test for when choosing the best one to move the car towards
local function decideBestDirection(self, currentTrackFixture, rayCount, progress)
  local rayCount = rayCount or 16
  -- remember that the track shape must be a ChainShape
  local rayLength = 1 -- setting as variable just for the sake of mantainability

  local angleStep = 2*math.pi / rayCount
  local farthestRay = {}
  local currentHighestFactor = 0
  local startAngle = 0
  if self.lastDirection then
    angleStep = 1*math.pi / rayCount
    self.lastDirection = self.lastDirection:norm()
    startAngle = math.acos(self.lastDirection.y) - 0.5*math.pi
  end
  for i=1,rayCount do
    local currentAngle = startAngle + angleStep * (i - 1)
    local rayVector = rayLength*vector(math.cos(currentAngle), math.sin(currentAngle))
    local rayCastValues = castRay(self, currentTrackFixture, rayVector)
    if rayCastValues[3] >= currentHighestFactor then
      farthestRay = rayVector:clone()

      currentHighestFactor = rayCastValues[3]
    end
  end
  --print("done", self.lastDirection, farthestRay)
  return farthestRay:clone()
end

function BotController:update(dt, currentTrackFixture, rayCount, trackProgress)
  if not self.active then return end

  self.cooldownElapsedTime = self.cooldownElapsedTime + dt
  if self.cooldownElapsedTime < self.cooldownTime + self.randomTimeNoise then return end
  self.cooldownElapsedTime = 0
  self.randomTimeNoise = 0.5 - math.random()

  local directionVector = decideBestDirection(self, currentTrackFixture, rayCount, progress)
  self.lastDirection = directionVector

  local cx, cy = self.car:getPosition()
  self.previousPositions[#self.previousPositions + 1] = vector(cx, cy/0.7)
  self.previousProgresses[#self.previousProgresses + 1] = progress

  local randomStrength = (30 + 20*math.random())/directionVector:getmag()
  directionVector = 50*directionVector*randomStrength

  directionVector.y = directionVector.y/0.7

  self.car:applyForce(directionVector:unpack())
end

function BotController:draw()

end

return BotController
