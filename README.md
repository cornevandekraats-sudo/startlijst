# SchaatsStartlijst – iPhone app

Een SwiftUI-app voor iPhone/iPad waarmee je een PDF-startlijst kunt laden, schaatsers handmatig kunt selecteren en tijdens een wedstrijd alleen de relevante schaatsers/ritten kunt tonen.

## Functies

- PDF-startlijst openen via de Bestanden-app.
- Startlijst automatisch uitlezen met PDFKit.
- Handmatig schaatsers aanvinken in **Mijn selectie**.
- Zoekfunctie bij het samenstellen van de selectie.
- Filterweergave: **Alle**, **Mijn selectie**, **Club**, **Selectie + club**.
- Clubfilter werkt wanneer de PDF een herkenbare clubkolom bevat.
- Selectie wordt per ingelezen startlijst op het apparaat bewaard.
- Ritten blijven gegroepeerd per onderdeel en ritnummer.
- Werkt lokaal; er is geen internetverbinding nodig.

## Openen in Xcode

1. Open `SchaatsStartlijst.xcodeproj` op een Mac met Xcode.
2. Kies een iPhone Simulator of aangesloten iPhone.
3. Run de app.
4. Tik op **PDF openen** en kies een startlijst.

De meegeleverde `Voorbeeld_Startlijst.pdf` is gebaseerd op de aangeleverde startlijst en staat in de app-resources.

## Opmerking over PDF-indelingen

De parser is afgestemd op de structuur van de aangeleverde startlijst: baan/kleur, rugnummer, naam, categorie en tijden. De parser probeert daarnaast een clubveld te herkennen als de PDF een kolom `Club` bevat. Omdat PDF's uit verschillende wedstrijdsystemen anders kunnen zijn opgemaakt, kan voor een andere startlijstindeling een kleine parseraanpassing nodig zijn.
