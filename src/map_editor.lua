local Vector = require "vector.vector"

local mapPath
local map
local mapName
local mapSize
local scale = Vector(1, 1/.7)

local t = 0

local currentTool
local currentToolName = ""


-- Substitui um marcador no arquivo do mapa por um trecho de código + esse mesmo
-- marcador
local function replace(section, replacement)
  local f = assert(io.open(mapPath, "r"))
  local content = f:read("*a")
  f:close()

  local marker = "--" .. section .. "--"

  local new_content, n = content:gsub(
    "(" .. marker .. ")",
    replacement .. "%1"
  )

  if n == 0 then
    error("marker not found: " .. marker)
  end

  f = assert(io.open(mapPath, "w"))
  f:write(new_content)
  f:close()
end


local tools = {
  function()
    currentToolName = "COLLISION"
    return function(x, y)
      replace("COLLISION", x..","..y..",".."\n    ")
    end
  end,
  function()
    currentToolName = "COLLISION 2"
    return function(x, y)
      replace("COLLISION2", x..","..y..",".."\n    ")
    end
  end,
  function()
    currentToolName = "TRACK"
    return function(x, y)
      replace("TRACK", x..","..y..",".."\n      ")
    end
  end,
  function()
    currentToolName = "BUMPER"
    return function(x, y)
      replace("OBJECTS", "Bumper:new{x="..x..", y="..y.."},".."\n    ")
    end
  end,
  function()
    currentToolName = "ICES"
    return function(x, y)
      replace("ICES", "Ice:new{x="..x..", y="..y.."},".."\n    ")
    end
  end
}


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

  map = require("data." .. mapName)
  mapPath = "data/" .. mapName .. ".lua"
  currentTool = tools[1]()

  mapSize = Vector(map.texture:getDimensions())
  local scaledMapSize = mapSize * scale
  love.window.setMode(scaledMapSize:unpack())
end


function love.update(dt)
  t = t + dt
  if t > .2 then
    t = t % .2
    package.loaded["data." .. mapName] = nil
    map = require("data." .. mapName)
  end
end


function love.draw()
  love.graphics.scale(scale:unpack())
  map:draw()
  map:drawCollision()
  map:drawTrack()

  love.graphics.reset()
  love.graphics.print(currentToolName, 10, 10)
end


function love.mousepressed(x, y, btn)
  x = math.floor(x / scale.x)
  y = math.floor(y / scale.y)

  if btn == 1 then
    currentTool(x, y)
  end
end


function love.keypressed(key)
  -- Troca a ferramenta
  if ("123456789"):find(key) and tonumber(key) <= #tools then
    local tool = tools[tonumber(key)]
    currentTool = tool()
  end
end
