-- DIAGRAMA: os números representam o progresso na pista
--  
--        C _____________________ E
--         /\                   |
--        /   \ H ______________| I (fim)
--       /     /\.5    .75     1|
--      /     /   \ ____________|
--     /     /     / D           F
--    /     /.25  /
-- A /_    /     /
--     --_/0    /
--      G  --__/
--  (início)   B

local Vector = require "vector.vector"

local Track = {}


local function computeSections(path, width)
  -- Transforma o caminho em vetores pra facilitar
  local vertices = {}
  for i=1, #path, 2 do
    local v = Vector(path[i], path[i+1])
    table.insert(vertices, v)
  end

  -- Segmentos que seguem a normal dos vértices da pista e formam os trapézios
  -- (seg. AB, CD, EF), alternando entre os pontos à esquerda (vert. A) e à
  -- direita (vert. B)
  local normalSegments = {}

  -- Adiciona os dois extremos de um segmento criado a partir de um ponto e um
  -- vetor direção (a direção da pista naquele ponto, perpendicular ao segmento)
  local addSegment = function(point, dir)
    local rotDir = dir:norm():rotate(math.pi / 2)
    table.insert(normalSegments, point - rotDir * width)
    table.insert(normalSegments, point + rotDir * width)
  end

  -- O primeiro segmento é perpendicular ao primeiro ponto da pista (seg. AB)
  addSegment(vertices[1], vertices[2] - vertices[1])

  -- Percorre cada segmento ligando três vértices (vert. G,H,I)
  for it=1, #vertices - 2 do
    local g, h, i = vertices[it], vertices[it+1], vertices[it+2]
    -- 'i-g' representa a direção média entre GH e HI
    addSegment(h, i - g)
  end

  -- Mesmo esquema do primeiro segmento, mas com o último (seg. EF)
  addSegment(vertices[#vertices], vertices[#vertices] - vertices[#vertices - 1])

  -- Com os segmentos já calculados, vamos construir as seções (trapézios):
  local sections = {}

  for i=1, #normalSegments - 2, 2 do
    local shape = love.physics.newPolygonShape(
      normalSegments[i].x,   normalSegments[i].y,
      normalSegments[i+1].x, normalSegments[i+1].y,
      normalSegments[i+3].x, normalSegments[i+3].y,
      normalSegments[i+2].x, normalSegments[i+2].y
    )
    table.insert(sections, shape)
    -- local g, h = -- TODO
    -- table.insert(sections, {
    --   shape = shape,
    --   -- TODO
    --   -- calcular os dois pontos (G e H) e a direção (normalizada) entre eles,
    --   -- além do dot prod. de G e de H com essa "reta" que passa na origem
    --   projectionLine = (h - g):norm(),
    --   projectionBoundaries = {projeção(g, line), projeção(h, line) }
    -- }
  end

  return sections
end


function Track:new(o)
  o = o or {}

  o.path = o.path or {}
  o.width = o.width or 10
  -- As seções são os trapézios que formam o espaço jogável da pista
  -- (trap. ABDC, CDFE)
  if #o.path >= 4 then
    o.sections = computeSections(o.path, o.width)
  else
    o.sections = {}
  end

  setmetatable(o, self)
  self.__index = self
  return o
end


-- Retorna um float em [0, 1], onde
--   a. '0' significa que o ponto está no extremo início da pista e
--   b. '1' significa que o ponto está no extremo final da pista
function Track:computeProgress(point)
  for _, section in ipairs(self.sections) do
    -- Verifica se o ponto está contido na seção
    local isInside = section:testPoint(0, 0, 0, point:unpack())

    if isInside then
      -- Se sim, projeta o ponto na pista em si (a reta que atravessa o
      -- trapézio) e calcula o progresso dentro daquela zona
      --
      -- TODO
      break
    end
  end
end


function Track:draw()
  for _, section in ipairs(self.sections) do
    love.graphics.polygon("line", section:getPoints())
    -- love.graphics.polygon
  end
end


return Track
