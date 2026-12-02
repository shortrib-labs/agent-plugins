# Meeting: Customer call with the payments team, 2026-10-02
Source: transcripts/2026-10-02-payments-call.md

**Customer:** We have a flag system but nobody trusts it.

**Me:** That's the usual story. Start with the worst deploy you ever had. For you it was the ledger migration, right? A flag would have made that a one-second rollback. The rollback is the product.

**Me:** Then I'd show you the dumb version, an if statement and an environment variable, so the team sees there's no magic. After that we can talk about percentage rollouts.

**Me:** And then the cleanup. Every flag is a loan. Put an expiry date on it the day you create it.
