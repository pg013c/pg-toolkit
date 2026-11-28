---
name: outreach
description: Last step of prospecting - from leads.md, write one message file per green or amber lead for its channel - a connection note within the network's character limit, a first message that opens a conversation about the lead's problem and signal and contains no offer, and one follow-up, in the lead's language - plus a manual sending checklist. Never sends anything. Use after /pg-sales:leads when you want personal, ready-to-send first messages that you send yourself.
argument-hint: "[path to leads.md]"
---

# /pg-sales:outreach [leads.md]

Writes first messages that start a conversation, not a pitch: the offer comes only once the lead asks for it. The last of four chained commands: `/pg-sales:offer` → `/pg-sales:icp` → `/pg-sales:leads` → `/pg-sales:outreach`.

## Steps

1. Find the input: the given path, else the newest `prospecting/*/*/leads.md` in the current directory. If none exists, say so and offer `/pg-sales:leads`. Read `offer.md` and `icp.md` from the same folder for the value, the problem and the legal notes.
2. Take the green and amber leads; skip red ones and anyone in `prospecting/suppression.md`.
3. For each lead, write `messages/<nn>-<company-slug>.md` next to `leads.md` with a header (lead, role, channel, signal with its source, flag) and, for its channel:
   - **Connection note** (professional networks): within the network's limit for a note, about 200 characters unless the user says otherwise;
   - **First message:** the first sentence is about them and their signal, then one question about the problem the offer solves; no offer, no price, no links or attachments; short (under about 80 words);
   - **Follow-up:** one, a few days later, adding one useful thought or question, still without an offer;
   - **Email only:** a plain subject line, the sender's name and a one-line opt-out ("Reply 'no' and I will not write again"), and a note saying where the address came from when the target country requires it.
   Write in the lead's language (the language of their company site), in plain words, without flattery or claims the source does not support. Amber leads get a one-line reminder of what to check before sending.
4. Write `messages/README.md`: the leads with links to their files, and a manual sending checklist - check each message against the lead's page, send from your own account by hand, a few a day, stop the sequence when someone replies, add anyone who declines to `prospecting/suppression.md`, and for email use a separate sending domain with SPF, DKIM and DMARC set up, never the main one.
5. Show a short summary in chat: how many messages, one example in full, and the folder path.

## Rules

- Never send, schedule, post or connect; the user sends every message by hand.
- No offer in the first message or the follow-up; the offer comes only after the lead asks.
- Never overwrite existing message files; add a suffix instead.
- Personal data stays in the run folder; nothing is uploaded or shared.
