# Fuel and airflow

The computer estimates air entering the engine, then adds fuel to hit a target. Airflow errors look like fuel errors, so get airflow right first.

- **EQ ratio**: 1.00 is the exact mix for the fuel. Above 1 is richer. **Lambda** is the reverse (1 / EQ): below 1 is richer. AFR depends on the fuel, so check which unit the table uses before saying "higher is richer".

| Setting | Axes, usually | Higher does | If wrong |
|---|---|---|---|
| VE / speed density | rpm and manifold pressure | More air counted, so more fuel | Fuel trims drift; lean at load can damage the engine |
| MAF Airflow vs. Frequency | sensor frequency | More air counted at that frequency | Same. Intake or MAF housing changes shift this curve |
| Power Enrich EQ Ratio | rpm, sometimes temperature | Richer at full throttle | Lean: heat and knock. Very rich: lost power, washed cylinders |
| Power Enrich enable (rpm, throttle, delay) | single values | Enrichment starts later | Late enrichment means lean time under load |
| Open loop EQ | temperature and load | Richer before closed loop | Hard cold start, stumble |
| Stoichiometric AFR | alcohol content | Less fuel for the same air | Wrong fueling everywhere |
| Injector flow rate | pressure | Computer thinks injectors are bigger, so opens them for less time | Everything lean or rich together |
| Injector offset | battery voltage and pressure | More opening time added | Idle and light load off most |
| DFCO | rpm and temperature limits | Later or higher cut on decel | Jerky decel, or popping |

**Fuel trims** (STFT, LTFT): positive means the computer is adding fuel. Steady positive trims suggest airflow is counted low, or a vacuum leak or weak fuel pressure. Rule out faults before tuning.

**Cold air intake**: 1) log trims at idle and cruise, stock tune. 2) MAF Airflow vs. Frequency, where trims are off. 3) VE, on cars that blend both. 4) Full throttle mixture with a wideband. 5) Spark last, with knock logged.

**New injectors**: flow rate, offset, minimum pulse width, all from the injector maker's data, before VE or MAF.
