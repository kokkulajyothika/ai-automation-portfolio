// Utility workflow: empties the demo tables (leads, inbox, chat_log) and keeps their structure. Kept UNPUBLISHED except when run on purpose.
const fs = require('fs');
const { workflow, node, trigger, validateWorkflow } = require('@n8n/workflow-sdk');

const hook = trigger({
  type: 'n8n-nodes-base.webhook', version: 2.1,
  config: { name: 'Reset demo data (open this URL)', parameters: { path: 'reset-demo1', httpMethod: 'GET', responseMode: 'lastNode', options: {} } },
});
const clearTable = (t) => node({
  type: 'n8n-nodes-base.dataTable', version: 1.1,
  config: { name: `Empty the ${t} table`, alwaysOutputData: true, parameters: { resource: 'table', operation: 'clear', dataTableId: { __rl: true, mode: 'name', value: t } } },
});
const wf = workflow('demo1-reset', 'Utility · Reset demo data (unpublished)')
  .add(hook).to(clearTable('leads')).to(clearTable('inbox')).to(clearTable('chat_log'));
const json = wf.toJSON();
const v = validateWorkflow(json);
console.log('reset valid=', v.valid, JSON.stringify(v.errors || []).slice(0, 300));
fs.writeFileSync('/files/workflows/98_reset_demo1.json', JSON.stringify(json, null, 2));
