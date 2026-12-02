param(
    [switch]$RemoveVolumes
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$composeFile = Join-Path $root 'docker-compose.local.yml'

$args = @('compose', '-f', $composeFile, 'down')
if ($RemoveVolumes) { $args += '-v' }
docker @args
if ($LASTEXITCODE -ne 0) { throw 'Failed to stop local middleware.' }
