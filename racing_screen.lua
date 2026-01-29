local vector = require "vector.vector"
local Map = require "map"

-- Variáveis locais

local mod = {}

local camera = {
  pos = vector(410, 450),
  zoom = 1
}
local currentMap
local world = love.physics.newWorld(0, 0, true)

-- Métodos

function mod.load()
  currentMap = Map.load("mapa1.json")
end

function mod.update(dt)
  if love.keyboard.isDown("a") then
    camera.pos = camera.pos + vector(-10, 0)
  end
  if love.keyboard.isDown("w") then
    camera.pos = camera.pos + vector(0, -10)
  end
  if love.keyboard.isDown("s") then
    camera.pos = camera.pos + vector(0, 10)
  end
  if love.keyboard.isDown("d") then
    camera.pos = camera.pos + vector(10, 0)
  end

  if love.keyboard.isDown("z") then
    camera.zoom = camera.zoom + .02
  end
end

function mod.draw()
  local w, h = love.window.getMode()

  love.graphics.translate(w/2, h/2)
  love.graphics.scale(camera.zoom)
  love.graphics.translate(-camera.pos.x, -camera.pos.y)

  currentMap:draw()
end

return mod
