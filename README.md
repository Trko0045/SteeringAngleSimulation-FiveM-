<div align="center">

# 🛞 StickyWheels: Steering Angle Simulation

**Realistic steering for FiveM: wheels that stay where you leave them.**

![Version](https://img.shields.io/badge/version-2.0.0-blue)
![FiveM](https://img.shields.io/badge/FiveM-cerulean-orange)
![Lua](https://img.shields.io/badge/Lua-5.4-2C2D72)
![Standalone](https://img.shields.io/badge/framework-standalone-success)
![Escrow](https://img.shields.io/badge/Cfx-escrow-lightgrey)

By **cmdrGreen** & **Nameless**, [EESFivePD](https://eesfivepd.dk)

<!-- Add a GIF or video here, e.g. ![Preview](docs/preview.gif) -->

</div>

---

## ✨ Features

- **Sticky wheels:** the wheels keep their angle while you stand still, with the engine on or off
- **Real steering axle feel:** the wheels straighten on their own when you roll, faster the faster you go
- **Parked cars keep their wheels turned** after you get out
- **Adjustable steering angle:** give cars more (or less) steering lock, with a safety cap
- **Adjustable recovery:** set how much the wheels straighten and how fast
- **Keyboard and controller** support
- **Per-player toggle** with `/stickywheels`, remembered between sessions
- **Vehicle exclusions** by class or model (bikes, boats and aircraft are excluded by default)
- **Exports** for other resources
- **Standalone:** no framework, no SQL, no dependencies
- **Light:** client-only, no network events, sleeps on foot, about 0.01–0.03 ms while driving

---

## 📦 Installation

1. Download the latest release and put the `SteeringAngleSimulation` folder in your `resources` folder.
2. Add this line to your `server.cfg`:
   ```cfg
   ensure SteeringAngleSimulation
   ```
3. Edit `config.lua` if you want, then restart the server or run `restart SteeringAngleSimulation`.

> **Note:** The resource is protected with Cfx.re asset escrow. `config.lua` stays fully editable, and all other Lua files are encrypted.

---

## ⚙️ Configuration

Everything is set in `config.lua`. These are the most important options and their default values.

### Steering angle

```lua
Config.SteeringLock = {
    Enabled      = false, -- false = every vehicle keeps its original angle
    Multiplier   = 1.0,   -- 1.25 = 25% more angle, 0.8 = 20% less
    ExtraDegrees = 0.0,   -- fixed degrees added on top (can be negative)
    MaxDegrees   = 70.0,  -- hard cap
}
```
The final angle is calculated as `(vehicle angle × Multiplier) + ExtraDegrees`, capped at `MaxDegrees`.

### Wheel recovery (self-centering)

```lua
Config.Recovery = {
    Amount      = 1.0, -- 1.0 = fully straight, 0.5 = halfway, 0.0 = stays turned
    BaseSpeed   = 0.0, -- recovery even at a crawl
    SpeedFactor = 0.5, -- higher = snaps back faster at speed
}
```
The recovery rate per second is `BaseSpeed + SpeedFactor × speed (m/s)`.

### All options

| Option | Default | Description |
|---|---|---|
| `EnabledByDefault` | `true` | Whether new players start with StickyWheels on |
| `Debug` | `false` | Prints wheel data every frame (keep this off in production) |
| `ToggleCommand` | `'stickywheels'` | Player on/off command (`false` disables the command) |
| `DebugCommand` | `'stickydebug'` | Debug toggle command (`false` disables the command) |
| `StopSpeed` | `0.5` | Speed in m/s below which a vehicle counts as stopped |
| `SteeringLock.*` | see above | Steering angle settings |
| `Recovery.*` | see above | Self-centering settings |
| `HoldWhenStopped` | `true` | Hold the angle while sitting in a stopped vehicle |
| `ParkedHold.Enabled` | `true` | Keep the wheels turned after getting out |
| `ParkedHold.MaxDistance` | `150.0` | Stop holding beyond this distance in metres |
| `ParkedHold.MaxTime` | `0` | Stop holding after this many seconds (`0` means no limit) |
| `ExcludedClasses` | bikes, cycles, boats, helis, planes, trains | Vehicle classes the script ignores |
| `ExcludedModels` | `{}` | Spawn names the script ignores |
| `InvertInput` | `false` | Set this only if releasing makes the wheels jump to the opposite side |
| `Locale` | English | Notification text |
| `Notify` | GTA feed | Replace with your own notification system (ox_lib, okokNotify, …) |

---

## 💬 Commands

| Command | Description |
|---|---|
| `/stickywheels` | Turn StickyWheels on or off for yourself (remembered) |
| `/stickydebug` | Print live steering data in the F8 console |

---

## 🔌 Exports

```lua
exports['SteeringAngleSimulation']:SetEnabled(true)   -- turn on/off for the local player
exports['SteeringAngleSimulation']:IsEnabled()        -- returns true/false
exports['SteeringAngleSimulation']:GetSavedAngle()    -- current held angle in degrees
```

---

## 🧩 Compatibility

- **Engine on/off scripts:** if the driver jitters with the engine off, your engine script is calling `SetVehicleEngineOn` every frame. Change it so the call only happens when the engine state changes, and pass `true` as the 4th argument (`disableAutoStart`) when turning the engine off.
- **Steering lock:** this uses `SetVehicleHandlingFloat` on the vehicle you drive. Each vehicle's original value is restored when the resource stops. If the new angle doesn't show right away, get out and back in once.
- **Frameworks:** works with any framework or with none.

---

## ❓ Troubleshooting

| Problem | Fix |
|---|---|
| Wheels jump to the opposite side when you let go | Set `Config.InvertInput = true` |
| Wheels straighten too fast or too slow | Change `Recovery.SpeedFactor` |
| Wheels never fully straighten | Check that `Recovery.Amount` is `1.0` |
| Driver jitters with the engine off | See *Engine on/off scripts* under Compatibility |
| Nothing happens in a vehicle | Check `ExcludedClasses` / `ExcludedModels` and `/stickywheels` |

---

## 📝 Changelog

<details>
<summary><b>2.0.0</b>: release build</summary>

- Escrow-ready (everything except `config.lua` is protected)
- New `config.lua` with steering lock (multiplier, extra degrees, max), recovery (amount, base speed, speed factor), parked hold limits, exclusions and notifications
- `/stickywheels` toggle remembered per player, and exports added
- Config values are validated so bad entries can't break the script
- Original steering lock restored when the resource stops
</details>

<details>
<summary>1.3.x</summary>

- **1.3.1:** No steering input with the engine off (stops the driver fighting the wheel)
- **1.3.0:** Held angle fed in as steering input instead of forcing the wheel, and speed-based self-centering
</details>

<details>
<summary>1.2.0 / 1.1.0</summary>

- Keyboard and controller detection, driver only, single thread, nil fixes, parked hold
</details>

<details>
<summary>1.0.0 (14/07/2024)</summary>

- First version
</details>

---

## 📄 License

This is proprietary software. © 2024–2026 cmdrGreen & Nameless (EESFivePD). All rights reserved.
You may use it on your own servers and edit `config.lua`. Redistribution, resale and bypassing escrow are not allowed. See [`LICENSE.txt`](LICENSE.txt).

## 🙌 Credits

- **cmdrGreen**: author
- **Nameless**: co-author
- Made for **[EESFivePD](https://eesfivepd.dk)**
