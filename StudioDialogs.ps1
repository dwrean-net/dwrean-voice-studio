function Show-StudioDialog([string]$kind) {
    [xml]$xml=[IO.File]::ReadAllText((Join-Path $Root 'StudioDialogs.xaml'))
    $reader=New-Object System.Xml.XmlNodeReader $xml
    try {$dialog=[System.Windows.Markup.XamlReader]::Load($reader)} finally {$reader.Close()}
    $dialog.Owner=$window;$dialog.Icon=$window.Icon
    $dialog.Background=$window.Resources['Panel'];$dialog.Foreground=$window.Resources['Ink']
    $dialog.FindName('DialogIcon').Source=$ui.BrandImage.Source
    $heading=$dialog.FindName('DialogHeading');$body=$dialog.FindName('DialogText');$note=$dialog.FindName('DialogNote');$link=$dialog.FindName('DialogLink');$extra=$dialog.FindName('DialogExtra')
    if ($kind -eq 'about') {
        $dialog.Title='Περί · dwrean Voice Studio'
        $heading.Text='dwrean Voice Studio v1.0'
        $body.Text="Δημιουργός: Κυριάκος Οικονομίδης από το dwrean.net`n`nΔωρεάν μετατροπή ελληνικού κειμένου σε φυσική ομιλία. Λειτουργεί τοπικά, χωρίς συνδρομή."
        $note.Text="Μηχανή: Pocket TTS Greek (Myned AI / Kyutai).`nΕπεξεργασία ήχου: FFmpeg.`nΚώδικας εφαρμογής: MIT · μοντέλο CC BY 4.0 · δείγματα φωνής CC0 (Myned AI)."
        $link.Content='Επίσκεψη στο dwrean.net'
        $link.Add_Click({try {Open-StudioLink 'https://www.dwrean.net/'} catch {Error-Dialog $_.Exception.Message}})
        $extra.Visibility=[System.Windows.Visibility]::Visible
        $extra.Add_Click({try {Invoke-Item -LiteralPath (Join-Path $Root 'THIRD_PARTY_NOTICES.md')} catch {Error-Dialog $_.Exception.Message}})
    } else {
        $dialog.Title='Δωρεά · dwrean Voice Studio';$heading.Text='Στήριξε την εφαρμογή'
        $body.Text='Αν σου αρέσει η εφαρμογή, μπορείς να συνεισφέρεις με όποιο ποσό θέλεις.'
        $note.Text='Η δωρεά είναι προαιρετική. Όλες οι λειτουργίες παραμένουν δωρεάν. Το PayPal ανοίγει στον προεπιλεγμένο browser και απαιτεί Internet.'
        $link.Content='Δωρεά μέσω PayPal'
        $link.Add_Click({try {Open-StudioLink 'https://www.paypal.com/donate/?hosted_button_id=U3JP9YC55LNEU'} catch {Error-Dialog $_.Exception.Message}})
    }
    $null=$dialog.ShowDialog()
}
