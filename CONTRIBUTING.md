# Ανάπτυξη και συνεισφορές

Καλωσορίζουμε αναφορές προβλημάτων, προτάσεις, βελτιώσεις ελληνικής εκφώνησης και pull requests. Χρησιμοποίησε μικρά, αναπαραγώγιμα παραδείγματα, χωρίς προσωπικά δεδομένα. Προτίμησε αλλαγές που δεν διακόπτουν τη συμβατότητα με Windows PowerShell 5.1 και JScript.

## Δομή

`VoiceStudio.ps1` / `.xaml`: περιβάλλον WPF. `VoiceWorker.ps1`: παραγωγή σε ανεξάρτητη διεργασία. `GreekText.js`: κανονικοποίηση και διαχωρισμός. `AudioCore.ps1` / `AudioExport.ps1`: WAV/MP3 και ρυθμίσεις. `StudioExtras.ps1`: DOCX, προφίλ, εκτίμηση. `launcher/`: κώδικας C και παραγωγή πόρων EXE. `tests/`: δοκιμές.

## Build

Ο εκκινητής χτίζεται σε Linux με Python 3, clang και lld-link διαθέσιμα στο PATH:

```sh
bash launcher/build.sh
node tests/text-engine.test.js
python3 scripts/package_release.py
```

Το τελευταίο δημιουργεί το δημόσιο ZIP και SHA-256 στον φάκελο `dist/` από ρητή λίστα αρχείων, χωρίς τα ιδιωτικά δεδομένα ή τις εξαρτήσεις τρίτων. Στα Windows, αφού προετοιμάσεις την εφαρμογή, τρέξε:

```powershell
powershell.exe -NoProfile -File tests/process.test.ps1
powershell.exe -NoProfile -File tests/audio.test.ps1
```

Οι δοκιμές δεν υποκαθιστούν τον έλεγχο του GUI, των φωνών, του πλήρους offline workflow και των αδειών. Πριν από release ακολούθησε το [checklist](docs/RELEASE-CHECKLIST.md). Για κώδικα PowerShell με ελληνικά διατήρησε UTF-8 BOM, και για GreekText.js διατήρησε την υπάρχουσα UTF-16 LE κωδικοποίηση. Μην κάνεις commit `data/`, `output/`, `cache/`, `models/`, `engine/` ή `tools/`.
