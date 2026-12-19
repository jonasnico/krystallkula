# Krystallkula roadmap

**Goal:** Watch a small group complete one round, from a chat invitation to
the result. Fix anything that gets in their way before opening another office.

## Ready for a low-cost model

Pick the first `Ready` task not already covered by `main` or an open PR.
Use the ID in the PR title. Stop after one task. For code, set `Done` in
the implementation PR so the change lands with the work. For chat-only
deliveries, record `Awaiting review` here and set `Done` after approval.
Keep status updates local unless explicitly asked to publish.

| ID | Status | Task | Done when |
| --- | --- | --- | --- |
| K01 | Ready | [Stress-test the phone](DESIGN.md#nå-prøv-de-vanskelige-skjermene) | Check empty and long content at 320 and 928 px. Report reproducible issues. Change only `application.css` and only for confirmed defects. |
| K02 | Ready | [Expand the oracle](DESIGN.md#nå-utvid-orakelets-repertoar) | Add six lines to `visions` in `app/javascript/phone.js`. Verify a full cycle without repeats or changes to an unsent pick. |
| K03 | Ready | [Draft five predictions](DESIGN.md#senere-lag-en-spørsmålsbank-til-gjennomgang) | Include two outcomes knowable within a week. Return sourced proposals in chat for approval. No code, seeds or publishing. |
| K04 | Ready | Add eight playful nicknames | Extend only `names` in `app/javascript/phone.js`. Keep names unique and within `User::NICKNAME_LIMIT`. Verify suggestions are editable and never submit the form. |

## Pilot with friends

An employee picks one approved, short-deadline question. Ask two friends to
try it on their phones without coaching. Record friction, not personal data.

- Can they save a first prediction in under 20 seconds and change it later?
- After the deadline, can they tell the group tally from the official result?
- Once the author publishes, can each player see what they picked and whether they were right?

## Decide after the pilot

These need product input before implementation. Use a stronger model to
scope changes spanning screens, permissions or game rules.

- **Receipt:** Is the saved choice clear enough, or should the feed show it too?
- **Reveal:** Does the result stand out from the most popular answer?
- **Office 102 · Skjebnearkivet:** Decide who can see past picks and how
  cancellations count before adding statistics or awards.

Keep Orakeltjenesten and Tilfeldighetsdirektoratet as concepts for now.
