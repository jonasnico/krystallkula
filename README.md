# Krystallkula

En liten Rails-app for å tippe på ting sammen med venner.

## Kjør lokalt

```sh
mise install
mise exec -- bin/setup --skip-server
mise exec -- bin/rails server
```

Åpne [localhost:3000](http://localhost:3000). Det er ingen åpen registrering.
Opprett vertskontoen med `mise exec -- bin/rails console`:

```ruby
require "io/console"
User.create!(email_address: "deg@example.com", password: STDIN.getpass("Passord: "))
```

Logg inn som vert og åpne **Invitasjoner** for å lage en gruppelenke. Spillere velger
bare et kallenavn. Test lenka i et privat nettleservindu hvis du allerede er logget inn.
Lenker fra `localhost` virker bare på maskinen appen kjører på.

## Første deploy til Fly.io

Sjekk **Billing** i den personlige Fly-organisasjonen før du oppretter noe.
Forbruket summeres på tvers av apper i organisasjonen. [Free-planen](https://docs.fly.io/about/free-plan/)
har $5 inkludert, ikke et hardt kostnadstak. Oppsettet bruker én maskin i Frankfurt,
256 MB RAM og autostopp. Volumet koster også når maskinen sover.

Fra repoet, med `flyctl` innlogget: sjekk at appnavnet i `fly.toml` er ledig,
og erstatt `DIN_ORG` med navnet på den personlige Free-organisasjonen din.
Hvis appnavnet er tatt, bytt det både i `fly.toml` og i kommandoen under.

```sh
test -s config/master.key &&
fly config validate --strict &&
fly apps create krystallkula --org DIN_ORG &&
fly volumes create krystallkula_data --region fra --size 1 &&
(printf 'RAILS_MASTER_KEY='; tr -d '\r\n' < config/master.key; printf '\n') | fly secrets import --stage &&
fly deploy --ha=false
```

Del aldri `config/master.key` i Git eller chat. Sjekk at
`https://<appnavn>.fly.dev/up` svarer med HTTP 200 etter deploy.

### Vert og pilotspørsmål

Åpne appen for å vekke maskinen. Bruk så `fly ssh console --user rails` og kjør
`cd /rails` og `bin/rails console`. Opprett én vert per person med samme
`User.create!`-kommando som lokalt, men med personens e-postadresse og eget passord.
Det finnes ingen standardkonto eller passordreset på e-post. For å endre et
vertspassord og logge ut vertens gamle økter, kjør dette i Rails-konsollen:

```ruby
require "io/console"
host = User.hosts.find_by!(email_address: "deg@example.com")
host.transaction do
  host.update!(password: STDIN.getpass("Nytt passord: "))
  host.sessions.destroy_all
end
```

Gå ut av Rails-konsollen. Kjør dette i samme SSH-økt for å legge inn piloten:

```sh
bin/rails 'pilot:seed[deg@example.com]'
```

Bruk vertens e-postadresse. Oppgaven hopper over spørsmål som allerede finnes eller
har passert fristen. Ingen pilotdata legges inn automatisk ved deploy.

**Fasitkilder:** I SeKlima brukes Oslo–Blindern (`SN18700`), snødybde kl. 07.00
norsk tid 24. desember; manglende måling er ikke «Nei». Hos FIDE teller kun VM-titlene
i åpen klasse i hurtig- og lynsjakk. Hos SSB brukes førsteplass i den nasjonale
oversikten over guttenavn i 2026, ikke statistikken over hele befolkningen.

### Sikkerhetskopi

Ta kopi før ny deploy eller migrering. I SSH-økten som `rails`, kjør:

```sh
backup=$(mktemp /tmp/krystallkula-backup-XXXXXX)
sqlite3 /data/krystallkula/production.sqlite3 ".backup '$backup'" && printf '%s\n' "$backup"
```

Last ned filen med `fly ssh sftp get <sti-på-maskinen> <lokal-sti>` til et beskyttet
sted utenfor repoet og Fly. Åpne den nedlastede kopien separat med SQLite, kjør
`PRAGMA integrity_check;` og sjekk at spørsmålene finnes. Slett den midlertidige
kopien fra maskinen etter nedlasting. Et app-rollback ruller ikke tilbake databasen.
