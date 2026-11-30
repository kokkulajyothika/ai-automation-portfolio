# Triggers the chatbot weekly insights workflow now and prints the briefing email it sends.
param([int]$WaitSeconds = 60, [int]$StartDelay = 0)
if ($StartDelay -gt 0) { Start-Sleep -Seconds $StartDelay }
$before = (Invoke-RestMethod 'http://localhost:8025/api/v1/messages?limit=500').total
try { "trigger -> HTTP " + (Invoke-WebRequest 'http://localhost:5679/webhook/chat-insights-now' -UseBasicParsing -TimeoutSec 30).StatusCode } catch { "trigger failed: $($_.Exception.Message)" }
$deadline = (Get-Date).AddSeconds($WaitSeconds)
do { Start-Sleep -Seconds 5; $msgs = (Invoke-RestMethod 'http://localhost:8025/api/v1/messages?limit=500').messages } while ((@($msgs).Count -le $before) -and ((Get-Date) -lt $deadline))
$brief = $msgs | Where-Object { $_.Subject -like 'Chatbot weekly insights*' } | Select-Object -First 1
if ($brief) {
  "email: $($brief.Subject)"
  (Invoke-RestMethod "http://localhost:8025/api/v1/message/$($brief.ID)").Text
} else { "no briefing email within $WaitSeconds s" }

