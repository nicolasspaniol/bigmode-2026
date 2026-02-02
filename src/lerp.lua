Lerp = {}


function Lerp:new(o)
  o = o or {
    default = 0,
    speed = 1,
    f = Lerp.linear
  }

  o.start = o.default
  o.target = o.default
  o.t = 0

  setmetatable(o, self)
  self.__index = self
  return o
end


function Lerp:update(dt)
  self.t = math.min(1, self.t + dt * self.speed)
  return self()
end


function Lerp:goto(target)
  if target ~= self.target then
    self.start = self()
    self.t = 0
    self.target = target
  end
end


function Lerp.__call(self)
  return self.f(self.t) * (self.target - self.start) + self.start
end


function Lerp.easeOut(x)
  return 1 - (1 - x) * (1 - x)
end


function Lerp.linear(x)
  return x
end


return Lerp
