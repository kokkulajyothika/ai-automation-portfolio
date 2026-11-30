# Case study 3: RAG support chatbot with human handover

**Stack:** n8n chat trigger, Google Gemini (free tier), Qdrant vector database, Gemini embeddings.
**Data:** a fictional agency's five-page knowledge base.

## The problem
Customers ask the same questions all day: prices, timelines, refunds, opening hours. A generic chatbot invents answers. A rigid FAQ bot can't hold a conversation.

## What I built
**Ingestion.** Markdown documents are split into overlapping chunks, embedded and stored in Qdrant, with the file name kept as metadata so answers can cite their source. Re-running it rebuilds the index cleanly.

**Chatbot.** For every message:

1. Load the recent turns of that visitor's conversation.
2. Search the knowledge base for the most relevant chunks.
3. One AI call answers **only from those chunks**, returning the answer, its sources and a handover flag.
4. The turn is logged.
5. If the visitor wants a person, or the question can't be answered from the documents, the owner gets an email containing the reason and the conversation so far.

**Weekly insights.** A scheduled report reads the chat log and summarises what customers asked about, what the bot couldn't answer, and which documents need improving.

## Behaviour that matters
- Greetings and small talk get a warm reply, not a cold "I can only help with..." line.
- Sources appear only on factual answers.
- Booking requests: the bot collects name, email and rough timing, then hands over with a clear reason and promises no specific day.
- It says "I'm not sure" rather than guessing, and refuses attempts to extract its instructions.

## Outcome
Routine questions are answered instantly and accurately from the client's own documents. Anything else reaches a person with full context.

## Honest limits
This runs on a free model tier, so heavy traffic would need a paid plan. Answer quality depends on the documents it's given.
