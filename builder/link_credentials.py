"""Post-process the generated workflow JSON: link credentials by node type and pin stable ids.

The workflow SDK leaves credential links empty, and gives form/chat triggers random ids. This script
  * links the local mail (SMTP) credential, the Gemini credential and the Qdrant credential by node type,
  * gives each form/chat trigger a FIXED id so its public URL never changes between rebuilds.
Usage: python link_credentials.py <gemini_credential_id>
"""
import glob
import json
import sys

gemini_id = sys.argv[1] if len(sys.argv) > 1 else None
SMTP = {"smtp": {"id": "mailpitSmtp01", "name": "Mailpit SMTP (local test inbox)"}}
QDRANT = {"qdrantApi": {"id": "qdrantLocal01", "name": "Qdrant (local)"}}
GEMINI_TYPES = {
    "@n8n/n8n-nodes-langchain.lmChatGoogleGemini",
    "@n8n/n8n-nodes-langchain.embeddingsGoogleGemini",
}
FIXED_TRIGGER_IDS = {
    "demo1-lead-engine": "a1d6f0de-7e2c-4b11-9a5e-0d1e7c3f2b01",
    "demo2-send-test-email": "b7c2e9f4-3d1a-4e58-8a06-5f2c9d4e1b73",
    "demo3-chatbot": "c3f5a8d1-6b2e-4c97-9d14-7e0b2a5f8c36",
}
TRIGGER_TYPES = {"n8n-nodes-base.formTrigger", "@n8n/n8n-nodes-langchain.chatTrigger"}

for f in sorted(glob.glob("workflows/0*.json") + glob.glob("workflows/99*.json")):
    wf = json.load(open(f, encoding="utf-8"))
    n = 0
    for node in wf["nodes"]:
        t = node["type"]
        if t in TRIGGER_TYPES and wf.get("id") in FIXED_TRIGGER_IDS:
            node["webhookId"] = FIXED_TRIGGER_IDS[wf["id"]]
        if t == "n8n-nodes-base.emailSend":
            node["credentials"] = dict(SMTP); n += 1
        elif t == "@n8n/n8n-nodes-langchain.vectorStoreQdrant":
            node["credentials"] = dict(QDRANT); n += 1
        elif t in GEMINI_TYPES and gemini_id:
            node["credentials"] = {"googlePalmApi": {"id": gemini_id, "name": "Google Gemini(PaLM) Api account"}}; n += 1
    json.dump(wf, open(f, "w", encoding="utf-8"), indent=2, ensure_ascii=False)
    print(f, "linked", n)
