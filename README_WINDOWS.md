# SchaatsStartlijst — TestFlight vanaf Windows

Dit project is voorbereid om vanaf Windows via GitHub Actions op een macOS runner te bouwen en naar TestFlight te uploaden.

## Eenmalig instellen

1. Maak een Apple Developer-account aan en zorg dat het contract voor App Store Connect is geaccepteerd.
2. Maak in App Store Connect een nieuwe iOS-app aan met dezelfde Bundle ID als in het Xcode-project. De standaardwaarde is `nl.schaatsstartlijst.app`; verander die indien nodig.
3. Maak een App Store Connect API key aan met rechten die voldoende zijn om TestFlight builds te uploaden.
4. Maak een GitHub repository en upload deze map.
5. Voeg in GitHub onder **Settings → Secrets and variables → Actions** deze repository secrets toe:
   - `APP_STORE_CONNECT_KEY_ID`
   - `APP_STORE_CONNECT_ISSUER_ID`
   - `APP_STORE_CONNECT_PRIVATE_KEY` (de inhoud van het `.p8` bestand, base64-gecodeerd)
6. Push een tag zoals `v1.0.0` of start de workflow handmatig via **Actions → Build and upload to TestFlight → Run workflow**.

## Belangrijk

De signing/provisioning wordt door Xcode op de macOS runner geregeld met automatische signing. Hiervoor moet de Bundle ID bestaan in het Apple Developer-account en moet de gebruikte App Store Connect/API-configuratie daarvoor geautoriseerd zijn.

## Lokale iPhone-test

Je hoeft op Windows geen Xcode te installeren. De bedoeling van deze configuratie is juist dat GitHub Actions de macOS/Xcode-build uitvoert. Na een geslaagde upload verschijnt de build in App Store Connect en kan hij via TestFlight op de iPhone worden geïnstalleerd.
