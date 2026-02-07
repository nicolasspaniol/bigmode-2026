local Bumper = require "src.bumper"
local Map = require "src.map"
local Track = require "src.track"

return Map:new{
  texture = love.graphics.newImage("assets/map_ice.png"),
  overlayTexture = love.graphics.newCanvas(1,1),
  clearColor = "#8b97b6",
  objects = {
    Bumper:new{x=1020, y=136},
    Bumper:new{x=1092, y=144},
    Bumper:new{x=630, y=494},
    --OBJECTS--
  },
  collision = {
    -- 609,98,
    -- 900, 100,

    -- 1020,105,
    -- 1114,124,
    -- 1108,163,
    -- 1060,198,
    -- 986,236,
    --644,93,


    770,42,
    908,30,
    896,60,
    768,49,
    --COLLISION--
  },
  track = Track:new{
    width = 70,
    path = {
      650,110,
      900, 110,
      958,125,
      1092,144,
      923,255,
      1143,346,
      1182,415,
      1157,464,
      1085,465,
      1008,394,
      967,345,
      901,361,
      893,396,
      972,458,
      998,503,
      984,546,
      876,550,
      784,518,
      820,429,
      734,407,
      658,451,
      629,503,
      575,682,
      531,755,
      450,841,
      306,862,
      168,814,
      90,719,
      116,613,
      272,499,
      562,336,
      604,273,
      576,243,
      454,222,
      232,222,
      126,198,
      140,149,
      338,113,
      650,110,
      --TRACK--
    }
  }
}


