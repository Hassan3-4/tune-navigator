# Limiters: a car usually has several

Never open one limiter and stop. Use `all` with the search in `words.md`, show every one with its value, and say which one acts first: **the lowest one that applies right now wins.**

## Engine speed

| Limiter | When it acts |
|---|---|
| Fuel Cutoff RPM (In Gear) | Any gear except Park or Neutral. Often a table by gear |
| P/N Fuel Cutoff, RPM Limit Neutral, RPM Limit (Park/Neutral) | Park or Neutral only |
| Extreme Cutoff | Above this, fuel is cut whatever the other settings say |
| ETC RPM limit | Closes the electronic throttle instead of cutting fuel |
| Startup, cold or hot engine, oil temperature | Lower limit until the engine is in its safe range |
| By gear, Reverse (Ford) | A separate limit for each selected gear |
| Bad VSS | Only when the speed sensor has failed |
| Method, delay | Whether it uses spark, fuel or throttle, and when it changes over |
| No lift shift (NLS) | Manual gearbox, clutch in while the throttle stays open |
| Spark or soft limiter | Pulls timing first, for a softer limit |
| Transmission or gear limits | The gearbox computer can shift or limit before the engine limiter |
| Resume, hysteresis | How far rpm must fall before fuel returns. Too small feels harsh |

Raising the in-gear limit alone often changes nothing, because another limit is lower. Check Extreme Cutoff, throttle, temperature and full throttle shift rpm too.

| Car | Engine limits found |
|---|---|
| 2002 Camaro | In gear, P/N, bad VSS, startup, throttle |
| 2002 Grand Prix | In gear, plus a spark limiter by gear |
| 2006 Chrysler 300C | Drive, Park/Neutral, cylinder shutoff failure, torque reduction, maximum |
| 2010 Camaro | In gear, extreme, oil temperature, cold start, plus spark, fuel and throttle switches |
| 2014 Corvette | In gear, extreme, oil temperature, cold start, hot engine, no lift shift |
| 2011 Mustang | One for each gear, **Reverse**, Neutral, main cutoff, oil temperature, throttle, soft limiter |

**No separate Park/Neutral limit in the list?** Say this car's tune does not show one, and open the in-gear and Extreme limits.

## Road speed

| Limiter | When it acts |
|---|---|
| Speed Limiter, Speed Limit 2 | Normal top speed |
| Speed Limit Source | On some GM cars the body computer sends the limit, so changing the engine's own number does nothing until the source is changed |
| 4WD Low | Low range |
| Minimum, Minimum Reverse | Lowest limit another computer may ask for, forward and reverse |
| Comms Fail, Comms Fail Reverse, ETC Fail, High ECT | Only with that fault |
| Tire Speed Limit | Matches the tire rating when enabled |
| Driveshaft, output shaft (Ford) | Protects the driveshaft |

Reverse has its own limits on some cars. It is not the same as Reverse Lockout, which is a manual gearbox part.

Fault and temperature limits are protection. Raising one is a risky change: ask twice.

## Idle by gear

Target idle can have separate values for Park/Neutral, drive, A/C on and off, cold start, low battery and economy mode. Read them all before changing one, or idle will jump when the gear or A/C changes.
