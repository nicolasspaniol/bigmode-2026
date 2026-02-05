local Map = require "src.map"

return Map:new{
  texture = love.graphics.newImage("assets/map_blue.png"),
  overlayTexture = love.graphics.newImage("assets/map_blue_overlay.png"),
  clearColor = "#222034",
  collision = {
    --COLLISION--
  },
  objects = {
    --OBJECTS--
  },
}

