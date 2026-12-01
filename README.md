# StickyWheels: Steering Angle Simulation

**By cmdrGreen & Nameless, EESFivePD**

Realistic steering for FiveM. The wheels stay where you leave them, straighten out on their own when you roll (faster at higher speed, like a real steering axle), and stay turned after you park and get out.

## Features
- Wheels hold their angle while standing still, with the engine on or off
- Self-centering that depends on speed, with configurable strength and speed
- Wheels stay turned on parked cars
- Optional extra steering angle (or less), with a safety cap
- Works with keyboard and controller
- Players can turn it on or off with `/stickywheels`, and the choice is remembered
- Vehicle class and model exclusions
- Exports for other resources
- Client-only, with no server load and no events sent over the network. Sleeps while you're on foot and costs about 0.01–0.03 ms while driving.

## Installation
1. Put the `SteeringAngleSimulation` folder in your `resources` folder.
2. Add `ensure SteeringAngleSimulation` to `server.cfg`.
3. Adjust `config.lua` if you want, then restart.

## Configuration (`config.lua`)
| Option | What it does |
|---|---|
| `SteeringLock.Enabled` | Turns the custom steering angle on |
| `SteeringLock.Multiplier` | `1.25` gives 25% more angle, `0.8` gives 20% less |
| `SteeringLock.ExtraDegrees` | Fixed degrees added on top (can be negative) |
| `SteeringLock.MaxDegrees` | Highest angle allowed |
| `Recovery.Amount` | How much the wheels straighten: `1.0` fully, `0.5` halfway, `0.0` not at all |
| `Recovery.BaseSpeed` | How fast they straighten even at a crawl |
| `Recovery.SpeedFactor` | How much faster they straighten as speed rises |
| `HoldWhenStopped` | Keep the angle while sitting in a stopped vehicle |
| `ParkedHold` | Keep the wheels turned after getting out (distance and time limits) |
| `ExcludedClasses` / `ExcludedModels` | Vehicles the script ignores |
| `InvertInput` | Only needed if releasing the wheel makes it jump to the opposite side |
| `Notify` / `Locale` | Plug in your own notification system and text |

## Exports
```lua
exports['SteeringAngleSimulation']:SetEnabled(true)   -- or false
exports['SteeringAngleSimulation']:IsEnabled()        -- returns true/false
exports['SteeringAngleSimulation']:GetSavedAngle()    -- current held angle in degrees
```

## Compatibility notes
- **Engine scripts:** if your engine on/off script calls `SetVehicleEngineOn` every frame, the driver will jitter with the engine off. That bug is in the engine script, not in this one. Only call it when the state changes.
- **Steering lock changes** use `SetVehicleHandlingFloat`. They apply to the vehicle you drive and are put back when the resource stops.

## Changelog
**2.0.0**
- Release build, escrow-ready (everything but `config.lua` is protected)
- New `config.lua`: steering lock multiplier, extra degrees and max; recovery amount, base speed and speed factor; parked hold limits; exclusions; notifications
- `/stickywheels` toggle remembered per player; exports added
- Config values are checked so bad entries can't break the script
- Original steering lock restored on resource stop

**1.3.1**
- No steering input with the engine off (stops the ped from fighting the wheel)

**1.3.0**
- Held angle fed in as steering input instead of forcing the wheel
- Speed-based self-centering

**1.2.0 / 1.1.0**
- Keyboard and controller detection, driver only, one thread, nil fixes, parked hold

**1.0.0** (14/07/2024)
- First version
