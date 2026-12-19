let audio;
let lifts = 0;
let glances = 0;
let recording = 0;
const recordings = [
  "Opptak fra 1976: «Trykk firkant for å gå tilbake.» Firkanttasten er dessverre ikke oppfunnet på denne modellen.",
  "Opptak fra 1981: «Hvis du hører din egen stemme fra i morgen, vennligst ikke avbryt.»",
  "Opptak fra 1987: «Fremtiden er på linje to. Linje to ble dessverre inndratt ved siste budsjettkutt.»",
  "Opptak fra 1993: «Ved mistanke om klarsyn, fyll ut skjema 4B. Vi sender det så snart vi vet når du trenger det.»"
];
const visions = [
  "Jeg ser en stor sum penger. Den går ut av kontoen din.",
  "En fremmed vil vite hvor du bor. Det er sannsynligvis et bud.",
  "Du skal snart få rett. Dessverre er det ingen som husker hva du sa.",
  "Jeg ser en høy, mørk skikkelse. Vent litt. Det er en gulvlampe.",
  "Merkur er i retrograd. Du kan likevel ta ut av oppvaskmaskinen.",
  "Noen tenker på deg akkurat nå. De lurer på hvor du la laderen.",
  "Du kommer til å åpne kjøleskapet igjen. Utvalget er uendret.",
  "En dør lukkes. En annen åpnes. Du er på Hamar stasjon.",
  "Jeg ser et langt og lykkelig liv. Batteriet er på 4 prosent.",
  "En melding fra fortiden er på vei. Du har glemt å melde deg ut av klassechatten.",
  "Det blir opphold. Hvor lenge du må vente på bussen, er en annen sak.",
  "En gammel flamme vender tilbake. Husk å rense lofilteret.",
  "Jeg ser kø på E18. Fremtiden ligger i venstre felt og kommer heller ingen vei.",
  "Vaffelpresset øker. Etaten har satt fram et ekstra jern.",
  "Fremtiden skulle vært klar før fellesferien. Den ble sendt på høring.",
  "Det blir glatt ved postkassa. Etaten strør så snart det er ført i protokollen.",
  "Jeg ser en pakke på vei. Orakelet har samme sporingsnummer som deg.",
  "Det blir dugnad på lørdag. Etaten stiller med én rive og tre observatører."
];
let vision = Math.floor(Math.random() * visions.length);
const motion = matchMedia("(prefers-reduced-motion: no-preference)");

function beep(frequency, delay = 0, duration = 0.12) {
  if (!audio) return;
  const time = audio.currentTime + delay;
  const oscillator = audio.createOscillator();
  const gain = audio.createGain();
  oscillator.frequency.value = frequency;
  gain.gain.setValueAtTime(0, time);
  gain.gain.linearRampToValueAtTime(0.04, time + 0.01);
  gain.gain.linearRampToValueAtTime(0, time + duration);
  oscillator.connect(gain).connect(audio.destination);
  oscillator.start(time);
  oscillator.stop(time + duration + 0.01);
}

function tone(index) {
  beep(index ? [697, 770, 852][Math.floor((index - 1) / 3) % 3] : 941);
  beep(index ? [1209, 1336, 1477][(index - 1) % 3] : 1336);
}

function melody(...notes) {
  notes.forEach((note, i) => beep(note, i * 0.105, 0.18));
}

function triggerClass(element, className) {
  if (!element || !motion.matches) return;
  element.classList.remove(className);
  void element.offsetWidth;
  element.classList.add(className);
}

window.addEventListener("keydown", (event) => {
  if (!document.querySelector(".cradle")) return;
  if (event.altKey || event.metaKey || event.ctrlKey || event.repeat) return;
  if (event.target.matches("input:not([type=radio]), textarea, select")) return;

  if (event.key === "Escape") document.querySelector("#home")?.click();
  if (event.key === "0") document.querySelector("#zero")?.click();
  if (/^[1-9]$/.test(event.key)) document.querySelector(`[data-digit="${event.key}"]`)?.click();
});

document.addEventListener("turbo:load", () => {
  const cradle = document.querySelector(".cradle");
  if (!cradle) return;

  const main = document.querySelector("main");
  const receiver = document.querySelector(".receiver");
  const glass = document.querySelector(".glass");
  const watch = document.querySelector(".watch");
  const pupil = document.querySelector(".pupil");
  const plate = document.querySelector(".plate");
  const line = document.querySelector("#line");
  const oracle = document.querySelector("#oracle");
  const sound = document.querySelector("#sound");

  function showSound() {
    sound.hidden = !window.AudioContext;
    sound.textContent = audio ? "Lyd på" : "Lyd av";
    sound.setAttribute("aria-pressed", String(Boolean(audio)));
  }

  function dispatch(text, notes = []) {
    const paragraph = document.createElement("p");
    paragraph.textContent = text;
    const close = document.createElement("button");
    close.type = "button";
    close.textContent = "Legg på";
    const trigger = document.activeElement;
    close.onclick = () => {
      oracle.replaceChildren();
      if (receiver) {
        receiver.classList.remove("off-hook", "ring");
        triggerClass(receiver, "hang-up");
      }
      melody(220, 165);
      if (trigger?.isConnected) trigger.focus({ preventScroll: true });
    };
    oracle.replaceChildren(paragraph, close);
    triggerClass(oracle, "paper");
    if (receiver) {
      receiver.classList.remove("hang-up");
      receiver.classList.add("off-hook");
      triggerClass(receiver, "ring");
    }
    if (notes.length) melody(...notes);
    oracle.scrollIntoView({ block: "nearest" });
  }

  if (receiver) receiver.onanimationend = () => receiver.classList.remove("ring", "hang-up");
  if (glass) {
    glass.onanimationend = () => glass.classList.remove("connect");
    triggerClass(glass, "connect");
  }
  if (oracle) oracle.onanimationend = () => oracle.classList.remove("paper");
  if (watch) watch.onanimationend = () => watch.classList.remove("blink");

  const chime = main?.dataset.chime;
  if (chime === "saved") {
    triggerClass(receiver, "ring");
    melody(440, 554, 659);
    delete main.dataset.chime;
  } else if (chime === "award") {
    triggerClass(receiver, "ring");
    melody(392, 494, 587, 784);
    delete main.dataset.chime;
  } else if (document.querySelector(".verdict.award")) {
    melody(392, 494, 587, 784);
  }

  showSound();
  sound.onclick = async () => {
    sound.disabled = true;
    try {
      if (audio) {
        await audio.close();
        audio = null;
      } else {
        audio = new AudioContext();
        await audio.resume();
        tone(0);
      }
    } catch {
      audio = null;
      dispatch("Ingen summetone. Du kan fortsatt spå uten lyd.");
    } finally {
      showSound();
      sound.disabled = false;
    }
  };

  const replies = [
    "Hallo? Det er deg fra i morgen. Ta med paraply.",
    "Det er fremdeles deg. Husk at paraplyen ligger på jobben.",
    "Televerket her. Du har ringt deg selv tre ganger. Det regnes som et møte."
  ];
  cradle.disabled = false;
  cradle.onclick = () => {
    lifts++;
    dispatch(replies[(lifts - 1) % replies.length], lifts % 3 ? [440, 440] : [392, 330, 262, 196]);
  };

  if (watch) {
    watch.disabled = false;
    watch.onclick = () => {
      triggerClass(watch, "blink");
      glances++;
      dispatch(
        glances % 2
          ? "Kula ser rett gjennom deg. Du har glemt å fjerne prislappen."
          : "Vennligst ikke stirr. Kula er ny i stillingen.",
        [660, 880]
      );
    };
  }

  if (plate) {
    plate.disabled = false;
    plate.onclick = () => {
      dispatch(recordings[recording], [523, 392, 440, 330, 262]);
      recording = (recording + 1) % recordings.length;
    };
  }

  const zero = document.querySelector("#zero");
  if (zero) {
    zero.hidden = false;
    zero.onclick = () => {
      vision = (vision + 1) % visions.length;
      dispatch(`Orakelet: ${visions[vision]}`, [523, 659, 523]);
    };
  }

  const alias = document.querySelector("#alias");
  if (alias) {
    const names = [
      "Tåke-Tor", "Astral-Britt", "Klarsynte Kåre", "Madame Mjøsa",
      "Spåle", "Rune Leser", "Siv med det tredje øyet"
    ];
    const input = document.querySelector("#user_nickname");
    const message = document.querySelector("#message");
    alias.hidden = false;
    alias.onclick = () => {
      const choices = names.filter((choice) => choice !== input.value);
      input.value = choices[Math.floor(Math.random() * choices.length)] || names[0];
      if (message) message.textContent = `Åndene foreslår ${input.value}. De er ikke enstemmige.`;
      tone(3);
    };
  }

  document.querySelectorAll(".option input[type=radio]").forEach((radio, index) => {
    radio.onchange = () => {
      tone(index + 1);
      const label = radio.closest(".option");
      if (line && label?.dataset.label) {
        const prefix = label.dataset.prefix || "Jeg ser ... ";
        const text = prefix === "Fasit: " ? label.dataset.label : label.dataset.label.toLowerCase();
        line.textContent = `${prefix}${text}`;
      }
      if (pupil && motion.matches) {
        pupil.style.translate = `${(index - 1.5) * 7}px`;
      }
    };
  });

  for (const button of document.querySelectorAll("[data-copy]")) {
    if (!navigator.clipboard) break;
    button.hidden = false;
    button.onclick = async () => {
      const field = document.getElementById(button.dataset.copy);
      try {
        await navigator.clipboard.writeText(field.value);
        button.textContent = "Lenka er kopiert.";
      } catch {
        field.select();
        button.textContent = "Kunne ikke kopiere. Kopier den merkede lenka manuelt.";
      }
    };
  }
});
