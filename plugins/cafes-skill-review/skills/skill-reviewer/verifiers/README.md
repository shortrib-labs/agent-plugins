# CAFE(S) verifiers

Pass/fail checks for `tessl change verify`, one per CAFE(S) dimension. They check the `SKILL.md` files a change touches. The review rubrics in `../references/rubrics/` score the same dimensions from 1 to 5; these verifiers are the floor a skill should clear on every pull request.

| Verifier              | Checks                                                                         |
| --------------------- | ------------------------------------------------------------------------------ |
| `cafes-clarity`       | Description names the task, when to use it and when not; referents defined     |
| `cafes-actionability` | Outcome, objective done signal, blocked path; destructive steps validated      |
| `cafes-fidelity`      | No self-contradiction, volatile facts sourced, no date-conditional guidance    |
| `cafes-efficiency`    | Lean description, no repeated instructions, no general-knowledge tutorials     |
| `cafes-security`      | No secrets or reviewer steering; untrusted input as data; risky actions guarded |

## Keep verifiers and rubrics in step

Each verifier's `sources` names the rubric in `../references/rubrics/` it is the floor of. A change to what a checklist item or a verifier's `context` counts, such as a definition, a `relevant_when` or an exception, is made to that rubric's `judging_guidelines` and anchors in the same pull request, and the other way round. Wording-only edits need no mirror.

## Turn them on

A plugin cannot register verifiers itself. After `tessl install shortrib-labs/cafes-skill-review`, add a group to your repository's `tessl.json`:

```json
{
  "verify": {
    "groups": {
      "cafes": {
        "path": ".tessl/plugins/shortrib-labs/cafes-skill-review/skills/skill-reviewer/verifiers/*.json",
        "level": "warn",
        "include": ["**/SKILL.md"],
        "exclude": [".tessl/**"]
      }
    }
  }
}
```

Narrow `include` to the skills your repository authors, and exclude vendored ones. Check the plan before spending judge calls:

```sh
tessl change verify --dry-run --all --group cafes --show-files
```

In CI, run `tessl install` before `tessl change verify`. The group's `path` points into `.tessl/plugins/`, which is usually not committed.

Start at `warn`. Move a verifier to `error` with a per-verifier override once it has run cleanly against your skills.
