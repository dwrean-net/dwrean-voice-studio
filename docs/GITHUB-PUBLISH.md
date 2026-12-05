# Δημοσίευση στο GitHub (για τον δημιουργό)

Πριν από δημόσια δημοσίευση ολοκλήρωσε το [checklist](RELEASE-CHECKLIST.md). Δημιούργησε repository `dwrean-voice-studio` στον λογαριασμό `dwrean-net` από https://github.com/new, χωρίς αρχικό README, license ή .gitignore (περιέχονται ήδη). Για GitHub Desktop, δημιούργησε/πρόσθεσε τοπικό repository από τον φάκελο του πηγαίου κώδικα, κάνε initial commit και Publish repository. Εναλλακτικά, με Git εγκατεστημένο, άνοιξε τερματικό μέσα στον φάκελο πηγαίου κώδικα και εκτέλεσε:

```sh
git init -b main
git add .
git status --short
git commit -m "Release dwrean Voice Studio v1.0.0"
git remote add origin https://github.com/dwrean-net/dwrean-voice-studio.git
git push -u origin main
```

Αν υπάρχει ήδη repository με commits, μη χρησιμοποιήσεις force push· κάνε clone και ενσωμάτωσε τα αρχεία εκεί. Ο κώδικας δεν περιέχει το EXE· το έτοιμο εκτελέσιμο βρίσκεται στο ξεχωριστό πακέτο ή παράγεται από το CI. Το CI δεν δημοσιεύει αυτόματα release.

Στην αρχική σελίδα του repository, About → γρανάζι: Description `Δωρεάν ελληνικό Text-to-Speech για Windows. Φυσικές φωνές, MP3/WAV και offline λειτουργία μετά την αρχική προετοιμασία.` Website `https://www.dwrean.net/`. Topics: `text-to-speech`, `tts`, `greek`, `windows`, `portable`, `offline`, `pocket-tts`, `wpf`, `powershell`, `accessibility`.

Αφού περάσουν οι δοκιμές, Releases → Draft a new release. Tag `v1.0.0`, target `main`, title `dwrean Voice Studio v1.0.0 – Greek Text-to-Speech`. Επικόλλησε το κείμενο από RELEASE-NOTES.md. Πρόσθεσε τα `dwrean-Voice-Studio-v1.0-Windows-x64.zip` και `dwrean-Voice-Studio-v1.0-Windows-x64.zip.sha256`. Έλεγξε τα ονόματα και το hash, και πάτησε Publish release. Μην ανεβάσεις το πλήρες προσωπικό ZIP που περιέχει τρίτα δυαδικά. Το GitHub προσθέτει αυτόματα Source code ZIP/TAR.GZ.

Πρόσθεσε πραγματικό screenshot του βασικού παραθύρου στο `assets/screenshot.png`, και κατόπιν στο README: `![dwrean Voice Studio σε λειτουργία](assets/screenshot.png)`. Ενεργοποίησε Issues και, εφόσον επιθυμείς, private vulnerability reporting. Το `.github/FUNDING.yml` περιέχει τον σύνδεσμο PayPal. Δεν χρειάζεται να μοιραστείς κωδικούς πρόσβασης ή tokens.
