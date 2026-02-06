local Controller = require "src.controller"
local Vector = require "vector.vector"


local PlayerController = Controller:new()

-- PlayerController.maxLength


local function aim(maxLen, scaleFactor)
  scaleFactor = scaleFactor or 0.01
  maxLen = maxLen or 5
  aim_force = love.mouse.isDown(1) or love.keyboard.isDown(",")
  local w, h = love.graphics.getDimensions()
  local cx, cy = w/2, h/2
  if aim_force then
    local mx, my = love.mouse.getPosition()

    ax, ay = scaleFactor*(mx - cx), scaleFactor*(my - cy)
    --ax, ay = 0.01*ax, 0.01*ay
    local len = (math.sqrt(ax^2 + ay^2) + 1)
    len = len^2/maxLen
    local newLen = math.min(len, maxLen)
    ax, ay = ax*newLen/len, ay*newLen/len
    len = newLen
    local ang = math.atan2(ay, ax)

    print(len)

    ax, ay = math.cos(ang) * len, math.sin(ang) * len

    return ax, ay
  else

    --love.mouse.setPosition(cx, cy)
    return 0, 0
  end
end


local function movePlayer()
  local l = 500 + 80*math.sqrt(ax^2 + ay^2)
  print(math.sqrt(ax^2 + ay^2))
  if l > 1e5 then return end
  print(ax*l, ay*l)
  cars[2]:applyForce(-ax*l, -ay*l/0.7)
end


function PlayerController:new(o)
  o = o or {}

  o.mouseIsDown = false

  setmetatable(o, self)
  self.__index = self
  return o
end


function PlayerController:update(dt)
  if love.mouse.isDown(1) ~= self.mouseIsDown then
    self.mouseIsDown = love.mouse.isDown(1)
    self.pivot = Vector(love.mouse:getPosition())
  end

end


function PlayerController:draw()
  if self.mouseIsDown then
    local mousePosition = Vector(love.mouse:getPosition())
    local direction = mousePosition - self.pivot
    local carPosition = Vector(self.car:getPosition())
    local endpoint = carPosition + direction

    love.graphics.line(carPosition.x, carPosition.y, endpoint.x, endpoint.y)
  end
  -- -- desenhar a flecha
  -- local px, py = cars[2]:getPosition()
  -- local ax, ay = aim()
  -- if ax ~= 0 or ay ~= 0 then
  --   love.graphics.line(px, py, px + -10*ax, py + -10*ay)
  -- end
end


-- function love.mousereleased(_, _, btn)
--   if btn == 1 then move_player() end
-- end

-- function love.keyreleased(key)
--   if key == "," then move_player() end
-- end


return PlayerController
