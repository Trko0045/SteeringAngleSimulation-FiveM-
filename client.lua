--[[
    StickyWheels / Steering Angle Simulation
    Author: cmdrGreen & Nameless - EESFivePD
]]

local RESOURCE = GetCurrentResourceName()
local KVP_KEY  = 'stickywheels_disabled'

------------------------------------------------------------------------
-- Config sanitising (bad values in config.lua should never break the script)
------------------------------------------------------------------------
local function num(value, default, min, max)
    value = tonumber(value) or default
    if min and value < min then value = min end
    if max and value > max then value = max end
    return value
end

local Lock     = Config.SteeringLock or {}
local Recovery = Config.Recovery or {}
local Parked   = Config.ParkedHold or {}

local STOP_SPEED       = num(Config.StopSpeed, 0.5, 0.0, 10.0)
local LOCK_ENABLED     = Lock.Enabled == true
local LOCK_MULT        = num(Lock.Multiplier, 1.0, 0.1, 5.0)
local LOCK_EXTRA       = num(Lock.ExtraDegrees, 0.0, -45.0, 45.0)
local LOCK_MAX         = num(Lock.MaxDegrees, 70.0, 1.0, 89.0)
local REC_AMOUNT       = num(Recovery.Amount, 1.0, 0.0, 1.0)
local REC_BASE         = num(Recovery.BaseSpeed, 0.0, 0.0, 50.0)
local REC_FACTOR       = num(Recovery.SpeedFactor, 0.5, 0.0, 50.0)
local HOLD_STOPPED     = Config.HoldWhenStopped ~= false
local PARKED_ENABLED   = Parked.Enabled ~= false
local PARKED_DISTANCE  = num(Parked.MaxDistance, 150.0, 1.0, 1000.0)
local PARKED_TIME_MS   = num(Parked.MaxTime, 0, 0, 86400) * 1000
local INVERT           = Config.InvertInput == true
local EXCLUDED_CLASSES = Config.ExcludedClasses or {}
local LOCALE           = Config.Locale or {}

local excludedModels = {}
for _, model in ipairs(Config.ExcludedModels or {}) do
    excludedModels[type(model) == 'string' and GetHashKey(model) or model] = true
end

local function notify(message)
    if message and type(Config.Notify) == 'function' then
        local ok, err = pcall(Config.Notify, message)
        if not ok then print(('[%s] Config.Notify error: %s'):format(RESOURCE, err)) end
    end
end

------------------------------------------------------------------------
-- State
------------------------------------------------------------------------
local enabled = Config.EnabledByDefault ~= false
if GetResourceKvpInt(KVP_KEY) == 1 then enabled = false end

local debugMode    = Config.Debug == true
local savedAngle   = 0.0 -- angle the wheels should be at
local releaseAngle = 0.0 -- angle when the player last let go (recovery works from this)
local currentVeh   = 0
local lockCache    = {}  -- [vehicle] = { raw, isRad, baseDeg, deg }

------------------------------------------------------------------------
-- Helpers
------------------------------------------------------------------------
local function isExcluded(veh)
    return EXCLUDED_CLASSES[GetVehicleClass(veh)] == true
        or excludedModels[GetEntityModel(veh)] == true
end

local function isSteering()
    if IsUsingKeyboard(0) then
        return IsControlPressed(0, 34) or IsControlPressed(0, 35)
            or IsControlPressed(0, 63) or IsControlPressed(0, 64)
    end
    return math.abs(GetControlUnboundNormal(0, 59)) > 0.25
end

-- Reads the vehicle's steering lock once, applies the configured change, returns degrees
local function applySteeringLock(veh)
    local cache = lockCache[veh]

    if not cache then
        local raw   = GetVehicleHandlingFloat(veh, 'CHandlingData', 'fSteeringLock')
        local isRad = raw > 0.0 and raw < 3.0 -- handling stores this in radians
        local deg   = isRad and math.deg(raw) or raw
        if deg <= 0.0 then raw, deg = nil, 40.0 end
        cache = { raw = raw, isRad = isRad, baseDeg = deg, deg = deg }
        lockCache[veh] = cache
    end

    local target = cache.baseDeg
    if LOCK_ENABLED and cache.raw then
        target = cache.baseDeg * LOCK_MULT + LOCK_EXTRA
        if target > cache.baseDeg then
            target = math.min(target, math.max(LOCK_MAX, cache.baseDeg))
        end
        target = math.max(1.0, target)

        if math.abs(target - cache.deg) > 0.01 then
            SetVehicleHandlingFloat(veh, 'CHandlingData', 'fSteeringLock',
                cache.isRad and math.rad(target) or target)
        end
    end

    cache.deg = target
    return target
end

local function restoreSteeringLock(veh)
    local cache = lockCache[veh]
    if cache and cache.raw and DoesEntityExist(veh) and math.abs(cache.deg - cache.baseDeg) > 0.01 then
        SetVehicleHandlingFloat(veh, 'CHandlingData', 'fSteeringLock', cache.raw)
    end
    lockCache[veh] = nil
end

local function pruneLockCache()
    for veh in pairs(lockCache) do
        if not DoesEntityExist(veh) then lockCache[veh] = nil end
    end
end

-- Wheel angle (degrees) -> steering input (-1 full left, 1 full right)
local function angleToInput(angle, maxDeg)
    local input = -angle / maxDeg
    if INVERT then input = -input end
    if input > 1.0 then return 1.0 elseif input < -1.0 then return -1.0 end
    return input
end

------------------------------------------------------------------------
-- Driver logic (runs every frame while you drive)
------------------------------------------------------------------------
local function driverTick(ped, veh, maxDeg)
    local speed = GetEntitySpeed(veh)
    local angle = GetVehicleSteeringAngle(veh)

    if isSteering() then
        savedAngle   = angle
        releaseAngle = angle

    elseif GetIsTaskActive(ped, 2) then
        -- Climbing out: hands are off the wheel, pin it directly
        SetVehicleSteeringAngle(veh, savedAngle)

    elseif not GetIsVehicleEngineRunning(veh) then
        -- Engine off: feeding input would make the ped fight the wheel. Keep the saved angle.

    else
        if speed >= STOP_SPEED or not HOLD_STOPPED then
            local target = releaseAngle * (1.0 - REC_AMOUNT)
            local rate   = REC_BASE + REC_FACTOR * speed
            local keep   = math.max(0.0, 1.0 - rate * GetFrameTime())
            savedAngle   = target + (savedAngle - target) * keep
        end
        SetControlNormal(0, 59, angleToInput(savedAngle, maxDeg))
    end

    if debugMode then
        print(('[StickyWheels] wheel %.1f  saved %.1f  lock %.1f  speed %.1f')
            :format(angle, savedAngle, maxDeg, speed))
    end
end

------------------------------------------------------------------------
-- Parked logic (after you leave the driver seat)
------------------------------------------------------------------------
local function holdParked(veh, angle)
    if math.abs(angle) < 1.0 then return end

    local giveUp = PARKED_TIME_MS > 0 and (GetGameTimer() + PARKED_TIME_MS) or nil

    while enabled
        and DoesEntityExist(veh)
        and IsVehicleSeatFree(veh, -1)
        and GetEntitySpeed(veh) < STOP_SPEED do

        local ped = PlayerPedId()
        if IsPedInAnyVehicle(ped, false) then break end
        if #(GetEntityCoords(ped) - GetEntityCoords(veh)) > PARKED_DISTANCE then break end
        if giveUp and GetGameTimer() > giveUp then break end

        SetVehicleSteeringAngle(veh, angle)
        Wait(0)
    end
end

------------------------------------------------------------------------
-- Main loop
------------------------------------------------------------------------
CreateThread(function()
    local maxDeg = 40.0

    while true do
        local sleep = 250

        if enabled then
            local ped = PlayerPedId()
            local veh = GetVehiclePedIsIn(ped, false)

            if veh ~= 0 and GetPedInVehicleSeat(veh, -1) == ped and not isExcluded(veh) then
                if veh ~= currentVeh then
                    pruneLockCache()
                    currentVeh   = veh
                    maxDeg       = applySteeringLock(veh)
                    savedAngle   = GetVehicleSteeringAngle(veh)
                    releaseAngle = savedAngle
                end

                driverTick(ped, veh, maxDeg)
                sleep = 0

            elseif currentVeh ~= 0 then
                local parked = currentVeh
                currentVeh = 0
                if PARKED_ENABLED then holdParked(parked, savedAngle) end
                sleep = 0
            end
        else
            currentVeh = 0
        end

        Wait(sleep)
    end
end)

------------------------------------------------------------------------
-- Commands
------------------------------------------------------------------------
local function setEnabled(state)
    enabled = state == true
    SetResourceKvpInt(KVP_KEY, enabled and 0 or 1)
    if not enabled then currentVeh = 0 end
end

if type(Config.ToggleCommand) == 'string' and Config.ToggleCommand ~= '' then
    RegisterCommand(Config.ToggleCommand, function()
        setEnabled(not enabled)
        notify(enabled and LOCALE.enabled or LOCALE.disabled)
    end, false)
end

if type(Config.DebugCommand) == 'string' and Config.DebugCommand ~= '' then
    RegisterCommand(Config.DebugCommand, function()
        debugMode = not debugMode
        print(debugMode and (LOCALE.debugOn or 'debug ON') or (LOCALE.debugOff or 'debug OFF'))
    end, false)
end

------------------------------------------------------------------------
-- Exports (for other resources)
--   exports['SteeringAngleSimulation']:SetEnabled(true/false)
--   exports['SteeringAngleSimulation']:IsEnabled()
--   exports['SteeringAngleSimulation']:GetSavedAngle()
------------------------------------------------------------------------
exports('SetEnabled', function(state) setEnabled(state) end)
exports('IsEnabled', function() return enabled end)
exports('GetSavedAngle', function() return savedAngle end)

------------------------------------------------------------------------
-- Cleanup: put every vehicle's original steering lock back
------------------------------------------------------------------------
AddEventHandler('onResourceStop', function(name)
    if name ~= RESOURCE then return end
    for veh in pairs(lockCache) do
        restoreSteeringLock(veh)
    end
end)
