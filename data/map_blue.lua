local Bumper = require "src.bumper"
local Map = require "src.map"
local Track = require "src.track"

return Map:new{
  texture = love.graphics.newImage("assets/map_blue.png"),
  overlayTexture = love.graphics.newImage("assets/map_blue_overlay.png"),
  clearColor = "#222034",
  objects = {
    Bumper:new{x=876, y=230},
    Bumper:new{x=873, y=149},
    Bumper:new{x=584, y=108},
    Bumper:new{x=693, y=94},
    --OBJECTS--
  },
  collision = {
    225,72,
    848,71,
    893,94,
    918,119,
    918,269,
    911,283,
    874,302,
    866,318,
    865,375,
    873,391,
    909,408,
    918,425,
    918,555,
    831,555,
    831,449,
    823,434,
    786,417,
    781,402,
    779,294,
    788,275,
    823,258,
    831,245,
    832,154,
    820,143,
    800,131,
    226,131,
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

