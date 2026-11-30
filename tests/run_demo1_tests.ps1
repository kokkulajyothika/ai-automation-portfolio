# Demo 1 test run: submits fake leads to the live form and reports what the workflow did.
# Everything is fake data; all email goes to the local Mailpit inbox (http://localhost:8025).
param([string]$FormUrl = 'http://localhost:5679/form/a1d6f0de-7e2c-4b11-9a5e-0d1e7c3f2b01')
$ErrorActionPreference = 'Continue'

function Submit-Lead($name, $email, $company, $budget, $message) {
  $code = curl.exe -s -o NUL -w "%{http_code}" -X POST $FormUrl --form-string "field-0=$name" --form-string "field-1=$email" --form-string "field-2=$company" --form-string "field-3=$budget" --form-string "field-4=$message"
  return $code
}
function Get-Inbox { (Invoke-RestMethod 'http://localhost:8025/api/v1/messages?limit=200').messages }
function Get-Execs($n = 6) {
  docker exec n8n-portfolio sh -c "cd /usr/local/lib/node_modules/n8n && node -e `"
const sq=require('sqlite3'); const fl=require('flatted'); const db=new sq.Database('/home/node/.n8n/database.sqlite', sq.OPEN_READONLY);
db.all('select e.id, e.status, d.data from execution_entity e join execution_data d on d.executionId=e.id where e.workflowId=\'demo1-lead-engine\' order by e.id desc limit $n', (er,r)=>{
  for (const x of r) { let err=''; try { const d=fl.parse(x.data); const e=d.resultData.error; if (e) err=' | ERROR at '+(e.node&&e.node.name)+': '+e.message; } catch(_){} console.log(x.id+' '+x.status+err); } });
`"" 2>&1
}
function Get-Crm {
  docker exec n8n-portfolio sh -c "cd /usr/local/lib/node_modules/n8n && node -e `"
const sq=require('sqlite3'); const db=new sq.Database('/home/node/.n8n/database.sqlite', sq.OPEN_READONLY);
db.all('select name from sqlite_master where name like \'data_table_user_%\'', (e,t)=>{ db.all('select lead_id,name,email,score,temperature,status,approved from '+t[0].name+' order by id', (er,r)=>{ for (const x of r) console.log([x.name,x.email,x.score,x.temperature,x.status,x.approved].join(' | ')); }); });
`"" 2>&1
}
function Click-Latest-Approval($which = 'approved=true') {
  $msg = Get-Inbox | Where-Object { $_.Subject -like 'Approve reply*' } | Select-Object -First 1
  if (-not $msg) { return 'no approval email found' }
  $full = Invoke-RestMethod "http://localhost:8025/api/v1/message/$($msg.ID)"
  $links = [regex]::Matches($full.Text, 'http://localhost:5679/webhook-waiting/[^\s\)]+') | ForEach-Object { $_.Value }
  $link = $links | Where-Object { $_ -match [regex]::Escape($which) } | Select-Object -First 1
  if (-not $link) { return "no link containing '$which' found. links: $($links -join ' ; ')" }
  try { $r = Invoke-WebRequest $link -UseBasicParsing -TimeoutSec 60; return "clicked ($which) -> HTTP $($r.StatusCode)" } catch { return "click failed: $($_.Exception.Message)" }
}

$tests = @(
  @{ label = 'HOT';  name = 'Daniel Okafor'; email = 'daniel@brightpath-logistics.test'; company = 'BrightPath Logistics'; budget = 'Over £10,000'; message = 'We need an automated system to track 300 daily deliveries and notify customers by SMS. Budget is signed off, go-live is 6 weeks away. Please call me tomorrow.'; approve = 'approved=true' },
  @{ label = 'WARM'; name = 'Hannah Lee';    email = 'hannah@oakstudio.test';           company = 'Oak Studio';          budget = '£500 – £2,000'; message = 'I run a small interior design studio and I am thinking about a better website at some point next year. Not sure what it would involve.'; approve = 'approved=false' },
  @{ label = 'COLD'; name = 'Tim';           email = 'tim.random@example.test';             company = '';                    budget = 'Under £500'; message = 'hi how much for free website lol' }
)
foreach ($t in $tests) {
  Write-Host "`n=== $($t.label): $($t.name) ===" -ForegroundColor Cyan
  $before = (Get-Inbox).Count
  "form POST -> HTTP " + (Submit-Lead $t.name $t.email $t.company $t.budget $t.message)
  Start-Sleep -Seconds 28
  if ($t.approve) { Click-Latest-Approval $t.approve; Start-Sleep -Seconds 10 }
  $after = Get-Inbox
  "emails received during this test: $($after.Count - $before)"
  $after | Select-Object -First ($after.Count - $before) | ForEach-Object { "   - to $(($_.To | ForEach-Object { $_.Address })) :: $($_.Subject)" }
}

Write-Host "`n=== DUPLICATE: Daniel submits again ===" -ForegroundColor Cyan
$b = (Get-Inbox).Count
"form POST -> HTTP " + (Submit-Lead 'Daniel Okafor' 'daniel@brightpath-logistics.test' 'BrightPath Logistics' 'Over £10,000' 'Resubmitting the same enquiry by mistake.')
Start-Sleep -Seconds 15
"new emails: $((Get-Inbox).Count - $b)   (expected 0, duplicate ignored)"

Write-Host "`n=== BROKEN EMAIL ===" -ForegroundColor Cyan
$b = (Get-Inbox).Count
"form POST -> HTTP " + (Submit-Lead 'Bad Input' 'not-an-email' '' 'Not sure yet' 'testing invalid address')
Start-Sleep -Seconds 15
"new emails (error alert expected): $((Get-Inbox).Count - $b)"
(Get-Inbox | Select-Object -First ((Get-Inbox).Count - $b)) | ForEach-Object { "   - $($_.Subject)" }

Write-Host "`n=== RESULTS ===" -ForegroundColor Green
"--- executions (newest first) ---"; Get-Execs 8
"--- CRM table ---"; Get-Crm
