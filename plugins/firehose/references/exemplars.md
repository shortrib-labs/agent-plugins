# Exemplars

Anonymized from real #firehose posts. Use them as the style bar.

## Morning update

> Today on Project Build Stability: making sure the right person hears when the merge queue is truly broken.
> • The merge queue now re-runs a failed test file once before ejecting a PR. Overnight that saved 6 PRs from being kicked out, and no real failure slipped through. The queue metric is back to amber (90%, up from 85%)
> • Today: on-call gets tagged only when nothing can merge (a required check failing for 30+ min across several PRs), in working hours
> • Change of direction since my last post: with Priya and Tomas we agreed a red build on a bad commit is CI doing its job. So we'll track how often builds fail first time and watch the trend, not chase an arbitrary target
> More in #proj-build-stability.

## Account roundup

> *Dana's customer follow-ups | Dec. 3*
>
> • <deal-link|Larkspur Logistics>: Jelena wants to see whether Factory can help with one piece of a monorepo split ahead of hack week. She's waiting on Security before connecting a repo. The demo repo is the fallback if she wants a demo without connecting company code. Dana and Chuck owe the recording and setup materials. Trial paperwork is still being finalized.
> • <deal-link|Brightwater Data>: Ivo sent the draft PoC agreement and brought in Legal. January is the target, not a booked start. Dana has routed the agreement for review.
> • <deal-link|Fenwick Events>: Chuck and Sam have Friday's Factory workshop on the calendar. The customer setup is still to prove.
> Recording coverage: Larkspur verified. The older Kestrel recording is still unavailable.

## Sales roundup bullet

> • *Halden Post:* Signed the first upsell: *$20k for 1.5M credits*, bringing total contracted value to *$40k*. Sam is running hands-on enablement this month as Group IT rolls out to more teams. <win-wire-link|Win wire>
> • *Corvid Labs:* Paul and Naveen are weighing build vs buy. The *14 Dec* demo will focus on getting one ticket to a reviewable PR using their own skills, with a human merge decision. Tessl to verify Jira availability in their environment before the demo.

## Evening update

> *Chuck's update*
>
> • *Model Downshift Loop.* Chuck built a Loop that tests whether a cheaper model can do the same work before proposing a switch. He's excited to try <link|Ravi's simulator work> to make that test stronger: replay a real Factory task and use the original PR and review as evidence for what good looks like.
> • *Dogfooding paid off.* Porting his workflow plugin surfaced a publishing bug: the registry stripped out a `.yml` file the skill needed. Chuck filed it through the Factory and <link|merged the fix>.
> • *A prospect came to us for the Skills Registry.* Chuck planned to pivot to the Factory, but their questions about the Registry took the time. The takeaway: when people come to us for skills, get to the Factory story early enough that it doesn't get crowded out.

## Tagged highlight

> One thing Chuck would repeat from the customer workshop: make getting the repo ready the Factory's first job. They didn't have verifiers yet, so the first ticket was to add them. Then we filed a ticket for the cloud setup hook. That's how he'd start the next workshop too: give the Factory real work right away, starting with what it needs to set up the environment and check its work before it takes on feature code.
