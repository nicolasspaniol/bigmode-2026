local Map = require "map"

local xScale = 2
local yScale = (1/.7) * xScale
local currentMap
local mapWidth, mapHeight
local objectTypes = {
  { name="collision", type="line", fill="blue" },
  { name="oil", type="point", fill="red" }
}
local currentObjectType = objectTypes[1]

function love.load(args)
  love.graphics.setDefaultFilter("nearest", "nearest")

  local mapPath = args[1]
  currentMap = Map.load(mapPath)

  mapWidth, mapHeight = currentMap.texture:getDimensions()
  love.window.setMode(mapWidth * xScale, mapHeight * yScale)
end

function love.draw()
  love.graphics.scale(xScale, yScale)
  currentMap:draw()

  for _, obj in ipairs(map.objects) do
    love.graphics.circle("line", obj.x, obj.y, 5)
  end
end

function love.mousepressed(x, y, btn)
  x = x / xScale
  y = y / yScale

  -- Botao esquerdo
  if btn == 1 then
    table.insert(placedObjects, { type=currentObject, x=x, y=y })
  end
end
