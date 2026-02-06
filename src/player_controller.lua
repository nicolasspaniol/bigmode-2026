local Controller = require "src.controller"


local PlayerController = Controller:new()

function PlayerController:new() end

function PlayerController:setCar() end

function PlayerController:getCar() end

function PlayerController:setActiveState() end

function PlayerController:update(dt) end

function PlayerController:draw() end


return PlayerController
