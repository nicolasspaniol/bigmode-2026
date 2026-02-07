local Button = {}

function Button:new(x, y, w, h, action, imagePath)
  local o = {}
  setmetatable(o, self)
  self.__index = self
  o.x, o.y = x, y
  o.w, o.h = w, h
  o.action = action
  if imagePath then
    o.image = love.graphics.newImage(imagePathb)
  end
  return o
end

function Button:draw()
  love.graphics.setColor(1,1,1,1)
  if not self.image then
    love.graphics.rectangle("fill",self.x,self.y,self.w, self.h)
  else
    love.graphics.draw(self.image, self.x, self.y)
  end
  --love.graphics.setColor(0,0,0,1)
end

function Button:update()
  if love.mouse.isDown(1) then
    local cx, cy = love.mouse:getPosition()
    if self.x > cx or self.x + self.w < cx or self.y > cy or self.y + self.h < cy then return end
    return self.action()
  end
end

return Button
