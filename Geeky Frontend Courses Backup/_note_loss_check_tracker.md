# Note-loss check tracker

## Why we are doing this

When Quick Check and the grouped Learn More section were added, the patch rewrote each note from `## Learn More` to the end of the file.

Risk: if personal notes, extra examples, or other content sat at the bottom (especially below the old Learn More links), that content could have been trimmed.

Check for every note:

1. Compare Google Drive version files against the current note.
2. Confirm the lesson body and pasted images are still there.
3. Confirm the bottom was not cut off: text that sat just before the old Learn More, and anything that sat after the old Learn More links.
4. If Drive only has one version, and that version is already after the patch, say so. The current ending can still be inspected, but the pre-patch bottom cannot be proven from Drive.

## Progress

### Javascript Interview Kit — 3 / 23 checked

Checked, nothing lost:

- 01-tricky-javascript-questions.md
- 02-polyfill-coding-questions.md
- 03-js-and-react-patterns-and-solid-principles.md

Not checked yet: 04 through 23.

### React Interview Kit — 13 / 62 checked

Checked:

- 01-what-is-react-virtual-dom-reconciliation.md — pre-patch Drive copy exists. Bottom ended at the last Learn More link. Nothing trimmed.
- 02-jsx-its-not-html.md — Drive had only one version, dated after the patch. Lesson ending (Key Takeaways) is still above Quick Check. Pre-patch bottom cannot be proven from Drive.
- 03-components-props-composition.md — pre-patch Drive copy exists. Bottom ended at the last Learn More link. Nothing trimmed.
- 04-state-usestate-deep-dive.md — Drive had only one version, dated after the patch. Lesson ending (Key Takeaways) is still above Quick Check. Pre-patch bottom cannot be proven from Drive.
- 05-component-lifecycle-useeffect-mastery.md — pre-patch Drive copy exists. Bottom ended at the last Learn More link. Nothing trimmed.
- 06-conditional-rendering-list-rendering.md — pre-patch Drive copy exists. Bottom ended at the last Learn More link. Nothing trimmed. Pasted images kept. Current has later highlight edits.
- 07-forms-controlled-vs-uncontrolled-components.md — Drive had only one post-patch version. Diff is only highlight markup. Pre-patch bottom cannot be proven from Drive.
- 08-event-handling-in-react.md — pre-patch Drive copy exists. Bottom ended at the last Learn More link. Nothing trimmed. Current note is larger and still has `#_My_Notes_START_` … `#_My_Notes_END_` above Quick Check.
- 09-refs-useref-beyond-dom-access.md — pre-patch Drive copy exists. Bottom ended at the last Learn More link. Nothing trimmed. Pasted images kept.
- 10-error-boundaries-handling-errors-gracefully.md — Drive had only one post-patch version. Diff is only highlight markup. Pre-patch bottom cannot be proven from Drive.
- 11-usereducer-when-usestate-isnt-enough.md — Drive had only one post-patch version, byte-identical to current. Pre-patch bottom cannot be proven from Drive.
- 12-usecontext-the-context-api.md — pre-patch Drive copy exists. Bottom ended at the last Learn More link. Nothing trimmed. Latest Drive copy identical to current.
- 13-usememo-usecallback-performance-hooks.md — pre-patch Drive copy exists. Bottom ended at the last Learn More link. Nothing trimmed. Latest Drive copy identical to current.

Not checked yet: 14 through 62.

### Nodejs Backend Kit — 0 / 70 checked

Not started. Download batches the same way and compare.

## Next

Continue with the next Drive version batch the user downloads.
