--[[
    StickyWheels / Steering Angle Simulation - configuration
    This file stays readable after escrow. Edit freely, then restart the resource.
]]

Config = {}

------------------------------------------------------------------------
-- General
------------------------------------------------------------------------
Config.EnabledByDefault = true    -- players start with StickyWheels on
Config.Debug            = false   -- prints wheel/angle info every frame (never leave on in production)

-- Player commands. Set to false to disable a command.
Config.ToggleCommand = 'stickywheels' -- lets each player turn it on/off (remembered between sessions)
Config.DebugCommand  = 'stickydebug'  -- toggles Config.Debug for that player only

Config.StopSpeed = 0.5 -- m/s; below this a vehicle counts as standing still

------------------------------------------------------------------------
-- Steering lock (how far the wheels can turn)
------------------------------------------------------------------------
-- Final angle = (vehicle's own angle * Multiplier) + ExtraDegrees, capped at MaxDegrees.
-- Example: a car with 40 degrees, Multiplier 1.25, ExtraDegrees 0  -> 50 degrees.
Config.SteeringLock = {
    Enabled      = false, -- false = keep every vehicle's original steering angle
    Multiplier   = 1.0,   -- 1.0 = unchanged, 1.25 = 25% more, 0.8 = 20% less
    ExtraDegrees = 0.0,   -- degrees added on top (can be negative)
    MaxDegrees   = 70.0,  -- hard cap so cars don't fold their wheels into the body
}

------------------------------------------------------------------------
-- Wheel recovery (self-centering when you let go while rolling)
------------------------------------------------------------------------
Config.Recovery = {
    -- How much the wheels straighten out after you let go:
    -- 1.0 = fully straight, 0.5 = halfway back, 0.0 = they stay where you left them
    Amount = 1.0,

    -- How fast they straighten. The rate grows with speed, like a real steering axle:
    --   recovery per second = BaseSpeed + SpeedFactor * (vehicle speed in m/s)
    BaseSpeed   = 0.0, -- recovery even at a crawl (0 = none while stopped)
    SpeedFactor = 0.5, -- higher = snaps back faster at speed
}

-- Keep the wheels where you left them while sitting in a stopped vehicle
Config.HoldWhenStopped = true

------------------------------------------------------------------------
-- Parked vehicles (after you get out)
------------------------------------------------------------------------
Config.ParkedHold = {
    Enabled     = true,
    MaxDistance = 150.0, -- stop holding once you're further away than this (m)
    MaxTime     = 0,     -- seconds; 0 = no time limit
}

------------------------------------------------------------------------
-- Vehicles
------------------------------------------------------------------------
-- Vehicle classes the script ignores (GTA class ids)
Config.ExcludedClasses = {
    [8]  = true, -- Motorcycles
    [13] = true, -- Cycles
    [14] = true, -- Boats
    [15] = true, -- Helicopters
    [16] = true, -- Planes
    [21] = true, -- Trains
}

-- Individual models the script ignores (spawn names)
Config.ExcludedModels = {
    -- 'police',
    -- 'firetruk',
}

-- Set true only if letting go makes the wheels jump to the OPPOSITE side
Config.InvertInput = false

------------------------------------------------------------------------
-- Text & notifications
------------------------------------------------------------------------
Config.Locale = {
    enabled  = 'StickyWheels ~g~enabled',
    disabled = 'StickyWheels ~r~disabled',
    debugOn  = '[StickyWheels] debug ON',
    debugOff = '[StickyWheels] debug OFF',
}

-- Replace with your own notification system if you like (e.g. ox_lib, okokNotify)
Config.Notify = function(message)
    BeginTextCommandThefeedPost('STRING')
    AddTextComponentSubstringPlayerName(message)
    EndTextCommandThefeedPostTicker(false, false)
end
