# Local-only document extraction and narration presets. Windows PowerShell 5.1.
function Read-StudioDocument([string]$path) {
    $ext=[IO.Path]::GetExtension($path).ToLowerInvariant()
    if ($ext -eq '.txt') {return (Read-TextFile $path)}
    if ($ext -ne '.docx') {throw 'Υποστηρίζονται μόνο TXT και DOCX.'}
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $archive=[IO.Compression.ZipFile]::OpenRead($path)
    try {
        $entry=$archive.GetEntry('word/document.xml')
        if ($null -eq $entry) {throw 'Δεν βρέθηκε το κυρίως κείμενο του εγγράφου Word.'}
        if ($entry.Length -gt 32MB) {throw 'Το εσωτερικό XML του Word είναι υπερβολικά μεγάλο. Χώρισε το έγγραφο ή χρησιμοποίησε TXT.'}
        $stream=$entry.Open()
        try {
            $settings=[Xml.XmlReaderSettings]::new();$settings.DtdProcessing=[Xml.DtdProcessing]::Prohibit;$settings.XmlResolver=$null;$settings.MaxCharactersInDocument=32MB
            $reader=[Xml.XmlReader]::Create($stream,$settings)
            try {$doc=[Xml.XmlDocument]::new();$doc.XmlResolver=$null;$doc.PreserveWhitespace=$true;$doc.Load($reader)} finally {$reader.Dispose()}
        } finally {$stream.Dispose()}
        $ns=[Xml.XmlNamespaceManager]::new($doc.NameTable);$ns.AddNamespace('w',$doc.DocumentElement.NamespaceURI)
        $paragraphs=[Collections.Generic.List[string]]::new()
        foreach ($p in $doc.SelectNodes('/w:document/w:body//w:p[not(ancestor::w:p)]',$ns)) {
            $line=[Text.StringBuilder]::new()
            foreach ($n in $p.SelectNodes('.//w:t[not(ancestor::w:del)] | .//w:tab | .//w:br | .//w:cr',$ns)) {
                switch ($n.LocalName) {'t' {$null=$line.Append($n.InnerText)} 'tab' {$null=$line.Append(' ')} default {$null=$line.Append("`n")}}
            }
            $paragraphs.Add($line.ToString())
        }
        $result=$paragraphs -join "`r`n"
        if ([string]::IsNullOrWhiteSpace($result)) {throw 'Το έγγραφο δεν περιέχει αναγνώσιμο κείμενο. Οι εικόνες δεν μετατρέπονται σε κείμενο.'}
        return $result
    } finally {$archive.Dispose()}
}
function Get-NarrationProfiles {
    [pscustomobject]@{Name='Φυσική αφήγηση';Speed=1.00;Pause=350}
    [pscustomobject]@{Name='Ηχητικό άρθρο';Speed=1.05;Pause=150}
    [pscustomobject]@{Name='Audiobook';Speed=0.95;Pause=350}
    [pscustomobject]@{Name='Ποίηση';Speed=0.85;Pause=900}
    [pscustomobject]@{Name='Εκπαιδευτικό υλικό';Speed=0.90;Pause=600}
}
function Get-EstimatedSeconds([string]$text,[double]$speed,[int]$pause) {
    $words=[regex]::Matches($text,'\S+').Count
    if ($words -eq 0) {return 0}
    $lines=0;foreach ($line in ($text -split '\r?\n')) {if (-not [string]::IsNullOrWhiteSpace($line)) {$lines++}}
    return [int][Math]::Ceiling(($words*60.0/145.0+[Math]::Max(0,$lines-1)*$pause/1000.0)/[Math]::Max(0.75,$speed))
}
function Format-EstimatedDuration([int]$seconds) {
    $h=[int][Math]::Floor($seconds/3600);$m=[int][Math]::Floor(($seconds%3600)/60);$s=$seconds%60
    if ($h -gt 0) {return ('{0}:{1:00}:{2:00}' -f $h,$m,$s)}
    return ('{0}:{1:00}' -f $m,$s)
}
