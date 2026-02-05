local Vector = require "vector.vector"

local currentMap
local mapName
local mapSize
local scale = Vector(1, 1/.7)

local t = 0

local tools = {
  function()
    print("-- COLLISION")
    io.write("{")
    return function(x, y)
      io.write(x .. "," .. y .. ",")
      io.flush()
    end
  end,
  function()
    print("-- BUMPER")
    return function(x, y)
      print("Bumper:new{x=" .. x .. ", y=" .. y .. "},")
    end
  end
}
local currentTool

-- LOAD -----------------------------------------
function love.load(args)
  love.graphics.setDefaultFilter("nearest", "nearest")

  mapName = args[1]
  if mapName == nil then
    print("USAGE: love . <map-name> <scale=1>")
    love.event.quit(1)
    return
  end

  if args[2] then
    local s = tonumber(args[2])
    scale = Vector(s, s/.7)
  end

  currentMap = require("data." .. mapName)
  currentTool = tools[1]()

  mapSize = Vector(currentMap.texture:getDimensions())
  local scaledMapSize = mapSize * scale
  love.window.setMode(scaledMapSize.x, scaledMapSize.y)
end

-- UPDATE -----------------------------------------
function love.update(dt)
  t = t + dt
  if t > .1 then
    t = t % .1
    package.loaded["data." .. mapName] = nil
    currentMap = require("data." .. mapName)
  end
end

-- DRAW -----------------------------------------
function love.draw()
  love.graphics.scale(scale.x, scale.y)
  currentMap:draw()

  for _, obj in ipairs(currentMap.objects or {}) do
    obj:draw()
  end

  if #(currentMap.collision or {}) > 2 then
    love.graphics.line(currentMap.collision)
  end
end

-- MOUSEPRESSED -----------------------------------------
function love.mousepressed(x, y, btn)
  x = math.floor(x / scale.x)
  y = math.floor(y / scale.y)

  if btn == 1 then
    currentTool(x, y)
  end
end

-- KEYPRESSED -----------------------------------------
function love.keypressed(key)
  -- Troca a ferramenta
  if ("123456789"):find(key) and tonumber(key) <= #tools then
    local tool = tools[tonumber(key)]
    currentTool = tool()
  end
end
