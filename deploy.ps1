# Rebuild all workflows, link credentials, import, publish, restart n8n.   Usage: .\deploy.ps1
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
$env:PYTHONIOENCODING = 'utf-8'
$nodeEnv = '-e NODE_PATH=/usr/local/lib/node_modules/n8n/node_modules'
foreach ($b in 'build_demo1.js','build_demo2.js','build_demo3.js','build_setup.js') { docker exec -e NODE_PATH=/usr/local/lib/node_modules/n8n/node_modules n8n-portfolio node /files/builder/$b }
docker exec n8n-portfolio n8n import:credentials --input=/files/workflows/_mailpit_credential.json 2>&1 | Select-Object -Last 1   # local SMTP + Qdrant (no secrets)
$creds = (docker exec n8n-portfolio n8n export:credentials --all 2>$null | Where-Object { $_ -match '^\[' }) | ConvertFrom-Json
$gem = ($creds | Where-Object { $_.type -eq 'googlePalmApi' } | Select-Object -First 1).id
python .\builder\link_credentials.py $gem
# every demo workflow reports failures to the shared error-alert workflow
foreach ($f in '01_demo1_lead_engine','02_demo2_inbox_triage','03_demo2_morning_briefing','04_demo2_test_form','05_demo3_ingest','06_demo3_chatbot','07_demo3_insights') {
  python -c "import json,sys; f='workflows/$f.json'; w=json.load(open(f,encoding='utf-8')); w.setdefault('settings',{})['errorWorkflow']='shared-error-handler'; json.dump(w,open(f,'w',encoding='utf-8'),indent=2,ensure_ascii=False)"
}
$ids = [ordered]@{ '00_demo1_setup'='demo1-setup'; '99_shared_error_alert'='shared-error-handler'; '01_demo1_lead_engine'='demo1-lead-engine'; '02_demo2_inbox_triage'='demo2-inbox-triage'; '03_demo2_morning_briefing'='demo2-digest'; '04_demo2_test_form'='demo2-send-test-email'; '05_demo3_ingest'='demo3-ingest'; '06_demo3_chatbot'='demo3-chatbot'; '07_demo3_insights'='demo3-insights' }
foreach ($f in $ids.Keys) { docker exec n8n-portfolio n8n import:workflow --input=/files/workflows/$f.json 2>&1 | Select-Object -Last 1 }
foreach ($id in $ids.Values) { docker exec n8n-portfolio n8n publish:workflow --id=$id 2>&1 | Select-Object -First 1 }
Start-Sleep 10   # let publish finish before restarting
docker restart n8n-portfolio | Out-Null
for ($i=0; $i -lt 40; $i++) { try { if ((Invoke-WebRequest 'http://localhost:5679/healthz' -UseBasicParsing -TimeoutSec 3).StatusCode -eq 200) { break } } catch {}; Start-Sleep 3 }
Start-Sleep 8
"deployed; n8n healthy"
