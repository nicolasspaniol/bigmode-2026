local Vector = require "vector.vector"
local Map = require "src.map"
local Car = require "src.car"
local mapaTeste = require "data.mapa_teste"

-- Variáveis locais

local mod = {}

local camera = {
  pos = Vector(410, 450),
  zoom = 1
}
local currentMap

--local nx, ny, cx, cy = 0, 0, 0, 0
local cars = {}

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

  object.draw = function (self)
    --love.graphics.line(scaledPoints)
    love.graphics.line(self.points)
  end

  return object
end

function beginContact(firstFixture, secondFixture, collision) end

-- funcoes copiadas diretamente da minha biblioteca de graficos 3d
-- altas chances de ter algum problema
-- úteis para testar algumas coisas doidas com colisões
-- infelizmente o modulo Vector nao conta com elas
function angle(firstVector, secondVector)
  --local firstLen, secondLen = len(firstVector), len(secondVector)
  local firstLen, secondLen = firstVector:getmag(), secondVector:getmag()
  local cos = firstVector.dot(firstVector, secondVector) / (firstLen*secondLen)
  return math.acos(cos)
end

function project(targetVector, planeNormal)
  -- x y z ...
  --local targetLen =
  local projectedFactor = targetVector.dot(targetVector, planeNormal) / planeNormal.dot(planeNormal, planeNormal)
  local projection =  projectedFactor * planeNormal

  return projection
end

function reflect(targetVector, planeNormal)
  local projection = project(targetVector, planeNormal)
  local residualVector = projection - targetVector
  return projection + residualVector
end


function endContact(firstFixture, secondFixture, collision)
  -- testando o que acontece quando jogo toda a velocidade dos corpos em colisão
  -- em um único corpo (no sentido oposto da normal da colisão)
  -- local vx, vy = cars[1].body:getLinearVelocity()
  -- local ifs = firstFixture == cars[1].fixture or firstFixture == cars[2].fixture
  -- local ofs = secondFixture == cars[1].fixture or secondFixture == cars[2].fixture
  -- if (ifs) and (ofs) then
  --   cars[1].body:setLinearVelocity(0, 0)
  --   cars[2].body:applyLinearImpulse(-vx, -vy)
  -- end
end

function preSolve(firstFixture, secondFixture, collision) end

function postSolve(firstFixture, secondFixture, collision, normalImpulse, tangentImpulse)
end

local world = love.physics.newWorld(0, 0, true)
world:setCallbacks(beginContact, endContact, preSolve, postSolve)

local track, cars, line = {}, {}, {}

-- Métodos

function mod.load()
  currentMap = require "data.mapa_teste"

  track = pointsToBody(world, mapaTeste.collision)
  cars[1] = Car:new(world, 100, 100, 10, 1, nil, 0.7)
  cars[2] = Car:new(world, 200, 100, 10, 1, nil, 0.7)
  line = {
    body = love.physics.newBody(world, 100/0.7, 100/0.7),
    shape = love.physics.newEdgeShape(0,0,50/0.7,50/0.7),
  }
  line.fixture = love.physics.newFixture(line.body, line.shape)

end

function mod.update(dt)
  world:update(dt)
  --Car[1]:applyForce(0,0)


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
    cars[2]:applyForce(-100,0)
  end
  if love.keyboard.isDown("right") then
    cars[2]:applyForce(100,0)
  end
  if love.keyboard.isDown("down") then
    cars[2]:applyForce(0,100)
  end
  if love.keyboard.isDown("up") then
    cars[2]:applyForce(0,-100)
  end
end

function mod.draw()
  local w, h = love.window.getMode()

  love.graphics.translate(w/2, h/2)
  love.graphics.scale(camera.zoom)
  love.graphics.translate(-camera.pos.x, -camera.pos.y)

  currentMap:draw()

  -- só para fins de debugar o objeto físico referente ao mapa atual
  track:draw()

  for i=1,2 do
    cars[i]:draw()
  end

  -- exemplo de como desenhar (espero eu) qualquer poligono, mas feito com uma linha
  local points = {line.body:getWorldPoints(line.shape:getPoints())}
  --for i=1,#points do points[i] = i % 2 == 0  and points[i] or points[i] end
  love.graphics.line(unpack(points))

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

return mod
