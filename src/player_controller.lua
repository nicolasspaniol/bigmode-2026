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
  o.percentage = .999
  o.active = false

  setmetatable(o, self)
  self.__index = self
  return o
end


function PlayerController:update(dt)
  if self.active == false then return end

  local mouseisDownNow = love.mouse.isDown(1) or love.keyboard.isDown(",")

  if mouseisDownNow ~= self.mouseIsDown then
    self.mouseIsDown = mouseisDownNow

    -- Acabou de soltar o mouse
    if not self.mouseIsDown then
      local mousePosition = Vector(love.mouse:getPosition())
      local direction = self.pivot - mousePosition
      direction = direction / 5

      if direction:getmag() > 0 and self.percentage == 1 then
        local strength = math.min(direction:getmag() / maxArrowLength, 1)
        self:moveCar(direction, strength)
        self.percentage = 0
      end
    end

    self.pivot = Vector(love.mouse:getPosition())
  end

  self.percentage = math.min(self.percentage + dt, 1)
end


-- Mira
function PlayerController:draw()
  if self.mouseIsDown then
    local mousePosition = Vector(love.mouse:getPosition())
    local direction = ((mousePosition - self.pivot) / 5):limit(maxArrowLength)
    local carPosition = Vector(self.car:getPosition())

    local strength = math.min(direction:getmag() / maxArrowLength, 1)
    local strengthLevel = math.floor(strength * 4.99999)

    local quad = love.graphics.newQuad(strengthLevel * 14, 0, 14, 30, 70, 30)
    local transform = love.math.newTransform(
      carPosition.x, carPosition.y,
      -direction:heading() - math.pi/2,
      1, 1,
      7, 45
    )

    if self.percentage < 1 then
      love.graphics.setColor(1,1,1,.5)
    end

    love.graphics.draw(self.arrowTexture, quad, transform)

    love.graphics.setColor(1,1,1,1)
  end
end


-- Barra de carregamento
function PlayerController:drawBar()
  local offset = (1 - self.percentage) * 90

  local w, h = love.window.getMode()
  love.graphics.setColor(1,1,1,.4)
  love.graphics.rectangle("fill", w - 40, h - 100, 30, 90)
  love.graphics.setColor(.1,.8,.3,1)
  love.graphics.rectangle("fill", w - 40, h - 100 + offset, 30, 90 - offset)
  love.graphics.setColor(1,1,1,1)
end


return PlayerController
