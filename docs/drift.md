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
Importen hopper over spørsmål som finnes fra før eller har passert fristen.

**Fasitkilder:** SeKlima: Snødybde på Oslo–Blindern (`SN18700`) kl. 07.00 norsk
tid 24. desember; manglende måling gir ingen fasit. FIDE: VM-titlene i hurtig-
og lynsjakk, åpen klasse. SSB: Førsteplass blant guttenavn gitt i 2026.

## Sikkerhetskopi

Før en migrering: Bruk SQLite sin `.backup` på `/data/krystallkula/production.sqlite3`.
Last ned kopien med `fly ssh sftp get`, sjekk den med `PRAGMA integrity_check;`
og lagre den kryptert utenfor Fly og Git. En app-rollback gjenoppretter ikke databasen.
