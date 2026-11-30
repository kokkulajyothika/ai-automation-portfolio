# Replays one multi-turn chat conversation (same session) and shows each reply, then any handover alert.
# Fake data only; the alert goes to the local Mailpit inbox.
param([string[]]$Messages = @('hey', 'yes', 'i want to book an appointment', 'okay', 'Sure, I am Sam Lee, sam.lee@example.test. Mornings next week would suit me.', 'thanks!'), [int]$GapSeconds = 8)
$Chat = 'http://localhost:5679/webhook/c3f5a8d1-6b2e-4c97-9d14-7e0b2a5f8c36/chat'
$session = "convo-$([DateTimeOffset]::Now.ToUnixTimeSeconds())"
$before = (Invoke-RestMethod 'http://localhost:8025/api/v1/messages?limit=500').total
foreach ($m in $Messages) {
  $body = @{ action = 'sendMessage'; sessionId = $session; chatInput = $m } | ConvertTo-Json
  try { $r = Invoke-RestMethod -Uri $Chat -Method Post -ContentType 'application/json' -Body $body -TimeoutSec 60; $reply = $r.output } catch { $reply = "ERROR: $($_.Exception.Message)" }
  Write-Host "You: $m" -ForegroundColor Cyan
  "Bot: $reply`n"
  Start-Sleep -Seconds $GapSeconds
}
Write-Host "=== HANDOVER ALERTS ===" -ForegroundColor Green
$msgs = (Invoke-RestMethod 'http://localhost:8025/api/v1/messages?limit=500').messages
$new = $msgs | Select-Object -First ($msgs.Count - $before)
if (-not $new) { 'none' }
foreach ($n in $new) {
  "{0} | {1}" -f $n.Created.ToString('HH:mm:ss'), $n.Subject
  if ($n.Subject -like 'Chatbot handover*') { (Invoke-RestMethod "http://localhost:8025/api/v1/message/$($n.ID)").Text }
}
