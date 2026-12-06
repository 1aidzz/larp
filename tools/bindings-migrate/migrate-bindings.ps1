<#
.SYNOPSIS
    Migrates a VIctory / Darner `bindings.ini` to a larp `controls.ini`.

.DESCRIPTION
    larp's controls.ini parser accepts the VIctory / Darner bindings.ini key names
    as they are (A, B, X, Y, LB, RB, LS, RS, Menu, View, DpadUp, MoveUp, ...), with
    comma-separated multi-key values. Nothing documents that, and three values do
    NOT carry over cleanly, so this tool does the translation and says what it left
    behind and why.

    Key names are passed through unchanged. Values are validated against the key
    names larp's `parse_vk` accepts; anything it would not understand is reported
    and dropped rather than silently written into the output.

.PARAMETER InputPath
    The bindings.ini (or an existing controls.ini) to read.

.PARAMETER OutputPath
    Where to write the controls.ini. Refuses to overwrite unless -Force.

.PARAMETER KeyboardDriving
    Also emit `keyboard_driving = 1`, so W / S are the gas / brake triggers at the
    wheel. Off by default in larp; VIctory did this without a switch.

.PARAMETER Force
    Overwrite an existing OutputPath.

.PARAMETER SelfCheck
    Run the built-in checks against tools/bindings-migrate/fixtures and exit.

.EXAMPLE
    .\migrate-bindings.ps1 -InputPath "$env:LOCALAPPDATA\victory\bindings.ini" `
        -OutputPath "D:\Larp\controls.ini" -KeyboardDriving

.EXAMPLE
    .\migrate-bindings.ps1 -SelfCheck
#>
[CmdletBinding()]
param(
    [string] $InputPath,
    [string] $OutputPath,
    [switch] $KeyboardDriving,
    [switch] $Force,
    [switch] $SelfCheck
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

# --------------------------------------------------------------------------
# What larp accepts. Kept in sync with
# crates/larp-hle/src/modules/gameinput/mouse.rs (build_bindings / parse_vk).
# --------------------------------------------------------------------------

# Keys that map to an Xbox pad button; several keys may be bound to one button.
$script:ButtonKeys = @(
    'menu', 'start', 'pause', 'view', 'back', 'select', 'map',
    'a', 'sprint', 'confirm', 'x', 'jump', 'melee', 'b', 'reload', 'cancel',
    'y', 'enter_vehicle', 'interact',
    'lb', 'weapon_wheel', 'rb', 'cover', 'ls', 'crouch', 'rs', 'look_behind',
    'dpadup', 'dpad_up', 'dpaddown', 'dpad_down',
    'dpadleft', 'dpad_left', 'dpadright', 'dpad_right',
    'focus'
)

# Keys that take a single key only (the first parseable one of a comma list).
$script:SingleKeys = @(
    'lt', 'aim_key', 'rt', 'shoot_key',
    'moveup', 'move_up', 'movedown', 'move_down',
    'moveleft', 'move_left', 'moveright', 'move_right',
    'handbrake', 'rightstickmouse', 'right_stick_mouse'
)

# Layer options, not key bindings: their values are not key names.
$script:ConfigKeys = @(
    'sensitivity', 'mouse_sensitivity', 'invert_y', 'wheel_invert',
    'vehicle_auto_center', 'enabled', 'keyboard_driving'
)

# The trigger keys, whose mouse-button values must not be carried over.
$script:TriggerKeys = @('rt', 'shoot_key', 'lt', 'aim_key')

$script:MouseNames = @(
    'MOUSE1', 'LMB', 'LEFTMOUSE', 'MOUSE2', 'RMB', 'RIGHTMOUSE', 'MOUSE3', 'MMB',
    'MOUSE4', 'XBUTTON1', 'MOUSE5', 'XBUTTON2'
)

$script:NamedKeyNames = @(
    'SPACE', 'SPACEBAR', 'SHIFT', 'LSHIFT', 'LEFT_SHIFT', 'LEFTSHIFT',
    'RSHIFT', 'RIGHT_SHIFT', 'RIGHTSHIFT',
    'CTRL', 'CONTROL', 'LCTRL', 'LCONTROL', 'LEFT_CTRL', 'LEFTCTRL',
    'RCTRL', 'RCONTROL', 'RIGHT_CTRL', 'RIGHTCTRL',
    'ALT', 'MENU', 'LALT', 'LMENU', 'LEFT_ALT', 'LEFTALT',
    'RALT', 'RMENU', 'RIGHT_ALT', 'RIGHTALT',
    'TAB', 'ENTER', 'RETURN', 'ESC', 'ESCAPE', 'BACKSPACE', 'BACK',
    'UP', 'ARROW_UP', 'DOWN', 'ARROW_DOWN', 'LEFT', 'ARROW_LEFT',
    'RIGHT', 'ARROW_RIGHT',
    'CAPSLOCK', 'CAPS', 'INSERT', 'INS', 'DELETE', 'DEL', 'HOME', 'END',
    'PAGEUP', 'PGUP', 'PAGEDOWN', 'PGDN',
    'F1', 'F2', 'F3', 'F4', 'F5', 'F6', 'F7', 'F8', 'F9', 'F10', 'F11', 'F12',
    'NUM0', 'NUMPAD0', 'NUM1', 'NUMPAD1', 'NUM2', 'NUMPAD2', 'NUM3', 'NUMPAD3',
    'NUM4', 'NUMPAD4', 'NUM5', 'NUMPAD5', 'NUM6', 'NUMPAD6', 'NUM7', 'NUMPAD7',
    'NUM8', 'NUMPAD8', 'NUM9', 'NUMPAD9',
    'MINUS', '-', 'EQUALS', 'PLUS', '=', 'COMMA', ',', 'PERIOD', 'DOT', '.',
    'SLASH', '/', 'SEMICOLON', ';', 'LBRACKET', '[', 'RBRACKET', ']',
    'BACKSLASH', '\', 'GRAVE', 'TILDE', '`', 'QUOTE', "'"
)

# --------------------------------------------------------------------------
# Parsing
# --------------------------------------------------------------------------

function Read-Ini {
    <# Reads `key = value` lines, dropping `#` / `;` comments and `[sections]`. #>
    param([string] $Text)

    $entries = New-Object System.Collections.ArrayList
    $lineNo = 0
    foreach ($raw in ($Text -split "`r?`n")) {
        $lineNo++
        $code = ($raw -split '[;#]')[0].Trim()
        if (-not $code -or $code.StartsWith('[')) { continue }
        $eq = $code.IndexOf('=')
        if ($eq -lt 1) { continue }
        $key = $code.Substring(0, $eq).Trim()
        $value = $code.Substring($eq + 1).Trim()
        if (-not $key -or -not $value) { continue }
        [void] $entries.Add([pscustomobject] @{
            Line  = $lineNo
            Key   = $key
            Value = $value
        })
    }
    return $entries
}

function Get-KeyTokenKind {
    <# 'Key', 'Mouse', 'Unbound' or $null, mirroring larp's parse_vk. #>
    param([string] $Token)

    $t = $Token.Trim().ToUpperInvariant()
    if ($t -eq 'NONE' -or $t -eq 'UNBOUND') { return 'Unbound' }
    if ($t.Length -eq 1) {
        $c = $t[0]
        if (($c -ge '0' -and $c -le '9') -or ($c -ge 'A' -and $c -le 'Z')) { return 'Key' }
    }
    if ($t -match '^0X[0-9A-F]{1,2}$') {
        $v = [Convert]::ToInt32($t.Substring(2), 16)
        if ($v -ge 1 -and $v -le 6) { return 'Mouse' }
        return 'Key'
    }
    if ($script:MouseNames -contains $t) { return 'Mouse' }
    if ($script:NamedKeyNames -contains $t) { return 'Key' }
    return $null
}

# --------------------------------------------------------------------------
# Conversion
# --------------------------------------------------------------------------

function Convert-Bindings {
    param(
        [object[]] $Entries,
        [switch] $KeyboardDriving
    )

    $carried = New-Object System.Collections.ArrayList
    $skipped = New-Object System.Collections.ArrayList

    foreach ($entry in $Entries) {
        $key = $entry.Key.ToLowerInvariant()

        if ($script:ConfigKeys -contains $key) {
            if ($key -eq 'sensitivity' -or $key -eq 'mouse_sensitivity') {
                [void] $skipped.Add([pscustomobject] @{
                    Key    = $entry.Key
                    Value  = $entry.Value
                    Reason = 'sensitivity'
                })
                continue
            }
            [void] $carried.Add($entry)
            continue
        }

        $isButton = $script:ButtonKeys -contains $key
        $isSingle = $script:SingleKeys -contains $key
        if (-not $isButton -and -not $isSingle) {
            [void] $skipped.Add([pscustomobject] @{
                Key    = $entry.Key
                Value  = $entry.Value
                Reason = 'unknown-key'
            })
            continue
        }

        $tokens = $entry.Value -split ','
        $bad = @($tokens | Where-Object { -not (Get-KeyTokenKind $_) })
        if ($bad.Count -gt 0) {
            [void] $skipped.Add([pscustomobject] @{
                Key    = $entry.Key
                Value  = $entry.Value
                Reason = 'unknown-value'
                Detail = ($bad | ForEach-Object { $_.Trim() }) -join ', '
            })
            continue
        }

        if ($script:TriggerKeys -contains $key) {
            $mouseBound = @($tokens | Where-Object { (Get-KeyTokenKind $_) -eq 'Mouse' })
            if ($mouseBound.Count -gt 0) {
                [void] $skipped.Add([pscustomobject] @{
                    Key    = $entry.Key
                    Value  = $entry.Value
                    Reason = 'trigger-mouse'
                })
                continue
            }
        }

        if ($isSingle -and $tokens.Count -gt 1) {
            # single_key() keeps the first parseable token only; say so.
            [void] $skipped.Add([pscustomobject] @{
                Key    = $entry.Key
                Value  = $entry.Value
                Reason = 'note-single-key'
                Detail = ($tokens[0]).Trim()
            })
        }

        [void] $carried.Add($entry)
    }

    $lines = New-Object System.Collections.ArrayList
    [void] $lines.Add('; controls.ini for larp, written by tools/bindings-migrate/migrate-bindings.ps1')
    [void] $lines.Add('; Key names are passed through unchanged: larp accepts the VIctory / Darner')
    [void] $lines.Add('; bindings.ini names (A, B, X, Y, LB, RB, LS, RS, Menu, View, DpadUp, MoveUp, ...)')
    [void] $lines.Add('; and comma-separated multi-key values.')
    [void] $lines.Add(';')
    [void] $lines.Add('; larp rewrites this file from the in-game editor (F10 -> Controls), keeping comments.')
    [void] $lines.Add('')
    foreach ($entry in $carried) {
        [void] $lines.Add(('{0} = {1}' -f $entry.Key, $entry.Value))
    }
    if ($KeyboardDriving) {
        [void] $lines.Add('')
        [void] $lines.Add('; At the wheel (cars, boats, bikes, not aircraft) W / S are the gas / brake')
        [void] $lines.Add('; triggers, Shift / Ctrl lean, and the mouse buttons are RB / LB.')
        [void] $lines.Add('keyboard_driving = 1')
    }

    $notes = New-Object System.Collections.ArrayList
    foreach ($s in $skipped) {
        switch ($s.Reason) {
            'sensitivity' {
                [void] $notes.Add(('; {0} = {1} was left out: VIctory measures sensitivity as stick' -f $s.Key, $s.Value))
                [void] $notes.Add(';   deflection per cursor pixel over an 8 ms polling interval, while larp''s')
                [void] $notes.Add(';   `sensitivity` is a multiplier where 1.0 is full stick deflection at about')
                [void] $notes.Add(';   800 counts per second. The number does not carry over. Tune it in game')
                [void] $notes.Add(';   with [ and ], or in F10 -> Controls.')
            }
            'trigger-mouse' {
                [void] $notes.Add(('; {0} = {1} was left out: larp already claims the left / right mouse' -f $s.Key, $s.Value))
                [void] $notes.Add(';   buttons for the right / left trigger, and keeps aim_key / shoot_key as')
                [void] $notes.Add(';   keyboard fallbacks. Binding a trigger to a mouse button here would drop')
                [void] $notes.Add(';   those fallbacks, and with keyboard_driving = 1 it would also stop the mouse')
                [void] $notes.Add(';   from accelerating or braking in a car, because the driving override reads')
                [void] $notes.Add(';   the trigger key from the keyboard only.')
            }
            'unknown-key' {
                [void] $notes.Add(('; {0} = {1} was left out: larp does not read this key name.' -f $s.Key, $s.Value))
            }
            'unknown-value' {
                [void] $notes.Add(('; {0} = {1} was left out: larp cannot parse {2} as a key name.' -f $s.Key, $s.Value, $s.Detail))
            }
            'note-single-key' {
                [void] $notes.Add(('; {0} lists several keys, but larp keeps only the first ({1}).' -f $s.Key, $s.Detail))
            }
        }
    }
    if ($notes.Count -gt 0) {
        [void] $lines.Add('')
        [void] $lines.Add('; --- left out, and why ---')
        foreach ($n in $notes) { [void] $lines.Add($n) }
    }

    return [pscustomobject] @{
        Text    = (($lines -join "`r`n") + "`r`n")
        Carried = $carried
        Skipped = $skipped
    }
}

# --------------------------------------------------------------------------
# Self check
# --------------------------------------------------------------------------

function Invoke-SelfCheck {
    $here = Split-Path -Parent $PSCommandPath
    $fixture = Join-Path $here 'fixtures/victory-nvidia-bindings.ini'
    if (-not (Test-Path -LiteralPath $fixture)) {
        Write-Host "FAIL  fixture missing: $fixture"
        return 1
    }

    $entries = @(Read-Ini (Get-Content -LiteralPath $fixture -Raw))
    $plain = Convert-Bindings -Entries $entries
    $driving = Convert-Bindings -Entries $entries -KeyboardDriving

    $script:CheckFailures = 0
    function Assert-True {
        param([bool] $Condition, [string] $Name)
        if ($Condition) {
            Write-Host "PASS  $Name"
        } else {
            Write-Host "FAIL  $Name"
            $script:CheckFailures++
        }
    }

    $carriedKeys = @($plain.Carried | ForEach-Object { $_.Key.ToLowerInvariant() })

    Assert-True ($entries.Count -eq 21) 'fixture has 21 key lines'
    Assert-True ($carriedKeys.Count -eq 18) '18 keys carried'
    Assert-True ($carriedKeys -notcontains 'sensitivity') 'Sensitivity dropped'
    Assert-True ($carriedKeys -notcontains 'rt') 'RT dropped'
    Assert-True ($carriedKeys -notcontains 'lt') 'LT dropped'
    Assert-True ($carriedKeys -contains 'rs') 'RS carried'
    Assert-True ($plain.Text -match '(?m)^RS = Mouse3\r?$') 'RS = Mouse3 kept verbatim'
    Assert-True ($plain.Text -match '(?m)^A = Shift, Enter\r?$') 'multi-key value kept verbatim'
    Assert-True ($plain.Text -notmatch '(?m)^keyboard_driving') 'no keyboard_driving without the switch'
    Assert-True ($driving.Text -match '(?m)^keyboard_driving = 1\r?$') 'keyboard_driving = 1 with the switch'

    $reasons = @($plain.Skipped | ForEach-Object { $_.Reason })
    $sensNotes = @($reasons | Where-Object { $_ -eq 'sensitivity' })
    $triggerNotes = @($reasons | Where-Object { $_ -eq 'trigger-mouse' })
    Assert-True ($sensNotes.Count -eq 1) 'one sensitivity note'
    Assert-True ($triggerNotes.Count -eq 2) 'two trigger notes'

    # Negative cases: an unknown key name and an unparseable key value.
    $bad = @(Read-Ini @'
NotAKey = Q
Jump = NotAKeyName
'@)
    $badResult = Convert-Bindings -Entries $bad
    $badKeys = @($badResult.Carried | ForEach-Object { $_.Key.ToLowerInvariant() })
    $badReasons = @($badResult.Skipped | ForEach-Object { $_.Reason })
    $unknownKeyNotes = @($badReasons | Where-Object { $_ -eq 'unknown-key' })
    $unknownValueNotes = @($badReasons | Where-Object { $_ -eq 'unknown-value' })
    Assert-True ($badKeys -notcontains 'notakey') 'unknown key name dropped'
    Assert-True ($badKeys -notcontains 'jump') 'unparseable key value dropped'
    Assert-True ($unknownKeyNotes.Count -eq 1) 'unknown key reported'
    Assert-True ($unknownValueNotes.Count -eq 1) 'unknown value reported'

    $failures = $script:CheckFailures
    if ($failures -eq 0) {
        Write-Host ''
        Write-Host 'self check: all checks passed'
        return 0
    }
    Write-Host ''
    Write-Host "self check: $failures check(s) failed"
    return 1
}

# --------------------------------------------------------------------------
# Entry point
# --------------------------------------------------------------------------

if ($SelfCheck) {
    exit (Invoke-SelfCheck)
}

if (-not $InputPath -or -not $OutputPath) {
    Write-Host 'usage: migrate-bindings.ps1 -InputPath <bindings.ini> -OutputPath <controls.ini> [-KeyboardDriving] [-Force]'
    Write-Host '       migrate-bindings.ps1 -SelfCheck'
    exit 2
}
if (-not (Test-Path -LiteralPath $InputPath)) {
    Write-Host "no such file: $InputPath"
    exit 2
}
if ((Test-Path -LiteralPath $OutputPath) -and -not $Force) {
    Write-Host "refusing to overwrite $OutputPath (pass -Force)"
    exit 2
}

$entries = Read-Ini (Get-Content -LiteralPath $InputPath -Raw)
$result = Convert-Bindings -Entries $entries -KeyboardDriving:$KeyboardDriving

$outDir = Split-Path -Parent $OutputPath
if ($outDir -and -not (Test-Path -LiteralPath $outDir)) {
    New-Item -ItemType Directory -Path $outDir -Force | Out-Null
}
[System.IO.File]::WriteAllText($OutputPath, $result.Text, (New-Object System.Text.UTF8Encoding $false))

Write-Host "read    $InputPath ($($entries.Count) key lines)"
Write-Host "carried $($result.Carried.Count)"
foreach ($s in $result.Skipped) {
    Write-Host ("left out {0} = {1} ({2})" -f $s.Key, $s.Value, $s.Reason)
}
Write-Host "wrote   $OutputPath"
exit 0
