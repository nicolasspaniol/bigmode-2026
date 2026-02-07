local Vector = require "vector.vector"
local Car = require "src.car"
local Camera = require "src.camera"
local Physics = require "src.physics"
local Bumper = require "src.bumper_physics"
local BotController = require "src.bot_controller"
local PlayerController = require "src.player_controller"
local Round = require "src.round"

-- Variáveis locais

local mod = {}

local currentMap
local camera = Camera:new{zoom=1.2}
local world = Physics.newWorld()
local track, cars, line = {}, {}, {}
local controllers = {}
local playerController
local playerCar
local round

-- Métodos

function mod.load()
  -- O 'require' precisa ser aqui pra textura n ficar borrada
  currentMap = require "data.map_ice"
  for i=1,3 do
    controllers[i] = BotController:new()
  end

  round = Round:new(currentMap.track, nil)
  print(round.registeredCars)
  -- table.insert(controllers, PlayerController:new())

  --love.mouse.setVisible(false)

  camera:load()

  track = Physics.pointsToBody(world, currentMap.collision)

  cars[1] = Car:new(world, 400, 100, 1, nil, 0.4)
  cars[2] = Car:new(world, 300, 100, 1, nil, 0.4)
  cars[3] = Car:new(world, 400, 110, 1, nil, 0.4)
  cars[4] = Car:new(world, 350, 100, 1, nil, 0.4)
  controllers[1]:setCar(cars[1])
  controllers[1]:setActiveState(true)
  controllers[2]:setCar(cars[3])
  controllers[3]:setCar(cars[4])
  controllers[2]:setActiveState(true)
  controllers[3]:setActiveState(true)

  obstacles = {}
  for i=1,#currentMap.objects do
    obstacles[i] = Bumper:new(world, currentMap.objects[i])
  end

  playerCar = cars[2]
  playerController = PlayerController:new{ car = playerCar }

  round:registerCar(playerCar)
end

function mod.update(dt)
  world:update(dt)
  camera:update(dt)
  for i=1,#controllers do
    local botProgress = currentMap.track:computeDirection(Vector(controllers[i]:getCar():getPosition()))
    controllers[i]:update(dt, track.fixture, nil, botProgress)
  end
  playerController:update(dt)

  local playerPosition = Vector(playerCar:getPosition())
  local playerLinearVelocity = Vector(playerCar:getLinearVelocity())

  round:update(dt)

  camera:track(
    playerPosition + playerLinearVelocity / 2
  )
end

function mod.draw()
  love.graphics.applyTransform(camera:transform())

  currentMap:draw()

  -- só para fins de debugar o objeto físico referente ao mapa atual
  -- track:draw()

  table.sort(cars, function(a, b)
    return Vector(a:getPosition()).y < Vector(b:getPosition()).y
  end)

  for i=1,#cars do
    cars[i]:draw()
  end

  for i=1,#currentMap.objects do
    obstacles[i]:draw()
  end

  for _, controller in ipairs(controllers) do
    controller:draw()
  end

  currentMap:drawOverlay()

  playerController:draw()

  -- Daqui pra baixo é UI --------------------------
  love.graphics.reset()

  -- só pra testar
  local playerProgress = currentMap.track:computeProgress(Vector(playerCar:getPosition()))
  love.graphics.print(string.format("%.2f", (playerProgress or 0) * 100) .. "%", 10, 10)

  round:draw()
end


return mod
