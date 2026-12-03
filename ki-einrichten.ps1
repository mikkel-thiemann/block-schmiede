# Block-Schmiede: eigene KI auf dem PC einrichten (Ollama)
# Ollama ist ein kostenloses Programm, das KI-Modelle direkt auf deinem Computer laufen laesst.
# Das ist viel schneller als die KI im Browser und braucht kein Konto.
#
# Was dieses Skript macht:
#   1. Ollama installieren (falls noch nicht da), ueber winget
#   2. Der Block-Schmiede-Webseite erlauben, mit Ollama zu sprechen (OLLAMA_ORIGINS)
#   3. Ollama neu starten
#   4. Das KI-Gehirn herunterladen (Standard: mittel = qwen2.5-coder:3b)
#
# Benutzung: Doppelklick auf ki-einrichten.bat
#            Grosses Gehirn dazu: ki-einrichten.bat gross

param([ValidateSet('klein', 'mittel', 'gross', 'riesig')][string]$Gehirn = 'mittel')

$ErrorActionPreference = 'Stop'
$modelle = @{ klein = 'qwen2.5-coder:1.5b'; mittel = 'qwen2.5-coder:3b'; gross = 'qwen2.5-coder:7b'; riesig = 'qwen2.5-coder:14b' }
$seiten = @('https://mikkel-thiemann.github.io', 'https://claude.ai', 'https://*.claudeusercontent.com', 'http://localhost', 'http://127.0.0.1')

function Schreib([string]$t, [string]$f = 'Gray') { Write-Host $t -ForegroundColor $f }
function Finde-Ollama {
    $cmd = Get-Command ollama -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    $p = Join-Path $env:LOCALAPPDATA 'Programs\Ollama\ollama.exe'
    if (Test-Path $p) { return $p }
    return $null
}

Schreib ''
Schreib '=== Block-Schmiede: eigene KI einrichten ===' 'Cyan'

# 1. Installieren
$ollama = Finde-Ollama
if (-not $ollama) {
    Schreib 'Ollama ist noch nicht installiert. Ich installiere es jetzt mit winget ...' 'Yellow'
    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
        Schreib 'winget fehlt. Lade Ollama selbst von https://ollama.com/download herunter und starte mich dann nochmal.' 'Red'
        return
    }
    winget install --id Ollama.Ollama -e --silent --accept-source-agreements --accept-package-agreements
    $env:Path = [Environment]::GetEnvironmentVariable('Path', 'User') + ';' + [Environment]::GetEnvironmentVariable('Path', 'Machine')
    $ollama = Finde-Ollama
    if (-not $ollama) { Schreib 'Die Installation hat nicht geklappt. Installiere Ollama von https://ollama.com/download.' 'Red'; return }
}
Schreib "Ollama gefunden: $ollama" 'Green'

# 2. Webseite erlauben
$alt = [Environment]::GetEnvironmentVariable('OLLAMA_ORIGINS', 'User')
$liste = @()
if ($alt) { $liste += $alt.Split(',') | ForEach-Object { $_.Trim() } | Where-Object { $_ } }
foreach ($s in $seiten) { if ($liste -notcontains $s) { $liste += $s } }
$neu = ($liste -join ',')
if ($neu -ne $alt) {
    [Environment]::SetEnvironmentVariable('OLLAMA_ORIGINS', $neu, 'User')
    Schreib 'Die Block-Schmiede-Webseite darf jetzt mit Ollama sprechen.' 'Green'
}
$env:OLLAMA_ORIGINS = $neu

# Grafikkarte benutzen (auch eingebaute Intel/AMD-Grafik ueber Vulkan): liest viel schneller als der Prozessor
[Environment]::SetEnvironmentVariable('OLLAMA_VULKAN', '1', 'User')
[Environment]::SetEnvironmentVariable('OLLAMA_IGPU_ENABLE', '1', 'User')
$env:OLLAMA_VULKAN = '1'; $env:OLLAMA_IGPU_ENABLE = '1'
Schreib 'Ollama darf die Grafikkarte benutzen.' 'Green'

# 3. Ollama neu starten, damit es die Erlaubnis kennt
Get-Process -Name 'ollama', 'ollama app' -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
Start-Sleep -Seconds 2
$app = Join-Path (Split-Path $ollama) 'ollama app.exe'
if (Test-Path $app) { Start-Process $app } else { Start-Process $ollama -ArgumentList 'serve' -WindowStyle Hidden }
$bereit = $false
for ($i = 0; $i -lt 90; $i++) {
    try { Invoke-RestMethod 'http://localhost:11434/api/version' -TimeoutSec 2 | Out-Null; $bereit = $true; break } catch { Start-Sleep -Seconds 1 }
}
if (-not $bereit) { Schreib 'Ollama startet nicht. Starte die Ollama-App einmal selbst und probiere es dann nochmal.' 'Red'; return }
Schreib 'Ollama laeuft.' 'Green'

# 4. Gehirn herunterladen
$modell = $modelle[$Gehirn]
Schreib "Lade das KI-Gehirn '$Gehirn' ($modell) herunter. Das passiert nur einmal ..." 'Yellow'
& $ollama pull $modell
if ($LASTEXITCODE -ne 0) { Schreib 'Das Herunterladen hat nicht geklappt.' 'Red'; return }

Schreib ''
Schreib 'Fertig! Starte jetzt "Block-Schmiede.bat" (Doppelklick).' 'Green'
Schreib 'Die Seite oeffnet sich dann auf http://localhost:8790 und findet Ollama automatisch.'
Schreib '(Auf der GitHub-Seite muesstest du Chrome erst den Zugriff auf das lokale Netzwerk erlauben.)'
