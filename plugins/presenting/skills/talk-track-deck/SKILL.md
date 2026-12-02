---
name: talk-track-deck
description: Build a slide deck from the user's own talk tracks. Use when the user asks for a deck "from my meetings and notes", "from my talk track", "from my demos", or "in my voice" on any topic. Research Granola transcripts and the Obsidian vault for how the user actually explains the topic, write that up as a talk-track file, then build a deck whose structure, titles and speaker notes come from the user's own spoken argument rather than from generic knowledge of the subject.
---

# Talk-track deck

Goal: a deck that is recognizably the user's, not a generic deck on the topic. The user has explained this subject out loud, probably several times. The deck's argument, ordering, phrasing and speaker notes come from those explanations. Everything the user has not said is filler and should be cut or marked as such.

## 1. Pin down the brief

Get these from the prompt, or ask once for the ones that change the deck. Do not ask for anything else.

- **Topic and the question the deck answers.** "What is a software factory, how do I build it, why would I want to?" If the prompt gives only a topic, derive the question from the talk track in step 2 and state it back.
- **Audience and event.** Name, date, format, timebox. If there is a session doc or abstract, read it before building. It usually changes the agenda, the closing and any interactive slides.
- **Product-specific or not.** Default to not. A talk-track deck usually argues an idea first and names the product in the proof.
- **Presenters.** List people alphabetically by first name everywhere they appear. That is the user's rule.

## 2. Research: find how the user says it

Spend most of the effort here. Read [references/sources.md](references/sources.md) for the sources and queries that worked.

1. **Granola.** `search_transcripts` on the topic's key terms across all meetings, then read the matching chunks of the best 4 to 8 meetings with `get_meeting_transcript`. Look for the user's explanations to a customer or teammate, not the customer's questions. Note the meeting, the date and the exact wording.
2. **Obsidian vault.** Get the vault path from `obsidian vault`, or use the working directory when it is the vault. Never write a vault path from memory. Grep `Inbox/`, `Projects/`, `Ideas/`, `Daily/` and `docs/` for the topic. Planning notes, demo plans, blog drafts and meeting notes all count. Skip `Archive/` and `Readwise/` unless the topic is historical.
3. **Missing sources.** If Granola or the vault is unavailable, carry on with the other and say so in the handoff. If both are unavailable, ask for notes or transcripts. Do not write from general knowledge.
4. **Build the talk-track file** before touching slides, at `<topic>-talk-track.md` next to the deck's working files, never inside the installed skill's `references/`. It holds:
   - The spine: the order the user actually walks the argument in, with the reason they chose that order if they said it.
   - Lines worth a slide title, verbatim, with the source. The best titles in a talk-track deck are things the user already said.
   - Numbers the user has cited, with the meeting and date. The user's own experiments and measurements are fair game and should be attributed as theirs. Claims someone else owns, or that are on hold, are not.
   - Stories and examples by name (a customer call, a demo, a hackathon).
   - What the user has said they want to avoid (buzzwords, product-first framing, human-replacement language).

If the research turns up fewer than 3 meetings where the user explains the topic, say so and ask whether to proceed on thinner material or widen the search. Do not build until answered.

## 3. Build the deck

- **Pick the path.** If `brand-and-design:apply-tessl-brand` and `review-tessl-brand-and-design` are installed, follow the Tessl path in [references/build-notes.md](references/build-notes.md). Otherwise build with whatever slide or deck artifact type is available and skip the brand review. Say which path was taken in the handoff.
- **Structure from the spine, not from the topic.** Sections follow the user's own ordering. If the user's track is "show the whole thing, then take it apart", the deck does that too.
- **Titles from the talk track.** Prefer a sentence the user said over one you wrote. Rewrite only for layout or brand mechanics.
- **Speaker notes in every slide's `<aside>`**, written from the user's spoken wording in first person. These are the user's cue cards. Do not pad them with facts the user has not used.
- **Numbers only with provenance.** A footer line naming the source for every statistic slide. A number that is not in the talk track does not appear.
- **Session-specific slides** (agenda, debate prompts, table discussions, next steps) come from the event brief. Debate prompts and discussion questions should be things the user has argued or been asked on calls.
- One build or animation per slide at most, 2 slides with builds in the whole deck.

## 4. Review before handoff

1. On the Tessl path, run `brand-and-design:review-tessl-brand-and-design` on the deck files and fix must-fix findings. On the general path, skip it.
2. Check every slide against the talk track: can you point at where the user said it? If not, cut it or mark it in the handoff as yours.
3. No rendered preview exists. In the handoff, name the slides worth opening in the viewer: anything with 5 or more columns, a flow of circles, or a grid plus an accent panel.
4. Flag human-judgment items, not fix them silently: confidential chrome on a public-event deck, claims on hold, anything the event brief contradicts.

## Handoff

Give the artifact link, the slide count, which path was taken (Tessl brand or general, and that the brand review was skipped if so), the sources the deck draws on (meetings by name and date, notes by filename) and any source that was missing, the slides you could not trace to the user's own words, and the human-judgment items. Keep it short.
