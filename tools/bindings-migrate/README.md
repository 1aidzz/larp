# `bindings.ini` → `controls.ini` migration

larp's `controls.ini` parser accepts the VIctory / Darner `bindings.ini` key names
as they are (`A`, `B`, `X`, `Y`, `LB`, `RB`, `LS`, `RS`, `Menu`, `View`, `DpadUp`,
`MoveUp`, ...), including comma-separated multi-key values such as
`A = Shift, Enter`. That is not documented anywhere, and three values in a typical
`bindings.ini` do **not** carry over cleanly.

This script does the translation, drops what larp cannot use, and writes the
reason for every dropped line into the output file as a comment.

## Usage

From the repository root, with the game closed:

```powershell
.\tools\bindings-migrate\migrate-bindings.ps1 `
    -InputPath "$env:LOCALAPPDATA\victory\bindings.ini" `
    -OutputPath "C:\path\to\Larp\controls.ini" -KeyboardDriving
```

| Parameter | Meaning |
|---|---|
| `-InputPath` | The `bindings.ini` (or an existing `controls.ini`) to read. |
| `-OutputPath` | Where to write the `controls.ini`. Refuses to overwrite unless `-Force`. |
| `-KeyboardDriving` | Also emit `keyboard_driving = 1`, so `W` / `S` are gas / brake at the wheel. Off by default in larp; VIctory did it without a switch. |
| `-Force` | Overwrite an existing `-OutputPath`. |
| `-SelfCheck` | Run the built-in checks against `fixtures/` and exit. |

Output is deterministic (no timestamp) and UTF-8 without BOM, so a rerun on an
unchanged input produces an unchanged file. The game rewrites `controls.ini` from
the in-game editor (`F10 → Controls`) and keeps comments, so the notes survive.

## What does not carry over

| In `bindings.ini` | Why it is dropped |
|---|---|
| `Sensitivity = 0.135` | VIctory measures sensitivity as stick deflection per cursor pixel over an 8 ms polling interval. larp's `sensitivity` is a plain multiplier where `1.0` is full stick deflection at about 800 counts per second. The two scales are not the same. Tune it in game with `[` / `]` or in `F10 → Controls`. |
| `RT = Mouse1`, `LT = Mouse2` | larp already claims the left / right mouse buttons for the right / left trigger while the mouse is captured, and keeps `shoot_key` / `aim_key` as keyboard fallbacks. Binding a trigger to a mouse button replaces those fallbacks with a mouse button, leaving no keyboard trigger key at all — and with `keyboard_driving = 1` it also stops the mouse from accelerating or braking, because the driving override reads the trigger key from the keyboard only. |
| Driving with `W` / `S` | Not a key binding. larp gates it behind `keyboard_driving = 1`; without it `W` / `S` only push the left stick in a car. Pass `-KeyboardDriving` to emit it. |

Key names are passed through unchanged. Values are validated against the key
names larp's `parse_vk` accepts; a key name larp does not read, or a value it
cannot parse as a key, is reported and dropped rather than written into the
output.

## Verification

`-SelfCheck` asserts against `fixtures/victory-nvidia-bindings.ini`, a real
VIctory-NVIDIA `bindings.ini` (21 key lines): 18 keys carried, `Sensitivity` /
`RT` / `LT` dropped with their notes, `RS = Mouse3` and `A = Shift, Enter` kept
verbatim, `keyboard_driving` emitted only with the switch, plus negative cases
for an unknown key name and an unparseable key value.

```powershell
.\tools\bindings-migrate\migrate-bindings.ps1 -SelfCheck
```

The script has no dependency on the workspace crates and is not part of
`cargo test --workspace`. The whitelists at the top of the script mirror
`build_bindings` / `parse_vk` in
`crates/larp-hle/src/modules/gameinput/mouse.rs`; if those change, update the
whitelists and the fixture expectations.
