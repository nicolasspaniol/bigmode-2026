local racingScreen = require "src.racing_screen"
local titleScreen = require "src.title_screen"

local screens  = {
  title = "src.title_screen",
  race = "src.racing_screen"
}

local currentScreen = titleScreen

function love.load()
  music = love.audio.newSource("assets/Runaround.ogg", "stream") -- the "stream" tells LÖVE to stream the file from disk, good for longer music tracks

  music:play()
  love.graphics.setDefaultFilter("nearest", "nearest")
  currentScreen.load()
end

function love.update(dt)
  if not music:isPlaying( ) then
    love.audio.play(music)
  end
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
