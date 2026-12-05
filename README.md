<div align="center">
  <img src="assets/VoiceStudio.png" width="88" alt="dwrean Voice Studio">
  <h1>dwrean Voice Studio</h1>
  <p><strong>Το κείμενό σου αποκτά φωνή.</strong></p>
  <p>Δωρεάν μετατροπή ελληνικού κειμένου σε φυσική ομιλία για Windows.</p>
  <a href="https://github.com/dwrean-net/dwrean-voice-studio/releases/latest"><img alt="Τελευταία έκδοση" src="https://img.shields.io/github/v/release/dwrean-net/dwrean-voice-studio?label=Release&color=2563eb"></a>
  <a href="https://github.com/dwrean-net/dwrean-voice-studio/actions/workflows/ci.yml"><img alt="CI" src="https://github.com/dwrean-net/dwrean-voice-studio/actions/workflows/ci.yml/badge.svg"></a>
  <a href="LICENSE"><img alt="MIT" src="https://img.shields.io/badge/license-MIT-green"></a>
  <img alt="Windows 10/11 x64" src="https://img.shields.io/badge/Windows-10%20%2F%2011%20x64-0078D4">
  <p><a href="https://github.com/dwrean-net/dwrean-voice-studio/releases/download/v1.0.0/dwrean-Voice-Studio-v1.0-Windows-x64.zip"><strong>⬇ Κατέβασε την εφαρμογή (ZIP)</strong></a> · <a href="https://www.dwrean.net/">dwrean.net</a></p>
</div>

<div align="center">
  <img src="assets/VoiceStudio-preview.png" alt="Περιβάλλον dwrean Voice Studio" width="100%">
  <p><sub>Προβολή του πραγματικού περιβάλλοντος WPF με το ενσωματωμένο ποίημα.</sub></p>
</div>

[English documentation](README.en.md) · [Cross-platform development](docs/ARCHITECTURE.en.md)

> Πειραματικός κλάδος ανάπτυξης. Για καθημερινή χρήση κατέβασε την επίσημη έκδοση Windows από τα Releases.

## Δυνατότητες

- Οκτώ φυσικές ελληνικές φωνές με προεπισκόπηση.
- Εισαγωγή κειμένου, TXT και DOCX, χωρίς εγκατεστημένο Word.
- Έξυπνη εκφώνηση αριθμών, ημερομηνιών και συντομογραφιών, με προσωπικό λεξικό.
- Εξαγωγή MP3 και WAV, ρύθμιση ταχύτητας, έντασης και παύσεων.
- Πέντε προφίλ αφήγησης, εκτίμηση διάρκειας και αυτόματος διαχωρισμός μεγάλων κειμένων.
- Φωτεινό και σκούρο θέμα, αποθήκευση κειμένου και προηγούμενες αφηγήσεις.

Όλα λειτουργούν τοπικά μετά την αρχική προετοιμασία, χωρίς συνδρομές, λογαριασμό ή API key.

## Λήψη και χρήση

1. Κατέβασε το [ZIP για Windows](https://github.com/dwrean-net/dwrean-voice-studio/releases/download/v1.0.0/dwrean-Voice-Studio-v1.0-Windows-x64.zip) και αποσυμπίεσέ το ολόκληρο.
2. Εκτέλεσε το `00-StartHere.cmd` μία φορά με Internet, για τη λήψη του μοντέλου και των εξαρτήσεων.
3. Άνοιξε το `dwrean Voice Studio.exe`, γράψε το κείμενό σου, επίλεξε φωνή και πάτησε «Δημιουργία ήχου».

**Απαιτήσεις:** Windows 10/11 64-bit, Windows PowerShell 5.1. Προτείνονται 8 GB RAM και 3 GB ελεύθερου χώρου. Δεν απαιτείται ξεχωριστή GPU. Η εφαρμογή παραμένει φορητή μετά την προετοιμασία: μετακίνησε ολόκληρο τον φάκελο, όχι μόνο το EXE.

## Οδηγίες και υποστήριξη

[Οδηγός χρήσης](docs/USER-GUIDE.el.md) · [Ιστορικό εκδόσεων](CHANGELOG.md) · [Ιδιωτικότητα](docs/PRIVACY.el.md) · [Αναφορά προβλήματος](https://github.com/dwrean-net/dwrean-voice-studio/issues) · [Συνεισφορές](CONTRIBUTING.md)

Η ακεραιότητα της έκδοσης ελέγχεται με SHA-256. Δες την [αναφορά ελέγχου](https://github.com/dwrean-net/dwrean-voice-studio/releases/download/v1.0.0/INTEGRITY-v1.0.0.txt) και τα [αποτυπώματα αρχείων](https://github.com/dwrean-net/dwrean-voice-studio/releases/download/v1.0.0/SHA256SUMS-v1.0.0.txt). Το EXE δεν διαθέτει ψηφιακή υπογραφή Authenticode.

## Δημιουργός και άδεια

Κυριάκος Οικονομίδης — [dwrean.net](https://www.dwrean.net/).

Η εφαρμογή διατίθεται με [MIT License](LICENSE) για τον δικό της κώδικα. Αξιοποιεί το [Pocket TTS Greek](https://huggingface.co/myned-ai/pocket-tts-greek) της Myned AI, το Pocket TTS της Kyutai και το FFmpeg. [Άδειες τρίτων](THIRD_PARTY_NOTICES.md).

Αν σου αρέσει η εφαρμογή, μπορείς να συνεισφέρεις με όποιο ποσό θέλεις.

[Προαιρετική δωρεά μέσω PayPal](https://www.paypal.com/donate/?hosted_button_id=U3JP9YC55LNEU)
