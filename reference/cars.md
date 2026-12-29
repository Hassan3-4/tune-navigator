# What different cars have

Counts of settings per area in HP Tuners' own sample tunes, read from VCM Editor 5.2.3. Use them to explain why something is missing. The open tune, checked with `find`, always wins.

| Sample | All | Turbo | Superch. | Cam phasing | Cylinder shutoff | Power Enrich | Torque model | Trans |
|---|---|---|---|---|---|---|---|---|
| 2000 Cavalier 4-cyl | 110 | 0 | 0 | 0 | 0 | 4 | 0 | 25 |
| 2002 Camaro P01 | 631 | 0 | 0 | 0 | 0 | 13 | 9 | 103 |
| 2002 Grand Prix P04 | 163 | 0 | 4 | 0 | 0 | 5 | 0 | 32 |
| 2005 GTO E40 | 609 | 0 | 0 | 0 | 33 | 8 | 2 | 146 |
| 2005 Mustang Oak | 603 | 0 | 0 | 17 | 0 | 0 | 10 | 202 |
| 2006 Chrysler 300C NGC3 | 427 | 0 | 0 | 0 | 0 | 10 | 5 | 3 |
| 2006 Cobalt P12 | 191 | 0 | 28 | 0 | 0 | 8 | 2 | 26 |
| 2009 Cobalt SS E69 | 142 | 4 | 2 | 24 | 0 | 1 | 3 | 0 |
| 2009 CTS-V E67 | 1618 | 0 | 31 | 60 | 149 | 16 | 199 | 619 |
| 2009 Silverado diesel E35 | 437 | 23 | 0 | 0 | 0 | 0 | 1 | 91 |
| 2010 Camaro E38 | 1618 | 0 | 31 | 60 | 149 | 16 | 196 | 621 |
| 2011 Mustang Copperhead | 1454 | 0 | 3 | 60 | 0 | 6 | 47 | 590 |
| 2012 Cruze 1.4T E78 | 1043 | 31 | 22 | 69 | 161 | 26 | 212 | 12 |
| 2014 Corvette E92 | 1177 | 29 | 22 | 70 | 152 | 28 | 219 | 18 |

## Reading this

- **A computer is shared by many cars.** The E92 lists turbo settings though this Corvette has no turbo. Listed means the computer knows the setting, not that the part is fitted.
- **Few transmission settings** usually means the transmission has its own computer that is not in this file, or a manual gearbox.
- **Older computers have less.** Cable-throttle cars have no driver demand or torque model to tune. They use VE, MAF and spark directly.
- **Names differ by maker.** GM: Power Enrich, High and Low Octane spark. Ford: Open Loop / Base fuel in lambda, Borderline and MBT spark.
- **Diesels** have injection timing and rail pressure in place of spark and Power Enrich.
- HP Tuners adds settings over time, so a missing one may be in a newer VCM Suite. Check docs.hptuners.com before saying it can never be tuned.
