# Σχέδιο ανάπτυξης για Windows, Linux και macOS

Πειραματικός κλάδος, ανεξάρτητος από το σταθερό Release v1.0.0.

## Πρώτη φάση: κοινός μηχανισμός κειμένου

Το `core/greek-text.js` είναι πλέον η κοινή πηγή αλήθειας. Ο ειδικός κώδικας Windows βρίσκεται στο `adapters/windows/`. Το `node scripts/build-web.js` δημιουργεί τόσο το UTF-16LE Windows bundle όσο και το UTF-8 browser bundle, χωρίς ActiveX και WScript στον browser. Με `node scripts/build-web.js --check` και `node tests/browser-text.test.js` ελέγχουμε ότι η συμπεριφορά παραμένει ίδια. Το `web/index.html` ανοίγει απευθείας στον browser από το αποθετήριο που έχεις κατεβάσει. Είναι μόνο επεξεργασία κειμένου, όχι TTS.

## Δεύτερη φάση: Linux AppImage

Σε συνεργασία με το OSarena: κοινό UI και πλατφορμο-ανεξάρτητος πυρήνας, με τοπική μηχανή Pocket TTS και FFmpeg. Το WPF, PowerShell και Windows Script Host είναι ειδικά για Windows. Δεν μεταφέρονται αυτούσια. Το τοπικό Web UI δεν σημαίνει αναγκαστικά απομακρυσμένο server: τυχόν local service να ακούει μόνο σε loopback, με περιορισμένα endpoints, χωρίς αυθαίρετη εκτέλεση εντολών και χωρίς τηλεμετρία.

- Μικρό AppImage: αρχική λήψη μοντέλου από την πηγή του, έλεγχος SHA-256, έπειτα offline.
- Πλήρες offline AppImage: διανομή μόνο μετά την επιβεβαίωση αδειών για συγκεκριμένα binaries, εξαρτήσεις και μοντέλο. Το μέγεθος δεν είναι ακόμη μετρημένο.
- Δοκιμές Linux x86_64, CPU flags, Unicode διαδρομών, φωνών, WAV/MP3, ακύρωσης και μεγάλων κειμένων.

## Τρίτη φάση: macOS και Speech-to-Text

macOS Intel/Apple Silicon: ξεχωριστά builds, δοκιμές και έλεγχος υπογραφής/notarization. Speech-to-Text: ξεχωριστή μηχανή και μοντέλο, ελληνική ακρίβεια και offline λειτουργία προς αξιολόγηση. Δεν είναι λειτουργίες της v1.0.0.

## Codeberg

Διατήρησε το GitHub ως κύριο αποθετήριο προς το παρόν. Στο Codeberg, χρησιμοποίησε New Migration → Git και εισαγωγή από https://github.com/dwrean-net/dwrean-voice-studio. Χρειάζεται λογαριασμός/δικαίωμα εγγραφής στο Codeberg. Έλεγξε branches, tags και τυχόν Releases. Η αντιγραφή Git δεν συγχρονίζει από μόνη της τα release assets ούτε εκτελεί GitHub Actions στο Codeberg. Το Codeberg δεν υποστηρίζει αυτόματο pull mirroring. Δες [τις οδηγίες μεταφοράς](CODEBERG.md) για ασφαλή ενημέρωση επιλεγμένων branches και tags.

Πηγές: https://github.com/kyutai-labs/pocket-tts · https://docs.appimage.org/ · https://docs.codeberg.org/advanced/migrating-repos/ · [άδειες τρίτων](../THIRD_PARTY_NOTICES.md).
