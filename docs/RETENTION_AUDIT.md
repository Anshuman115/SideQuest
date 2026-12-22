# Retention audit

## What was getting in the way

SideQuest had strong system-design material, but the first screen behaved like a catalog. The user had to choose a long quest before getting a payoff. That is too much work for a spare minute.

The UI audit found a second problem in the first redesign: the short reel was followed by the same daily quests again lower on the page. The screen therefore asked the user to scan the same content twice. The 560 pixel nested reel also pushed the next useful action far below the first card.

The best part of the product is the trade-off question. It was not visible soon enough. This made SideQuest feel like a course instead of a quick engineering challenge.

The app also needed a clear return cue tied to the next decision, not only a progress view.

## What changed

- Home now starts with a short decision reel.
- Each reel card has a hook, one concept tag, one question, answer choices, and a reveal button.
- The selected answer is saved to the existing progress and review system.
- A user can swipe to the next decision without opening a long page.
- The duplicate daily cards were removed from the home screen.
- The reel is shorter and keeps one concept tag instead of a row of small tags.
- Every decision shows why it appeared, such as `Today`, `Due review`, or `Weak spot`.
- A three-decision recap gives one takeaway and a direct path back to the reel.
- On 320 pixel phones, nonessential labels give way so all three choices stay visible.
- Compact choices are shortened at the first useful break instead of filling the card with long prose.
- Narrow cards keep a small numbered architecture strip, so the diagram cue remains visible.
- A daily local reminder points to one short HLD interview drill.
- Android notification permission and core library desugaring are configured.

The full quest remains available after the quick reveal. This keeps depth without making depth the entry price.

## Product direction

Use this loop for the first minute:

1. Scenario: `Payments are retried after a timeout.`
2. Guess: choose one of three plausible designs.
3. Reveal: show the trade-off in three short points.
4. Diagram: show the request path and failure point.
5. Continue: offer a related or due concept.

Keep the deep explanation, sources, and interview mode one tap away. Do not remove them. Move them after the first win.

## Next changes to test

- Add a first-open mode choice: `Quick decisions`, `Interview practice`, or `Deep dive`.
- Make the first reel resume from the last unanswered or due decision.
- Track first reveal, second decision, three-card session, and next-day return.

## Evidence

Retrieval before explanation is more useful than passive reading, especially when the same idea returns later:
https://doi.org/10.1038/s44159-022-00089-1

Short-form feeds need careful control of recommendation and user choice. The CHI study on TikTok engagement is a useful warning against chasing watch time alone:
https://doi.org/10.1145/3613904.3642433

Use reminders as a simple prompt for a useful next drill. Do not turn them into guilt messages:
https://research.duolingo.com/
