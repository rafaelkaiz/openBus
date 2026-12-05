# Draws the openBus icon and wordmark and writes every icon file the builds use:
#   assets/icons/app/openbus{,-macos,-ios}.svg, openbus-256.png, openbus-512.png,
#   openbus.ico, openbus.icns, launcher/ui/logo.svg, the Android launcher icons,
#   the Apple AppIcon / AppLogo PNGs and the assets/logos/openbus-wordmark-*.svg files.
# The artwork is a list of simple shapes, rendered both as SVG and (with GDI+) as PNG,
# so it needs nothing but Windows PowerShell:  powershell -File scripts\make-icons.ps1
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$root = Split-Path -Parent $PSScriptRoot
$utf8 = New-Object System.Text.UTF8Encoding($false)

# ---------------------------------------------------------------- palette
$C = @{
    bgTop = '#24395E'; bgBot = '#0D1626'
    body = '#FFFFFF'; bodyBot = '#D9DFE9'
    dark = '#0E1626'; glassTop = '#3A5585'; glassBot = '#15223B'
    accent = '#F78034'; trim = '#2A3448'; slat = '#9AA6B8'; wheel = '#0A101B'
}

# ---------------------------------------------------------------- artwork (1024 x 1024)
# rr = rounded rectangle, poly = polygon, ell = ellipse, curve = stroked cubic bezier.
# fill is a colour or @(top, bottom) for a vertical gradient; a = opacity.
$bus = @(
    @{ t='ell';   x=512; y=828; rx=300; ry=24; fill='#000000'; a=0.35 }
    @{ t='rr';    x=300; y=724; w=96;  h=96;  r=24; fill=$C.wheel }
    @{ t='rr';    x=628; y=724; w=96;  h=96;  r=24; fill=$C.wheel }
    @{ t='curve'; p=@(270,300, 214,292, 196,318, 196,362); sw=18; fill=$C.body }
    @{ t='curve'; p=@(754,300, 810,292, 828,318, 828,362); sw=18; fill=$C.body }
    @{ t='rr';    x=172; y=350; w=48;  h=104; r=18; fill=$C.body }
    @{ t='rr';    x=804; y=350; w=48;  h=104; r=18; fill=$C.body }
    @{ t='rr';    x=262; y=196; w=500; h=580; r=96; fill=@($C.body, $C.bodyBot) }
    @{ t='rr';    x=318; y=236; w=388; h=72;  r=20; fill=$C.dark }
    @{ t='rr';    x=342; y=258; w=120; h=28;  r=12; fill=$C.accent }
    @{ t='rr';    x=478; y=258; w=84;  h=28;  r=12; fill=$C.accent }
    @{ t='rr';    x=578; y=258; w=104; h=28;  r=12; fill=$C.accent }
    @{ t='rr';    x=300; y=336; w=424; h=252; r=40; fill=@($C.glassTop, $C.glassBot) }
    @{ t='poly';  p=@(470,348, 566,348, 436,576, 340,576); fill='#FFFFFF'; a=0.13 }
    @{ t='poly';  p=@(590,348, 622,348, 492,576, 460,576); fill='#FFFFFF'; a=0.09 }
    @{ t='rr';    x=306; y=626; w=104; h=52;  r=24; fill=$C.accent }
    @{ t='rr';    x=614; y=626; w=104; h=52;  r=24; fill=$C.accent }
    @{ t='rr';    x=322; y=638; w=36;  h=28;  r=12; fill='#FFFFFF'; a=0.55 }
    @{ t='rr';    x=666; y=638; w=36;  h=28;  r=12; fill='#FFFFFF'; a=0.55 }
    @{ t='rr';    x=452; y=634; w=120; h=16;  r=8;  fill=$C.slat }
    @{ t='rr';    x=472; y=660; w=80;  h=12;  r=6;  fill=$C.slat }
    @{ t='rr';    x=282; y=710; w=460; h=44;  r=22; fill=$C.trim }
)

# Variants: background shape and how much the bus is scaled about the centre.
$variants = @{
    win = @{ bg=@{ x=24;  y=24;  w=976;  h=976;  r=200 }; s=1.0 }
    mac = @{ bg=@{ x=100; y=100; w=824;  h=824;  r=185 }; s=0.8 }
    ios = @{ bg=@{ x=0;   y=0;   w=1024; h=1024; r=0   }; s=1.0 }
}

# ---------------------------------------------------------------- SVG
function Format-N([double]$v) { $v.ToString('0.##', [Globalization.CultureInfo]::InvariantCulture) }
function Get-SvgFill($e, $defs, [ref]$n) {
    if ($e.fill -is [array]) {
        $id = "g$($n.Value)"; $n.Value++
        [void]$defs.Add("<linearGradient id=`"$id`" x1=`"0`" y1=`"0`" x2=`"0`" y2=`"1`"><stop offset=`"0`" stop-color=`"$($e.fill[0])`"/><stop offset=`"1`" stop-color=`"$($e.fill[1])`"/></linearGradient>")
        return "url(#$id)"
    }
    return $e.fill
}
function New-IconSvg($v) {
    $defs = New-Object System.Collections.ArrayList; $n = 0; $body = New-Object System.Collections.ArrayList
    $bg = $v.bg.Clone(); $bg.t = 'rr'; $bg.fill = @($C.bgTop, $C.bgBot)
    $all = @(@{ e=$bg; inner=$false }) + ($bus | ForEach-Object { @{ e=$_; inner=$true } })
    foreach ($it in $all) {
        $e = $it.e; $f = Get-SvgFill $e $defs ([ref]$n)
        $op = if ($e.a) { " opacity=`"$(Format-N $e.a)`"" } else { '' }
        $s = switch ($e.t) {
            'rr'    { "<rect x=`"$($e.x)`" y=`"$($e.y)`" width=`"$($e.w)`" height=`"$($e.h)`" rx=`"$($e.r)`" fill=`"$f`"$op/>" }
            'ell'   { "<ellipse cx=`"$($e.x)`" cy=`"$($e.y)`" rx=`"$($e.rx)`" ry=`"$($e.ry)`" fill=`"$f`"$op/>" }
            'poly'  { "<polygon points=`"$(($e.p -join ' '))`" fill=`"$f`"$op/>" }
            'curve' { $p = $e.p; "<path d=`"M$($p[0]) $($p[1])C$($p[2]) $($p[3]) $($p[4]) $($p[5]) $($p[6]) $($p[7])`" fill=`"none`" stroke=`"$f`" stroke-width=`"$($e.sw)`" stroke-linecap=`"round`"$op/>" }
        }
        [void]$body.Add(@{ s=$s; inner=$it.inner })
    }
    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine('<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" viewBox="0 0 1024 1024">')
    [void]$sb.AppendLine("<defs>$($defs -join '')</defs>")
    [void]$sb.AppendLine($body[0].s)
    $g = if ($v.s -ne 1) { "<g transform=`"translate(512 512) scale($(Format-N $v.s)) translate(-512 -512)`">" } else { '<g>' }
    [void]$sb.AppendLine($g)
    foreach ($b in $body | Select-Object -Skip 1) { [void]$sb.AppendLine($b.s) }
    [void]$sb.AppendLine('</g>')
    [void]$sb.Append('</svg>')
    $sb.ToString() + "`n"
}

# ---------------------------------------------------------------- GDI+
function ConvertTo-Color([string]$hex, [double]$a = 1) {
    $c = [Drawing.ColorTranslator]::FromHtml($hex)
    [Drawing.Color]::FromArgb([int][math]::Round(255 * $a), $c)
}
function New-RoundRectPath($x, $y, $w, $h, $r) {
    $p = New-Object Drawing.Drawing2D.GraphicsPath
    if ($r -le 0) { $p.AddRectangle((New-Object Drawing.RectangleF($x, $y, $w, $h))); return $p }
    $d = 2 * $r
    $p.AddArc($x, $y, $d, $d, 180, 90); $p.AddArc($x + $w - $d, $y, $d, $d, 270, 90)
    $p.AddArc($x + $w - $d, $y + $h - $d, $d, $d, 0, 90); $p.AddArc($x, $y + $h - $d, $d, $d, 90, 90)
    $p.CloseFigure(); $p
}
function New-Brush($e, $y, $h) {
    $a = if ($e.a) { $e.a } else { 1 }
    if ($e.fill -is [array]) {
        $r = New-Object Drawing.RectangleF(0, ($y - 1), 10, ($h + 2))
        return New-Object Drawing.Drawing2D.LinearGradientBrush($r, (ConvertTo-Color $e.fill[0] $a), (ConvertTo-Color $e.fill[1] $a), 90.0)
    }
    New-Object Drawing.SolidBrush (ConvertTo-Color $e.fill $a)
}
function Write-Shape($g, $e) {
    switch ($e.t) {
        'rr'   { $p = New-RoundRectPath $e.x $e.y $e.w $e.h $e.r; $b = New-Brush $e $e.y $e.h; $g.FillPath($b, $p) }
        'ell'  { $b = New-Brush $e 0 0; $g.FillEllipse($b, ($e.x - $e.rx), ($e.y - $e.ry), (2 * $e.rx), (2 * $e.ry)) }
        'poly' { $b = New-Brush $e 0 0; $pts = for ($i = 0; $i -lt $e.p.Count; $i += 2) { New-Object Drawing.PointF($e.p[$i], $e.p[$i + 1]) }; $g.FillPolygon($b, [Drawing.PointF[]]$pts) }
        'curve' {
            $a = if ($e.a) { $e.a } else { 1 }
            $pen = New-Object Drawing.Pen((ConvertTo-Color $e.fill $a), $e.sw)
            $pen.StartCap = 'Round'; $pen.EndCap = 'Round'; $p = $e.p
            $g.DrawBezier($pen, $p[0], $p[1], $p[2], $p[3], $p[4], $p[5], $p[6], $p[7])
        }
    }
}
function New-IconBitmap($v, [int]$size) {
    # draw at 4x (at most 2048) and scale down: GDI+ antialiasing alone looks soft at small sizes
    $work = [math]::Min(2048, [math]::Max(1024, $size * 4))
    $bmp = New-Object Drawing.Bitmap($work, $work, [Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = 'AntiAlias'; $g.PixelOffsetMode = 'HighQuality'; $g.Clear([Drawing.Color]::Transparent)
    $g.ScaleTransform($work / 1024, $work / 1024)
    $bg = $v.bg.Clone(); $bg.t = 'rr'; $bg.fill = @($C.bgTop, $C.bgBot)
    Write-Shape $g $bg
    if ($v.s -ne 1) { $g.TranslateTransform(512, 512); $g.ScaleTransform($v.s, $v.s); $g.TranslateTransform(-512, -512) }
    foreach ($e in $bus) { Write-Shape $g $e }
    $g.Dispose()
    if ($work -eq $size) { return $bmp }
    $out = New-Object Drawing.Bitmap($size, $size, [Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [Drawing.Graphics]::FromImage($out)
    $g.InterpolationMode = 'HighQualityBicubic'; $g.PixelOffsetMode = 'HighQuality'; $g.CompositingQuality = 'HighQuality'
    $g.Clear([Drawing.Color]::Transparent)
    $attr = New-Object Drawing.Imaging.ImageAttributes; $attr.SetWrapMode('TileFlipXY')
    $g.DrawImage($bmp, (New-Object Drawing.Rectangle(0, 0, $size, $size)), 0, 0, $work, $work, 'Pixel', $attr)
    $g.Dispose(); $bmp.Dispose(); $out
}
function Get-PngBytes($v, [int]$size, [switch]$Opaque) {
    $bmp = New-IconBitmap $v $size
    if ($Opaque) {   # iOS icons must not have an alpha channel
        $o = New-Object Drawing.Bitmap($size, $size, [Drawing.Imaging.PixelFormat]::Format24bppRgb)
        $g = [Drawing.Graphics]::FromImage($o); $g.Clear((ConvertTo-Color $C.bgBot)); $g.DrawImage($bmp, 0, 0, $size, $size); $g.Dispose(); $bmp.Dispose(); $bmp = $o
    }
    $ms = New-Object IO.MemoryStream; $bmp.Save($ms, [Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose(); $ms.ToArray()
}
function Save-Bytes($rel, [byte[]]$bytes) {
    $path = Join-Path $root $rel; New-Item -ItemType Directory -Force (Split-Path $path) | Out-Null
    [IO.File]::WriteAllBytes($path, $bytes); Write-Host "  $rel"
}
function Save-Text($rel, $text) {
    $path = Join-Path $root $rel; New-Item -ItemType Directory -Force (Split-Path $path) | Out-Null
    [IO.File]::WriteAllText($path, $text, $utf8); Write-Host "  $rel"
}

# ---------------------------------------------------------------- ICO / ICNS containers
function New-Ico($v, [int[]]$sizes) {
    $pngs = foreach ($s in $sizes) { , (Get-PngBytes $v $s) }
    $ms = New-Object IO.MemoryStream; $w = New-Object IO.BinaryWriter($ms)
    $w.Write([uint16]0); $w.Write([uint16]1); $w.Write([uint16]$sizes.Count)
    $off = 6 + 16 * $sizes.Count
    for ($i = 0; $i -lt $sizes.Count; $i++) {
        $d = if ($sizes[$i] -ge 256) { 0 } else { $sizes[$i] }
        $w.Write([byte]$d); $w.Write([byte]$d); $w.Write([byte]0); $w.Write([byte]0)
        $w.Write([uint16]1); $w.Write([uint16]32); $w.Write([uint32]$pngs[$i].Length); $w.Write([uint32]$off)
        $off += $pngs[$i].Length
    }
    foreach ($p in $pngs) { $w.Write($p) }
    $w.Flush(); $ms.ToArray()
}
function Write-BE([IO.BinaryWriter]$w, [uint32]$n) { $b = [BitConverter]::GetBytes($n); [array]::Reverse($b); $w.Write($b) }
function New-Icns($v) {
    $types = [ordered]@{ icp4=16; icp5=32; icp6=64; ic07=128; ic08=256; ic09=512; ic10=1024; ic11=32; ic12=64; ic13=256; ic14=512 }
    $cache = @{}
    $ms = New-Object IO.MemoryStream; $w = New-Object IO.BinaryWriter($ms)
    foreach ($t in $types.Keys) {
        $s = $types[$t]; if (-not $cache[$s]) { $cache[$s] = Get-PngBytes $v $s }
        $w.Write([Text.Encoding]::ASCII.GetBytes($t)); Write-BE $w ([uint32]($cache[$s].Length + 8)); $w.Write($cache[$s])
    }
    $w.Flush(); $body = $ms.ToArray()
    $ms2 = New-Object IO.MemoryStream; $w2 = New-Object IO.BinaryWriter($ms2)
    $w2.Write([Text.Encoding]::ASCII.GetBytes('icns')); Write-BE $w2 ([uint32]($body.Length + 8)); $w2.Write($body); $w2.Flush()
    $ms2.ToArray()
}

# ---------------------------------------------------------------- wordmark (1142 x 303)
# Geometric letters drawn as round-capped strokes: "open" in the text colour, "Bus" in orange.
$sw = 36
$open = @(
    'M90 121A52 52 0 1 1 90 225A52 52 0 1 1 90 121Z'                       # o
    'M202 121V275M202 173A52 52 0 1 1 306 173A52 52 0 1 1 202 173'           # p
    'M366 173H470A52 52 0 1 0 457.83 206.42'                                 # e
    'M530 121V225M530 173A52 52 0 0 1 634 173V225'                           # n
)
$busWord = @(
    'M700 55V225M700 55H750A40 40 0 0 1 750 135H700M700 135H758A45 45 0 0 1 758 225H700'  # B
    'M863 121V173A52 52 0 0 0 967 173V121M967 121V225'                       # u
    'M1085.21 132.09A32 26 0 1 0 1059 173A32 26 0 1 1 1032.79 213.91'       # s
)
function New-Wordmark($ink, $accent) {
    $a = ($open | ForEach-Object { "<path d=`"$_`"/>" }) -join ''
    $b = ($busWord | ForEach-Object { "<path d=`"$_`"/>" }) -join ''
    @"
<svg width="1142" height="303" viewBox="0 0 1142 303" fill="none" xmlns="http://www.w3.org/2000/svg">
<g stroke-width="$sw" stroke-linecap="round" stroke-linejoin="round">
<g stroke="$ink">$a</g>
<g stroke="$accent">$b</g>
</g>
</svg>

"@
}

# ---------------------------------------------------------------- write everything
Write-Host 'openBus icons:'
Save-Text 'assets/icons/app/openbus.svg'       (New-IconSvg $variants.win)
Save-Text 'assets/icons/app/openbus-macos.svg' (New-IconSvg $variants.mac)
Save-Text 'assets/icons/app/openbus-ios.svg'   (New-IconSvg $variants.ios)
Save-Text 'launcher/ui/logo.svg'               (New-IconSvg $variants.win)
Save-Bytes 'assets/icons/app/openbus-256.png' (Get-PngBytes $variants.win 256)
Save-Bytes 'assets/icons/app/openbus-512.png' (Get-PngBytes $variants.win 512)
Save-Bytes 'assets/icons/app/openbus.ico'     (New-Ico $variants.win @(256, 128, 64, 48, 32, 24, 16))
Save-Bytes 'assets/icons/app/openbus.icns'    (New-Icns $variants.mac)
foreach ($d in @{ mdpi=48; hdpi=72; xhdpi=96; xxhdpi=144; xxxhdpi=192 }.GetEnumerator()) {
    Save-Bytes "android/res/mipmap-$($d.Key)/ic_launcher.png" (Get-PngBytes $variants.win $d.Value)
}
$set = 'apple/Resources/Assets.xcassets'
Save-Bytes "$set/AppIcon.appiconset/ios-1024.png" (Get-PngBytes $variants.ios 1024 -Opaque)
foreach ($s in 16, 32, 64, 128, 256, 512, 1024) { Save-Bytes "$set/AppIcon.appiconset/mac-$s.png" (Get-PngBytes $variants.mac $s) }
Save-Bytes "$set/AppLogo.imageset/app-logo@2x.png" (Get-PngBytes $variants.ios 240)
Save-Bytes "$set/AppLogo.imageset/app-logo@3x.png" (Get-PngBytes $variants.ios 360)
Save-Text 'assets/logos/openbus-wordmark-dark.svg'       (New-Wordmark '#11151C' $C.accent)
Save-Text 'assets/logos/openbus-wordmark-light.svg'      (New-Wordmark '#FFFFFF' $C.accent)
Save-Text 'assets/logos/openbus-wordmark-mono-dark.svg'  (New-Wordmark '#11151C' '#11151C')
Save-Text 'assets/logos/openbus-wordmark-mono-light.svg' (New-Wordmark '#FFFFFF' '#FFFFFF')
Write-Host 'done'
