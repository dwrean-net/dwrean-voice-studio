# Integrated editor for the existing TSV dictionary. No external editor required.
function Show-LexiconEditor {
    Add-Type -AssemblyName System.Data
    [xml]$markup=[IO.File]::ReadAllText((Join-Path $Root 'LexiconEditor.xaml'))
    $reader=New-Object System.Xml.XmlNodeReader $markup
    try {$script:lexWindow=[System.Windows.Markup.XamlReader]::Load($reader)} finally {$reader.Close()}
    $lexWindow.Owner=$window
    $script:lexTable=New-Object System.Data.DataTable
    $null=$lexTable.Columns.Add('Word',[string]);$null=$lexTable.Columns.Add('Pronunciation',[string])
    $script:lexPreserved=New-Object 'System.Collections.Generic.List[string]'
    foreach ($line in ((Read-TextFile $lex) -split '\r?\n')) {
        if ([string]::IsNullOrWhiteSpace($line)) {continue}
        if ($line -match '^\s*#') {$lexPreserved.Add($line);continue}
        $parts=$line -split "`t",2
        if ($parts.Count -eq 2) {$null=$lexTable.Rows.Add($parts[0],$parts[1])} else {$lexPreserved.Add($line)}
    }
    $script:lexGrid=$lexWindow.FindName('Words');$lexGrid.ItemsSource=$lexTable.DefaultView
    $script:lexWord=$lexWindow.FindName('NewWord');$script:lexPron=$lexWindow.FindName('NewPronunciation')
    $script:lexHint=$lexWindow.FindName('Hint')
    $script:lexSaved=$false
    $lexWindow.FindName('AddWord').Add_Click({
        $word=$lexWord.Text.Trim();$pron=$lexPron.Text.Trim()
        if (-not $word -or -not $pron -or $word.StartsWith('#') -or $word -match '[\r\n\t]' -or $pron -match '[\r\n\t]') {$lexHint.Text='Συμπλήρωσε και τα δύο πεδία (χωρίς αλλαγές γραμμής ή TAB).';return}
        foreach ($row in $lexTable.Rows) {if ($row.RowState -eq [System.Data.DataRowState]::Deleted) {continue};if ([string]$row.Word -ieq $word) {$lexHint.Text='Η λέξη υπάρχει ήδη. Επίλεξέ την στον πίνακα για αλλαγή.';return}}
        $null=$lexTable.Rows.Add($word,$pron);$lexWord.Clear();$lexPron.Clear();$lexWord.Focus() | Out-Null
        $lexHint.Text='Η εγγραφή προστέθηκε. Πάτησε Αποθήκευση για οριστική καταχώριση.'
    })
    $lexWindow.FindName('RemoveWord').Add_Click({
        $null=$lexGrid.CommitEdit([System.Windows.Controls.DataGridEditingUnit]::Cell,$true)
        $null=$lexGrid.CommitEdit([System.Windows.Controls.DataGridEditingUnit]::Row,$true)
        if ($lexGrid.SelectedItem -is [System.Data.DataRowView]) {$lexGrid.SelectedItem.Delete();$lexHint.Text='Η εγγραφή αφαιρέθηκε.'}
    })
    $lexWindow.FindName('CancelEdit').Add_Click({$lexWindow.Close()})
    $lexWindow.FindName('SaveWords').Add_Click({
        try {
            if (-not $lexGrid.CommitEdit([System.Windows.Controls.DataGridEditingUnit]::Cell,$true) -or -not $lexGrid.CommitEdit([System.Windows.Controls.DataGridEditingUnit]::Row,$true)) {throw 'Ολοκλήρωσε την επεξεργασία του πίνακα.'}
            if ($lexWord.Text.Trim() -or $lexPron.Text.Trim()) {throw 'Υπάρχει μη καταχωρισμένη εγγραφή. Πάτησε Προσθήκη ή καθάρισε τα δύο πεδία.'}
            $seen=@{};$lines=New-Object 'System.Collections.Generic.List[string]'
            foreach ($line in $lexPreserved) {$lines.Add($line)}
            foreach ($row in $lexTable.Rows) {
                if ($row.RowState -eq [System.Data.DataRowState]::Deleted) {continue}
                $word=([string]$row.Word).Trim();$pron=([string]$row.Pronunciation).Trim()
                if (-not $word -or -not $pron -or $word.StartsWith('#') -or $word -match '[\r\n\t]' -or $pron -match '[\r\n\t]') {throw 'Κάθε εγγραφή χρειάζεται λέξη και προφορά χωρίς TAB ή αλλαγή γραμμής.'}
                if ($seen.ContainsKey($word)) {throw "Διπλή εγγραφή: $word"};$seen[$word]=$true
                $lines.Add("$word`t$pron")
            }
            $temp=$lex+'.tmp';$backup=$lex+'.bak'
            [IO.File]::WriteAllText($temp,(($lines.ToArray() -join "`r`n")+"`r`n"),$Utf8)
            if (Test-Path -LiteralPath $lex) {[IO.File]::Replace($temp,$lex,$backup)} else {[IO.File]::Move($temp,$lex)}
            $script:lexSaved=$true;$lexWindow.Close()
        } catch {$lexHint.Text=$_.Exception.Message}
    })
    $null=$lexWindow.ShowDialog()
    return $lexSaved
}
