local cx, cy
local psx, psy = 0, 0
local ax, ay = 0, 0
local px, py = 400, 100
local aiming = false
local speed = 150
local line_length = 10

local projectiles = {}
local proj_speed = 10
local proj_size = 20

function love.load()
    cx, cy = love.window.getMode()
    cx, cy = cx / 2, cy / 2

    love.mouse.setVisible(false)
end

function love.update(dt)
    aiming = love.mouse.isDown(1) or love.keyboard.isDown(",")

    -- Aiming
    if aiming then
        local mx, my = love.mouse.getPosition()
        ax, ay = mx - cx, my - cy
        local ang = math.atan2(ay, ax)
        local len = math.log(math.sqrt(ax^2 + ay^2) + 1)
        ax, ay = math.cos(ang) * len, math.sin(ang) * len
    else
        love.mouse.setPosition(cx, cy)
    end

    -- Movement
    if love.keyboard.isDown("a") then
        px = px - dt * speed
    end
    if love.keyboard.isDown("d") then
        px = px + dt * speed
    end
    if love.keyboard.isDown("w") then
        py = py - dt * speed
    end
    if love.keyboard.isDown("s") then
        py = py + dt * speed
    end

    -- Projectile movement
    for _, pr in ipairs(projectiles) do
        pr.x = pr.x + pr.dx * proj_speed
        pr.y = pr.y + pr.dy * proj_speed
    end

    px = px + psx
    py = py + psy
end

function love.draw()
    -- Aiming
    if aiming then
        love.graphics.line(px, py, px + ax * line_length, py + ay * line_length)
    end

    -- Projectiles
    for _, pr in ipairs(projectiles) do
        love.graphics.line(pr.x, pr.y, pr.x + pr.dx * proj_size, pr.y + pr.dy * proj_size)
    end

    -- Player
    love.graphics.circle("line", px, py, 5)

    -- Obstacle
    love.graphics.circle("line", 100, 100, 20)
    love.graphics.circle("line", 300 + math.cos(love.timer.getTime()) * 100, 400 + math.sin(love.timer.getTime()) * 100, 20)
end

local function spawn_arrow()
    local l = math.sqrt(ax^2 + ay^2)
    -- table.insert(projectiles, {
    --     x = px, y = py,
    --     dx = ax / l, dy = ay / l
    -- })
    psx = psx + ax / l
    psy = psy + ay / l
end

function love.mousereleased(_, _, btn)
    if btn == 1 then spawn_arrow() end
end

function love.keyreleased(key)
    if key == "," then spawn_arrow() end
end
