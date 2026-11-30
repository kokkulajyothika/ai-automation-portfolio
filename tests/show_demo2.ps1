# Shows the Demo 2 inbox table, the emails sent by the agent, and run statuses. Optional wait first.
param([int]$WaitSeconds = 0, [switch]$Drafts)
if ($WaitSeconds -gt 0) { Start-Sleep -Seconds $WaitSeconds }
$draftCols = if ($Drafts) { ', draft_subject, draft_body' } else { '' }
Write-Host '=== INBOX TABLE ===' -ForegroundColor Green
docker exec n8n-portfolio sh -c "cd /usr/local/lib/node_modules/n8n && node -e `"
const sq=require('sqlite3'); const db=new sq.Database('/home/node/.n8n/database.sqlite', sq.OPEN_READONLY);
db.get('select id from data_table where name=\'inbox\'', (e,t)=>{ db.all('select sender,category,priority,sentiment,needs_reply,status,summary$draftCols from data_table_user_'+t.id+' order by id', (er,r)=>{
  for (const x of r) { console.log([x.sender, x.category, x.priority, x.sentiment, 'reply:'+x.needs_reply, '=> '+x.status].join(' | ')+'\n      summary: '+x.summary); if (x.draft_body) console.log('      DRAFT: '+x.draft_subject+'\n'+x.draft_body.split('\n').map(l=>'        '+l).join('\n')); }
  console.log('rows: '+r.length); }); });
`"" 2>&1
Write-Host "`n=== EMAILS IN THE TEST INBOX ===" -ForegroundColor Green
(Invoke-RestMethod 'http://localhost:8025/api/v1/messages?limit=500').messages | ForEach-Object { "  {0} | to {1} | {2}" -f $_.Created.ToString('HH:mm:ss'), (($_.To | ForEach-Object { $_.Address }) -join ','), $_.Subject }
Write-Host "`n=== RUNS ===" -ForegroundColor Green
docker exec n8n-portfolio sh -c "cd /usr/local/lib/node_modules/n8n && node -e `"
const sq=require('sqlite3'); const fl=require('flatted'); const db=new sq.Database('/home/node/.n8n/database.sqlite', sq.OPEN_READONLY);
db.all('select e.id, e.workflowId, e.status, d.data from execution_entity e left join execution_data d on d.executionId=e.id where e.workflowId like \'demo2%\' order by e.id', (er,r)=>{ for (const x of r) { let n=''; try { const e=fl.parse(x.data).resultData.error; if (e) n=' | ERROR at '+(e.node&&e.node.name)+': '+e.message; } catch(_){} console.log(x.workflowId+' run '+x.id+' '+x.status+n); } });
`"" 2>&1
