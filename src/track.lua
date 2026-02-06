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


-- Dado um triângulo formado pelos vetores a, b e c, retorna uma função que
-- calcula as coordenadas baricêntricas de um ponto nesse triângulo (evitando
-- repetir operações comuns a todos os pontos)
local function barycentricFunction(a, b, c)
    local v0 = b-a
    local v1 = c-a

    local d00 = v0:magSq()
    local d01 = v0:dot(v1)
    local d11 = v1:magSq()

    local denom = d00 * d11 - d01 * d01

    -- Triângulo não pode ter área nula
    assert(math.abs(denom) > 1e-12)

    return function(p)
        local v2 = p-a
        local d20 = v0:dot(v2)
        local d21 = v1:dot(v2)

        local v = (d11 * d20 - d01 * d21) / denom
        local w = (d00 * d21 - d01 * d20) / denom
        local u = 1 - v - w

        return u, v, w
    end
end


local function computeSections(path, width)
  -- Transforma o caminho em vetores pra facilitar
  local vertices = {}
  for i=1, #path, 2 do
    local v = Vector(path[i], path[i+1])
    table.insert(vertices, v)
  end

  -- Segmentos que seguem a normal dos vértices da pista (seg. AB, CD, EF) e
  -- formam os triângulos, alternando entre os pontos à esquerda (vert. A) e à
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
    addSegment(h, (h - g):norm() + (i - h):norm())
  end

  -- Mesmo esquema do primeiro segmento, mas com o último (seg. EF)
  addSegment(vertices[#vertices], vertices[#vertices] - vertices[#vertices - 1])

  -- Com os segmentos já calculados, vamos construir as seções (triângulos):
  local sections = {}

  local totalLen = 0
  for i=1, #normalSegments - 2, 2 do
    local g = (normalSegments[i] + normalSegments[i+1]) / 2
    local h = (normalSegments[i+2] + normalSegments[i+3]) / 2

    local currentTotalLen = totalLen
    local len = (g - h):getmag()

    local pointsUpper = { normalSegments[i], normalSegments[i+1], normalSegments[i+3] }
    local pointsLower = { normalSegments[i], normalSegments[i+3], normalSegments[i+2] }

    local barycentricUpper = barycentricFunction(unpack(pointsUpper))
    local barycentricLower = barycentricFunction(unpack(pointsLower))

    table.insert(sections, {
      points = pointsUpper,
      barycentric = barycentricUpper,
      progress = function(u, v, w) -- Viva o garbage collector
        return (currentTotalLen + w * len) / totalLen
      end,
      direction = (h - g):norm()
    })
    table.insert(sections, {
      points = pointsLower,
      barycentric = barycentricLower,
      progress = function(u, v, w)
        return (currentTotalLen + (v + w) * len) / totalLen
      end,
      direction = (h - g):norm()
    })

    totalLen = totalLen + len
  end

  return sections
end


-- Calcula, a partir das coordenadas baricêntricas de um ponto sobre um
-- triângulo, se o ponto está contido no triângulo
local function isInsideTriangle(u, v, w)
  return u >= 0 and v >= 0 and w >= 0
end


function Track:new(o)
  o = o or {}

  o.path = o.path or {}
  o.width = o.width or 10
  -- As seções são os triângulos que formam o espaço jogável da pista
  -- (tri. ACB, BCD)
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
    local u, v, w = section.barycentric(point)
    if isInsideTriangle(u, v, w) then
      return section.progress(u, v, w)
    end
  end
end


function Track:computeDirection(point)
  for _, section in ipairs(self.sections) do
    local u, v, w = section.barycentric(point)
    if isInsideTriangle(u, v, w) then
      return section.direction
    end
  end
end


function Track:draw()
  local trackLine = {}

  for _, section in ipairs(self.sections) do
    love.graphics.polygon(
      "line",
      section.points[1].x, section.points[1].y,
      section.points[2].x, section.points[2].y,
      section.points[3].x, section.points[3].y
    )
    local mid = (section.points[1] + section.points[2]) / 2
    table.insert(trackLine, mid.x)
    table.insert(trackLine, mid.y)
  end

  if #self.sections > 0 then
    local lastSection = self.sections[#self.sections]
    local lastMid = (lastSection.points[3] + lastSection.points[2]) / 2
    table.insert(trackLine, lastMid.x)
    table.insert(trackLine, lastMid.y)

    love.graphics.setColor(1,.5,.5)
    love.graphics.line(unpack(trackLine))
    love.graphics.setColor(1,1,1)
  end
end


return Track
