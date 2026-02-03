local mod = {}
mod.type = "obstacle"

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

  o.body = love.physics.newBody(world, o.x, o.y/0.7, "kinematic")
  o.body:setMass(mass)
  o.shape = love.physics.newRectangleShape(w, h)
  o.fixture = love.physics.newFixture(o.body, o.shape)
  o.fixture:setRestitution(restitutionValue)

  o.draw = object.draw

  return o
end

return mod
