local Vector = require "vector.vector"
local Round = {}
local epsilon = 1e-2
local trackMilestones = {0.2, 0.4, 0.6, 0.8, 0.99, 0.01}
function Round:new(trackObject, endRoundCallback)
  local o = {}
  setmetatable(o, self)
  self.__index = self
  o.track = trackObject
  o.registeredCars = {}
  o.registeredLaps = {}
  o.registeredProgress = {}
  o.endRoundCallback = endRoundCallback
  o.reachedMarks = {} -- a table that tracks if the car is really going through all the track
  o.roundLaps = 3
  o.currentLap = 0
  o.carCallback = nil
  return o
end

-- registers a car in the round, for it to keep track of its progress and laps
function Round:registerCar(car)
  self.registeredCars[#self.registeredCars + 1] = car

  local progress = self.track:computeProgress(Vector(car:getPosition()))
  self.registeredProgress[#self.registeredProgress + 1] = 0
  self.registeredLaps[#self.registeredLaps + 1] = 0

  self.reachedMarks[#self.reachedMarks + 1] = {}
  for i=1, #trackMilestones do
    self.reachedMarks[#self.reachedMarks][i] = false
  end
  self.reachedMarks[#self.reachedMarks][0] = true -- important
end

-- gets the current lap of the race itself, that is, the max lap between all the cars
function Round:getCurrentLap()
  return self.currentLap
end

-- to get the current lap of one specific car in the race
-- (as we're using == operator to compare tables, this might not work properly)
function Round:getCarCurrentLap(car)
  local carIndex
  for i=1,#self.registeredCars do
    if self.registeredCars[i] == car then
      carIndex = i
    end
  end
  return self.registeredLaps[carIndex]
end

-- fixes the endGameCallback function to be called
-- just after a specific car reaches the last lap
function Round:fixCallbackInCar(car)
  local carIndex = 0
  for i=1,#self.registeredCars do
    if self.registeredCars[i] == car then
      carIndex = i
    end
  end
  self.carCallback = carIndex
end

-- gets a list of cars, sorted by the progress they made in the race, that is,
-- the closest a car is to finish all the laps, the sooner it appears in the table
function Round:getScoreboard()
  local scoreboard = {}
  local indexScoreboard = {}
  local sort = function(a,b)
    if self.registeredLaps[a] > self.registeredLaps[b] then
      return true
    elseif self.registeredLaps[a] == self.registeredLaps[b] then
      return self.registeredProgress[a] > self.registeredProgress[b]
    else
      return false
    end
  end

  for i=1,#self.registeredCars do
    indexScoreboard[i] = i
  end
  table.sort(indexScoreboard, sort)

  for i=1,#indexScoreboard do
    scoreboard[i] = self.registeredCars[indexScoreboard[i]]
  end

  return scoreboard
end

-- takes a car and update the table that registers how many of the track milestones it reached.
-- the milestones are like steps needed to be taken in order to increase the lap of the car
-- when it reaches the goal line
function Round:processMarks(i)
  local marks = self.reachedMarks[i]
  local progress = self.registeredProgress[i]
  for j=1,#marks do
    if marks[j-1] and math.abs(progress - trackMilestones[j]) <= epsilon then
      self.reachedMarks[i][j] = true
    end
  end
end

-- update the current lap of the car
function Round:updateCarLaps(i)
  local marks = self.reachedMarks[i]
  for j=1,#marks do
    if not marks[j] then
      return
    end
  end

  for j=1,#marks do
    marks[j] = false
  end
  self.registeredLaps[i] = self.registeredLaps[i] + 1
end

-- update the progress of the car and calls other update functions for it
function Round:updateProgress(i)
  local car, previousProgress = self.registeredCars[i], self.registeredProgress[i]
  local newProgress = self.track:computeProgress(Vector(car:getPosition()))

  self:processMarks(i)
  self:updateCarLaps(i)

  self.registeredProgress[i] = newProgress
end

-- updates the current lap the race is in, and handles
function Round:update(dt)
  for i=1,#self.registeredCars do
    self:updateProgress(i)
    if self.registeredLaps[i] > self.currentLap then
      self.currentLap = self.registeredLaps[i]
    end
  end
  if self.carCallback then
    if self.registeredLaps[self.carCallback] == self.roundLaps then
      self.endRoundCallback()
    end
  elseif not self.carCallback and self.currentLap == self.roundLaps then
    self.endRoundCallback()
  end
end

function Round:draw()
  love.graphics.print("Lap " .. (self.currentLap + 1) .. "/3", 10, 30)
end

return Round
