local Vector = require "vector.vector"
local Car = require "src.car"
local Camera = require "src.camera"
local Physics = require "src.physics"
local Bumper = require "src.bumper_physics"
local BotController = require "src.bot_controller"
print(BotController)

-- Variáveis locais

local mod = {}

local currentMap
local camera = Camera:new{zoom=1.2}
local world = Physics.newWorld()
local track, cars, line = {}, {}, {}
local bots = {}

-- Métodos

function mod.load()
  -- O 'require' precisa ser aqui pra textura n ficar borrada
  currentMap = require "data.map_blue"
  for i=1,3 do
    bots[i] = BotController:new()
  end

  --love.mouse.setVisible(false)

  camera:load()

  track = Physics.pointsToBody(world, currentMap.collision)

  cars[1] = Car:new(world, 400, 100, 1, nil, 0.4)
  cars[2] = Car:new(world, 300, 100, 1, nil, 0.4)
  cars[3] = Car:new(world, 400, 110, 1, nil, 0.4)
  cars[4] = Car:new(world, 350, 100, 1, nil, 0.4)
  bots[1]:setCar(cars[1])
  bots[1]:setActiveState(true)

  bots[2]:setCar(cars[3])
  bots[3]:setCar(cars[4])
  bots[2]:setActiveState(true)
  bots[3]:setActiveState(true)

  obstacles = {}
  for i=1,#currentMap.objects do
    obstacles[i] = Bumper:new(world, currentMap.objects[i])
  end
end

function mod.update(dt)
  world:update(dt)
  camera:update(dt)
  for i=1,#bots do
    local botProgress = currentMap.track:computeDirection(Vector(bots[i]:getCar():getPosition()))
    bots[i]:update(dt, track.fixture, nil, botProgress)
  end
  if love.keyboard.isDown("a") then
    cars[2]:applyForce(-10,0)
  end
  if love.keyboard.isDown("d") then
    cars[2]:applyForce(10,0)
  end
  if love.keyboard.isDown("s") then
    cars[2]:applyForce(0,10/0.7)
  end
  if love.keyboard.isDown("w") then
    cars[2]:applyForce(0,-10/0.7)
  end

  local playerPosition = Vector(cars[2]:getPosition())
  local playerLinearVelocity = Vector(cars[2]:getLinearVelocity())
  camera:track(
    playerPosition + playerLinearVelocity / 2
  )
end

local function aim(maxLen, scaleFactor)
  scaleFactor = scaleFactor or 0.01
  maxLen = maxLen or 5
  aim_force = love.mouse.isDown(1) or love.keyboard.isDown(",")
  local w, h = love.graphics.getDimensions()
  local cx, cy = w/2, h/2
  if aim_force then
    local mx, my = love.mouse.getPosition()

    ax, ay = scaleFactor*(mx - cx), scaleFactor*(my - cy)
    --ax, ay = 0.01*ax, 0.01*ay
    local len = (math.sqrt(ax^2 + ay^2) + 1)
    len = len^2/maxLen
    local newLen = math.min(len, maxLen)
    ax, ay = ax*newLen/len, ay*newLen/len
    len = newLen
    local ang = math.atan2(ay, ax)

    print(len)

    ax, ay = math.cos(ang) * len, math.sin(ang) * len

    return ax, ay
  else

    --love.mouse.setPosition(cx, cy)
    return 0, 0
  end
end


function mod.draw()
  love.graphics.applyTransform(camera:transform())

  currentMap:draw()

  -- só para fins de debugar o objeto físico referente ao mapa atual
  -- track:draw()


  for i=1,#cars do
    cars[i]:draw()
  end

  for i=1,#currentMap.objects do
    obstacles[i]:draw()
  end

  -- desenhar a flecha
  local px, py = cars[2]:getPosition()
  local ax, ay = aim()
  if ax ~= 0 or ay ~= 0 then
    love.graphics.line(px, py, px + -10*ax, py + -10*ay)
  end

  for i=1,#bots do
    bots[i]:draw()
  end

  currentMap:drawOverlay()

  -- Daqui pra baixo é UI --------------------------
  love.graphics.reset()

  -- só pra testar
  local playerProgress = currentMap.track:computeProgress(Vector(cars[2]:getPosition()))
  love.graphics.print(string.format("%.2f", playerProgress * 100) .. "%", 10, 10)
end

local function move_player()
  local l = 500 + 80*math.sqrt(ax^2 + ay^2)
  print(math.sqrt(ax^2 + ay^2))
  if l > 1e5 then return end
  print(ax*l, ay*l)
  cars[2]:applyForce(-ax*l, -ay*l/0.7)
end

function love.mousereleased(_, _, btn)
  if btn == 1 then move_player() end
end

function love.keyreleased(key)
  if key == "," then move_player() end
end


return mod
