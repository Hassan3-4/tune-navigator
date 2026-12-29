# Words people use, and what to search for

Try the search words left to right. Names differ by car, so `find` decides.

| They say | `find` words | Notes |
|---|---|---|
| fuel graph, fuel map, fueling | ask: full throttle (`power enrich`), airflow (`VE`, `MAF`), or cruise (`open loop`) | Several tables fit |
| PE, WOT fuel, full throttle AFR | `power enrich EQ`, `power enrich`; Ford: `open loop base fuel` | |
| VE, volumetric efficiency | `main VE`, `VE MAP RPM`, `dynamic airflow`, `speed density` | Many 2006+ GM cars also have Edit > Virtual Volumetric Efficiency |
| MAF, MAF curve | `MAF airflow frequency`, `MAF calibration` | |
| injectors, injector data | `injector flow`, `injector offset`, `pulse width` | |
| stoich, E85, flex | `stoichiometric`, `flex fuel`, `alcohol` | |
| DFCO, decel cut, burble | `deceleration fuel cutoff`, `DFCO` | |
| spark, timing, spark map | `main spark high octane`, `spark advance base` | GM has High and Low Octane |
| MBT, borderline | `spark MBT`, `spark borderline` | Borderline is Ford |
| knock, KR | `knock retard`, `knock learn` | |
| IAT or ECT timing | `IAT spark`, `ECT spark` | |
| rev limiter, redline | `RPM limits`, `fuel cutoff RPM` | |
| speed limiter, top speed, governor | `speedometer limiter`, `speed limit` | |
| idle, surging, stalling | `desired idle`, `idle airflow`, `adaptive idle` | |
| pedal, throttle response | `driver demand`, `desired pedal`, `electronic throttle` | |
| torque management, abuse mode | `torque management`, `torque model` | |
| boost, wastegate, blow off | `wastegate`, `turbocharger`, `supercharger boost` | See boost.md |
| cams, VCT, VVT, phasing | `camshaft`, `VCT` | |
| cylinder shutoff, AFM, DOD, MDS | `displacement on demand`, `DOD` | |
| COT, cat protection | `catalyst protection`, `over-temp` | Protection. Emissions rule applies |
| shift points, shift RPM | `WOT shift`, `shift scheduling`, `full throttle shift` | |
| shift firmness, line pressure | `line pressure`, `shift pressure`, `shift time` | |
| TCC, lockup, converter | `torque converter`, `TCC apply` | |
| fans, cooling | `fans`, `fan ECT` | |
| tire size, gears, speedo off | `gear ratio tire`, `final drive` | Edit > Gear/Tire Wizard also does this |
| DTC, check engine | `engine diagnostics` | Emissions rule applies |
| VATS, security | `VATS` | Only explain. Do not help defeat theft protection |

## Whole topics, for `all`

One search shows every related setting with its value. `_` keeps words together as a phrase, `|` means or.

| They say | `all` search |
|---|---|
| rev limiter, limiters, redline | `rpm_limit\|fuel_cutoff_rpm\|fuel_resume_rpm\|spark_limiter\|soft_limiter\|cmd_gear_max_rpm` |
| speed limiters | `speedometer_>_limiter\|_speed_limit` |
| neutral, park | `neutral\|p/n\|_pn\|(pn` |
| reverse | `reverse` |
| idle | `target_idle_speed\|desired_idle\|base_setpoint\|startup_idle` |
| full throttle shifts | `wot_shift\|full_throttle_shift\|rpm_normal_-_wot` |
| torque limits | `torque_limit\|max_torque\|torque_max` |
| boost limits | `boost_limit\|overboost\|overspeed\|boost_max` |
| launch, abuse mode | `launch\|abuse\|burnout` |
| fuel trims, closed loop | `closed_loop\|stft\|ltft` |
| fans | `system_>_fans` |
| cylinder shutoff, AFM, DOD, MDS | `displacement_on_demand\|cylinder_deact\|mds` |

In the command write `|` without the backslash.
