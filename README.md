# AI Automation Portfolio

Three working AI automations built with n8n and the free Google Gemini tier. Everything runs locally in Docker, and all data in this repo is made up.

| Demo | What it does | Case study |
|---|---|---|
| 1. Lead qualification | Scores every enquiry, saves it to a CRM, drafts a reply, and asks the owner to approve with one click | [read](docs/case-study-1-lead-qualification.md) |
| 2. Inbox triage | Categorises and prioritises email, drafts replies, alerts on urgent items, sends a morning briefing | [read](docs/case-study-2-inbox-triage.md) |
| 3. Support chatbot (RAG) | Answers from your own documents, hands over to a human when needed, reports weekly on what customers ask | [read](docs/case-study-3-rag-support-chatbot.md) |

<p>
  <img src="assets/thumb-lead-scoring.png" width="32%" alt="Lead scoring demo">
  <img src="assets/thumb-inbox-triage.png" width="32%" alt="Inbox triage demo">
  <img src="assets/thumb-support-chatbot.png" width="32%" alt="Support chatbot demo">
</p>

## How they work

### Demo 1: lead engine
```mermaid
flowchart LR
  A[Enquiry form] --> B[Clean and validate] --> C[Skip duplicates]
  C --> D[AI scores the lead] --> E[(CRM table)]
  E --> F{Temperature}
  F -->|hot / warm| G[AI drafts reply] --> H[Owner approves by email]
  H -->|yes| I[Send reply] --> J[Mark replied]
  H -->|no| K[Mark rejected]
  F -->|cold| L[Polite auto-reply]
```

### Demo 2: inbox triage
```mermaid
flowchart LR
  A[Incoming email] --> B[Clean and de-duplicate] --> C[AI triage] --> D[(Inbox table)]
  D --> E{Spam or no reply?}
  E -->|yes| F[Archive]
  E -->|no| G[AI drafts reply] --> H[Save draft for review]
  H --> I{Urgent?}
  I -->|yes| J[Alert the owner]
  K[Weekdays 8:00] --> L[Morning briefing email]
```

### Demo 3: support chatbot
```mermaid
flowchart LR
  subgraph Ingest
    D[Markdown docs] --> S[Split into chunks] --> E[Gemini embeddings] --> Q[(Qdrant)]
  end
  subgraph Chat
    U[Visitor message] --> H[Recent turns] --> R[Search Qdrant] --> A[AI answers from the documents]
    Q --> R
    A --> L[(Chat log)] --> X{Needs a person?}
    X -->|yes| O[Email owner with conversation]
    X --> V[Reply to visitor]
  end
  L --> W[Weekly insights report]
```

## Built-in safeguards
- Humans approve sales replies and review drafts. Nothing important is sent automatically.
- Customer text is treated as untrusted, which defends against prompt injection.
- AI output is validated and auto-repaired, and AI calls retry on rate limits.
- A shared error workflow alerts the owner when anything fails.

## Run it yourself
Requires Docker, plus a free Gemini API key from Google AI Studio.

1. `docker compose up -d`
2. Open n8n at http://localhost:5679, create the owner account and add your Gemini key as a credential.
3. Import the files in `workflows/`, or run `deploy.ps1` on Windows.
4. Test mail lands in Mailpit at http://localhost:8025.

The `tests/` folder has scripts that replay sample enquiries, emails and chats.

## Work with me
Fiverr: https://www.fiverr.com/jyothikakokkula

## Licence
MIT. See `LICENSE`.
