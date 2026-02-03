local Vector = require "vector.vector"
local Car = require "src.car"
local Camera = require "src.camera"

-- Variáveis locais

local mod = {}

local currentMap

--local nx, ny, cx, cy = 0, 0, 0, 0
local cars = {}

local camera = Camera:new{zoom=.7}

-- indices impares: ponto onde o vetor comeca, world coordinates
-- indices pares: o vetor em si
local vectorsToDraw = {}
local vectorColors = {}

-- function that turns a series of vertices into a physical body
-- table in {x1,y1,x2,y2,...} format
function pointsToBody(world, pointsTable, ox, oy)
  local unscaledPoints = {}
  for i=1,#pointsTable do
    unscaledPoints[i] = i % 2 == 0 and pointsTable[i]/0.7 or pointsTable[i]
  end
  local object = {
    points = pointsTable,
    unscaledPoints = unscaledPoints,
    body = love.physics.newBody( world, ox, oy, "static" ),
    shape = love.physics.newChainShape(true, unscaledPoints)
  }
  object.fixture = love.physics.newFixture(object.body, object.shape)

  object.draw = function(self)
    love.graphics.line(self.points)
    for i=1,#self.points,2 do
      love.graphics.circle("line", self.points[i], self.points[i+1], 5, 20)
    end
  end

  return object
end

function beginContact(firstFixture, secondFixture, collision)
  local firstBody = firstFixture:getShape()
  local tbl = {collision:getPositions()}
  for i=1,#tbl do
    tbl[i] = i % 2 == 0 and tbl[i]*0.7 or tbl[i]
  end
  print(unpack(tbl))
end

function endContact(firstFixture, secondFixture, collision) end

function preSolve(firstFixture, secondFixture, collision) end

function postSolve(firstFixture, secondFixture, collision, normalImpulse, tangentImpulse)
end

local world = love.physics.newWorld(0, 0, true)
world:setCallbacks(beginContact, endContact, preSolve, postSolve)

local track, cars, line = {}, {}, {}

-- Métodos

function mod.load()
  -- O 'require' precisa ser aqui pra textura n ficar borrada
  currentMap = require "data.map_blue"
  love.mouse.setVisible(false)

  camera:load()

  track = pointsToBody(world, currentMap.collision)
  cars[1] = Car:new(world, 300, 100, 10, 1, nil, 0.4)
  cars[2] = Car:new(world, 400, 100, 10, 1, nil, 0.4)
end

function mod.update(dt)
  world:update(dt)
  camera:update(dt)

  if love.keyboard.isDown("a") then
    cars[2]:applyForce(-100,0)
  end
  if love.keyboard.isDown("d") then
    cars[2]:applyForce(100,0)
  end
  if love.keyboard.isDown("s") then
    cars[2]:applyForce(0,100)
  end
  if love.keyboard.isDown("w") then
    cars[2]:applyForce(0,-100)
  end

  camera:track(
    Vector(cars[2]:getPosition()),
    Vector(cars[2]:getLinearVelocity())
  )
end

local function aim()
  aim_force = love.mouse.isDown(1) or love.keyboard.isDown(",")
  local cx, cy = love.graphics.getDimensions()
  cx, cy = cx/2, cy/2
  if aim_force then
    local mx, my = love.mouse.getPosition()
    ax, ay = mx - cx, my - cy
    local ang = math.atan2(ay, ax)
    local len = math.log(math.sqrt(ax^2 + ay^2) + 1)
    print(len)

    ax, ay = math.cos(ang) * len, math.sin(ang) * len

    return ax, ay
  else

    love.mouse.setPosition(cx, cy)
    return 0, 0
  end
end


function mod.draw()
  camera:applyTransforms()

  currentMap:draw()

  -- só para fins de debugar o objeto físico referente ao mapa atual
  track:draw()

  for i=1,2 do
    cars[i]:draw()
  end

  -- desenhar a flecha
  local px, py = cars[2].body:getX(), cars[2].body:getY()*0.7
  ax, ay = aim()
  if ax ~= 0 or ay ~= 0 then
    love.graphics.line(px, py, px + -10*ax, py + -10*ay)
  end

  -- desenha os vetores guardados em vectorsToDraw
  -- atencao para a maneira como sao armazenados
  for i=1,#vectorsToDraw,2 do
    if #vectorColors < (i+1)/2 then
      vectorColors[(i+1)/2] = {math.random(), math.random(), math.random(), 1}
    end
    love.graphics.setColor(unpack(vectorColors[(i+1)/2]))
    vectorsToDraw[i + 1]:setmag(40)
    local cx, cy = vectorsToDraw[i]:unpack()
    local x, y = vectorsToDraw[i+1]:unpack()
    love.graphics.line(cx, cy*0.7, cx + x, (cy + y)*0.7)
    love.graphics.setColor(1,1,1,1)
    love.graphics.print( tostring((i+1)/2), cx + x, (cy + y)*0.7)

  end
end


local function move_player()
  local l = 10000/math.sqrt(ax^2 + ay^2)
  if l > 1e5 then return end
  print(ax, ay)
  cars[2].body:applyForce(-ax*l, -ay*l)
end

function love.mousereleased(_, _, btn)
  if btn == 1 then move_player() end
end

function love.keyreleased(key)
  if key == "," then move_player() end
end


return mod
