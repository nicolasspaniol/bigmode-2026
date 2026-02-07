local Bumper = require "src.bumper"
local Map = require "src.map"
local Track = require "src.track"

return Map:new{
  texture = love.graphics.newImage("assets/map_ice.png"),
  overlayTexture = love.graphics.newCanvas(1,1),
  clearColor = "#8b97b6",
  objects = {
    --OBJECTS--
  },
  collision = {
    225,72,
    848,71,
    893,94,
    --COLLISION--
  },
  track = Track:new{
    width = 70,
    path = {
      214,102,
      809,98,
      874,142,
      878,258,
      820,295,
      817,397,
      879,434,
      876,564,
      --TRACK--
    }
  }
}


