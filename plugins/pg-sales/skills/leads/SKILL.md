---
name: leads
description: Third step of prospecting - from icp.md, find companies that show a buying signal, then the right person in each, using public sources only (job boards, public company registers, company websites, public profile pages read one by one, no scraping or paid data), and write leads.md - one row per lead with the signal and its source, the person and role, a contact the company published itself, a fit score 0-100 with a reason and a legal risk flag - skipping anyone suppressed or already in an earlier run, then propose /pg-sales:outreach. Nothing is sent. Use after /pg-sales:icp when you want a short list of well-matched leads rather than a long list of names.
argument-hint: "[path to icp.md] [--count 20] [--channel linkedin|email|form]"
---

# /pg-sales:leads [icp.md] [--count N] [--channel linkedin|email|form]

Finds a short list of leads that fit the profile and have a reason to talk now. Quality over count: fewer leads above the threshold beat filling the number. The third of four chained commands: `/pg-sales:offer` → `/pg-sales:icp` → `/pg-sales:leads` → `/pg-sales:outreach`.

## Steps

1. Find the input: the given path, else the newest `prospecting/*/*/icp.md` in the current directory. If none exists, say so and offer `/pg-sales:icp`. `--count` defaults to 20 (at most 50); `--channel` defaults to the channel `icp.md` recommends.
2. Without a web search or fetch tool, say so and stop.
3. Build the skip list: every name and company in `prospecting/suppression.md` (people who declined or asked not to be contacted; create nothing if it is missing) and every lead in earlier `leads.md` files under `prospecting/`.
4. Find companies first, from the signals in `icp.md`, through public sources: job boards, the country's public company register, news, industry directories, event speaker and exhibitor lists, company websites. Check each against the company profile and exclusions; keep the signal with its source URL and date.
5. For each company, find the decision maker named in `icp.md`: the company's team, about or contact pages, then public profile pages opened one at a time. Take a contact only as the company or the person published it (a named address, a role address, a profile link) and keep its source. Never guess address patterns, scrape lists or use logged-in or paid data.
6. Score each lead 0-100 from three parts - fit with the profile, strength and freshness of the signal, reachability on the chosen channel - with a one-line reason. Flag the legal risk green, amber or red from the table in `icp.md` for the lead's country and channel. Drop leads below 50 and red leads on the chosen channel; if fewer than `--count` remain, stop there and say why.
7. Write `leads.md` next to `icp.md`: a short header (source files, date, count, channel, threshold), then a table sorted by score - #, company, signal (with source link and date), person and role, contact (with source), channel, score, reason, flag - and a short section with the leads left out and why. Never overwrite an existing `leads.md`; add a suffix instead.
8. Show a short summary in chat: how many found, checked and kept, the top three, and the path.
9. End with exactly one line proposing the next step: `Next: /pg-sales:outreach <path to leads.md>`.

## Rules

- Public sources only, read one page at a time; no scraping, no bulk downloads, no logins, no paid data sources, no guessed addresses.
- Keep personal data to what outreach needs: name, role, company, a published contact and its source.
- Never contact anyone; the only file written is `leads.md`.
- Every signal and contact has a source; a lead without one is left out.
