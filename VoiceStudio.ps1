. (Join-Path $PSScriptRoot 'AudioCore.ps1')
. (Join-Path $PSScriptRoot 'AudioExport.ps1')
. (Join-Path $PSScriptRoot 'StudioExtras.ps1')
$ErrorActionPreference='Stop'
# The process is PowerShell; give it a distinct Windows taskbar identity before creating a window.
$script:taskbarReady=$false
function Write-TaskbarDiagnostic([string]$message) {
    try {$null=New-Item -ItemType Directory -Force -Path (Join-Path $Root 'data');[IO.File]::AppendAllText((Join-Path $Root 'data/taskbar.log'),((Get-Date -Format o)+' '+$message+"`r`n"),$Utf8)} catch {}
}
try {Add-Type -Path (Join-Path $Root 'TaskbarIdentity.cs');[DvsTaskbarIdentity]::SetProcessIdentity();$script:taskbarReady=$true} catch {Write-TaskbarDiagnostic $_.Exception.Message}
Add-Type -AssemblyName PresentationFramework,PresentationCore,WindowsBase
try {
    foreach ($d in @('output','data','cache')) {$null=New-Item -ItemType Directory -Force -Path (Join-Path $Root $d)}
    $script:lock=[IO.File]::Open((Join-Path $Root 'data/studio.lock'),[IO.FileMode]::OpenOrCreate,[IO.FileAccess]::ReadWrite,[IO.FileShare]::None)
    $script:lex=Join-Path $Root 'data/pronunciation.tsv'
    if (-not (Test-Path -LiteralPath $lex)) {[IO.File]::WriteAllText($lex,"# Μία εγγραφή ανά γραμμή: λέξη, TAB, προφορά.`r`n",$Utf8)}
    [xml]$xaml=[IO.File]::ReadAllText((Join-Path $Root 'VoiceStudio.xaml'))
    $reader=New-Object System.Xml.XmlNodeReader $xaml
    $script:window=[System.Windows.Markup.XamlReader]::Load($reader);$reader.Close()
    $script:ui=@{}
    foreach ($n in @('OpenTxt','Example','Clear','Tabs','ProcessedTab','Original','Processed','Count','Voice','Sample','Smart','Normalize','UseEdited','Lexicon','Generate','Cancel','Play','Stop','Save','Folder','Percent','Status','Progress','Speed','SpeedText','Loudness','Format','Bitrate','AudioReady','BrandImage','Theme','About','Donate','Estimate','Profile','ApplyProfile','Pause','Metadata','MetaTitle','MetaArtist','MetaYear','History')) {$ui[$n]=$window.FindName($n);if ($null -eq $ui[$n]) {throw "Λείπει στοιχείο: $n"}}
    $script:ids=@($Voices.Keys);foreach ($id in $ids) {$null=$ui.Voice.Items.Add($Voices[$id])};$ui.Voice.SelectedIndex=1
    $settings=Read-StudioSettings
    $iconUri=[Uri]::new((Join-Path $Root 'assets/VoiceStudio.ico'))
    try {$window.Icon=[System.Windows.Media.Imaging.BitmapFrame]::Create($iconUri)} catch {$window.Icon=[System.Windows.Media.Imaging.BitmapFrame]::Create([Uri]::new((Join-Path $Root 'assets/VoiceStudio.png')))}
    $window.ShowInTaskbar=$true
    $window.Add_SourceInitialized({
        if ($taskbarReady) {try {
            $hwnd=([System.Windows.Interop.WindowInteropHelper]::new($window)).Handle
            [DvsTaskbarIdentity]::SetWindowIdentity($hwnd,(Join-Path $Root 'dwrean Voice Studio.exe'))
        } catch {Write-TaskbarDiagnostic $_.Exception.Message}}
    })
    $ui.BrandImage.Source=[System.Windows.Media.Imaging.BitmapImage]::new([Uri]::new((Join-Path $Root 'assets/VoiceStudio.png')))
    $script:theme=[string]$settings.Theme
    function Apply-StudioTheme {
        $palette=@{Canvas='#101827';Panel='#1A2638';ButtonBg='#26384F';Ink='#E5EDF9';Muted='#A8B9CE';Edge='#394B63';Offline='#6EE7B7';Caret='#FFFFFF'}
        if ($theme -eq 'light') {$palette=@{Canvas='#F0F5FB';Panel='#FFFFFF';ButtonBg='#36516E';Ink='#162334';Muted='#435A70';Edge='#B8C9DA';Offline='#176C49';Caret='#162334'}}
        $convert=New-Object System.Windows.Media.BrushConverter
        foreach ($key in $palette.Keys) {$window.Resources[$key]=$convert.ConvertFromString($palette[$key])}
        $window.Background=$window.Resources['Canvas'];$window.Foreground=$window.Resources['Ink']
        $ui.Theme.Content=if ($theme -eq 'light') {'Σκούρο θέμα'} else {'Φωτεινό θέμα'}
    }
    function Open-StudioLink([string]$url) {
        $info=New-Object System.Diagnostics.ProcessStartInfo
        $info.FileName=$url;$info.UseShellExecute=$true
        $null=[System.Diagnostics.Process]::Start($info)
    }
    . (Join-Path $Root 'StudioDialogs.ps1')
    $ui.Theme.Add_Click({if ($theme -eq 'dark') {$script:theme='light'} else {$script:theme='dark'};Apply-StudioTheme})
    $ui.About.Add_Click({try {Show-StudioDialog 'about'} catch {Error-Dialog $_.Exception.Message}})
    $ui.Donate.Add_Click({try {Show-StudioDialog 'donate'} catch {Error-Dialog $_.Exception.Message}})
    Apply-StudioTheme
    $script:formats=@('wav','mp3');$null=$ui.Format.Items.Add('WAV — χωρίς απώλειες');$null=$ui.Format.Items.Add('MP3 — μικρό αρχείο')
    $script:bitrates=@(64,96,128,160);foreach ($b in $bitrates) {$null=$ui.Bitrate.Items.Add("$b kbps")}
    $ui.Voice.SelectedIndex=[Array]::IndexOf($ids,$settings.Voice);$ui.Smart.IsChecked=$settings.Smart
    $ui.Format.SelectedIndex=[Array]::IndexOf($formats,$settings.Format);$ui.Bitrate.SelectedIndex=[Array]::IndexOf($bitrates,[int]$settings.Bitrate)
    $ui.Speed.Value=$settings.Speed;$ui.Loudness.IsChecked=$settings.Loudness
    $script:pauses=@(0,150,350,600,900);foreach ($p in $pauses) {$null=$ui.Pause.Items.Add("$p ms")};$ui.Pause.SelectedIndex=[Array]::IndexOf($pauses,[int]$settings.Pause)
    $script:profiles=@(Get-NarrationProfiles);foreach ($p in $profiles) {$null=$ui.Profile.Items.Add($p.Name)};$ui.Profile.SelectedIndex=0
    $ui.ApplyProfile.Add_Click({$p=$profiles[$ui.Profile.SelectedIndex];$ui.Speed.Value=$p.Speed;$ui.Pause.SelectedIndex=[Array]::IndexOf($pauses,[int]$p.Pause)})
    function Refresh-AudioOptions {
        $ui.SpeedText.Text=('{0:0.00}×' -f $ui.Speed.Value)
        $ui.Bitrate.IsEnabled=(-not $busy) -and ($ui.Format.SelectedIndex -eq 1)
        $ui.Metadata.IsEnabled=(-not $busy) -and ($ui.Format.SelectedIndex -eq 1)
        Refresh-Count
        try {$null=Get-FFmpeg;$ui.AudioReady.Text='Επεξεργασία ήχου: διαθέσιμη'} catch {$ui.AudioReady.Text='Για πρόσθετες λειτουργίες: 05-PrepareAudio.cmd'}
    }
    function Current-Settings {
        return [pscustomobject]@{Voice=$ids[$ui.Voice.SelectedIndex];Smart=[bool]$ui.Smart.IsChecked;Format=$formats[$ui.Format.SelectedIndex];Speed=[double]$ui.Speed.Value;Bitrate=$bitrates[$ui.Bitrate.SelectedIndex];Loudness=[bool]$ui.Loudness.IsChecked;Theme=$theme;Pause=$pauses[$ui.Pause.SelectedIndex]}
    }
    $script:process=$null;$script:job=$null;$script:action=$null;$script:audio=$null;$script:mp3Audio=$null;$script:player=New-Object System.Media.SoundPlayer
    $script:busy=$false;$script:cancelPending=$false
    function Error-Dialog([string]$message) {$null=[System.Windows.MessageBox]::Show($window,$message,'dwrean Voice Studio',[System.Windows.MessageBoxButton]::OK,[System.Windows.MessageBoxImage]::Error)}
    function Set-Status([int]$percent,[string]$message) {$ui.Progress.Value=$percent;$ui.Percent.Text="$percent%";$ui.Status.Text=$message}
    function Set-Busy([bool]$value) {
        $script:busy=$value
        foreach ($n in @('OpenTxt','Example','Clear','Original','Processed','Voice','Sample','Smart','Normalize','UseEdited','Lexicon','Generate','Speed','Loudness','Format','Bitrate','Profile','ApplyProfile','Pause','Metadata','History')) {$ui[$n].IsEnabled=(-not $value)}
        $ui.Cancel.IsEnabled=$value -and (-not $cancelPending);Refresh-AudioOptions
    }
    function Refresh-Count {
        $txt=$ui.Original.Text;$words=[regex]::Matches($txt,'\S+').Count
        $ui.Count.Text="$words λέξεις · $($txt.Length) χαρακτήρες"
        if ($ui.UseEdited.IsChecked) {$txt=$ui.Processed.Text}
        $secs=Get-EstimatedSeconds $txt ([double]$ui.Speed.Value) ([int]$pauses[$ui.Pause.SelectedIndex])
        $ui.Estimate.Text=if ($secs -gt 0) {"Διάρκεια ≈ "+(Format-EstimatedDuration $secs)} else {'Διάρκεια: —'}
    }
    function Invalidate-Processed {$ui.UseEdited.IsChecked=$false;$ui.Processed.Clear()}
    function Set-Audio([string]$path,[string]$mp3Path) {
        $player.Stop();$script:audio=$path;$script:mp3Audio=$mp3Path
        foreach ($n in @('Play','Stop','Save')) {$ui[$n].IsEnabled=([bool]$path)}
    }
    function Play-Audio {
        if (-not $audio -or (-not (Test-Path -LiteralPath $audio))) {return}
        try {
            $player.Stop();$player.SoundLocation=$audio;$player.Play()
        } catch {
            $ui.Status.Text='Δεν ήταν δυνατή η ενσωματωμένη αναπαραγωγή. Το WAV έχει αποθηκευτεί.'
            $choice=[System.Windows.MessageBox]::Show($window,"Δεν ήταν δυνατή η αναπαραγωγή μέσα στην εφαρμογή.`nΝα ανοίξει το WAV στην προεπιλεγμένη εφαρμογή ήχου;",'Αναπαραγωγή',[System.Windows.MessageBoxButton]::YesNo)
            if ($choice -eq [System.Windows.MessageBoxResult]::Yes) {Invoke-Item -LiteralPath $audio}
        }
    }
    function Start-JobUI([string]$kind) {
        if ($busy) {return}
        try {
            $mode='raw';if ($ui.Smart.IsChecked) {$mode='smart'}
            $txt=$ui.Original.Text
            if ($kind -eq 'sample') {$txt='Καλώς ήρθες στο δωρεάν Voice Studio. Με αυτή τη φωνή μπορείς να μετατρέψεις το ελληνικό κείμενό σου σε φυσική αφήγηση.';$mode='raw'}
            elseif ($kind -eq 'generate' -and $ui.UseEdited.IsChecked) {$txt=$ui.Processed.Text;$mode='raw'}
            if ([string]::IsNullOrWhiteSpace($txt)) {throw 'Γράψε ή άνοιξε ένα κείμενο πρώτα.'}
            $opts=Current-Settings
            if ($kind -eq 'sample') {$opts.Format='wav'}
            if ($kind -ne 'normalize') {$null=Get-Engine; if ((Get-AudioFilters $opts) -or $opts.Format -eq 'mp3') {$null=Get-FFmpeg};$player.Stop()}
            $parent=Join-Path $Root 'output';if ($kind -ne 'generate') {$parent=Join-Path $Root 'cache'}
            $script:job=Join-Path $parent ($kind+'-'+(Get-Date -Format 'yyyyMMdd-HHmmss-fff')+'-'+[Guid]::NewGuid().ToString('N').Substring(0,8))
            $null=New-Item -ItemType Directory -Path $job
            [IO.File]::WriteAllText((Join-Path $job 'original.txt'),$txt,[Text.Encoding]::Unicode)
            [IO.File]::WriteAllText((Join-Path $job 'lexicon-used.tsv'),(Read-TextFile $lex),[Text.Encoding]::Unicode)
            $metadata=@{}
            if ($kind -eq 'generate' -and $opts.Format -eq 'mp3') {
                $year=$ui.MetaYear.Text.Trim();if ($year -and $year -notmatch '^[0-9]{4}$') {throw 'Το έτος πρέπει να έχει τέσσερα ψηφία.'}
                $metadata=@{title=$ui.MetaTitle.Text.Trim();artist=$ui.MetaArtist.Text.Trim();date=$year}
            }
            $req=@{Action=$kind;Voice=$opts.Voice;Mode=$mode;Speed=$opts.Speed;Loudness=$opts.Loudness;Format=$opts.Format;Bitrate=$opts.Bitrate;Pause=$opts.Pause;Metadata=$metadata}|ConvertTo-Json -Compress
            [IO.File]::WriteAllText((Join-Path $job 'request.json'),$req,$Utf8)
            $script:action=$kind;$script:cancelPending=$false
            $arg=@('-NoLogo','-NoProfile','-ExecutionPolicy','Bypass','-File',(Join-Path $Root 'VoiceWorker.ps1'),'-Job',$job)
            $script:process=Start-LoggedChild (Join-Path $PSHOME 'powershell.exe') $arg (Join-Path $job 'worker')
            Set-Busy $true;Set-Status 0 'Έναρξη εργασίας…';$timer.Start()
        } catch {Set-Busy $false;Set-Status 0 'Δεν ξεκίνησε η εργασία.';Error-Dialog $_.Exception.Message}
    }
    $script:timer=New-Object System.Windows.Threading.DispatcherTimer;$timer.Interval=[TimeSpan]::FromMilliseconds(300)
    $timer.Add_Tick({
        try {
            if ($null -eq $process) {return}
            if (-not $cancelPending) {
                try {$s=[IO.File]::ReadAllLines((Join-Path $job 'progress.txt'),[Text.Encoding]::UTF8);if ($s.Count -ge 2 -and $s[0] -match '^\d+$') {Set-Status ([int]$s[0]) $s[1]}} catch {}
            }
            if (-not $process.Process.HasExited) {return}
            $timer.Stop();$completed=$process;$script:process=$null;$code=Close-LoggedChild $completed;Set-Busy $false
            if ($code -eq 0 -and (Test-Path -LiteralPath (Join-Path $job 'success.txt'))) {
                if ($action -eq 'normalize') {$ui.Processed.Text=[IO.File]::ReadAllText((Join-Path $job 'normalized.txt'));$ui.UseEdited.IsChecked=$true;$ui.Tabs.SelectedIndex=1;Set-Status 100 'Το κείμενο εκφώνησης είναι έτοιμο. Μπορείς να το διορθώσεις.'}
                else {$result=Join-Path $job 'narration.wav';$null=Get-WavInfo $result;$mp3=Join-Path $job 'narration.mp3';if (-not (Test-Path -LiteralPath $mp3 -PathType Leaf)) {$mp3=$null};Set-Audio $result $mp3;Set-Status 100 'Ο ήχος δημιουργήθηκε.';if ($action -eq 'sample') {Play-Audio}}
            } elseif ($code -eq 2) {Set-Status 0 'Η εργασία ακυρώθηκε. Τα ολοκληρωμένα τμήματα διατηρήθηκαν.'}
            else {
                Set-Status 0 'Παρουσιάστηκε σφάλμα.';$err=Join-Path $job 'error.txt';$msg="Αποτυχία παραγωγής (κωδικός $code).";if (Test-Path -LiteralPath $err) {$msg=[IO.File]::ReadAllText($err)} else {$msg+="`n"+(Get-ChildError (Join-Path $job 'worker'))};Error-Dialog "$msg`n`nΦάκελος καταγραφής: $job"
            }
        } catch {if ($process) {try {[IO.File]::WriteAllText((Join-Path $job 'cancel'),'cancel');$script:cancelPending=$true;$ui.Cancel.IsEnabled=$false} catch {};Set-Status 0 'Σφάλμα παρακολούθησης. Ακύρωση…'} else {$timer.Stop();Set-Busy $false;Error-Dialog $_.Exception.Message}}
    })
    . (Join-Path $Root 'LexiconEditor.ps1')
    $script:draftPath=Join-Path $Root 'data/draft.txt'
    $script:draftTimer=New-Object System.Windows.Threading.DispatcherTimer
    $draftTimer.Interval=[TimeSpan]::FromSeconds(2)
    function Save-StudioDraft {
        $tmp=$draftPath+'.part'
        [IO.File]::WriteAllText($tmp,$ui.Original.Text,$Utf8)
        if ([IO.File]::Exists($draftPath)) {[IO.File]::Replace($tmp,$draftPath,($draftPath+'.bak'));Remove-Item -LiteralPath ($draftPath+'.bak') -Force -ErrorAction SilentlyContinue} else {[IO.File]::Move($tmp,$draftPath)}
    }
    $draftTimer.Add_Tick({$draftTimer.Stop();try {Save-StudioDraft} catch {$ui.Status.Text='Δεν αποθηκεύτηκε το πρόχειρο κείμενο.'}})
    if (Test-Path -LiteralPath $draftPath -PathType Leaf) {try {$ui.Original.Text=[IO.File]::ReadAllText($draftPath,[Text.Encoding]::UTF8)} catch {}}
    $ui.Original.Add_TextChanged({Refresh-Count;Invalidate-Processed;$draftTimer.Stop();$draftTimer.Start()})
    $ui.Smart.Add_Click({Invalidate-Processed})
    $ui.OpenTxt.Add_Click({try {$dlg=New-Object Microsoft.Win32.OpenFileDialog;$dlg.Filter='Κείμενο και Word (*.txt;*.docx)|*.txt;*.docx|Αρχεία κειμένου (*.txt)|*.txt|Έγγραφα Word (*.docx)|*.docx';if ($dlg.ShowDialog($window)) {$ui.Original.Text=Read-StudioDocument $dlg.FileName;$ui.Tabs.SelectedIndex=0}}catch {Error-Dialog $_.Exception.Message}})
    $ui.Example.Add_Click({try {$ui.Original.Text=Read-TextFile (Join-Path $Root 'sample-el.txt');$ui.Tabs.SelectedIndex=0}catch {Error-Dialog $_.Exception.Message}})
    $ui.Clear.Add_Click({if ([System.Windows.MessageBox]::Show($window,'Να καθαριστεί το κείμενο;','Καθαρισμός',[System.Windows.MessageBoxButton]::YesNo) -eq [System.Windows.MessageBoxResult]::Yes) {$ui.Original.Clear();$ui.Tabs.SelectedIndex=0}})
    $ui.Lexicon.Add_Click({try {if (Show-LexiconEditor) {Invalidate-Processed}}catch {Error-Dialog $_.Exception.Message}})
    $ui.Normalize.Add_Click({Start-JobUI 'normalize'});$ui.Sample.Add_Click({Start-JobUI 'sample'});$ui.Generate.Add_Click({Start-JobUI 'generate'})
    $ui.Cancel.Add_Click({try {if ($busy -and $job) {[IO.File]::WriteAllText((Join-Path $job 'cancel'),'cancel');$script:cancelPending=$true;$ui.Cancel.IsEnabled=$false;$ui.Status.Text='Ακύρωση σε εξέλιξη…'}}catch {Error-Dialog $_.Exception.Message}})
    $ui.Play.Add_Click({try {Play-Audio}catch {Error-Dialog $_.Exception.Message}});$ui.Stop.Add_Click({$player.Stop()})
    $ui.Save.Add_Click({try {
        if ($audio) {
            $dlg=New-Object Microsoft.Win32.SaveFileDialog;$dlg.AddExtension=$true
            if ($mp3Audio) {$dlg.Filter='Αρχείο MP3 (*.mp3)|*.mp3|Αρχείο WAV (*.wav)|*.wav';$dlg.DefaultExt='.mp3';$dlg.FileName='narration'}
            else {$dlg.Filter='Αρχείο WAV (*.wav)|*.wav';$dlg.DefaultExt='.wav';$dlg.FileName='narration'}
            if ($dlg.ShowDialog($window)) {
                $src=$audio;$ext='.wav';if ($mp3Audio -and $dlg.FilterIndex -eq 1) {$src=$mp3Audio;$ext='.mp3'}
                if ([IO.Path]::GetExtension($dlg.FileName) -ine $ext) {throw "Το όνομα αρχείου πρέπει να τελειώνει σε $ext. Επίλεξε τη σωστή μορφή."}
                if ([IO.Path]::GetFullPath($dlg.FileName) -ne [IO.Path]::GetFullPath($src)) {[IO.File]::Copy($src,$dlg.FileName,$true)}
                $ui.Status.Text='Το αρχείο αποθηκεύτηκε.'
            }
        }
    } catch {Error-Dialog $_.Exception.Message}})
    $ui.Folder.Add_Click({try {$p=Join-Path $Root 'output';if ($job -and (Test-Path -LiteralPath $job)) {$p=$job} elseif ($audio) {$p=Split-Path -Parent $audio};Start-Process explorer.exe -ArgumentList (Quote-Arg $p)}catch {Error-Dialog $_.Exception.Message}})
    $ui.History.Add_Click({try {
        $dlg=New-Object Microsoft.Win32.OpenFileDialog;$dlg.InitialDirectory=Join-Path $Root 'output';$dlg.Filter='Αφηγήσεις WAV (narration.wav)|narration.wav';$dlg.Title='Επίλεξε προηγούμενη αφήγηση'
        if ($dlg.ShowDialog($window)) {
            $null=Get-WavInfo $dlg.FileName;$mp3=Join-Path (Split-Path -Parent $dlg.FileName) 'narration.mp3';if (-not (Test-Path -LiteralPath $mp3 -PathType Leaf)) {$mp3=$null}
            Set-Audio $dlg.FileName $mp3;$ui.Status.Text='Φορτώθηκε προηγούμενη αφήγηση.'
        }
    } catch {Error-Dialog $_.Exception.Message}})
    $ui.Pause.Add_SelectionChanged({Refresh-Count});$ui.Processed.Add_TextChanged({Refresh-Count});$ui.UseEdited.Add_Checked({Refresh-Count});$ui.UseEdited.Add_Unchecked({Refresh-Count})
    $ui.Speed.Add_ValueChanged({Refresh-AudioOptions});$ui.Format.Add_SelectionChanged({Refresh-AudioOptions})
    $window.Add_Closing({param($sender,$e) if ($busy) {$e.Cancel=$true;$ui.Status.Text='Ακύρωσε την εργασία ή περίμενε να ολοκληρωθεί πριν κλείσεις.'} else {try {Save-StudioSettings (Current-Settings);Save-StudioDraft} catch {Error-Dialog ('Δεν αποθηκεύτηκαν οι ρυθμίσεις: '+$_.Exception.Message)}}})
    $window.Add_Closed({$draftTimer.Stop();$timer.Stop();$player.Stop();$player.Dispose()})
    Refresh-Count;Refresh-AudioOptions;$null=$window.ShowDialog()
} catch { $null=[System.Windows.MessageBox]::Show($_.Exception.Message,'dwrean Voice Studio') } finally {if ($script:lock) {$script:lock.Dispose()}}
