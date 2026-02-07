local mod = {}


local function beginContact(firstFixture, secondFixture, collision)
  if firstFixture:isSensor() then
    local userData = (firstFixture:getBody()):getUserData()
    if type(userData) == "function" then
      userData(firstFixture, secondFixture, collision)
    end
  elseif secondFixture:isSensor() then
    local userData = (secondFixture:getBody()):getUserData()
    if type(userData) == "function" then
      userData(firstFixture, secondFixture, collision)
    end
  end
end

local function endContact(firstFixture, secondFixture, collision)

end

local function preSolve(firstFixture, secondFixture, collision)

end

local function postSolve(firstFixture, secondFixture, collision, normalImpulse, tangentImpulse)
end

mod.getCollisionCallbacks = function()
  return beginContact, endContact, preSolve, postSolve
end

mod.newWorld = function()
  local world = love.physics.newWorld(0, 0, true)
  world:setCallbacks(mod.getCollisionCallbacks())
  return world
end

-- function that turns a series of vertices into a physical body
-- table in {x1,y1,x2,y2,...} format
mod.pointsToBody = function(world, pointsTable, ox, oy, isSensor)
  if #pointsTable < 3 then return end
  local unscaledPoints = {}
  for i=1,#pointsTable do
    unscaledPoints[i] = i % 2 == 0 and pointsTable[i]/0.7 or pointsTable[i]
  end
  local object = {
    points = pointsTable,
    unscaledPoints = unscaledPoints,
    body = love.physics.newBody( world, ox, oy, "static" ),
    shape = love.physics.newChainShape(true, unscaledPoints)
  }
  object.fixture = love.physics.newFixture(object.body, object.shape)

  if isSensor then
    object.fixture:setSensor(true)
  end

  object.draw = function(self)
    love.graphics.line(self.points)
    for i=1,#self.points,2 do
      love.graphics.circle("line", self.points[i], self.points[i+1], 5, 20)
    end
  end

  return object
end

return mod
