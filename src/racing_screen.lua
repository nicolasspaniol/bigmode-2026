local Vector = require "vector.vector"
local Map = require "src.map"
local Car = require "src.car"

-- Variáveis locais

local mod = {}

local camera = {
  pos = Vector(410, 450),
  zoom = 1
}
local currentMap

function beginContact(firstFixture, secondFixture, collision) end

function beginContact(firstFixture, secondFixture, collision) end

function beginContact(firstFixture, secondFixture, collision) end

function beginContact(firstFixture, secondFixture, collision, preSolve, postSolve) end

local world = love.physics.newWorld(0, 0, true)
world:setCallbacks(beginContact, endContact, preSolve, postSolve)

local cars = {}
Car[1] = Car:new(world, 100, 100, 10, 1)
Car[2] = Car:new(world, 200, 100, 10, 1)
local line = {
  body = love.physics.newBody(world, 100/0.7, 100/0.7),
  shape = love.physics.newEdgeShape(0,0,50/0.7,50/0.7),
}
line.fixture = love.physics.newFixture(line.body, line.shape)

-- Métodos

function mod.load()
  currentMap = require "data.mapa_teste"
end

function mod.update(dt)
  world:update(dt)
  Car[1]:applyForce(0,1)

  if love.keyboard.isDown("a") then
    camera.pos = camera.pos + Vector(-10, 0)
  end
  if love.keyboard.isDown("w") then
    camera.pos = camera.pos + Vector(0, -10)
  end
  if love.keyboard.isDown("s") then
    camera.pos = camera.pos + Vector(0, 10)
  end
  if love.keyboard.isDown("d") then
    camera.pos = camera.pos + Vector(10, 0)
  end

  if love.keyboard.isDown("z") then
    camera.zoom = camera.zoom + .02
  end

  if love.keyboard.isDown("left") then
    Car[2]:applyForce(-10,0)
  end
  if love.keyboard.isDown("right") then
    Car[2]:applyForce(10,0)
  end
  if love.keyboard.isDown("down") then
    Car[2]:applyForce(0,10)
  end
  if love.keyboard.isDown("up") then
    Car[2]:applyForce(0,-10)
  end
end

function mod.draw()
  local w, h = love.window.getMode()

  love.graphics.translate(w/2, h/2)
  love.graphics.scale(camera.zoom)
  love.graphics.translate(-camera.pos.x, -camera.pos.y)

  currentMap:draw()

  for i=1,2 do
    Car[i]:draw()
  end

  local points = {line.body:getWorldPoints(line.shape:getPoints())}
  for i=1,#points do points[i] = i % 2 ==0  and points[i]*0.7 or points[i] end
  love.graphics.line(unpack(points))
end

return mod
