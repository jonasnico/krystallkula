module PilotQuestions
  REPLACED_TITLES = [
    "Måler Blindern minst 5 cm snø på bakken kl. 07.00 på julaften 2026?",
    "Hvilket navn står først på SSBs liste over guttenavn i 2026?"
  ].freeze

  ENTRIES = {
    rent: {
      title: "Husleiekontoret spør: Koster en toroms over 12 000 kr i måneden i snitt?",
      previous_title: "Koster en toroms over 12 000 kr i måneden i snitt?",
      deadline: [ 2026, 12, 21, 7, 55 ],
      source_url: "https://www.ssb.no/priser-og-prisindekser/boligpriser-og-boligprisindekser/statistikk/leiemarkedsundersokelsen",
      result_rule: "Bruk SSBs første publiserte gjennomsnittlige månedsleie for toromsboliger i hele Norge i 2026. Nøyaktig 12 000 kr teller som nei.",
      answers: [ "Over 12 000 kr", "12 000 kr eller mindre" ],
      check_after: [ 2026, 12, 21, 8 ]
    },
    trump: {
      title: "Blir det jul i caps lock hos Trump?",
      deadline: [ 2026, 12, 23, 23, 59 ],
      source_url: "https://truthsocial.com/@realDonaldTrump",
      result_rule: "Ja hvis Trump skriver «MERRY CHRISTMAS» med store bokstaver i et eget Truth Social-innlegg 24. eller 25. desember 2026, norsk tid. Delinger og tekst i bilder teller ikke.",
      answers: %w[Ja Nei],
      check_after: [ 2026, 12, 24 ]
    },
    earthquakes: {
      title: "Får etatens seismograf julefri, eller blir det skjelv på minst 6,0?",
      previous_title: "Registrerer USGS minst ett jordskjelv med styrke 6,0 eller høyere i julehelgen?",
      deadline: [ 2026, 12, 23, 23, 59 ],
      source_url: "https://earthquake.usgs.gov/fdsnws/event/1/count?starttime=2026-12-23T23:00:00Z&endtime=2026-12-26T22:59:59.999Z&minmagnitude=6&eventtype=earthquake",
      result_rule: "Tell jordskjelv i hele verden fra 24. desember 2026 kl. 00.00 til rett før 27. desember kl. 00.00, norsk tid. Nøyaktig 6,0 teller. Les av 28. desember kl. 18.00. Et svar på 0 betyr ingen; en utilgjengelig kilde betyr at vi venter.",
      answers: [ "Ingen", "Minst ett" ],
      check_after: [ 2026, 12, 28, 18 ]
    },
    retail: {
      title: "Julehandelen er til revisjon: Handlet vi mer i november enn i oktober?",
      previous_title: "Tok julehandelen fart allerede i november?",
      deadline: [ 2026, 12, 29, 7, 55 ],
      source_url: "https://www.ssb.no/varehandel-og-tjenesteyting/varehandel/statistikk/varehandelsindeksen",
      result_rule: "Bruk SSBs først publiserte månedsendring fra oktober til november 2026 for sesongjustert salgsvolum, rad 47 (detaljhandel). Bruk volum, ikke omsetning i kroner. 0,0 % teller som uendret.",
      answers: [ "Steg", "Uendret eller falt" ],
      check_after: [ 2026, 12, 29, 8 ]
    },
    snow: {
      title: "Kan etaten føre minst fem centimeter nyttårssnø på Blindern?",
      previous_title: "Ligger det minst 5 cm snø på Blindern på nyttårsaften?",
      deadline: [ 2026, 12, 30, 23, 59 ],
      source_url: "https://www.yr.no/nb/historikk/tabell/1-73738/Norge/Oslo/Oslo/Blindern?q=siste-30-dager",
      result_rule: "Bruk «Snødybde cm» for 31. desember 2026 i Yrs målinger fra Oslo (Blindern), ikke værvarselet. Nøyaktig 5 cm teller som minst 5 cm. En manglende måling teller ikke som 0.",
      answers: [ "Minst 5 cm", "Under 5 cm" ],
      check_after: [ 2027, 1, 1 ]
    },
    times_square_dog: {
      title: "Etaten følger med: Får en hund skjermtid på Times Square ved midnatt?",
      previous_title: "Får en hund skjermtid på Times Square?",
      deadline: [ 2026, 12, 31, 23, 59 ],
      source_url: "https://www.timessquarenyc.org/nye/nye-live-webcast",
      result_rule: "Se det første minuttet etter midnatt i New York (1. januar 2027 kl. 06.00 norsk tid) i arrangørens offisielle sending. Ja hvis en ekte hund er synlig. Reklame og arkivklipp teller ikke. Hvis minuttet ikke kan sjekkes, venter vi med fasit.",
      answers: %w[Ja Nei]
    },
    bigfoot: {
      title: "Får etaten en Bigfoot-sak å journalføre i januar?",
      previous_title: "Kommer Bigfoot på rapport i januar?",
      deadline: [ 2026, 12, 31, 23, 59 ],
      source_url: "https://www.bfro.net/GDB/newadd.asp?Show=AB",
      result_rule: "Sjekk BFROs liste over nye rapporter 1. februar 2027 kl. 18.00 norsk tid. Ja hvis minst én oppføring gjelder en hendelse i januar 2027. Datoen for hendelsen teller, ikke publiseringsdatoen eller om Bigfoot finnes. En utilgjengelig liste gir ikke fasit.",
      answers: %w[Ja Nei]
    },
    jensen: {
      title: "Antrekkskontroll på CES: Stiller Jensen Huang i skinnjakke?",
      previous_title: "Stiller Jensen Huang i skinnjakke på CES?",
      deadline: [ 2027, 1, 4, 23, 59 ],
      source_url: "https://www.youtube.com/@NVIDIA/videos",
      result_rule: "Se antrekket første gang Jensen selv snakker i det tidligst publiserte offisielle CES 2027-opptaket på NVIDIAs YouTube-kanal. Finner vi ingen slik opptreden innen 12. januar kl. 23.59 norsk tid, teller det som ingen opptreden.",
      answers: [ "Skinnjakke", "Annet antrekk", "Ingen opptreden publisert" ]
    },
    globes: {
      title: "Etaten fører referat: Nevner Nikki Glaser Trump eller AI først på Golden Globes?",
      previous_title: "Hva nevner Nikki Glaser først på Golden Globes: Trump eller AI?",
      deadline: [ 2027, 1, 10, 23, 59 ],
      source_url: "https://goldenglobes.com/articles/nominations-announced-for-84th-annual-golden-globes/",
      result_rule: "Bruk hele åpningsmonologen 11. januar norsk tid. Det første uttalte ordet «Trump», «AI» eller uttrykket «artificial intelligence» avgjør. Antydninger teller ikke. «Ingen av dem» krever at vi kan sjekke hele monologen.",
      answers: [ "Trump først", "AI først", "Ingen av dem" ]
    }
  }.freeze

  def self.attributes(entry)
    entry.slice(:title, :source_url, :result_rule).merge(locks_at: Time.zone.local(*entry.fetch(:deadline)))
  end

  def self.matches?(question, attributes, entry)
    attributes.all? { |name, value| question.public_send(name) == value } &&
      question.answer_options.pluck(:label) == entry.fetch(:answers)
  end
end
