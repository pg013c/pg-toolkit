---
name: offer
description: First step of prospecting for your own services or products - read the offer's website, or a plain description when there is no site yet, and write offer.md - what is sold, the value for the buyer in the buyer's words, proof, weak spots of the page, pricing hints and two or three hypotheses of the ideal customer (ICP) - into prospecting/<offer>/<date>/, then propose /pg-sales:icp. Public sources only, nothing is sent. Use when you want to find out what you can sell and to whom before looking for leads; the chain continues with /pg-sales:icp, /pg-sales:leads and /pg-sales:outreach.
argument-hint: "<url | description of the offer>"
---

# /pg-sales:offer <url | description>

Turns an offer into a clear statement of value and a first guess at who buys it. The first of four chained prospecting commands: `/pg-sales:offer` → `/pg-sales:icp` → `/pg-sales:leads` → `/pg-sales:outreach`.

## Steps

1. Read the input. A URL: fetch the page and the pages it links to that describe the offer (services, product, pricing, cases, about), at most about ten. A description: use it as it is. Without a web fetch tool, ask for a description instead. When the input is too short to tell what is sold, ask once.
2. Pick a short kebab-case slug for the offer (two to four words) and the folder `prospecting/<slug>/<YYYY-MM-DD>/` in the current directory. If `offer.md` already exists there, add a suffix to the folder (`-2`) instead of overwriting.
3. Work out, and mark every guess as a guess:
   - **What is sold:** each service or product in one line, with its form (project, subscription, retainer, licence);
   - **Value for the buyer:** the outcome the buyer gets, in the buyer's words (time, money, risk, growth), not the seller's feature list;
   - **Proof:** cases, numbers, clients named on the page, testimonials; say plainly when there is none;
   - **Weak spots of the page:** what a buyer would not understand, miss or doubt, as short fixes (skip for a description);
   - **Pricing hints:** prices stated or implied, and the likely deal size;
   - **ICP hypotheses:** two or three segments that would gain most, each with industry, company size, location, the decision maker, the problem the offer solves for them and why they would buy now.
4. Write `offer.md` with these sections in the language of the input, with a short header: source (URL or "description"), date, and the slug.
5. Show a short summary in chat: the value in one sentence, the ICP hypotheses in one line each, and the path of the file.
6. End with exactly one line proposing the next step: `Next: /pg-sales:icp prospecting/<slug>/<date>/offer.md`.

## Rules

- Public pages and the user's input only. Nothing is sent, posted or submitted anywhere.
- Writes only `offer.md` in its run folder; never overwrites an existing file.
- No invented proof: a case or a number not found in the source is not in the file.
