local Vector = require "vector.vector"
local Physics = require "src.physics"
Ice = {}

function Ice:new(world, x, y, w, h)
  w = w or 5 -- 37
  h = h or 12 -- 16

  o = {
    body = love.physics.newBody( world, x + 23, (y + 2)/0.7, "static" ),
    shape = love.physics.newRectangleShape(w, h)
  }

  setmetatable(o, self)
  self.__index = self

  --local o = Physics.pointsToBody(world, points, 0, 0, true)

  o.fixture = love.physics.newFixture(o.body, o.shape)
  o.fixture:setSensor(true)
  o.x, o.y = x, y
  o.image = love.graphics.newImage("assets/ice.png")

  local wrapper = function(firstFixture, secondFixture, collision)
    o:manageCollision(fistFixture, secondFixture, collision)
  end
  o.body:setUserData(wrapper)

  return o
end

function Ice:manageCollision(firstFixture, secondFixture, collision)
  print(firstFixture, secondFixture, collision)
  local carBody = {}
  if firstFixture == nil or firstFixture == self.fixture then
    carBody = secondFixture:getBody()
  elseif secondFixture == nil or secondFixture == self.fixture then
    carBody = firstFixture:getBody()
  else
    error()
  end

  local randomAngle = math.random()*math.pi*2
  local directionVector = 3000*Vector.fromAngle(randomAngle)

  carBody:applyForce(directionVector:unpack())
end

function Ice:draw()
  love.graphics.draw(self.image, self.x, self.y)
end

return Ice
