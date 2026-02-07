local racingScreen = require "src.racing_screen"
local titleScreen = require "src.title_screen"

local screens  = {
  title = "src.title_screen",
  race = "src.racing_screen"
}

local currentScreen = titleScreen

function love.load()
  love.graphics.setDefaultFilter("nearest", "nearest")
  currentScreen.load()
end

function love.update(dt)
  newScreen = currentScreen.update(dt)
  if newScreen then
    package.loaded[screens[newScreen]] = nil
    currentScreen = require(screens[newScreen])
    love.graphics.setDefaultFilter("nearest", "nearest")
    currentScreen.load()
  end
end

function love.draw()
  currentScreen.draw()
end
