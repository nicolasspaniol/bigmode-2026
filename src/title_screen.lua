local mod = {}
local Button = require "src.button"

local seconds = 0
local texture

local x, y = love.graphics.getDimensions()
local PlayButton = Button:new(x/2-25, y/2-25, 50, 50, function() return "race" end, "assets/play_button.png")

function mod.load(changeScreen)
  changeScreen = changeScreen
  texture = love.graphics.newImage("assets/title_screen.png")
end

function mod.update(dt)
  seconds = seconds+dt

  if seconds < 1 then
    return end
  return PlayButton:update()
end

function mod.draw()
  love.graphics.draw(texture, 0, 0)
  PlayButton:draw()
end

return mod
