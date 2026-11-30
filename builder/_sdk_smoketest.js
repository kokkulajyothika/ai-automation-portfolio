// Quick check that the n8n workflow SDK builds + validates a workflow inside the container.
const sdk = require('@n8n/workflow-sdk');
const { workflow, trigger, node, expr, validateWorkflow, workflowToMermaid } = sdk;

const start = trigger({ type: 'n8n-nodes-base.manualTrigger', version: 1, config: { name: 'Start' } });
const setNode = node({
  type: 'n8n-nodes-base.set',
  version: 3.4,
  config: {
    name: 'Say Hello',
    parameters: {
      mode: 'manual',
      includeOtherFields: false,
      assignments: { assignments: [{ id: 'a1', name: 'hello', value: expr('{{ "world " + $now.toISO() }}'), type: 'string' }] },
    },
  },
});

const wf = workflow('smoke-test', 'SDK smoke test').add(start).to(setNode);
const json = wf.toJSON ? wf.toJSON() : wf;
console.log('builder methods:', Object.getOwnPropertyNames(Object.getPrototypeOf(wf)).join(', '));
console.log('nodes:', (json.nodes || []).map((n) => `${n.name} (${n.type} v${n.typeVersion})`).join(' | '));
const v = validateWorkflow(json);
console.log('validation:', JSON.stringify(v).slice(0, 600));
try { console.log(workflowToMermaid(json).slice(0, 300)); } catch (e) { console.log('mermaid err', e.message); }
