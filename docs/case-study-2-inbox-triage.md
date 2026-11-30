# Case study 2: AI inbox triage agent and morning briefing

**Stack:** n8n, Google Gemini (free tier), Data Tables, scheduled digest email.
**Data:** all demo emails are made up.

## The problem
A shared business inbox mixes sales enquiries, support issues, invoices, complaints and spam. Urgent messages get buried, and drafting replies eats the morning.

## What I built
**Workflow 1: triage.** Each incoming email hits a webhook and goes through:

1. Clean and validate, then skip anything already processed (de-duplicated by message ID).
2. **AI triage**: category (sales, support, billing, complaint, spam/marketing, other), priority, sentiment, a one-line summary and whether a reply is needed.
3. Saved to an inbox table.
4. Spam and no-reply mail is archived.
5. Everything else gets an **AI-drafted reply** using the company's facts and tone rules, saved as a draft for a human to review.
6. Urgent items trigger an instant alert to the owner.

**Workflow 2: morning briefing.** Every weekday at 8:00 a digest summarises what came in overnight: counts by category, the urgent items, and drafts waiting for review.

## Details worth noting
- Drafts are only **drafts**. Nothing is sent without review.
- The drafting prompt carries a fact sheet, so the AI can't invent prices or policies.
- A test form lets a client try the whole flow without wiring a real mailbox.

## Outcome
Instead of opening a raw inbox, the owner starts the day with a short briefing, urgent items already flagged, and drafts that need a quick edit rather than a blank page.

## Adapting it
Connect Gmail, Outlook or IMAP as the trigger, and send the digest to Slack or Teams instead of email.
