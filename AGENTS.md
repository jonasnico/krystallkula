# Krystallkula

Krystallkula is the public portal. Spådomsetaten runs Spåtelefonen, a private
prediction game for friends. A new player should get from a chat invitation
to a saved prediction in under 20 seconds, without a detour through the portal.

## Before you start

- Asked to pick the next task? Follow [ROADMAP.md](ROADMAP.md). Take one task.
- Changing UI, copy, sound or motion? Read the relevant section of
  [DESIGN.md](DESIGN.md). Write UI copy in Norwegian Bokmål. Joke about the
  agency, not the player. Use «ansatt» for the internal `host` role.
- For local setup, see [README.md](README.md). Preview all four question states
  with `mise exec -- bin/rails demo:seed`. For deployment, see [drift](docs/drift.md).

## Keep these boundaries

- Use server-rendered ERB, vanilla CSS, Propshaft and Importmap. Predictions
  must work without JavaScript. Check interactive features after Turbo navigation.
- Only the portal is public among the game screens. Keep questions and picks
  behind authentication. Never expose invitation links in screenshots or logs.
- Rails enforces deadlines. Display Oslo time. Never send other players’ picks
  to the browser before the deadline, even if the question was cancelled.
- Only the question author can publish the result, once, after the deadline.
  The source is checked manually. Neither staff status nor the majority decides.

## Delivery

Run `mise exec -- bin/ci` before finishing (covers tests, system tests in Chrome,
RuboCop, Brakeman, bundler-audit, and importmap audit), or targeted runs such as
`mise exec -- bin/rails test test/integration/question_flow_test.rb` while iterating.
For UI work, also check the changed screen at 320, 928 and 1280 px using the
checklist in DESIGN.md.

Default to one independent PR per task from updated `main`. Independent PRs
can run in parallel. Stack only when one change requires another unmerged PR.
Use a short English title and description. Never merge or push to `main`
without explicit approval: non-documentation changes deploy after green CI.
