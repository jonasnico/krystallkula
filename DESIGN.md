# Krystallkula

**Et offentlig tjenestetilbud for uavklarte fremtidsforhold.**

Krystallkula er universet og hovedportalen. Spådomsetaten er den første
leietakeren. Spåtelefonen er apparatet på kontor 101.

## Hovedportalen

På `/` står et norsk administrasjonsbygg fra 1970-tallet
sett i snitt. Vinduene er innganger, ikke pynt. De samme romnumrene finnes på
en lesbar etasjetavle ved siden av bygget, under på mobil. Den åpne tjenesten
står først på tavla og er en vanlig lenke. Delte invitasjoner og spørsmål skal
gå rett til tjenesten, aldri via en obligatorisk omvisning. Bygget er åpent
for alle. Spåtelefonen krever at du er invitert spiller eller ansatt.

| Kontor | Leietaker | Funksjon |
| --- | --- | --- |
| 101 | Spådomsetaten | Spå om virkelige hendelser sammen. Åpent. |
| 102 | Skjebnearkivet | Arkivskap for gamle spådommer og tvilsomme prestasjoner. |
| 201 | Orakeltjenesten | Personlige råd fra en automat. |
| 202 | Tilfeldighetsdirektoratet | Mekanisk trekning av små og store avgjørelser. |
| 301 | Drømmetydningskontoret | Skriftlig uttalelse om nattens hendelser. |
| 302 | Institutt for alternative tidslinjer | Hva om du hadde fått rett? |

101 er åpent. Resten er under utredning: gi en kort, lokal beskjed fra
kontoret ved besøk. Ikke lat som tjenesten er ferdig. Et rom åpner først når
det har en egen destinasjon. Gi da både vinduet og tavla samme lenke.

Hold universet sammen med øyet i kula, det kursive navnet, trykte skilt og
tørr bokmålshumor. Alt det absurde presenteres med største selvfølgelighet.
Ingen forklarer vitsen. Hver leietaker kan ha sin egen tidsepoke, palett,
lyd og bruksgjenstand. Ikke sett telefontaster på et arkivskap.

Portalen har dempet turkis himmel, furugrønn skiltemalje, lys betong og
oransje sol. Vis etatene gjennom tingene på pultene. Behold minst 48 px
trefflate, tydelig tastaturfokus og tekstlige svar også når heisen står
stille. Små hemmeligheter skal være frivillige, også for førstegangsbesøkende.

## Spådomsetaten · kontor 101

Spådomsetaten er avsenderen. Spåtelefonen står på typeskiltet.
Øyet og «Til Krystallkula» viser veien tilbake til portalen.
Bruk [spaatelefonen-v2.html](spaatelefonen-v2.html) som referanse for stil,
animasjoner, samspill og ordlyd i Spåtelefonen — med to faste unntak:
både lydknappen og «0 Orakelet» sitter øverst i `.hardware` ved telefonrøret som
mekaniske spesialknapper (mens bunnen er forbeholdt navigasjon til sentralen),
og vi bruker «ansatt» (ikke «vert») for den interne `host`-rollen.

Operatøren tar klarsyn på største
alvor, selv når saken gjelder tre centimeter snø på Blindern. Målet er at en venn
kan åpne en lenke fra en chat, velge et navn og spå på under 20 sekunder.

Sentralen ligger på `/spaatelefonen`. En invitasjon via `/bli-med` sender
spilleren direkte dit. Delte spørsmål har fortsatt adressen `/questions/:id`.

### Slik snakker vi i telefonen

Skriv på bokmål. Bruk «du», korte verb og konkrete beskjeder. La operatøren
være tørr og hjelpsom. Vitsen går på etaten, aldri på den som bommet.
Én rar detalj er nok. Ikke la en vits erstatte frist, konsekvens eller løsning.

| Situasjon | På skjermen | Handling |
| --- | --- | --- |
| Første besøk | Hvem har jeg på tråden? | Velg spånavn · Sett meg over |
| Personlig lenke | Hei, Liv! Vi fant deg i kartoteket. | Fortsett som Liv |
| Oversikt | Spåsentralen | Etterlys et syn |
| Åpent | Åpen linje · frist i norsk tid | Avgi spådom |
| Kvittering | Du spådde: 6–15 cm | Jeg har fått et nytt syn |
| Låst | Skjebnen tenker. Svarene er låst. | Se hvem som spådde hva |
| Avgjort | Fasiten har ringt | Les fasit og egen spådom uten ekstra trykk |
| Avlyst | Brutt forbindelse · Avlyst: [grunn] | Til spåsentralen |
| Ansatt | Ansattinngang | Logg inn |
| Utløpt | Lenka virker ikke lenger. | Be en ansatt om en ny lenke |
| 404 | Denne siden finnes ikke. Vi burde ha forutsett det. | Til spåsentralen |
| Driftsfeil | Vi har mistet kontakten med den andre siden. | Prøv igjen |

Bruk «Slett spørsmålet», «Avlys spørsmålet» og «Publiser fasit» bokstavelig.
Hvis en innsending feiler: behold feltene, si hva som må rettes og flytt fokus dit.
Ikke vis en kvittering før lagring er bekreftet.

### Apparatet

Ett apparat med ett display og ett sett taster. Ingen ekstra kort inni telefonen.
Øverst står aktuell linje, deretter spørsmålet og nødvendig kontekst. Tastene
under viser valgene. Mørk tast er neste hovedhandling. Lydknappen og «0 Orakelet»
sitter øverst ved typeskiltet og telefonrøret, mens bunnen er forbeholdt
navigasjon tilbake til sentralen fra undersidene. Når et påskeegg eller orakelet
åpner en lapp, står telefonrøret av gaffelen til man trykker «Legg på».
Ingen funksjon skal kreve at man husker et nummer.

| Materiale | Farge | Bruk |
| --- | --- | --- |
| Grønn tapet | `#103D34` | Bakgrunn med svakt geometrisk mønster |
| Støpt plast | `#FFB25E` → `#F57926` → `#DF601D` | Kabinett og telefonrør, lys fra øvre venstre hjørne |
| Bakelitt | `#FFF0C6` / `#332117` | Lyse taster, mørk tekst og mekaniske kanter |
| Fosfor | `#C2FFB9` på `#092B26`–`#204F40` | Spørsmål og meldinger; `#B4DFC5` for støttetekst |
| Rav | `#FFCA64` | Valgt tast og fasit, alltid med tekst eller radioknapp |
| Feil | `#872009` på `#FFF1D3` | Feilmelding og destruktiv handling |

**Typografi:** Georgia fet kursiv til logo og typeskilt. Courier New eller
monospace i displayet, 22–29 px til spørsmål, 14–15 px til brødtekst.
Arial eller sans-serif 16 px på taster og i felt. Ingen nettfonter.

**Form:** Bruk 4, 8, 12, 16, 20, 24 og 32 px som avstander. Hjørner:
8 px på felt, 12 på taster, 20 på glass, 36 på kabinett. En tast har
2 px kant og 5 px synlig sokkel. Unngå gradienter uten en fysisk flate.

**Mobil:** 12 px ytre marg. Vis navn og en kompakt utgave av øyet over
apparatet. Ved 928 px får illustrasjonen en egen venstrespalte og spiralledning.
Telefonen skal ikke flytte seg når innholdet blir høyere. La lange navn bryte.
Test med 320 px, skjermtastatur, stor skrift og faktisk nettleser i chat.

### Spådommens gang

- En gruppelenke gjelder i én uke. En ny erstatter den gamle. En personlig
  lenke er privat, varer 30 minutter og kan brukes én gang. Ikke vis den i en
  delbar gruppemelding. Utlogging må forklare hvordan man kommer tilbake.
- Alle spillere kan stille spørsmål. Krev to ulike svar, fremtidig frist i
  `Europe/Oslo` og HTTPS-kilde. Vis `DD.MM.YYYY kl. HH:MM norsk tid`.
- Et trykk velger. Først «Avgi spådom» sender. Vis siste lagrede valg. Før
  fristen er andres svar hemmelige, også ved avlysning. Ikke send dem til klienten.
- Etter fristen vises alternativene i samme rekkefølge, også null svar.
  Vis antall, proporsjon og navn. Bare forfatteren publiserer fasit. Skill
  riktig svar fra flertallet. Vis treff, bom eller «Du spådde ikke denne gangen».
- Ansatte kan endre eller slette før første svar og før fristen. Deretter
  kan et uavgjort spørsmål avlyses med offentlig grunn på maks 200 tegn.
  Ikke slett spådommene. Vis en egen bekreftelsesside for begge handlinger.

### Lyd, bevegelse og små hemmeligheter

Lyd er av ved oppstart. Etter aktivt samtykke: korte, svake totonesignaler
ved valg, en stigende kvittering ved lagring og en liten kjenningsmelodi ved
avsløring. Av-knappen skal også stoppe pågående lyd. Ingen tale eller mikrofon.

Tast: 4 px ned på 100 ms. Blikk: 160 ms. Linjeskift: 200 ms. Telefonrøret
vipper to ganger à 250 ms. Bruk `cubic-bezier(.23,1,.32,1)` for respons,
`ease-in-out` for ringingen. Ikke vent på animasjoner for å vise fasit.
Ved redusert bevegelse: behold teksten og sluttstillingen uten bevegelse.

Påskeegg hører hjemme i apparatet, ikke i kritiske handlinger. La et trykk på
en fysisk detalj gi en kort replikk, et blunk eller en lyd. Gjentatte trykk kan
avsløre en ny replikk. Ikke bruk nedtelling, skjult poengsum eller daglige krav.
Ingen hemmelighet skal endre svar, tømme et skjema, kapre fokus eller kreve lyd.

## Før en skjerm er ferdig

Kan den brukes uten lyd, animasjon, mus eller kjennskap til internvitsen?
Er tastene minst 48 px, fokus synlig og kontrasten minst 4,5:1 for vanlig tekst?
Bruk `fieldset`, `legend`, radio, `time`, `role="status"` og `role="alert"`.
Test tomt, langt, feil, tilbake og dobbelttrykk. I Rails er ERB og serveren
fasit for rettigheter, klokkeslett og lagring. Turbo, CSS og små lydmoduler
forsterker opplevelsen. Ikke flytt prototypens lokale ruting inn i produksjon.

## Avgrensede oppgaver som kan delegeres

Gi én oppgave om gangen. Les språkreglene over, hold deg til oppgitte filer
og lever en liten diff med en kort beskrivelse av hva du prøvde. Ikke endre
tilgang, frister, lagring eller fasit. Stopp hvis oppgaven krever slike endringer.

### Nå: Utvid orakelets repertoar

Legg til seks replikker i `visions` i `app/javascript/phone.js`. Maks 90 tegn
per replikk. Bruk norsk hverdag og etatens tørre tone. Ikke endre hendelser
eller lyd. Trykk «Orakelet» gjennom hele runden med lyd av: ingen gjentakelser
før første replikk kommer tilbake, og et påbegynt svar skal stå urørt.

### Nå: Prøv de vanskelige skjermene

Bruk lokale testdata: tom sentral, 32 tegn uten mellomrom i spånavnet og en
lang spørsmålstittel. Prøv 320 og 928 px, med tastatur og redusert bevegelse.
Rapporter skjerm, bredde og steg for å gjenskape hvert problem. Rett kun
bekreftede layoutfeil i `app/assets/stylesheets/application.css`. Ikke skjul
overflyt eller forkort teksten. Vis før og etter med fiktive data.

### Senere: Lag en spørsmålsbank til gjennomgang

Lever fem forslag som tekst, uten å skrive til databasen. For hvert forslag:
ett uventet spørsmål, gjensidig utelukkende og uttømmende svar, frist i norsk
tid før utfallet kan bli kjent, offentlig HTTPS-kilde og en setning om hvordan
forfatteren leser av fasiten. Oppgi hva som skjer ved delt førsteplass eller
manglende tall. Merk kilder som ikke er kontrollert. En ansatt godkjenner før bruk.
