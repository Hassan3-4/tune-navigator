# Boost

First check that the car has the part. Turbo and supercharger settings appear on many cars that have neither.

| Setting | Higher does | If wrong |
|---|---|---|
| Desired boost or airflow | Asks for more boost | Knock, lean mixture, broken parts |
| Wastegate base duty cycle | Usually more boost: the wastegate stays shut longer. Direction can differ by system, so confirm in a log | Overshoot or slow spool |
| Max pressure ratio, turbo speed limits | Lets the turbo work harder | Turbo overspeed failure |
| Bypass / blow off valve | Opens sooner or longer | Surge or lost boost |
| Overboost checks | Later fault and power cut | Lost protection |
| Supercharger boost limits by ECT, IAT, COT | Less boost removed when hot | Heat damage |

On torque model cars boost follows the torque request, so raising only the boost table may do nothing.

Before more boost: injector and fuel pump headroom, MAP sensor range, spark for the new airmass, wideband and knock logging. Injector duty near its limit means no fuel left.

**Aftermarket turbo or blower on a non-boost car**: MAP sensor scaling, tables that reach above 100 kPa, injectors, spark, then boost control if the computer supports it. Some GM computers offer a 2 or 3 bar Speed Density option under Operating System; many cars do not.
