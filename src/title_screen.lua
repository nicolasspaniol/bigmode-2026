local mod = {}

local PlayButton = {}
PlayButton.x, PlayButton.y = 100, 100
PlayButton.w, PlayButton.h = 50, 50
PlayButton.action = function()
  return "race"
end

function PlayButton:draw()
  love.graphics.setColor(1,1,1,1)
  love.graphics.rectangle("fill",self.x,self.y,self.w,self.h)
  love.graphics.setColor(0,0,0,1)
end

function PlayButton:update()
  if love.mouse.isDown(1) then
    local cx, cy = love.mouse:getPosition()
    if self.x > cx or self.x + self.w < cx or self.y > cy or self.y + self.h < cy then return end
    return self.action()
  end
end

function mod.load(changeScreen)
  changeScreen = changeScreen
end

function mod.update()
  return PlayButton:update()
end

function mod.draw()
  PlayButton:draw()
end

return mod
