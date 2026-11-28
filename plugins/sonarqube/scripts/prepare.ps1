# Prepares the SonarQube MCP server launch for start.cmd.
# stdout is read by start.cmd as KEY=VALUE lines; every message goes to stderr.
# Keep this file ASCII: Windows PowerShell 5.1 reads BOM-less scripts as ANSI.

$Version = '1.33.0.5260'
$Sha256  = '10588A1C895560FC71C2BA2456108FF2C2D64583FA69AA00BCBA8603DE9D044D'
$JarUrl  = "https://binaries.sonarsource.com/Distribution/sonarqube-mcp-server/sonarqube-mcp-server-$Version.jar"
$MinJava = 21

function Stop-Launch([string]$Message) {
    [Console]::Error.WriteLine("[sonarqube] $Message")
    exit 1
}

# Settings: the project's .claude/sonarqube.env wins over the user's ~/.claude/sonarqube.env.
$candidates = @()
if ($env:CLAUDE_PROJECT_DIR) { $candidates += Join-Path $env:CLAUDE_PROJECT_DIR '.claude\sonarqube.env' }
$candidates += Join-Path $HOME '.claude\sonarqube.env'
$envFile = $candidates | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
if (-not $envFile) {
    Stop-Launch "Settings file not found. Create one of these with 'TOKEN=<your SonarQube user token>' and 'URL=<SonarQube server URL>' lines: $($candidates -join ', ')"
}
# Get-Content honours a UTF-8 or UTF-16 BOM, so files saved by Notepad or PowerShell both work.
$lines = Get-Content -LiteralPath $envFile
function Get-EnvValue([string]$Key) {
    $line = $lines | Where-Object { $_ -match "^\s*$Key\s*=" } | Select-Object -First 1
    if ($line) { ($line -split '=', 2)[1].Trim().Trim('"', "'") }
}
$token = Get-EnvValue 'TOKEN'
if (-not $token) { Stop-Launch "No 'TOKEN=<value>' line in $envFile" }
$url = Get-EnvValue 'URL'
if (-not $url) { Stop-Launch "No 'URL=<value>' line in $envFile" }

# Java 21 or later: JAVA_HOME first, then PATH.
$java = $null
if ($env:JAVA_HOME -and (Test-Path -LiteralPath (Join-Path $env:JAVA_HOME 'bin\java.exe'))) {
    $java = Join-Path $env:JAVA_HOME 'bin\java.exe'
} else {
    $cmd = Get-Command java.exe -ErrorAction SilentlyContinue
    if ($cmd) { $java = $cmd.Source }
}
if (-not $java) { Stop-Launch "Java $MinJava or later is required but java.exe was not found (JAVA_HOME or PATH)." }
# Read the version from the file header instead of running 'java -version', whose stderr
# Windows PowerShell 5.1 would turn into error records. 0 means unknown, so let it try.
$major = (Get-Item -LiteralPath $java).VersionInfo.ProductMajorPart
if ($major -gt 0 -and $major -lt $MinJava) {
    Stop-Launch "Java $MinJava or later is required, but $java is Java $major. Install a newer JDK/JRE or point JAVA_HOME at one."
}

# Server JAR: downloaded once into the plugin data directory, which survives plugin updates.
$dataDir = $env:CLAUDE_PLUGIN_DATA
$storage = Join-Path $dataDir 'storage'
New-Item -ItemType Directory -Force -Path $storage | Out-Null
$jar = Join-Path $dataDir "sonarqube-mcp-server-$Version.jar"
if (-not (Test-Path -LiteralPath $jar)) {
    [Console]::Error.WriteLine("[sonarqube] Downloading SonarQube MCP Server $Version (about 80 MB)...")
    $part = "$jar.$PID.part"
    & curl.exe -fsSL -o $part $JarUrl
    if ($LASTEXITCODE -ne 0) {
        Remove-Item -LiteralPath $part -Force -ErrorAction SilentlyContinue
        Stop-Launch "Download failed: $JarUrl"
    }
    if ((Get-FileHash -LiteralPath $part -Algorithm SHA256).Hash -ne $Sha256) {
        Remove-Item -LiteralPath $part -Force -ErrorAction SilentlyContinue
        Stop-Launch "Checksum mismatch for $JarUrl; the file was discarded."
    }
    Move-Item -LiteralPath $part -Destination $jar -Force
    # Drop JARs left by earlier plugin versions.
    Get-ChildItem -LiteralPath $dataDir -Filter 'sonarqube-mcp-server-*.jar' |
        Where-Object { $_.FullName -ne $jar } |
        Remove-Item -Force -ErrorAction SilentlyContinue
}

"JAVA=$java"
"JAR=$jar"
"STORAGE_PATH=$storage"
"SONARQUBE_TOKEN=$token"
"SONARQUBE_URL=$url"
