local vector = require "vector.vector"
local Map = require "map"
local car = require "car"

-- Variáveis locais

local mod = {}

local camera = {
  pos = vector(410, 450),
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
car[1] = car:new(world, 100, 100, 10, 1)
car[2] = car:new(world, 200, 100, 10, 1)
local line = {
  body = love.physics.newBody(world, 100/0.7, 100/0.7),
  shape = love.physics.newEdgeShape(0,0,50/0.7,50/0.7),
}
line.fixture = love.physics.newFixture(line.body, line.shape)

-- Métodos

function mod.load()
  currentMap = Map.load("mapa1.json")
end

function mod.update(dt)
  world:update(dt)
  car[1]:applyForce(0,1)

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

  if love.keyboard.isDown("left") then
    car[2]:applyForce(-10,0)
  end
  if love.keyboard.isDown("right") then
    car[2]:applyForce(10,0)
  end
  if love.keyboard.isDown("down") then
    car[2]:applyForce(0,10)
  end
  if love.keyboard.isDown("up") then
    car[2]:applyForce(0,-10)
  end
end

function mod.draw()
  local w, h = love.window.getMode()

  love.graphics.translate(w/2, h/2)
  love.graphics.scale(camera.zoom)
  love.graphics.translate(-camera.pos.x, -camera.pos.y)

  currentMap:draw()

  for i=1,2 do
    car[i]:draw()
  end

  local points = {line.body:getWorldPoints(line.shape:getPoints())}
  for i=1,#points do points[i] = i % 2 ==0  and points[i]*0.7 or points[i] end
  love.graphics.line(unpack(points))
end

return mod
