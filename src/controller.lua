local Controller = {}

function Controller:new(o)
  o = o or {}
  setmetatable(o, self)
  self.__index = self
  return o
end

function Controller:setCar(car)
  self.car = car
end

function Controller:setActiveState(isActive)
  self.active = isActive
end

function Controller:getCar()
  return self.car
end

function Controller:update(dt) end

function Controller:draw() end

return Controller
