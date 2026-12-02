# Meeting: Platform sync, 2026-09-14
Source: transcripts/2026-09-14-platform-sync.md

**Me:** Here's how I explain feature flags. I never start with what a flag is. I start with the worst deploy you ever had, the one where you sat in a war room for three hours. Then I say: the rollback is the product. A flag is a rollback you can press in a second, so you ship every day and stop being afraid of Fridays.

**Me:** Second, I show the dumb version. An if statement and an environment variable. Nobody needs a vendor to understand it. Only after that do I talk about targeting, percentages and cohorts.

**Me:** Last, and people skip this, the cleanup. Every flag is a loan. If you don't pay it back you get a codebase nobody can reason about. Our flag audit found that 41 percent of our flags were dead after six months.
