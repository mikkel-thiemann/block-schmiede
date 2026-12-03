# Block-Schmiede auf dem eigenen PC starten
# Startet einen kleinen Webserver nur fuer diesen Computer (http://localhost:8790)
# und oeffnet die Seite im Browser. So darf die Seite ohne Extra-Erlaubnis mit Ollama sprechen.
# Fenster schliessen = Server aus.

$ErrorActionPreference = 'Stop'
$port = 8790
$root = Join-Path $PSScriptRoot 'docs'
if (-not (Test-Path (Join-Path $root 'index.html'))) { Write-Host 'docs/index.html fehlt.' -ForegroundColor Red; return }

# Ollama starten, falls es nicht laeuft
try { Invoke-RestMethod 'http://localhost:11434/api/version' -TimeoutSec 2 | Out-Null }
catch {
    $app = Join-Path $env:LOCALAPPDATA 'Programs\Ollama\ollama app.exe'
    if (Test-Path $app) { Write-Host 'Starte Ollama ...'; Start-Process $app }
}

$types = @{ '.html' = 'text/html; charset=utf-8'; '.js' = 'text/javascript'; '.css' = 'text/css'; '.json' = 'application/json'; '.png' = 'image/png'; '.svg' = 'image/svg+xml' }
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$port/")
try { $listener.Start() }
catch { Write-Host "Port $port ist schon belegt - die Block-Schmiede laeuft vielleicht schon." -ForegroundColor Yellow; Start-Process "http://localhost:$port/"; return }

Write-Host ''
Write-Host '=== Block-Schmiede laeuft auf deinem PC ===' -ForegroundColor Cyan
Write-Host "Adresse: http://localhost:$port/"
Write-Host 'Lass dieses Fenster offen, solange du die Block-Schmiede benutzt.'
Start-Process "http://localhost:$port/"

while ($listener.IsListening) {
    $ctx = $listener.GetContext()
    try {
        $rel = [Uri]::UnescapeDataString($ctx.Request.Url.AbsolutePath.TrimStart('/'))
        if (-not $rel) { $rel = 'index.html' }
        $file = [IO.Path]::GetFullPath((Join-Path $root $rel))
        if (-not $file.StartsWith([IO.Path]::GetFullPath($root)) -or -not (Test-Path $file -PathType Leaf)) {
            $ctx.Response.StatusCode = 404; $bytes = [Text.Encoding]::UTF8.GetBytes('Nicht gefunden')
        } else {
            $bytes = [IO.File]::ReadAllBytes($file)
            $ext = [IO.Path]::GetExtension($file).ToLower()
            $ctx.Response.ContentType = $(if ($types[$ext]) { $types[$ext] } else { 'application/octet-stream' })
            $ctx.Response.Headers.Add('Cache-Control', 'no-cache')
        }
        $ctx.Response.OutputStream.Write($bytes, 0, $bytes.Length)
    } catch {} finally { $ctx.Response.Close() }
}
