# Build notes

## Deck mechanics

- Keep the deck's working files together in one folder: a manifest (`deck.json`), a stylesheet (`deck.css`) and one file per slide under `slides/<id>.html`. Put the talk-track file beside them, not inside them.
- One `<section>` per slide file.
- Speaker notes go in the slide's `<aside>`.
- No rendered preview exists, so name the slides to check by eye in the handoff.
- At most 2 slides with builds in the whole deck.
- Write files with the Write tool or a heredoc. A Write after a scripted edit can fail with "modified since read".

## Example spine: what, how, why

An example shape, not content to reuse. Title, agenda, then a section for each question:

- **What:** the idea in one picture, then its parts one at a time.
- **How:** where to start, the levers, how to measure, how to improve.
- **Why:** risks, evidence with sources, what changes for the people involved.

Then any interactive slide the event calls for, next steps and an end slide. Replace every section with the user's own ordering from the talk track.

## Tessl path

Use only when `brand-and-design:apply-tessl-brand` and `review-tessl-brand-and-design` are installed.

- Follow `brand-and-design:apply-tessl-brand`: the Tessl Slides artifact type, the Tessl design system, the deck templates for title, agenda, section, next steps and end, and the content-slide chrome.
- Chrome on every content slide: mark, confidential line, date, "N of M".
- Flow and column gaps are 48px, not 24px.
- Eyebrows are 1 or 2 words, uppercase, green.
- Numerals for counts, including small ones.
- No em dashes anywhere, including notes and handoff.
- Run `review-tessl-brand-and-design` on the deck files before handoff.
