// One-time setup as a webhook workflow, so it can be run with a single web request
// (n8n's command-line mode cannot create Data Tables; the running server can).
const fs = require('fs');
const { workflow, node, trigger, expr, validateWorkflow } = require('@n8n/workflow-sdk');

const hook = trigger({
  type: 'n8n-nodes-base.webhook', version: 2.1,
  config: { name: 'Run setup (open this URL once)', parameters: { path: 'setup-demo1', httpMethod: 'GET', responseMode: 'lastNode', options: {} } },
});
const cols = ['lead_id','received_at','name','email','company','budget','message','score','temperature','reasons','service_fit','status','reply_subject','reply_body','approved'];
const mk = node({
  type: 'n8n-nodes-base.dataTable', version: 1.1,
  config: {
    name: 'Create leads table',
    parameters: {
      resource: 'table', operation: 'create', tableName: 'leads',
      columns: { column: cols.map((n) => ({ name: n, type: n === 'score' ? 'number' : 'string' })) },
      options: { createIfNotExists: true },
    },
  },
});
const icols = ['email_id','received_at','sender','subject','body_preview','category','priority','sentiment','summary','needs_reply','status','draft_subject','draft_body'];
const mk2 = node({
  type: 'n8n-nodes-base.dataTable', version: 1.1,
  config: {
    name: 'Create inbox table',
    parameters: {
      resource: 'table', operation: 'create', tableName: 'inbox',
      columns: { column: icols.map((n) => ({ name: n, type: 'string' })) },
      options: { createIfNotExists: true },
    },
  },
});
const ccols = ['session_id','asked_at','question','answer','sources','handover','handover_reason'];
const mk3 = node({
  type: 'n8n-nodes-base.dataTable', version: 1.1,
  config: {
    name: 'Create chat_log table',
    parameters: {
      resource: 'table', operation: 'create', tableName: 'chat_log',
      columns: { column: ccols.map((n) => ({ name: n, type: 'string' })) },
      options: { createIfNotExists: true },
    },
  },
});
const wf = workflow('demo1-setup', 'Setup · create demo tables (run once)').add(hook).to(mk).to(mk2).to(mk3);
const json = wf.toJSON();
const v = validateWorkflow(json);
console.log('setup valid=', v.valid, JSON.stringify(v.errors || []).slice(0, 300));
fs.writeFileSync('/files/workflows/00_demo1_setup.json', JSON.stringify(json, null, 2));
