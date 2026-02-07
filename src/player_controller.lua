local Controller = require "src.controller"
local Vector = require "vector.vector"


local PlayerController = Controller:new()

local maxArrowLength = 30


function PlayerController:new(o)
  o = o or {}

  o.mouseIsDown = false

  setmetatable(o, self)
  self.__index = self
  return o
end


function PlayerController:update(dt)
  local mouseDown = love.mouse.isDown(1) or love.keyboard.isDown(",")

  if mouseDown ~= self.mouseIsDown then
    self.mouseIsDown = mouseDown

    -- Acabou de soltar o mouse
    if not self.mouseIsDown then
      local mousePosition = Vector(love.mouse:getPosition())
      local direction = self.pivot - mousePosition
      direction = direction / 5

      if direction:getmag() > 0 then
        self:moveCar(
          direction,
          math.min(direction:getmag(), maxArrowLength) / maxArrowLength
        )
      end
    end

    self.pivot = Vector(love.mouse:getPosition())
  end
end


function PlayerController:draw()
  if self.mouseIsDown then
    local mousePosition = Vector(love.mouse:getPosition())
    local direction = mousePosition - self.pivot
    direction = (direction / 5):limit(maxArrowLength)
    local carPosition = Vector(self.car:getPosition())
    local endpoint = carPosition - direction

    love.graphics.line(carPosition.x, carPosition.y, endpoint.x, endpoint.y)
  end
end


return PlayerController
