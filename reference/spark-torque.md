# Spark and torque

Spark is in degrees before top dead center. More advance adds power up to **MBT**, the best point. Beyond it power falls and heat rises. Low octane or hot air brings **knock** before MBT, and knock can break pistons.

| Setting | Axes, usually | Higher does | If wrong |
|---|---|---|---|
| Main Spark, High Octane | rpm and airmass (GM) | More advance | Too much at load: knock |
| Main Spark, Low Octane | same | Same, used when knock has been learned | If equal to High Octane, the safety fallback is gone |
| Spark Borderline (Ford) | rpm and load | Raises the knock limit | Knock |
| Spark MBT | rpm and load | Best-torque reference | Torque estimate goes wrong too |
| IAT / ECT correction | temperature | Less pulled when hot, if raised | Knock on hot days |
| Knock retard, knock learn | knock level, rpm | Faster or larger pull | Weakened: no protection |

GM cars move between High and Low Octane tables as knock is learned. Final spark is the base table plus corrections, so the table number is not always what the engine runs. Log the final value.

**Torque model** cars (about 2005+): the pedal asks for torque and the computer works out throttle and spark to make it. More airflow without matching torque tables can close the throttle or cut power. That is a mismatch, not always a fault.

**Torque management** protects the gearbox and driveline by cutting torque in shifts and wheelspin. Less of it means more stress on parts.

**Rev limit**: the safe value depends on valve springs, rods and the gearbox. The computer accepts numbers the engine will not survive.
