local vector = require("vectorlua.vector")

local camera = {
    pos = vector(0, 0),
    zoom = 1
}

local cx, cy
local psx, psy = 0, 0
local ax, ay = 0, 0
local px, py = 400, 100
local aim_force = false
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

function aim_force()
    aim_force = love.mouse.isDown(1) or love.keyboard.isDown(",")

    if aim_force then
        local mx, my = love.mouse.getPosition()
        ax, ay = mx - cx, my - cy
        local ang = math.atan2(ay, ax)
        local len = math.log(math.sqrt(ax^2 + ay^2) + 1)
        ax, ay = math.cos(ang) * len, math.sin(ang) * len

        return ax, ay
    else
        love.mouse.setPosition(cx, cy)
    end
end

function love.update(dt)
    local fx, fy = aim_force()

    px = px + psx
    py = py + psy
end

function love.draw()
    -- Desenha a mira
    if aim_force then
        love.graphics.line(px, py, px + ax * line_length, py + ay * line_length)
    end

    -- Jogador
    love.graphics.circle("line", px, py, 5)

    -- Atualiza a câmera
    love.graphics.translate(unpack(camera.pos))
    love.graphics.scale(camera.zoom)
end

local function move_player()
    local l = math.sqrt(ax^2 + ay^2)
    psx = psx + ax / l
    psy = psy + ay / l
end

function love.mousereleased(_, _, btn)
    if btn == 1 then move_player() end
end

function love.keyreleased(key)
    if key == "," then move_player() end
end
