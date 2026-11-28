# SchaatsStartlijst — gratis webapp

Deze versie is bedoeld voor gebruik op iPhone via Safari en kan als webapp aan het beginscherm worden toegevoegd. Er is geen Apple Developer-abonnement of TestFlight nodig.

## Online zetten via GitHub Pages (Windows)
1. Pak `SchaatsStartlijst-Webapp.zip` uit.
2. Open je bestaande GitHub-repository.
3. Kies **Add file → Upload files**.
4. Upload alle bestanden uit deze map naar de hoofdmap van de repository: `index.html`, `manifest.webmanifest`, `sw.js`, `icon-192.png`, `icon-512.png`.
5. Klik **Commit changes**.
6. Ga in GitHub naar **Settings → Pages**.
7. Bij **Build and deployment** kies je **Deploy from a branch**.
8. Kies branch **main** en map **/(root)** en klik **Save**.
9. Wacht tot GitHub Pages de URL toont, meestal `https://JOUW-GITHUB-NAAM.github.io/REPOSITORY/`.

## Op je iPhone installeren
1. Open de GitHub Pages-URL in **Safari** (niet in de ingebouwde browser van een andere app).
2. Tik op **Delen**.
3. Kies **Zet op beginscherm** / **Add to Home Screen**.
4. Geef de app eventueel de naam `Startlijst` en tik **Voeg toe**.

## Gebruik
- Tik op **Startlijst openen** en kies een PDF uit Bestanden, iCloud Drive of Downloads.
- Vink rijders aan; de selectie wordt lokaal in Safari op dat apparaat bewaard.
- Gebruik Alle, Mijn selectie, Club of Selectie + club.
- De clubfilter wordt beschikbaar als de PDF een herkenbare clubkolom bevat.

## Privacy en beperkingen
- PDF-inhoud en selecties worden lokaal in de browser verwerkt/opgeslagen; ze worden niet naar een eigen server geüpload.
- De PDF-tekstextractie gebruikt PDF.js vanaf cdnjs, dus de eerste keer PDF openen vereist internet. De app-interface zelf wordt gecachet voor heropenen.
- Dit is een eerste webversie. PDF's met afwijkende opmaak, scans/foto's of tabellen zonder tekstlaag kunnen handmatige correctie of OCR vereisen. Controleer na import of ritten en namen goed zijn herkend.
- iOS kan lokale opslag wissen bij weinig ruimte of wanneer websitegegevens worden verwijderd. Bewaar belangrijke selecties daarom niet uitsluitend in de browser.
