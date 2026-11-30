# Tone check: sends a few fake messages and prints the replies the agents draft, so the writing style can be judged.
$stamp = [DateTimeOffset]::Now.ToUnixTimeSeconds()
function Post-Email($from, $subject, $body) {
  $p = @{ from = $from; subject = $subject; body = $body; message_id = "tone-$stamp-$([guid]::NewGuid().ToString('N').Substring(0,6))" } | ConvertTo-Json
  (Invoke-WebRequest -Uri 'http://localhost:5679/webhook/inbound-email' -Method Post -ContentType 'application/json' -Body $p -UseBasicParsing -TimeoutSec 30).StatusCode
}
$Form1 = 'http://localhost:5679/form/a1d6f0de-7e2c-4b11-9a5e-0d1e7c3f2b01'

"--- Demo 2 inbox agent ---"
"question  -> " + (Post-Email "leo.martin$stamp@example.test" 'Weekend support?' 'Hi, quick one: is anyone around at the weekend if something breaks on our site? Leo')
Start-Sleep 12
"quote     -> " + (Post-Email "priya.nair$stamp@example.test" 'Website for my dental practice' 'Hello, I run a small dental practice with two dentists and we need a proper website with online booking. Roughly what would that cost, and how long would it take? Thanks, Priya')
Start-Sleep 12
"angry     -> " + (Post-Email "tom.reed$stamp@example.test" 'Third time asking' 'I paid you three weeks ago and my contact form still does not work. I have emailed twice and heard nothing. I am losing enquiries every day. What is going on?')
Start-Sleep 12
"--- Demo 1 lead (hot) ---"
"lead      -> " + (curl.exe -s -o NUL -w "%{http_code}" -X POST $Form1 --form-string "field-0=Nadia Hussain" --form-string "field-1=nadia$stamp@example.test" --form-string "field-2=Hussain Physio" --form-string "field-3=£2,000 – £10,000" --form-string "field-4=We have three physiotherapy clinics and want online booking plus automatic appointment reminders by SMS. Budget is agreed and we would like to start in January. Could we talk this week?")
Start-Sleep 110

Write-Host "`n=== DEMO 2 DRAFTS ===" -ForegroundColor Green
docker exec n8n-portfolio sh -c "cd /usr/local/lib/node_modules/n8n && node -e `"
const sq=require('sqlite3'); const db=new sq.Database('/home/node/.n8n/database.sqlite', sq.OPEN_READONLY);
db.get('select id from data_table where name=\'inbox\'', (e,t)=>{ db.all('select sender,category,priority,status,draft_subject,draft_body from data_table_user_'+t.id+' where sender like \'%$stamp%\' order by id', (er,r)=>{
  for (const x of r) console.log('\n['+x.category+' / '+x.priority+'] from '+x.sender+'  =>  '+x.status+'\nSubject: '+x.draft_subject+'\n'+x.draft_body); }); });
`"" 2>&1

Write-Host "`n=== DEMO 1 DRAFT (shown to the owner for approval) ===" -ForegroundColor Green
$m = (Invoke-RestMethod 'http://localhost:8025/api/v1/messages?limit=100').messages | Where-Object { $_.Subject -like 'Approve reply to Nadia*' } | Select-Object -First 1
if ($m) { $t = (Invoke-RestMethod "http://localhost:8025/api/v1/message/$($m.ID)").Text; $i = $t.IndexOf('*Re:'); if ($i -lt 0) { $i = $t.IndexOf('Why this score') }; $t.Substring([Math]::Max(0,$i), [Math]::Min(1400, $t.Length - [Math]::Max(0,$i))) } else { 'approval email not found yet' }

