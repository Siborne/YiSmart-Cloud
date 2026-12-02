param(
    [switch]$Reset
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$snapshot = Join-Path $root 'YiSmartCloud-background\sql\yismart_could.sql'

if (-not (Test-Path $snapshot)) {
    throw "Database snapshot not found: $snapshot"
}

function Wait-Docker {
    for ($i = 0; $i -lt 60; $i++) {
        docker info *> $null
        if ($LASTEXITCODE -eq 0) { return }
        Start-Sleep -Seconds 2
    }
    throw 'Docker Desktop engine did not become ready.'
}

docker info *> $null
if ($LASTEXITCODE -ne 0) {
    $dockerDesktop = 'S:\Study\Docker\Docker Desktop.exe'
    if (Test-Path $dockerDesktop) {
        Start-Process -FilePath $dockerDesktop -WindowStyle Hidden
    }
}
Wait-Docker

$composeFile = Join-Path $root 'docker-compose.local.yml'

if ($Reset) {
    docker compose -f $composeFile down -v
}

docker compose -f $composeFile up -d
if ($LASTEXITCODE -ne 0) { throw 'docker compose up failed.' }

Write-Host 'Waiting for MySQL to accept connections...'
for ($i = 0; $i -lt 90; $i++) {
    $mysqlRootPassword = (docker exec yismart-mysql printenv MYSQL_ROOT_PASSWORD 2>$null).Trim()
    docker exec yismart-mysql mysqladmin ping -h 127.0.0.1 -uroot "-p$mysqlRootPassword" --silent *> $null
    if ($LASTEXITCODE -eq 0) { break }
    Start-Sleep -Seconds 2
}
if ($LASTEXITCODE -ne 0) { throw 'MySQL did not become ready.' }

Write-Host 'Waiting for Redis to accept connections...'
for ($i = 0; $i -lt 30; $i++) {
    $redisPassword = (docker exec yismart-redis printenv REDIS_PASSWORD 2>$null).Trim()
    docker exec yismart-redis redis-cli -a $redisPassword ping *> $null
    if ($LASTEXITCODE -eq 0) { break }
    Start-Sleep -Seconds 2
}
if ($LASTEXITCODE -ne 0) { throw 'Redis did not become ready.' }

docker compose -f $composeFile ps
