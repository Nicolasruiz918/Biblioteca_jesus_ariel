param(
  [switch]$RemoveData
)

$ErrorActionPreference = 'Stop'

$Root = Resolve-Path (Join-Path $PSScriptRoot '..')
$ComposeFile = Join-Path $Root 'docker-compose.yml'

$Networks = @(
  'biblioteca_oneclick_net',
  'biblioteca-app_default'
)

$Volumes = @(
  'biblioteca_postgres_oneclick_data',
  'biblioteca-app_biblioteca-postgres-data'
)

$Containers = @(
  'biblioteca_frontend_oneclick',
  'biblioteca_backend_oneclick',
  'biblioteca_liquibase_oneclick',
  'biblioteca_postgres_oneclick',
  'biblioteca_frontend',
  'biblioteca_backend',
  'biblioteca_liquibase',
  'biblioteca_postgres'
)

function Invoke-DockerQuiet {
  param([string[]]$Arguments)

  $oldPreference = $ErrorActionPreference
  $ErrorActionPreference = 'Continue'
  try {
    & docker @Arguments > $null 2> $null
    return $LASTEXITCODE
  } finally {
    $ErrorActionPreference = $oldPreference
  }
}

function Assert-Docker {
  $exitCode = Invoke-DockerQuiet @('version')
  if ($exitCode -ne 0) {
    throw 'Docker no esta disponible. Abre Docker Desktop y vuelve a ejecutar el script.'
  }
}

function Get-DockerNames {
  param([string[]]$Arguments)

  $output = & docker @Arguments 2> $null
  if ($LASTEXITCODE -ne 0) {
    return @()
  }
  return @($output)
}

function Remove-ContainerIfExists {
  param([string]$Name)

  $names = Get-DockerNames @('ps', '-a', '--format', '{{.Names}}')
  if ($names -contains $Name) {
    Write-Host "Apagando $Name"
    Invoke-DockerQuiet @('rm', '-f', $Name) | Out-Null
  }
}

function Remove-NetworkIfExists {
  param([string]$Name)

  $exitCode = Invoke-DockerQuiet @('network', 'inspect', $Name)
  if ($exitCode -eq 0) {
    Write-Host "Quitando red $Name"
    Invoke-DockerQuiet @('network', 'rm', $Name) | Out-Null
  }
}

function Remove-VolumeIfExists {
  param([string]$Name)

  $exitCode = Invoke-DockerQuiet @('volume', 'inspect', $Name)
  if ($exitCode -eq 0) {
    Write-Host "Borrando volumen $Name"
    Invoke-DockerQuiet @('volume', 'rm', $Name) | Out-Null
  }
}

Assert-Docker

if (Test-Path $ComposeFile) {
  Write-Host "Apagando servicios de docker compose si existen"
  & docker compose -f $ComposeFile down
}

foreach ($container in $Containers) {
  Remove-ContainerIfExists $container
}

foreach ($network in $Networks) {
  Remove-NetworkIfExists $network
}

if ($RemoveData) {
  foreach ($volume in $Volumes) {
    Remove-VolumeIfExists $volume
  }
}

Write-Host "Servicios apagados."
