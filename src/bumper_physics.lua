local mod = {}
mod.type = "obstacle"
local correctionFactor = {1, 0.9}


function mod:new(world, object, restitutionValue, mass)
  restitutionValue = restitutionValue or 0.7
  mass = mass or 30

  local o = {}
  setmetatable(o, self)
  self.__index = self

  o.originalObject = object
  o.x, o.y = object.x, object.y
  o.texture = object.texture
  local w, h = object.texture:getDimensions()

  o.body = love.physics.newBody(world, o.x-2, (o.y-2)/0.7, "kinematic")
  o.body:setMass(mass)
  --o.shape = love.physics.newRectangleShape(w*correctionFactor[1], h*correctionFactor[2])
  o.shape = love.physics.newCircleShape(w/2)
  o.fixture = love.physics.newFixture(o.body, o.shape)
  o.fixture:setRestitution(restitutionValue)

  o.draw = object.draw

  return o
end

return mod
