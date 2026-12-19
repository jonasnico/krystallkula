# Drift av Krystallkula

Fly.io holder én maskin med 512 MB RAM i gang i Frankfurt også uten trafikk.
SQLite ligger på et eget volum. Push til `main` deployer etter grønn CI.
Pull requests og endringer som bare berører `docs/` eller Markdown-filer
i roten, kjører sjekkene uten deploy.

## Deploy

Opprett `FLY_API_TOKEN` i GitHub før første automatiske deploy. Dette tokenet
gjelder bare Krystallkula og utløper etter 90 dager. Kjør samme kommando for å fornye:

```sh
(
  token=$(fly tokens create deploy --app krystallkula --name github-actions --expiry 2160h) &&
    printf '%s' "$token" | gh secret set FLY_API_TOKEN --repo jonasnico/krystallkula
)
```

`RAILS_MASTER_KEY` ligger separat i Fly Secrets, ikke i GitHub. Ved manuell
deploy fra repoet: `fly deploy --remote-only --ha=false`. Sjekk
[`/up`](https://krystallkula.fly.dev/up) etter deploy.

## Ansatte og pilotspørsmål

Koble til med `fly ssh console --user rails`.
Fra `/rails` kan du opprette en ansatt i `bin/rails console`:

```ruby
require "io/console"
User.create!(email_address: "deg@example.com", password: STDIN.getpass("Passord: ")); nil
```

Gå ut av konsollen og kjør `bin/rails 'pilot:seed[deg@example.com]'` med den ansattes adresse.
Hvis det bare finnes én ansatt, holder `bin/rails pilot:seed`. Importen legger
inn de ni godkjente spørsmålene og hopper over eksisterende eller utløpte
spørsmål. Den tar de gamle spørsmålene om julesnø og guttenavn ut av sentralen,
men beholder lagrede svar. Carlsen-spørsmålet endres ikke.

Kjør `bin/rails pilot:check` for forslag til fasit for låste, uavgjorte
pilotspørsmål. Den sjekker SSB (toroms og julehandel), USGS (jordskjelv) og
Yr (Blindern), og skriver ut kilde eller grunn til at den må vente. For Trump
foreslår den bare «Ja» ved treff i arkivet, med lenke til originalinnlegget.
Uten treff må forfatteren sjekke manuelt. Sjekk SSB
ved publisering: oppslag senere kan vise reviderte tall. Times Square,
Bigfoot, Jensen Huang og Golden Globes sjekkes manuelt. Kommandoen publiserer ingenting; bare
forfatteren kan publisere den kontrollerte fasiten i Spåtelefonen.

## Sikkerhetskopi

Før en migrering: Bruk SQLite sin `.backup` på `/data/krystallkula/production.sqlite3`.
Last ned kopien med `fly ssh sftp get`, sjekk den med `PRAGMA integrity_check;`
og lagre den kryptert utenfor Fly og Git. En app-rollback gjenoppretter ikke databasen.
