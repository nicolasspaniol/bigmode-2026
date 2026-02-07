local Controller = require "src.controller"
local Vector = require "vector.vector"


local PlayerController = Controller:new()

local maxArrowLength = 30


function PlayerController:new(o)
  o = o or {}

  o.mouseIsDown = false
  o.arrowTexture = love.graphics.newImage("assets/arrows.png")
  o.arrowCanvas = love.graphics.newCanvas(14, 30)
  o.strength = 0

  setmetatable(o, self)
  self.__index = self
  return o
end


function PlayerController:update(dt)
  local mouseisDownNow = love.mouse.isDown(1) or love.keyboard.isDown(",")

  if mouseisDownNow ~= self.mouseIsDown then
    self.mouseIsDown = mouseisDownNow

    -- Acabou de soltar o mouse
    if not self.mouseIsDown then
      local mousePosition = Vector(love.mouse:getPosition())
      local direction = self.pivot - mousePosition
      direction = direction / 5

      if direction:getmag() > 0 then
        local strength = math.min(direction:getmag() / maxArrowLength, 1)
        self:moveCar(direction, strength)
      end
    end

    self.pivot = Vector(love.mouse:getPosition())
  end
end


function PlayerController:draw()
  if self.mouseIsDown then
    local mousePosition = Vector(love.mouse:getPosition())
    local direction = ((mousePosition - self.pivot) / 5):limit(maxArrowLength)
    local carPosition = Vector(self.car:getPosition())
    local endpoint = carPosition - direction

    local strength = math.min(direction:getmag() / maxArrowLength, 1)
    local strengthLevel = math.floor(strength * 4.99999)

    local quad = love.graphics.newQuad(strengthLevel * 14, 0, 14, 30, 70, 30)
    local transform = love.math.newTransform(
      carPosition.x, carPosition.y,
      -direction:heading() - math.pi/2,
      1, 1,
      7, 45
    )

    -- love.graphics.line(carPosition.x, carPosition.y, endpoint.x, endpoint.y)
    love.graphics.draw(self.arrowTexture, quad, transform)
  end
end


return PlayerController
