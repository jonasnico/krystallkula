let audio;

function beep(frequency,delay=0,duration=.12) {
  if (!audio) return;
  const time = audio.currentTime + delay;
  const oscillator = audio.createOscillator();
  const gain = audio.createGain();
  oscillator.frequency.value = frequency;
  gain.gain.setValueAtTime(0,time);
  gain.gain.linearRampToValueAtTime(.04,time+.01);
  gain.gain.linearRampToValueAtTime(0,time+duration);
  oscillator.connect(gain).connect(audio.destination);
  oscillator.start(time);
  oscillator.stop(time+duration+.01);
}
function tone(index) {
  beep(index ? [697,770,852][Math.floor((index-1)/3)%3] : 941);
  beep(index ? [1209,1336,1477][(index-1)%3] : 1336);
}
function melody(...notes) {
  notes.forEach((note,i) => beep(note,i*.105,.18));
}

document.addEventListener("turbo:load", () => {
  const cradle = document.querySelector(".cradle");
  if (!cradle) return;

  const oracle = document.querySelector("#oracle");
  const sound = document.querySelector("#sound");
  function showSound() {
    sound.hidden = !window.AudioContext;
    sound.textContent = audio ? "Lyd på" : "Lyd av";
    sound.setAttribute("aria-pressed", String(Boolean(audio)));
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
      oracle.textContent = "Ingen summetone. Du kan fortsatt spå uten lyd.";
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
  let lifts = 0;
  cradle.disabled = false;
  cradle.onclick = () => {
    oracle.textContent = replies[lifts++ % replies.length];
    melody(440, 440);
  };

  const zero = document.querySelector("#zero");
  const visions = [
    "Du vil snart motta et tegn. Sannsynligvis et spørsmålstegn.",
    "En gammel flamme vender tilbake. Sjekk brødristeren.",
    "Svaret er ja. Spørsmålet er unntatt offentlighet."
  ];
  let calls = 0;
  zero.hidden = false;
  zero.onclick = () => {
    oracle.textContent = `Orakelet: ${visions[calls++ % visions.length]}`;
    oracle.scrollIntoView({ block: "nearest" });
    melody(523, 659, 523);
  };

  const alias = document.querySelector("#alias");
  if (alias) {
    const names = ["Tåke-Tor", "Premonika", "Spåre", "Synske Synnøve", "Nostradumle"];
    let index = Math.floor(Math.random() * names.length);
    alias.hidden = false;
    alias.onclick = () => {
      document.querySelector("#user_nickname").value = names[index++ % names.length];
      tone(1);
    };
  }

  document.querySelectorAll(".option input").forEach((radio, index) => {
    radio.onchange = () => tone(index + 1);
  });
  for (const button of document.querySelectorAll("[data-copy]")) {
    if (!navigator.clipboard) break;
    button.hidden = false;
    button.onclick = async () => {
      const field = document.getElementById(button.dataset.copy);
      try {
        await navigator.clipboard.writeText(field.value);
        button.textContent = "Lenka er kopiert";
      } catch {
        field.select();
        button.textContent = "Kopier den markerte lenka manuelt";
      }
    };
  }
});
