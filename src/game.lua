local racingScreen = require "src.racing_screen"

local currentScreen = racingScreen

function love.load()
  love.graphics.setDefaultFilter("nearest", "nearest")
  currentScreen.load()
end

function love.update(dt)
  currentScreen.update(dt)
end

function love.draw()
  currentScreen.draw()
end
