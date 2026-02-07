local racingScreen = require "src.racing_screen"
local titleScreen = require "src.title_screen"

local screens  = {
  title = titleScreen,
  race = racingScreen
}

local currentScreen = titleScreen

function love.load()
  love.graphics.setDefaultFilter("nearest", "nearest")
  currentScreen.load()
end

function love.update(dt)
  newScreen = currentScreen.update(dt)
  if newScreen then
    currentScreen = screens[newScreen]
    currentScreen.load()
  end
end

function love.draw()
  currentScreen.draw()
end
