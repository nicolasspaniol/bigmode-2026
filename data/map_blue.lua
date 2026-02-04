local Map = require "src.map"

return Map:new{
  texture = love.graphics.newImage("assets/map_blue.png"),
  overlayTexture = love.graphics.newImage("assets/map_blue_overlay.png"),
  clearColor = "#222034",
  collision = {
    226,133,802,133,818,143,831,154,832,244,826,256,790,275,780,293,781,399,789,417,823,434,832,450,832,555,917,555,919,426,910,409,873,389,866,377,867,318,874,302,910,284,918,268,919,119,893,94,849,72,227,70
  },
  objects = {
  },
}

