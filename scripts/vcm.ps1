# Finds, opens, reads and edits tables in HP Tuners VCM Editor through Windows accessibility.
# Run: pwsh -NoProfile -File vcm.ps1 <command> [args]. Never touches the Flash menu.
param(
    [Parameter(Mandatory)][ValidateSet('status', 'tune', 'copy', 'list', 'find', 'open', 'read', 'set', 'save', 'compare', 'page', 'all', 'learn', 'describe')][string]$Command,
    [string]$Text,          # tune/copy/compare: file path. find: words. open/read/set/describe: name or full path. page: words of a page. all: words, | between alternatives, rpm_limit for an exact phrase.
    [string[]]$Cells,       # set: "row,col=value" using the row/col numbers read prints, for example "3,5=1.02;3,6=1.03". Single setting: just the new value.
    [ValidateSet('main', 'compare', 'differences')][string]$From  # read: which file's numbers, after compare.
)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes
Add-Type @"
using System;using System.Runtime.InteropServices;using System.Text;
public class Win {
 [DllImport("user32.dll")] public static extern IntPtr GetLastActivePopup(IntPtr h);
 [DllImport("user32.dll")] public static extern IntPtr GetDlgItem(IntPtr h,int id);
 [DllImport("user32.dll",CharSet=CharSet.Unicode)] public static extern IntPtr FindWindowEx(IntPtr p,IntPtr a,string c,string t);
 [DllImport("user32.dll",CharSet=CharSet.Unicode)] public static extern int GetClassName(IntPtr h,StringBuilder s,int n);
 [DllImport("user32.dll",CharSet=CharSet.Unicode)] public static extern int GetWindowText(IntPtr h,StringBuilder s,int n);
 [DllImport("user32.dll",CharSet=CharSet.Unicode)] public static extern IntPtr SendMessageTimeout(IntPtr h,uint m,IntPtr w,string l,uint f,uint t,out IntPtr r);
 [DllImport("user32.dll",CharSet=CharSet.Unicode,EntryPoint="SendMessageTimeoutW")] static extern IntPtr ReadText(IntPtr h,uint m,IntPtr w,StringBuilder l,uint f,uint t,out IntPtr r);
 public static string BoxText(IntPtr h){var s=new StringBuilder(4000);IntPtr r;ReadText(h,0x000D,(IntPtr)4000,s,2,1000,out r);return s.ToString();}
 [DllImport("user32.dll")] public static extern bool PostMessage(IntPtr h,uint m,IntPtr w,IntPtr l);
 public static string Class(IntPtr h){var s=new StringBuilder(200);GetClassName(h,s,200);return s.ToString();}
 public static string Text(IntPtr h){var s=new StringBuilder(500);GetWindowText(h,s,500);return s.ToString();}
}
"@
$AE = [System.Windows.Automation.AutomationElement]
$CT = [System.Windows.Automation.ControlType]
$Z = [IntPtr]::Zero
function Say($m) { [Console]::WriteLine($m) }
# A blocked Invoke in another runspace would keep a normal exit waiting.
function Quit($code) { [Console]::Out.Flush(); [Environment]::Exit($code) }
function Fail($m) { Say "ERROR: $m"; Quit 1 }
trap { Fail $_.Exception.Message }

function Cond($prop, $val) { [System.Windows.Automation.PropertyCondition]::new($prop, $val) }
function Pat($el, $name) { $el.GetCurrentPattern(("System.Windows.Automation.${name}Pattern" -as [type])::Pattern) }
function ById($root, $id) { $root.FindFirst('Descendants', (Cond $AE::AutomationIdProperty $id)) }
function OfType($root, $type) { $root.FindAll('Descendants', (Cond $AE::ControlTypeProperty $CT::$type)) }
function WaitFor($seconds, [scriptblock]$test) {
    $sw = [Diagnostics.Stopwatch]::StartNew()
    do { $v = & $test; if ($v) { return $v }; Start-Sleep -Milliseconds 150 } while ($sw.Elapsed.TotalSeconds -lt $seconds)
}

$proc = Get-Process 'VCM Editor' -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne 0 } | Select-Object -First 1
if ($Command -ne 'copy' -and -not $proc) { Fail 'VCM Editor is not running. Ask the user to open it.' }
if ($proc) { $main = $proc.MainWindowHandle }
function Root { $AE::FromHandle($main) }
function Popup { $h = [Win]::GetLastActivePopup($main); if ($h -ne $main -and [Win]::Text($h)) { $h } }
function TuneName { ([Win]::Text($main) -replace '^VCM Editor( - )?', '') }
function NoPopup { $p = Popup; if ($p) { Fail "VCM Editor is waiting on its '$([Win]::Text($p))' window. The user must answer it." } }

function InvokeAsync($el) {
    $ps = [PowerShell]::Create()
    [void]$ps.AddScript({ param($p) try { $p.Invoke() } catch {} }).AddArgument((Pat $el 'Invoke'))
    [void]$ps.BeginInvoke()
}
function MenuItem($name) {
    foreach ($w in $AE::RootElement.FindAll('Children', (Cond $AE::ProcessIdProperty $proc.Id))) {
        $m = OfType $w 'MenuItem' | Where-Object { $_.Current.Name -eq $name } | Select-Object -First 1
        if ($m) { return $m }
    }
}
function Menu($top, $item) {
    if ($top -eq 'Flash') { Fail 'The Flash menu is off limits.' }
    $t = MenuItem $top
    (Pat $t 'ExpandCollapse').Expand(); Start-Sleep -Milliseconds 400
    $m = MenuItem $item
    if (-not $m -or -not $m.Current.IsEnabled) { (Pat $t 'ExpandCollapse').Collapse(); return $false }
    InvokeAsync $m; $true
}

# Local memory, so a repeated question does not need the app. Holds setting names and descriptions, never values.
$memory = Join-Path $HOME '.tune-navigator'
function ListFile {
    # The title cuts long paths. Two tunes could then look the same, so those are not remembered.
    $t = TuneName; $f = if ($t -match '\.hpt$') { Get-Item -LiteralPath $t -ErrorAction SilentlyContinue }
    if ($f) { Join-Path $memory ("list-{0}.txt" -f [Convert]::ToHexString([Security.Cryptography.MD5]::HashData([Text.Encoding]::UTF8.GetBytes("$t|$($f.Length)|$($f.LastWriteTimeUtc.Ticks)")))) }
}
function Paths {
    if (-not (TuneName)) { Fail 'No tune is open.' }
    $file = ListFile
    if ($file -and (Test-Path $file)) { return Get-Content -LiteralPath $file }
    $all = @((Leaves (Navigator '')) | ForEach-Object { $_.Path })
    if ($file -and $all.Count) { [void](New-Item -ItemType Directory -Force $memory); Set-Content -LiteralPath $file $all }
    $all
}
function Match($paths, $text) {
    $sets = @($text -split '\|' | ForEach-Object { , @($_ -split '\s+' | Where-Object { $_ } | ForEach-Object { $_ -replace '_', ' ' }) })
    $paths | Where-Object { $p = $_; foreach ($set in $sets) { if ($set.Count -and -not ($set | Where-Object { $p.IndexOf($_, [StringComparison]::OrdinalIgnoreCase) -lt 0 })) { return $true } } }
}
# "Engine > Fuel > Cutoff, DFCO > RPM Limits > X" sits on page "Engine > Fuel > Cutoff, DFCO".
function PageOf($path) { $a = $path -split ' > '; $a[0..([math]::Max(0, [math]::Min(2, $a.Count - 3)))] -join ' > ' }

function Descriptions {
    $d = @{}; $f = Join-Path $memory 'descriptions.tsv'
    if (Test-Path $f) { foreach ($l in [IO.File]::ReadLines($f)) { $k, $v = $l -split "`t", 2; $d[$k] = $v } }
    $d
}
function SaveDescriptions($d) {
    [void](New-Item -ItemType Directory -Force $memory)
    [IO.File]::WriteAllLines((Join-Path $memory 'descriptions.tsv'), [string[]]($d.Keys | Sort-Object | ForEach-Object { "$_`t$($d[$_])" }))
}

function PageNav {
    $nav = Navigator ''; [void](Leaves $nav)
    # The app ignores the first selection after a new filter.
    (Pat (OfType (ById $nav 'treeView1') 'TreeItem')[0] 'SelectionItem').Select(); Start-Sleep -Milliseconds 300
    $nav
}
# Shows one page and returns a row per setting: name, value, unit and VCM Editor's own description.
function PageRows($nav, $nodes, $page) {
    $req = [System.Windows.Automation.CacheRequest]::new()
    foreach ($x in $AE::NameProperty, $AE::AutomationIdProperty, $AE::NativeWindowHandleProperty, [System.Windows.Automation.ValuePattern]::ValueProperty) { $req.Add($x) }
    $req.TreeScope = 'Subtree'
    $box = [IntPtr](ById $nav 'textBoxParameterDescription').Current.NativeWindowHandle
    $limits = ById $nav 'lblBounds'; $limits = if ($limits) { [IntPtr]$limits.Current.NativeWindowHandle }
    $pane = (ById $nav 'splitContainer1').FindAll('Children', [System.Windows.Automation.Condition]::TrueCondition) | Where-Object { -not (ById $_ 'treeView1') } | Select-Object -First 1
    $rows = [System.Collections.Generic.List[object]]::new()
    function Collect($el) {
        $kid = @{}; foreach ($k in $el.CachedChildren) { if ($k.Cached.AutomationId) { $kid[$k.Cached.AutomationId] = $k } }
        if ($kid.label1) {
            $v = if ($kid.textBox1) { $kid.textBox1 } else { $kid.comboBox1 }
            $rows.Add([pscustomobject]@{ Label = $kid.label1.Cached.Name; Hwnd = [IntPtr]$kid.label1.Cached.NativeWindowHandle; Name = ''; About = ''; Allowed = ''
                Value = if ($v) { $v.GetCachedPropertyValue([System.Windows.Automation.ValuePattern]::ValueProperty) } else { '(table)' }
                Unit = if ($kid.linkLabel1) { $kid.linkLabel1.Cached.Name } })
        } else { foreach ($k in $el.CachedChildren) { Collect $k } }
    }
    function Shot { $rows.Clear(); Collect $pane.GetUpdatedCache($req); $rows.Hwnd -join ',' }
    # The old page stays up for a moment, so wait for a change, then for two equal looks.
    $was = Shot
    (Pat $nodes[$page] 'SelectionItem').Select()
    $sw = [Diagnostics.Stopwatch]::StartNew(); $prev = $null
    do { Start-Sleep -Milliseconds 80; $now = Shot; $done = $now -and $now -eq $prev -and ($now -ne $was -or $sw.ElapsedMilliseconds -gt 1500); $prev = $now } until ($done -or $sw.ElapsedMilliseconds -gt 4000)
    foreach ($r in $rows) {
        # A posted mouse-over makes the app show the description. The real mouse does not move.
        $old = [Win]::BoxText($box); $sw = [Diagnostics.Stopwatch]::StartNew()
        [void][Win]::PostMessage($r.Hwnd, 0x0200, $Z, [IntPtr]0x00050005)
        do { [Threading.Thread]::Sleep(8); $t = [Win]::BoxText($box) } while ($t -eq $old -and $sw.ElapsedMilliseconds -lt 300)
        if ($t -ne $old -and $t -match '(?s)^\[\w+\] \d+ - (.+?): ?(.*)$') { $r.Name = $Matches[1]; $r.About = ($Matches[2] -replace '\s+', ' ').Trim(); if ($limits) { $r.Allowed = [Win]::BoxText($limits) } }
    }
    $rows
}
function PickFile($top, $item, $file) {
    NoPopup
    if (-not (Menu $top $item)) { Fail "$top > $item is disabled." }
    $d = WaitFor 8 { Popup }
    if (-not $d) { Fail 'The Open window did not appear.' }
    if ([Win]::Text($d) -ne 'Open') { Fail "VCM Editor asks: '$([Win]::Text($d))'. The user must answer it." }
    Start-Sleep -Milliseconds 400
    $e = [Win]::FindWindowEx([Win]::FindWindowEx([Win]::GetDlgItem($d, 1148), $Z, 'ComboBox', $null), $Z, 'Edit', $null)
    if ($e -eq $Z) { Fail 'File name box not found.' }
    $r = $Z
    [void][Win]::SendMessageTimeout($e, 0x000C, $Z, $file, 2, 3000, [ref]$r)
    [void][Win]::PostMessage([Win]::GetDlgItem($d, 1), 0x00F5, $Z, $Z)
}

function Navigator($filter) {
    NoPopup
    if (-not (TuneName)) { Fail 'No tune is open.' }
    if (-not (ById (Root) 'ParameterNavigatorForm')) { [void](Menu 'Edit' 'Navigator') }
    $nav = WaitFor 8 { ById (Root) 'ParameterNavigatorForm' }
    if (-not $nav) { Fail 'The Navigator window did not open.' }
    # These buttons hide settings by type, group and Basic/Advanced. One left off would look like "not in this car".
    foreach ($b in OfType (ById $nav 'toolStripParameters') 'CheckBox') {
        $t = Pat $b 'Toggle'
        if ($t.Current.ToggleState -eq 'Off') { $t.Toggle(); if (-not $script:told) { $script:told = $true; Say 'note: a Navigator filter was hiding settings, turned it on' } }
    }
    (Pat (ById $nav 'txtSearchFilter') 'Value').SetValue($filter); Start-Sleep -Milliseconds $(if ($filter) { 250 } else { 700 })
    # Second button of the tree toolbar is "Expand All".
    (Pat (OfType (ById $nav 'toolStripTreeView') 'Button')[1] 'Invoke').Invoke()
    Start-Sleep -Milliseconds $(if ($filter) { 100 } else { 1500 })
    $nav
}
function Leaves($win) {
    $req = [System.Windows.Automation.CacheRequest]::new()
    $req.Add($AE::NameProperty); $req.TreeScope = 'Subtree'
    $req.TreeFilter = Cond $AE::ControlTypeProperty $CT::TreeItem
    $out = [System.Collections.Generic.List[object]]::new(); $script:nodes = @{}
    function Walk($el, $prefix) {
        foreach ($k in $el.CachedChildren) {
            $p = if ($prefix) { "$prefix > $($k.Cached.Name)" } else { $k.Cached.Name }
            $script:nodes[$p] = $k
            if ($k.CachedChildren.Count) { Walk $k $p } else { $out.Add([pscustomobject]@{ Path = $p; El = $k }) }
        }
    }
    Walk ((ById $win 'treeView1').GetUpdatedCache($req)) ''
    , $out
}

# Opens a setting. Returns the table grid, or the value box and label of a single setting.
function OpenSetting($wanted) {
    # A few tunes hold two settings with the same full path; " #2" picks the second.
    $pick = 0
    if ($wanted -match '^(.+) #(\d+)$') { $wanted = $Matches[1]; $pick = [int]$Matches[2] }
    $name = ($wanted -split ' > ')[-1].Trim()
    $isHit = { $_ -eq $wanted -or ($wanted -notmatch ' > ' -and ($_ -split ' > ')[-1] -eq $name) }
    $known = @(Paths | Where-Object $isHit)
    if ($known.Count -eq 0) { Fail "Not in this tune: $wanted" }
    if ($pick -gt $known.Count) { Fail "Only $($known.Count) match: $wanted" }
    if ($known.Count -gt 1 -and -not $pick) {
        Say 'SEVERAL MATCHES, use one of these:'
        foreach ($g in $known | Group-Object) { if ($g.Count -eq 1) { Say $g.Name } else { 1..$g.Count | ForEach-Object { Say "$($g.Name) #$_" } } }
        Quit 2
    }
    $nav = Navigator $name
    $hits = WaitFor 5 { $h = @((Leaves $nav) | Where-Object { $_.Path | Where-Object $isHit }); if ($h.Count -eq $known.Count) { , $h } }
    if (-not $hits) { Fail "Navigator did not show it: $wanted" }
    $hit = $hits[[math]::Max(0, $pick - 1)]
    (Pat $hit.El 'ScrollItem').ScrollIntoView()
    # Without a selection change through the parent, the pane keeps showing the previous page.
    (Pat (OfType (ById $nav 'treeView1') 'TreeItem')[0] 'SelectionItem').Select(); Start-Sleep -Milliseconds 250
    (Pat $hit.El 'SelectionItem').Select()
    $script:quiet = 0
    $shown = WaitFor 4 {
        $f = ById $nav 'TableEditorForm'
        if ($f -and $f.Current.Name.EndsWith("- $name")) { return @{ Path = $hit.Path; Nav = $nav; Form = $f; Grid = (Pat (OfType $f 'Table')[0] 'Grid') } }
        # One value alone on the page is the setting itself. Twins with the same name get longer, a table may still come.
        $n = $nav.FindAll('Descendants', (Cond $AE::AutomationIdProperty 'textBox1')).Count + $nav.FindAll('Descendants', (Cond $AE::AutomationIdProperty 'comboBox1')).Count
        if (-not $f -and $n -eq 1 -and ++$script:quiet -ge $(if ($known.Count -gt 1) { 8 } else { 2 })) { return @{ Path = $hit.Path; Nav = $nav } }
    }
    if (-not $shown) { Fail "VCM Editor did not show it: $wanted" }
    $shown
}
function CellPat($grid, $r, $c) { Pat ($grid.GetItem($r, $c)) 'Value' }
function Cell($grid, $r, $c) { (CellPat $grid $r $c).Current.Value }

switch ($Command) {
    'status' {
        Say "tune: $(if (TuneName) { TuneName } else { 'none open' })"
        $p = Popup; if ($p) { Say "waiting on window: $([Win]::Text($p))" }
    }
    'copy' {
        $src = Get-Item -LiteralPath $Text
        $base = $src.BaseName -replace ' v\d+$', ''; $n = 1
        while (Test-Path -LiteralPath ($dst = Join-Path $src.DirectoryName "$base v$n.hpt")) { $n++ }
        Copy-Item -LiteralPath $src.FullName $dst
        (Get-Item -LiteralPath $dst).IsReadOnly = $false
        Say $dst
    }
    'tune' {
        $file = (Resolve-Path -LiteralPath $Text).Path
        PickFile 'File' 'Open' $file
        # The app cuts long paths in its title, so compare the visible part.
        if (-not (WaitFor 15 { $t = TuneName; $t.Length -gt 3 -and $file.StartsWith($t) -and -not (Popup) })) { $p = Popup; Fail "The tune did not open.$(if ($p) { " Window showing: '$([Win]::Text($p))'" })" }
        Say "opened: $file"
    }
    'list' { Paths | ForEach-Object { Say $_ } }
    'find' {
        $hits = @(Match (Paths) $Text)
        Say "$($hits.Count) matches"
        $hits | Select-Object -First 40 | ForEach-Object { Say $_ }
        if ($hits.Count -gt 40) { Say "... $($hits.Count - 40) more. Use more words." }
    }
    'page' {
        $pages = @(Paths | ForEach-Object { PageOf $_ } | Select-Object -Unique)
        $hit = @($pages | Where-Object { $_ -eq $Text })
        if (-not $hit) { $hit = @(Match $pages $Text) }
        if (-not $hit) { $hit = @(Match (Paths) $Text | ForEach-Object { PageOf $_ } | Select-Object -Unique) }
        if ($hit.Count -eq 0) { Fail "Not in this tune: $Text" }
        if ($hit.Count -gt 1) { Say 'SEVERAL PAGES, use one of these:'; $hit | ForEach-Object { Say $_ }; Quit 2 }
        $nav = PageNav
        Say "page: $($hit[0])"; Say "setting`tvalue`tunit`tallowed`tabout"
        foreach ($r in PageRows $nav $nodes $hit[0]) { Say "$(if ($r.Name) { $r.Name } else { $r.Label })`t$($r.Value)`t$($r.Unit)`t$($r.Allowed)`t$($r.About)" }
    }
    'all' {
        $hits = @(Match (Paths) $Text)
        if (-not $hits) { Fail "Not in this tune: $Text" }
        $groups = @($hits | Group-Object { PageOf $_ })
        if ($groups.Count -gt 12) { Fail "$($hits.Count) settings on $($groups.Count) pages. Use more words." }
        $nav = PageNav
        Say "$($hits.Count) settings on $($groups.Count) pages"
        # Fewest matches first, so the main page is the one left on screen.
        foreach ($g in $groups | Sort-Object Count) {
            $want = $g.Group | ForEach-Object { ($_ -split ' > ')[-1] }
            Say "page: $($g.Name)"
            $rows = @(PageRows $nav $nodes $g.Name)
            foreach ($n in $want | Select-Object -Unique) {
                $r = @($rows | Where-Object Name -eq $n)
                if ($r) { $r | ForEach-Object { Say "$n`t$($_.Value)`t$($_.Unit)`t$($_.Allowed)`t$($_.About)" } } else { Say "$n`t(not read, use open)" }
            }
        }
    }
    'learn' {
        $paths = @(Paths); $about = Descriptions; $before = $about.Count; $seen = 0; $missing = @()
        $nav = PageNav
        foreach ($g in $paths | Group-Object { PageOf $_ }) {
            $rows = @(PageRows $nav $nodes $g.Name)
            foreach ($path in $g.Group) {
                $r = $rows | Where-Object Name -eq ($path -split ' > ')[-1] | Select-Object -First 1
                if ($r) { $seen++; if ($r.About) { $about[$path] = $r.About } } else { $missing += $path }
            }
        }
        SaveDescriptions $about
        Say "read $seen of $($paths.Count) settings, $($about.Count - $before) new descriptions"
        $missing | ForEach-Object { Say "not read: $_" }
    }
    'describe' {
        $hits = @(Paths | Where-Object { $_ -eq $Text -or ($_ -split ' > ')[-1] -eq $Text } | Select-Object -Unique)
        if (-not $hits) { Fail "Not in this tune: $Text" }
        $about = Descriptions
        foreach ($h in $hits) { Say "$h`t$(if ($about[$h]) { $about[$h] } else { 'No description remembered. Run page or learn.' })" }
    }
    'open' {
        $s = OpenSetting $Text
        Say "path: $($s.Path)"
        if (-not $s.Grid) { Say 'type: single setting'; break }
        # Toolbar buttons have no names. Order: single, horizontal split, vertical split, ...
        $bar = @((ById $s.Form 'toolStrip2').FindAll('Children', [System.Windows.Automation.Condition]::TrueCondition))
        if ($bar.Count -ge 2 -and $bar[1].Current.ControlType -eq $CT::Button) { InvokeAsync $bar[1]; Start-Sleep -Milliseconds 500 }
        Say "type: table, $($s.Grid.Current.RowCount - 1) x $($s.Grid.Current.ColumnCount - 1)"
    }
    'read' {
        $s = OpenSetting $Text
        Say "path: $($s.Path)"
        if ($From) {
            if (-not $s.Grid) { Fail '-From only works on tables.' }
            # Unnamed buttons in fixed order: open, save, print, add favorite, remove favorite, main, compare, differences.
            $b = (OfType (ById $s.Form 'toolStrip1') 'Button')[5 + @('main', 'compare', 'differences').IndexOf($From)]
            if (-not $b.Current.IsEnabled) { Fail 'No compare file is open, or this table is the same in both.' }
            InvokeAsync $b; Start-Sleep -Milliseconds 700
            Say "numbers from: $From"
        }
        if ($s.Grid) {
            $nr = $s.Grid.Current.RowCount; $nc = $s.Grid.Current.ColumnCount
            Say ("row\col`t" + ((0..($nc - 1)) -join "`t"))
            for ($r = 0; $r -lt $nr; $r++) { Say ("$r`t" + ((0..($nc - 1) | ForEach-Object { Cell $s.Grid $r $_ }) -join "`t")) }
            $labels = OfType $s.Form 'Text' | ForEach-Object { $_.Current.Name } | Where-Object { $_ } | Select-Object -Unique
            if ($labels) { Say "labels: $($labels -join ' | ')" }
        } else {
            Say 'page values (labels are short forms of the setting name):'
            $up = [System.Windows.Automation.TreeWalker]::ControlViewWalker
            foreach ($id in 'textBox1', 'comboBox1') {
                foreach ($e in $s.Nav.FindAll('Descendants', (Cond $AE::AutomationIdProperty $id))) {
                    $row = $up.GetParent($e); $lab = ById $row 'label1'; $unit = ById $row 'linkLabel1'
                    if ($lab) { Say "$($lab.Current.Name)`t$((Pat $e 'Value').Current.Value)`t$(if ($unit) { $unit.Current.Name })" }
                }
            }
        }
    }
    'set' {
        if ((TuneName) -notmatch ' v\d+\.hpt$') { Fail "Only edits a versioned copy such as 'my car v1.hpt'. Open now: $(TuneName). Run copy, then tune. A path too long for the title bar also stops here." }
        $s = OpenSetting $Text
        if ($s.Path -match '^Operating System > ') { Fail 'Operating system patches can brick the computer. The user makes that change.' }
        if (-not $s.Grid) {
            $new = "$Cells".Trim()
            $box = $s.Nav.FindAll('Descendants', (Cond $AE::AutomationIdProperty 'textBox1')); $pick = $s.Nav.FindAll('Descendants', (Cond $AE::AutomationIdProperty 'comboBox1'))
            if ($box.Count + $pick.Count -ne 1) { Fail "Expected one value on the page, found $($box.Count + $pick.Count). Nothing was changed." }
            if ($box.Count) {
                if ($new -notmatch '^-?\d+(\.\d+)?$') { Fail "Not a number: $new" }
                $old = (Pat $box[0] 'Value').Current.Value; $h = [IntPtr]$box[0].Current.NativeWindowHandle
                function Enter-Value($v) {
                    (Pat $box[0] 'Value').SetValue($v)
                    foreach ($m in 0x0100, 0x0101) { [void][Win]::PostMessage($h, $m, [IntPtr]13, $Z) }  # Enter, sent to this box only
                    Start-Sleep -Milliseconds 300; NoPopup
                    # The box shows any typed text. Only leaving and coming back shows what the app accepted.
                    $script:s = OpenSetting $Text; $script:box = $s.Nav.FindAll('Descendants', (Cond $AE::AutomationIdProperty 'textBox1')); $script:h = [IntPtr]$box[0].Current.NativeWindowHandle
                    (Pat $box[0] 'Value').Current.Value
                }
                $shown = Enter-Value $new
                $places = if ($old -match '\.(\d+)$') { $Matches[1].Length } else { 0 }
                if ([math]::Abs([double]$shown - [double]$new) -gt [math]::Pow(10, -$places)) { [void](Enter-Value $old); Fail "It shows $shown instead of $new. Put the old value $old back." }
            } else {
                $old = (Pat $pick[0] 'Value').Current.Value
                (Pat $pick[0] 'ExpandCollapse').Expand(); Start-Sleep -Milliseconds 300
                $items = OfType $pick[0] 'ListItem'; $item = $items | Where-Object { $_.Current.Name -eq $new } | Select-Object -First 1
                if ($item) { (Pat $item 'SelectionItem').Select() }
                (Pat $pick[0] 'ExpandCollapse').Collapse(); Start-Sleep -Milliseconds 300
                if (-not $item) { Fail "No choice named '$new'. Choices: $(($items | ForEach-Object { $_.Current.Name }) -join ', ')" }
                $shown = (Pat $pick[0] 'Value').Current.Value
                if ($shown -ne $new) { Fail "It shows '$shown' instead of '$new'." }
            }
            Say "path: $($s.Path)"; Say "old: $old"; Say "new: $shown"; Say 'NOT SAVED YET. Run save.'; Quit 0
        }
        $todo = foreach ($c in $Cells -split ';' | Where-Object { $_ }) {
            if ($c -notmatch '^\s*(\d+)\s*,\s*(\d+)\s*=\s*(-?\d+(\.\d+)?)\s*$') { Fail "Bad cell: $c" }
            $r = [int]$Matches[1]; $k = [int]$Matches[2]
            if ($r -lt 1 -or $k -lt 1 -or $r -ge $s.Grid.Current.RowCount -or $k -ge $s.Grid.Current.ColumnCount) { Fail "Cell $r,$k is an axis or outside the table." }
            [pscustomobject]@{ R = $r; C = $k; Old = (Cell $s.Grid $r $k); New = [double]$Matches[3] }
        }
        $done = @()
        foreach ($t in $todo) {
            (CellPat $s.Grid $t.R $t.C).SetValue($t.New.ToString([cultureinfo]::InvariantCulture)); Start-Sleep -Milliseconds 60
            $done += $t
            $shown = Cell $s.Grid $t.R $t.C
            $places = if ($t.Old -match '\.(\d+)$') { $Matches[1].Length } else { 0 }
            if ([math]::Abs([double]$shown - $t.New) -gt [math]::Pow(10, -$places)) {
                foreach ($u in $done) { (CellPat $s.Grid $u.R $u.C).SetValue($u.Old) }
                Fail "Cell $($t.R),$($t.C) shows $shown instead of $($t.New). Put all old values back. Nothing was saved."
            }
        }
        Say "path: $($s.Path)"; Say "row`tcol`told`tnew"
        foreach ($t in $todo) { Say "$($t.R)`t$($t.C)`t$($t.Old)`t$(Cell $s.Grid $t.R $t.C)" }
        Say 'NOT SAVED YET. Run save.'
    }
    'save' {
        $file = TuneName
        if ($file -notmatch ' v\d+\.hpt$') { Fail "Only saves a versioned copy. Open now: $file" }
        NoPopup
        $h = (Get-FileHash -LiteralPath $file).Hash
        if (-not (Menu 'File' 'Save')) { Fail 'Save is greyed out in VCM Editor. Nothing was saved.' }
        $ok = WaitFor 10 { (Get-FileHash -LiteralPath $file -ErrorAction SilentlyContinue).Hash -notin $null, $h }
        if (-not $ok) { $p = Popup; Fail "The file did not change on disk.$(if ($p) { " Window showing: '$([Win]::Text($p))'" })" }
        Say "saved: $file"
    }
    'compare' {
        PickFile 'Compare' 'Open Compare File' (Resolve-Path -LiteralPath $Text).Path
        Start-Sleep -Seconds 2
        if (-not (WaitFor 12 { -not (Popup) })) { NoPopup }
        if (-not (Menu 'Compare' 'View Comparison Log')) { Fail 'The compare file did not load.' }
        $log = WaitFor 10 { ById (Root) 'ComparisonLogForm' }
        if (-not $log) { NoPopup; Fail 'The comparison log did not open.' }
        (Pat (OfType $log 'Button' | Where-Object { $_.Current.Name -eq 'Expand All' }) 'Invoke').Invoke(); Start-Sleep -Milliseconds 1000
        $diff = Leaves $log
        Say "$($diff.Count) settings differ"
        $diff | ForEach-Object { Say $_.Path }
    }
}
Quit 0
