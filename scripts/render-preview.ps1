# Documentation-only preview from the shipped XAML. No synthesis or downloads.
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName PresentationFramework,PresentationCore,WindowsBase
$root = Split-Path -Parent $PSScriptRoot
. (Join-Path $root 'Common.ps1')
. (Join-Path $root 'StudioExtras.ps1')
[xml]$xaml = [IO.File]::ReadAllText((Join-Path $root 'VoiceStudio.xaml'))
$reader = New-Object System.Xml.XmlNodeReader $xaml
$window = [Windows.Markup.XamlReader]::Load($reader)
$reader.Close()
$window.Width = 1080
$window.Height = 740
$window.WindowStyle = 'None'
$window.ResizeMode = 'NoResize'
$window.ShowInTaskbar = $false
$window.ShowActivated = $false
function Control([string]$name) { $window.FindName($name) }
(Control 'BrandImage').Source = [Windows.Media.Imaging.BitmapImage]::new([Uri]::new((Join-Path $root 'assets/VoiceStudio.png')))
foreach ($v in $Voices.Values) { $null = (Control 'Voice').Items.Add($v) }
(Control 'Voice').SelectedIndex = 1
foreach ($p in (Get-NarrationProfiles)) { $null = (Control 'Profile').Items.Add($p.Name) }
(Control 'Profile').SelectedIndex = 3
foreach ($p in @(0,150,350,600,900)) { $null = (Control 'Pause').Items.Add("$p ms") }
(Control 'Pause').SelectedIndex = 4
(Control 'Speed').Value = 0.85
(Control 'SpeedText').Text = '0,85×'
foreach ($f in @('WAV — χωρίς απώλειες','MP3 — μικρό αρχείο')) { $null = (Control 'Format').Items.Add($f) }
(Control 'Format').SelectedIndex = 1
foreach ($b in @(64,96,128,160)) { $null = (Control 'Bitrate').Items.Add("$b kbps") }
(Control 'Bitrate').SelectedIndex = 2
(Control 'Loudness').IsChecked = $true
$t = [IO.File]::ReadAllText((Join-Path $root 'sample-el.txt'))
(Control 'Original').Text = $t
(Control 'Count').Text = "$([regex]::Matches($t,'\S+').Count) λέξεις · $($t.Length) χαρακτήρες"
(Control 'Estimate').Text = 'Διάρκεια ≈ ' + (Format-EstimatedDuration (Get-EstimatedSeconds $t 0.85 900))
(Control 'AudioReady').Text = 'Για πρόσθετες λειτουργίες: 05-PrepareAudio.cmd'
$window.Show()
try {
    $window.UpdateLayout()
    $window.Dispatcher.Invoke([Action]{},[Windows.Threading.DispatcherPriority]::Render)
    $window.UpdateLayout()
    $w = [int][Math]::Ceiling($window.ActualWidth)
    $h = [int][Math]::Ceiling($window.ActualHeight)
    if ($w -lt 780 -or $h -lt 580) { throw 'Unexpected layout size' }
    $bmp = [Windows.Media.Imaging.RenderTargetBitmap]::new($w,$h,96,96,[Windows.Media.PixelFormats]::Pbgra32)
    $bmp.Render($window)
    $stride = $w*4
    $pixels = New-Object byte[] ($stride*$h)
    $bmp.CopyPixels($pixels,$stride,0)
    $colors = [Collections.Generic.HashSet[int]]::new()
    for ($i=0; $i -lt $pixels.Length; $i+=128) { $null = $colors.Add([BitConverter]::ToInt32($pixels,$i)) }
    if ($colors.Count -lt 20) { throw 'Preview appears blank' }
    $encoder = [Windows.Media.Imaging.PngBitmapEncoder]::new()
    $encoder.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($bmp))
    $stream = [IO.File]::Create((Join-Path $root 'assets/VoiceStudio-preview.png'))
    try { $encoder.Save($stream) } finally { $stream.Dispose() }
    Write-Output "Rendered $w x $h; sampled colors $($colors.Count)"
} finally { $window.Close() }
