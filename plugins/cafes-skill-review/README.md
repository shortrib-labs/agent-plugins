# cafes-skill-review

A Tessl skill review rubric based on DX's CAFE(S) context-quality framework (ACM Queue, 2026). It scores a skill on Clarity, Actionability, Fidelity, Efficiency and Security, which Tessl's default quality and security reviews don't cover.

Forked from `lyman-thorndike-platform/cafes-skill-review` 0.2.2. It is maintained here from now on, and the version numbers carry on from the original's.

## Skills

- `skill-reviewer`: applies the CAFE(S) rubrics in `references/rubrics/` to a skill and reports a score per dimension.

## Usage

Run a quality review of a skill with this plugin as the review plugin:

```bash
tessl review run quality <skill> --review-plugin plugins/cafes-skill-review
```

The `verifiers/` directory holds one verifier per dimension. See `skills/skill-reviewer/verifiers/README.md` for wiring them into a `tessl.json` verify group.
