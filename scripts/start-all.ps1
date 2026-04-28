param(
  [switch]$NoBuild,
  [switch]$FreePorts
)

$ErrorActionPreference = 'Stop'

$Root = Resolve-Path (Join-Path $PSScriptRoot '..')
$ComposeFile = Join-Path $Root 'docker-compose.yml'
$EnvFile = Join-Path $Root '.env'

$Containers = @(
  'biblioteca_frontend',
  'biblioteca_backend',
  'biblioteca_liquibase',
  'biblioteca_postgres'
)

$LegacyContainers = @(
  'biblioteca_frontend_oneclick',
  'biblioteca_backend_oneclick',
  'biblioteca_liquibase_oneclick',
  'biblioteca_postgres_oneclick'
)

$LegacyNetworks = @(
  'biblioteca_oneclick_net'
)

function Write-Step {
  param([string]$Message)
  Write-Host ""
  Write-Host "==> $Message" -ForegroundColor Cyan
}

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

function Read-EnvValue {
  param(
    [string]$Name,
    [string]$DefaultValue
  )

  if (-not (Test-Path $EnvFile)) {
    return $DefaultValue
  }

  foreach ($line in Get-Content $EnvFile) {
    if ($line -match "^\s*$Name\s*=\s*(.+)\s*$") {
      return $Matches[1].Trim()
    }
  }

  return $DefaultValue
}

function Get-DockerNames {
  param([string[]]$Arguments)

  $oldPreference = $ErrorActionPreference
  $ErrorActionPreference = 'Continue'
  try {
    $output = & docker @Arguments 2> $null
    if ($LASTEXITCODE -ne 0) {
      return @()
    }
    return @($output)
  } finally {
    $ErrorActionPreference = $oldPreference
  }
}

function Remove-ContainerIfExists {
  param([string]$Name)

  $names = Get-DockerNames @('ps', '-a', '--format', '{{.Names}}')
  if ($names -contains $Name) {
    Write-Host "Quitando contenedor anterior: $Name"
    Invoke-DockerQuiet @('rm', '-f', $Name) | Out-Null
  }
}

function Remove-NetworkIfExists {
  param([string]$Name)

  $exitCode = Invoke-DockerQuiet @('network', 'inspect', $Name)
  if ($exitCode -eq 0) {
    Write-Host "Quitando red anterior: $Name"
    Invoke-DockerQuiet @('network', 'rm', $Name) | Out-Null
  }
}

function Ensure-Port {
  param(
    [int]$Port,
    [string]$Service
  )

  $owners = @(
    Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue |
      Select-Object -ExpandProperty OwningProcess -Unique
  )

  if ($owners.Count -eq 0) {
    return
  }

  if (-not $FreePorts) {
    $joined = $owners -join ', '
    throw "$Service necesita el puerto $Port, pero esta ocupado por PID $joined. Cierra ese proceso o ejecuta el script con -FreePorts."
  }

  foreach ($ownerPid in $owners) {
    if ($ownerPid -ne $PID) {
      Write-Host "Liberando puerto $Port usado por PID $ownerPid"
      Stop-Process -Id $ownerPid -Force -ErrorAction SilentlyContinue
    }
  }

  Start-Sleep -Seconds 1
}

function Wait-ForUrl {
  param(
    [string]$Url,
    [string]$Service,
    [string]$LogContainer
  )

  Write-Step "Esperando $Service"

  for ($i = 1; $i -le 60; $i++) {
    try {
      Invoke-WebRequest -Uri $Url -UseBasicParsing -TimeoutSec 3 | Out-Null
      return
    } catch {
      Start-Sleep -Seconds 2
    }
  }

  docker logs $LogContainer
  throw "$Service no respondio en $Url"
}

if (-not (Test-Path $ComposeFile)) {
  throw "No se encontro docker-compose.yml en $Root"
}

$FrontendPort = [int](Read-EnvValue 'FRONTEND_PORT' '3000')
$BackendPort = [int](Read-EnvValue 'BACKEND_PORT' '8080')
$DatabasePort = [int](Read-EnvValue 'POSTGRES_HOST_PORT' '25433')

Assert-Docker

Write-Step 'Limpiando contenedores sueltos anteriores'
foreach ($container in $LegacyContainers) {
  Remove-ContainerIfExists $container
}

foreach ($network in $LegacyNetworks) {
  Remove-NetworkIfExists $network
}

Write-Step 'Apagando version anterior del proyecto si existe'
& docker compose -f $ComposeFile --env-file $EnvFile down

foreach ($container in $Containers) {
  Remove-ContainerIfExists $container
}

Ensure-Port -Port $FrontendPort -Service 'Frontend'
Ensure-Port -Port $BackendPort -Service 'Backend'
Ensure-Port -Port $DatabasePort -Service 'PostgreSQL'

Write-Step 'Iniciando proyecto con Docker Compose'
$composeArgs = @('compose', '-f', $ComposeFile, '--env-file', $EnvFile, 'up', '-d')
if (-not $NoBuild) {
  $composeArgs += '--build'
}

& docker @composeArgs
if ($LASTEXITCODE -ne 0) {
  throw 'No se pudo iniciar el proyecto con Docker Compose.'
}

Wait-ForUrl -Url "http://localhost:$BackendPort/api/usuarios" -Service 'backend' -LogContainer 'biblioteca_backend'
Wait-ForUrl -Url "http://localhost:$FrontendPort" -Service 'frontend' -LogContainer 'biblioteca_frontend'

Write-Host ""
Write-Host "Todo quedo corriendo en el mismo grupo de Docker Compose." -ForegroundColor Green
Write-Host "Pagina web:  http://localhost:$FrontendPort"
Write-Host "Swagger:     http://localhost:$BackendPort/swagger-ui/index.html"
Write-Host "API:         http://localhost:$BackendPort/api"
Write-Host "PostgreSQL:  localhost:$DatabasePort"
Write-Host ""
Write-Host "Contenedores:"
Write-Host "biblioteca_postgres"
Write-Host "biblioteca_backend"
Write-Host "biblioteca_frontend"
Write-Host ""
Write-Host "Para apagar todo:"
Write-Host "powershell -ExecutionPolicy Bypass -File .\scripts\stop-all.ps1"
