# tune-navigator

A Claude skill for HP Tuners VCM Editor. Ask in normal words and Claude finds the table, opens it with its graph, reads the numbers, explains them, compares tunes, and types changes you approve into a copy.

> "open all the limiters" / "what limits rpm in neutral and reverse?" / "go to the full throttle fuel table" / "tell me the numbers" / "does my car have boost control?" / "compare this with stock"

If your car doesn't have something, it says so, why, and what is closest.

## Version

Tested on VCM Editor 5.2.3. Not tested on 5.1.58 or on versions newer than 5.2.3, but most features should work.

## Install

**Easy way: let the AI install it.** Open Claude Code, or ChatGPT's coding agent (Codex), on your Windows PC. Paste this:

```text
Install this skill for me: https://github.com/Hassan3-4/tune-navigator

1. Put the whole repository in a folder named tune-navigator, with SKILL.md directly inside it:
   - Claude Code: C:\Users\<me>\.claude\skills\tune-navigator
   - ChatGPT / Codex: C:\Users\<me>\.agents\skills\tune-navigator
   Use git clone, or download the ZIP if I don't have Git. If the folder already exists, ask me before replacing it.
2. Check that PowerShell 7 (pwsh) is installed. If not, ask me before installing it.
3. Tell me when it is done. Don't open or change any tune.
```

Then open a tune in VCM Editor, start a new chat, and ask: `open all the limiters`.

The normal Claude and ChatGPT websites can't install it, because they can't reach the programs on your PC. It was built and tested with Claude Code. ChatGPT / Codex is not tested yet.

You need Windows, HP Tuners VCM Suite and [PowerShell 7](https://aka.ms/powershell).

<details>
<summary>Install by hand</summary>

1. Click Code > Download ZIP on this page and unzip it.
2. Rename the `tune-navigator-main` folder to `tune-navigator`.
3. Move it into the skills folder for your app, shown above. `SKILL.md` must be directly inside `tune-navigator`.

</details>

## Faster answers

The first time, Claude can read every page of your tune (1 to 3 minutes). Setting names and HP Tuners' descriptions are then kept on your PC in `C:\Users\<you>\.tune-navigator`. No values from your tune are kept there. Delete the folder any time.

## Safety

- It never flashes a car. You do that yourself.
- It only edits copies (`name v1.hpt`), asks before each change, and asks twice if it is risky.
- It checks what it typed. If VCM Editor shows a different number, it puts the old ones back.
- A bad tune can destroy an engine or gearbox. Claude can be wrong. Have a tuner review changes, and log before and after.
- It won't disable emissions equipment.

## Save is greyed out

Editing worked in our tests, but **saving has not been tested successfully**: on the test PC, Save stayed greyed out even for changes typed by hand. HP Tuners says devices older than MPVI2 need the vehicle licensed before saving. Forum users fixed similar problems by connecting the MPVI by USB, resyncing it and restarting VCM Editor.

- https://docs.hptuners.com/VCM_Editor/Introduction/Licensing_Vehicles/
- https://forum.hptuners.com/showthread.php?101602-Says-I-need-to-license-a-vehicle-to-*save-a-file*-not-flash&p=713916

## Limits

- DTC lists and code modifications are not read or changed by the script.
- A VCM Suite update can change the window layout and break the script.
- VCM Scanner is not covered.

Not made by, or connected with, HP Tuners. Share no `.hpt` files here: they can contain a VIN.

## License

[MIT](LICENSE)
