# [![Krystallkula](docs/krystallkula.svg)](https://krystallkula.fly.dev/)

Spå om virkelige hendelser med venner. Åpne invitasjonen, velg et spånavn og
ring inn spådommen. Når fristen går ut, får dere se hva alle svarte.

## Kjør lokalt

```sh
mise install
mise exec -- bin/setup
```

Åpne [kontor 101](http://localhost:3000/spaatelefonen), logg inn med
`v@t.test` og `vert`, og lag en lenke under **Invitasjoner**.

`mise exec -- bin/rails demo:seed` gir fem fiktive spillere og fire spørsmål
i ulike tilstander. Kjør nettlesertestene med `mise exec -- bin/rails test:system` (Chrome).

[Design](DESIGN.md) · [Veikart](ROADMAP.md) · [Drift](docs/drift.md)
