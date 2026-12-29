---
name: tune-navigator
description: Use when someone wants to find, open, explain, compare or change anything in HP Tuners VCM Editor or an .hpt tune file, such as "go to the fuel graph", "open the spark map", "tell me the numbers", "does my car have boost control", VE, PE, MAF, MBT, DFCO, TCC, shift points, line pressure, rev limit, fans or speed limiter.
---

# Tune Navigator

Drives HP Tuners VCM Editor on Windows by script: fast, and it reads real numbers instead of guessing from screenshots.

Run every command like this, from this skill's folder:

```
pwsh -NoProfile -File scripts/vcm.ps1 <command> "<text>"
```

| Command | Does |
|---|---|
| `status` | Which tune is open, and any window waiting for an answer |
| `find "words"` | Settings whose full path contains every word |
| `open "name or path"` | Opens it, with table and graph together |
| `all "words\|other words"` | Every matching setting with value, unit, allowed range and HP Tuners' own description |
| `page "page path"` | The same for one whole page |
| `learn` | Reads every page once (1 to 3 minutes) and remembers the descriptions. Values are not stored |
| `describe "name"` | The remembered description, at once |
| `read "name or path"` | Prints the numbers. Row 0 and column 0 are the axes |
| `read "..." -From compare` | Numbers from the compare file. Also `differences`, `main` |
| `compare "file.hpt"` | Lists every setting that differs |
| `list` | Every setting in the open tune (up to about 1,700 lines) |
| `copy "file.hpt"` | Makes the next copy: `name v1.hpt`, `name v2.hpt` |
| `tune "file.hpt"` | Opens a tune |
| `set "name" -Cells "3,5=1.02;3,6=1.03"` | Types cells, checks them, puts all back if one is wrong |
| `save` | Saves the open versioned copy |

Exit code 1 is an error: tell the user what it says. Exit code 2 means several matches: ask which one. Two settings can share one path; use the ` #1` or ` #2` it prints.
If the script cannot reach VCM Editor, make sure the window is open and not minimized.

## "Go to ..."

1. Turn their words into search words with `reference/words.md`. Slang and typos are normal.
2. `find`. Use fewer words if nothing matches, then other names from the same row.
3. One clear match: `open` it. Several: list up to 5 and ask which one.
4. Reply with the path and one line on what it does. Nothing more.

```
Engine > Fuel > Power Enrich > Power Enrichment > Power Enrich EQ Ratio
Target fuel mixture at full throttle. Higher numbers are richer.
```

## One word, many settings

Limiters, idle, shift points, boost and neutral/reverse are groups, not one setting. For these use `all` with the topic search from `reference/words.md`. Then:
1. Say how many this car has, list each with its value and when it acts.
2. Say which one acts first. See `reference/limits.md`.
3. `open` the main table. Name the rest so they can say "next".

Never answer with one limiter when `all` shows more.

## First time with a tune

Run `learn` in the background after opening a tune that has not been learned. Later questions are then answered from memory with `find` and `describe`.

## When it is not there

Say these three things, after trying other names with `find`:
1. The car's tune does not have it.
2. Why, if known: `reference/cars.md`. If the reason is not known, say that.
3. The closest thing it does have, checked with `find`.

**A setting in the list does not prove the car has the part.** A non-turbo 2010 Camaro lists supercharger settings. If they ask "does my car have a turbo", explain that difference.

## "Tell me the numbers"

`read` it, then give lowest, highest, and the idle, cruise and full throttle areas in plain words. Use the units VCM Editor shows. If an axis is unclear, look at the window; do not guess it.

## "Explain it"

Start from `describe`, or the description `all` and `page` print: it is written by HP Tuners for that exact setting. Then cover: what it controls, both axes, units, what higher and lower do, what else it works with, what goes wrong if it is off. Use the guide for the area: `reference/fuel-airflow.md`, `spark-torque.md`, `boost.md`, `transmission.md`, `limits.md`, `other.md`. How the app itself works: `app.md`.

Not covered or not sure: say so, open the matching page in `reference/help-pages.md`, then forum.hptuners.com and the web, and give the link. Never guess. Forum numbers are what someone else ran, never "safe for this car".

## Compare

`compare`, then list every difference grouped by area. For values, `read` with `-From main` and `-From compare`.

## Goals, like "I added a cold air intake"

List the tables to check in order, open them one at a time, explain what to look for. Suggest numbers only with a reason and from this car's own data (a log, its stock tune). With no log, say which log is needed first.

## Changing numbers

Follow in order. Do not skip steps, even when the user is in a hurry.

1. Only a versioned copy is edited. If the open tune is not `... v1.hpt` style, run `copy`, then `tune` with the new file. The original stays as it is.
2. `read` the table. Work out the new values. Copying from another tune needs the same axes and units.
3. Show table, cells, old and new values, and why. Ask for a yes.
4. Risky change: explain what can break and ask a second time. Risky means leaner at load, more spark at load, more boost, higher rev limit, less shift or line pressure, weaker knock, torque or temperature protection.
5. `set`, then compare what it prints with what was approved.
6. `save`. The yes in step 3 covers this. If Save is greyed out, say the change is not saved; see README, "Save is greyed out".
7. Add to `<copy name> changes.md` next to the tune: date, table path, cells, old, new, reason, saved or not.

Undo: `set` the old values from that file, after a yes.
Single settings and switches: `set "name" -Cells "5900"` or `-Cells "Enabled"`. Check the value is inside the allowed range that `page` shows first.

## Never

- Flash or write to a car, or open the Flash menu. The user does that.
- Edit or save over the original tune.
- Turn off or weaken emissions parts: catalyst, O2 sensors, EGR, EVAP, their checks and codes. Open and explain them, and say that disabling them can be illegal on road cars. Make no change.
- Answer an "Unsaved Changes" window. Ask the user.
- Upload or share a tune file. It can hold the VIN.

Reply in the user's language. Keep setting names in English so they match the app.
