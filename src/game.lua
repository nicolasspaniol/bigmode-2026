local vector = require "vector.vector"

local racingScreen = require "src.racing_screen"

local currentScreen = racingScreen

-- local function aim_force()
--   aim_force = love.mouse.isDown(1) or love.keyboard.isDown(",")

--   if aim_force then
--     local mx, my = love.mouse.getPosition()
--     ax, ay = mx - cx, my - cy
--     local ang = math.atan2(ay, ax)
--     local len = math.log(math.sqrt(ax^2 + ay^2) + 1)
--     ax, ay = math.cos(ang) * len, math.sin(ang) * len

--     return ax, ay
--   else
--     -- love.mouse.setPosition(cx, cy)
--   end
-- end

function love.load()
  love.graphics.setDefaultFilter("nearest", "nearest")
  currentScreen.load()
end

function love.update(dt)
  currentScreen.update(dt)

  -- local fx, fy = aim_force()

  -- px = px + psx
  -- py = py + psy
end

function love.draw()
  currentScreen.draw()

    -- Desenha a mira
  -- if aim_force then
  --   love.graphics.line(px, py, px + ax * line_length, py + ay * line_length)
  -- end

  -- Jogador
  -- love.graphics.circle("line", px, py, 5)
end

-- local function move_player()
--   local l = math.sqrt(ax^2 + ay^2)
--   psx = psx + ax / l
--   psy = psy + ay / l
-- end

-- function love.mousereleased(_, _, btn)
--   if btn == 1 then move_player() end
-- end

-- function love.keyreleased(key)
--   if key == "," then move_player() end
-- end
