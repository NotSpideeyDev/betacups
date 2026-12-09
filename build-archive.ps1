# Builds archive.json: a local index of every OnlineObservation scan on Sketchfab, so BetaCups
# can pick a random boulder instantly instead of waiting on the (slow) Sketchfab API.
# Usage: powershell -ExecutionPolicy Bypass -File build-archive.ps1 [-Slices 16]
# The site also adds newly uploaded scans to archive.json by itself, so you rarely need to rerun this.
param([int]$Slices = 16)

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$out = Join-Path $root 'archive.json'
$from = [datetime]'2017-01-01'
$to = (Get-Date).ToUniversalTime().AddDays(2)
$step = ($to - $from).Ticks / $Slices

# Each job walks one time slice, newest first, starting from a crafted cursor at the slice's end.
$crawl = {
  param([datetime]$sliceStart, [datetime]$sliceEnd)
  [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
  $iso = $sliceEnd.ToString("yyyy-MM-dd'T'HH:mm:ss").Replace(':', '%3A')
  $cursor = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("p=$iso"))
  $items = @()
  while ($cursor) {
    $url = "https://api.sketchfab.com/v3/models?user=onlineobservation&count=24&sort_by=-publishedAt&cursor=$([Uri]::EscapeDataString($cursor))"
    $resp = $null
    for ($try = 0; $try -lt 5 -and -not $resp; $try++) {
      try { $resp = Invoke-RestMethod -Uri $url -TimeoutSec 120 } catch { Start-Sleep -Seconds (5 * ($try + 1)) }
    }
    if (-not $resp) { Write-Warning "Gave up on slice $sliceStart"; break }
    $done = $false
    foreach ($m in $resp.results) {
      if ([datetime]$m.publishedAt -lt $sliceStart) { $done = $true; break }
      $desc = (($m.description -split "`n") | Where-Object { $_.Trim() } | Select-Object -First 3) -join "`n"
      $items += [pscustomobject]@{ uid = $m.uid; name = $m.name; publishedAt = $m.publishedAt; description = $desc }
    }
    if ($done) { break }
    $cursor = $resp.cursors.next
  }
  return $items
}

Write-Host "Crawling the OnlineObservation archive in $Slices parallel slices (the Sketchfab API can be slow; this may take several minutes)..."
$jobs = for ($i = 0; $i -lt $Slices; $i++) {
  $s = $from.AddTicks([long]($step * $i)); $e = $from.AddTicks([long]($step * ($i + 1)))
  Start-Job -ScriptBlock $crawl -ArgumentList $s, $e
}
$all = $jobs | Wait-Job | Receive-Job
$jobs | Remove-Job

$seen = @{}
$models = $all | Where-Object { $_.uid -and -not $seen.ContainsKey($_.uid) -and ($seen[$_.uid] = 1) } |
  Sort-Object publishedAt -Descending | Select-Object uid, name, publishedAt, description  # drops PowerShell's job metadata
$json = [ordered]@{ updated = (Get-Date).ToString('s'); models = @($models) } | ConvertTo-Json -Depth 4 -Compress
[IO.File]::WriteAllText($out, $json, (New-Object System.Text.UTF8Encoding $false))
Write-Host "Wrote $($models.Count) scans to archive.json"
