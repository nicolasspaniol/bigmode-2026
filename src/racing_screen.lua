local Vector = require "vector.vector"
local Car = require "src.car"
local Camera = require "src.camera"
local Physics = require "src.physics"
local Bumper = require "src.bumper_physics"
local BotController = require "src.bot_controller"
local PlayerController = require "src.player_controller"
local Round = require "src.round"
local Ice = require "src.ices"
local util = require "src.util"
local Button = require "src.button"

-- Variáveis locais

local mod = {}
mod.load = function() end

local gameEnded = false
local countdown = 0
local countdownTexture
local countdownFinished = false

-- os botões
local x, y = love.graphics.getDimensions()
local MenuButton = Button:new(x/2-55, y/2-25, 50, 50, function() return "title" end, "assets/home_button.png")

local action = function()
  love.graphics.setDefaultFilter("nearest", "nearest")
  countdown = 0
  countdownFinished = false
  gameEnded = false
  mod.load()
end

local ReplayButton =  Button:new(x/2 + 3, y/2-25, 50, 50, action, "assets/restart_button.png")

local UnpauseButton = Button:new(x/2-25, y/2+30, 50, 50, function() return false end, "assets/play_button.png")

local font = love.graphics.newFont("assets/pixelated_simple.ttf")
local pausedLogo = love.graphics.newImage("/assets/paused.png")
mod.isPaused = false
local canvas
local shader = love.graphics.newShader[[
    extern vec2 direction;
    extern number radius;
    vec4 effect(vec4 color, Image texture, vec2 tc, vec2 _) {
      vec4 c = vec4(0.0);

      for (float i = -radius; i <= radius; i += 1.0)
      {
        c += Texel(texture, tc + i * direction);
      }
      return c / (2.0 * radius + 1.0) * color;
    }]]
function drawShader()
  love.graphics.setShader(shader)
  local shaderCanvas = love.graphics.newCanvas()

  love.graphics.setCanvas(shaderCanvas)
  local directions = {
    {0, 1 / love.graphics.getHeight()},
    {1 / love.graphics.getWidth(), 0}
  }

  for i=1,4 do
    shader:send('direction', directions[i % 2 + 1])
    shader:send('radius', math.floor(5 + .5))
    love.graphics.draw(canvas, 0,0)
    love.graphics.setCanvas(canvas)
    love.graphics.draw(shaderCanvas, 0,0)
    love.graphics.setCanvas(shaderCanvas)
    love.graphics.clear(0,0,0,0)
  end

  love.graphics.setCanvas()
  love.graphics.draw(canvas, 0,0)
  love.graphics.setShader()
end

local currentMap
local camera
local world
local track, track2, cars, ices = {}, {}, {}, {}
local controllers = {}
local playerController
local playerCar
local round

-- Métodos

local endingString = "The game is over, and the winner is..."
local winner = ""
local function endGamePopup()
  gameEnded = true
end

function mod.load()
  mod.isPaused = false
  canvas  = love.graphics.newCanvas()
  world = Physics.newWorld()

  -- O 'require' precisa ser aqui pra textura n ficar borrada
  currentMap = require "data.map_ice"
  for i=1,3 do
    controllers[i] = BotController:new()
  end

  local endGameCallback = function()
    endGamePopup()
  end

  round = Round:new(currentMap.track, endGameCallback)
  print(round.registeredCars)
  -- table.insert(controllers, PlayerController:new())

  --love.mouse.setVisible(false)


  for i=1,#currentMap.ices do
    ices[#ices + 1] = Ice:new(world, currentMap.ices[i].x, currentMap.ices[i].y)
  end
  -- ices = {Ice:new(world, 800, 108),
  --         Ice:new(world, 448, 113),
  --         Ice:new(world, 266, 219),
  --         Ice:new(world, 226, 844),
  --         Ice:new(world, 902, 551)
  -- }

  track[1] = Physics.pointsToBody(world, currentMap.collision[1])
  track[2] = Physics.pointsToBody(world, currentMap.collision[2])

  cars[1] = Car:new(world, 600, 110, 1, nil, 0.4, nil, 0, "Red", {util.hexToRgb("#c12458")})
  cars[2] = Car:new(world, 700, 100, 1, nil, 0.4, nil, 1, "You", {util.hexToRgb("#ffffff")})
  cars[3] = Car:new(world, 800, 110, 1, nil, 0.4, nil, 2, "Blue", {util.hexToRgb("#1831a7")})
  cars[4] = Car:new(world, 750, 110, 1, nil, 0.4, nil, 3, "Green", {util.hexToRgb("#005f41")})
  controllers[1]:setCar(cars[1])
  controllers[2]:setCar(cars[3])
  controllers[3]:setCar(cars[4])

  obstacles = {}
  for i=1,#currentMap.objects do
    obstacles[i] = Bumper:new(world, currentMap.objects[i])
  end

  playerCar = cars[2]
  playerController = PlayerController:new{ car = playerCar }

  camera = Camera:new{zoom=1.2, startingPos=Vector(playerCar:getPosition())}
  camera:load()

  countdownTexture = love.graphics.newImage("assets/countdown.png")

  for _, car in ipairs(cars) do
    round:registerCar(car)
  end

  round:fixCallbackInCar(playerCar)
end

function mod.update(dt)
  if mod.isPaused then
    ReplayButton:update()
    local a = UnpauseButton:update()
    if a ~= nil then
      mod.isPaused = a
    end
    return MenuButton:update()
  elseif gameEnded then
    local scoreboard = round:getScoreboard()
    if scoreboard[1] == playerController:getCar() then
      winner = "YOU!"
    else
      winner = "not you..."
    end
    ReplayButton:update()
    return MenuButton:update()
  end

  countdown = countdown + dt

  if countdown > 3 and not countdownFinished then
    countdownFinished = true
    for i=1,#controllers do
      controllers[i]:setActiveState(true)
    end
    playerController:setActiveState(true)
  end

  world:update(dt)
  camera:update(dt)
  for i=1,#controllers do
    local botProgress = currentMap.track:computeDirection(Vector(controllers[i]:getCar():getPosition()))
    controllers[i]:update(dt, {track[1].fixture, track[2].fixture}, nil, botProgress)
  end
  playerController:update(dt)

  local playerPosition = Vector(playerCar:getPosition())
  local playerLinearVelocity = Vector(playerCar:getLinearVelocity())

  round:update(dt)

  camera:track(playerPosition + playerLinearVelocity / 2)
end

function mod.pause()
  mod.isPaused = not mod.isPaused
end

function mod.draw()
  love.graphics.setCanvas(canvas)
  love.graphics.clear(0, 0, 0, 0)
  love.graphics.setBlendMode("alpha")

  love.graphics.applyTransform(camera:transform())



  currentMap:draw()

  -- só para fins de debugar o objeto físico referente ao mapa atual
  -- track:draw()

  table.sort(cars, function(a, b)
    return Vector(a:getPosition()).y < Vector(b:getPosition()).y
  end)


  for i=1,#ices do
    ices[i]:draw()
  end

  for i=1,#cars do
    cars[i]:draw()
  end

  for i=1,#currentMap.objects do
    obstacles[i]:draw()
  end

  for i=1,#cars do
    cars[i]:draw()
  end

  for _, controller in ipairs(controllers) do
    controller:draw()
  end

  if not mod.isPaused then
    playerController:draw()
  end

  -- Daqui pra baixo é UI --------------------------
  love.graphics.reset()
  love.graphics.setCanvas(canvas)
  love.graphics.setFont(font)

  -- só pra testar
  local playerProgress = currentMap.track:computeProgress(Vector(playerCar:getPosition()))
  love.graphics.print(string.format("Progress %.0f", (playerProgress or 0) * 100) .. "%", 10, 10)

  playerController:drawBar()

  round:draw()

  local w, h = love.window.getMode()

  if countdown < 5 then
    local sprite = math.floor(countdown)
    local transform = love.math.newTransform(w / 2 - 40, h / 2 - 40, 0, 4, 4)
    local quad = love.graphics.newQuad(sprite * 25, 0, 25, 25, countdownTexture)
    love.graphics.setColor(1,1,1,math.min(4 - countdown, 1))
    love.graphics.draw(countdownTexture, quad, transform)
    love.graphics.setColor(1,1,1,1)
  end

  love.graphics.print("Scoreboard:", w - 150, 10)
  for i, car in ipairs(round:getScoreboard()) do
    local color = car.color
    love.graphics.setColor(color)
    love.graphics.print(tostring(i) .. ". " .. car.name, w - 150, 10 + 15 * i)
  end

  love.graphics.setCanvas()
  love.graphics.setColor(1,1,1,1)

  if mod.isPaused then
    drawShader(canvas)
    -- love.graphics.setColor(0,0,0,1)
    -- love.graphics.print("jogo pausado", love.graphics.getWidth()/2-30, love.graphics.getHeight()/2)
    -- love.graphics.setColor(1,1,1,1)
    local w, h = love.graphics.getDimensions()
    local iw, ih = pausedLogo:getDimensions()
    love.graphics.draw(pausedLogo, (w - iw)/2, (h - ih)/2-ih)
    --love.graphics.rectangle("fill", w/2 - 25, h/2, 50, 50)
    MenuButton:draw()
    UnpauseButton:draw()
    ReplayButton:draw()
  elseif gameEnded then
    drawShader(canvas)
    local w, h = love.graphics.getDimensions()
    local iw, ih = pausedLogo:getDimensions()
    love.graphics.print(endingString, (w - 500)/2, (h - 2*ih)/2-ih)
    love.graphics.print(winner, (w - iw)/2, (h - ih)/2-ih)
    MenuButton:draw()
    ReplayButton:draw()
  else
    love.graphics.setBlendMode("alpha", "premultiplied")
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(canvas, 0,0)
  end
end



function love.keypressed(key)
  if key == "p" or key == "escape" then
    mod.isPaused = not mod.isPaused
  end
end

return mod
