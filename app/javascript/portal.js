document.addEventListener("turbo:load", () => {
  const house = document.querySelector(".house");
  if (!house) return;
  document.documentElement.classList.add("portal-ready");
  const messages = {
    102:"Stengt for opptelling. Vi har funnet tre tilfeller av klarsyn og 412 tilfeller av «det var det jeg mente».",
    201:"Orakelet er på kurs i aktiv lytting. Det vet allerede hvordan det går.",
    202:"Åpningsdatoen avgjøres ved loddtrekning. Ingen er foreløpig trukket ut til å trekke.",
    301:"Saksbehandleren sover. Vi ber publikum respektere arbeidstiden.",
    302:"I den andre tidslinja er kontoret åpent. Der valgte du imidlertid å bli hjemme."
  };
  const car = document.querySelector("#car");
  const note = document.querySelector(".note");
  const pigeon = document.querySelector("#pigeon");
  let floor = 1;
  let knocks = 0;
  function announce(from,text) {
    note.querySelector("strong").textContent = from;
    note.querySelector("span").textContent = text;
    const rect = note.getBoundingClientRect();
    if (rect.bottom > innerHeight || rect.top < 0) note.scrollIntoView({block:"nearest"});
  }
  function travel(next) {
    floor = next;
    car.style.transform = `translateY(${(1-floor)*138}px)`;
  }
  for (const button of document.querySelectorAll("button[data-office]")) {
    const office = button.dataset.office;
    button.setAttribute("aria-pressed","false");
    button.addEventListener("click",()=>{
      for (const item of document.querySelectorAll("button[data-office]")) {
        const selected = item.dataset.office === office;
        item.classList.toggle("lit",selected);
        item.setAttribute("aria-pressed",String(selected));
      }
      travel(Number(office[0]));
      house.classList.toggle("shut",office==="102" && !house.classList.contains("shut"));
      announce(`Kontor ${office} · Under utredning`,messages[office]);
    });
  }
  document.querySelector("#lift").onclick = ()=>{
    travel(floor%3+1);
    announce(`Heisen · ${floor}. etasje`,["De er tilbake der De begynte.","Neste stopp: mellommenneskelige forhold.","Videre oppgang krever dispensasjon fra tyngdekraften."][floor-1]);
  };
  pigeon.onanimationend = ()=>pigeon.classList.remove("hop");
  document.querySelector("#bird").onclick = ()=>{
    if (matchMedia("(prefers-reduced-motion: no-preference)").matches) pigeon.classList.add("hop");
    announce("Internposten",["Budet tar kun imot henvendelser i form av rundstykker.","Skriftlig klage mottatt. Skriftlig klage spist.","De er nå registrert som pårørende til en måke."][knocks++%3]);
  };
});
