local Controller = {}

Controller.minimumForce = nil
Controller.maximumForce = nil

function Controller:new(o)
  o = o or {}
  setmetatable(o, self)
  self.__index = self
  o.minimumForce, o.maximumForce = 30, 1000
  return o
end

function Controller:setCar(car)
  self.car = car
end

function Controller:moveCar(direction, strengthPercentage)
  local strength = self.minimumForce + strengthPercentage*(self.maximumForce - self.minimumForce)
  direction = direction*strength
  self.car:applyForce(direction:unpack())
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
