local mod = {}
local Button = require "src.button"

local seconds = 0

local x, y = love.graphics.getDimensions()
local PlayButton = Button:new(x/2-25, y/2-25, 50, 50, function() return "race" end)

function mod.load(changeScreen)
  changeScreen = changeScreen
end

function mod.update(dt)
  seconds = seconds+dt

  if seconds < 1 then
    return end
  return PlayButton:update()
end

function mod.draw()
  PlayButton:draw()
end

return mod
