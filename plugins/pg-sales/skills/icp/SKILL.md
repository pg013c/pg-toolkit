---
name: icp
description: Second step of prospecting - from offer.md, pick one target segment with the user and write icp.md - company profile (industry, size, location), the decision maker and their problem, buying signals that say "why now", exclusions, the recommended outreach channel and the legal risk of each channel in the target country (marked as not legal advice) - then propose /pg-sales:leads. Nothing is sent. Use after /pg-sales:offer, or with your own offer.md, when you want a clear ideal customer profile (ICP) before searching for leads.
argument-hint: "[path to offer.md]"
---

# /pg-sales:icp [offer.md]

Narrows the offer down to one segment worth contacting, with the signals that show who needs it now and the channel that is allowed and likely to work. The second of four chained commands: `/pg-sales:offer` → `/pg-sales:icp` → `/pg-sales:leads` → `/pg-sales:outreach`.

## Steps

1. Find the input: the given path, else the newest `prospecting/*/*/offer.md` in the current directory. If none exists, say so and offer `/pg-sales:offer`.
2. Read `offer.md`. Show its ICP hypotheses as a numbered list with your recommendation and one line why, and ask the user to pick one, merge two or describe their own. One segment per run; the others can get their own run later.
3. For the chosen segment, write out:
   - **Company profile:** industry, size (people or revenue), location, stage, technology or other traits that matter;
   - **Decision maker:** role, what they are measured on, the problem the offer solves for them, in their words;
   - **Buying signals:** public events that show a need now, each with where it can be found (for example a job ad for a role the offer replaces or supports, a new office, funding, a public statement about the problem, an outdated or slow website), strongest first;
   - **Exclusions:** who looks like a fit but is not (too small, already served, wrong model);
   - **Channel:** the recommended first channel and why;
   - **Legal risk:** a table of channels (email, LinkedIn or similar network, contact form, phone, post) by target country with green, amber or red and one line why.
4. For the legal table, use what you reliably know about the country's rules on unsolicited commercial messages and on personal data. Common ground: work email addresses of people are personal data under GDPR in the EU; some countries require prior consent for any electronic commercial message, also between companies (for example Poland since its 2024 electronic communications law), while others allow business-to-business email with an opt-out. When unsure, mark the channel amber and say what to check. Where email is red, recommend a professional network or an offline channel, and a first message without an offer. Head the table with: "Not legal advice; check with a lawyer before a campaign."
5. Write `icp.md` next to `offer.md`, in the language of `offer.md`, with a header linking back to it. Never overwrite an existing `icp.md`; add a suffix instead.
6. Show a short summary in chat: the segment in one sentence, the top three signals, the channel and its risk, and the path.
7. End with exactly one line proposing the next step: `Next: /pg-sales:leads <path to icp.md> --count 20 --channel <recommended>`.

## Rules

- Nothing is sent or published; the only file written is `icp.md`.
- Legal notes are general information, marked as not legal advice, and never invented: an unknown rule is amber with what to check.
- Signals must be observable in public sources, so `/pg-sales:leads` can find them.
