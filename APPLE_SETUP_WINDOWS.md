# TestFlight instellen vanaf Windows

## Wat je nodig hebt
- Windows-pc
- GitHub-account
- Apple Developer Program-account
- App Store Connect toegang
- iPhone met TestFlight

## 1. GitHub repository
Maak een lege repository aan op GitHub en upload de inhoud van dit project.

## 2. Bundle ID
In `SchaatsStartlijst.xcodeproj/project.pbxproj` staat voorlopig:

`nl.schaatsstartlijst.app`

Gebruik bij voorkeur een unieke Bundle ID, bijvoorbeeld `nl.jouwclub.schaatsstartlijst`, en maak exact dezelfde identifier aan in Apple Developer → Certificates, Identifiers & Profiles → Identifiers.

## 3. App Store Connect
Maak in App Store Connect een nieuwe iOS-app aan met dezelfde Bundle ID.

## 4. API-key
Maak in App Store Connect → Users and Access → Integrations → App Store Connect API een API key aan.
Bewaar het `.p8` bestand goed. Je hebt Key ID en Issuer ID nodig.

Encodeer het `.p8` bestand als base64 voor de GitHub secret `APP_STORE_CONNECT_PRIVATE_KEY`.

## 5. GitHub secrets
Voeg onder Settings → Secrets and variables → Actions deze secrets toe:

- `APP_STORE_CONNECT_KEY_ID`
- `APP_STORE_CONNECT_ISSUER_ID`
- `APP_STORE_CONNECT_PRIVATE_KEY`

## 6. Build starten
Open Actions → Build and upload to TestFlight → Run workflow.

Je kunt ook een release tag pushen, bijvoorbeeld `v1.0.0`.

Na een geslaagde build wordt de app naar TestFlight geüpload. Apple moet de build eerst verwerken voordat hij op de iPhone verschijnt.
