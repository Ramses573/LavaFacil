<#
  Detener-LavaFacil.ps1 - detiene los procesos del proyecto LavaFacil.

  Uso:
    powershell -File Tools\Detener-LavaFacil.ps1
    powershell -File Tools\Detener-LavaFacil.ps1 -DetenerSql

  Lo usan Detener.cmd y Detener.cmd sql. Tambien se puede ejecutar directo.
#>
[CmdletBinding()]
param(
    [switch]$DetenerSql
)

$ErrorActionPreference = 'Continue'
$puertos = @(5088, 5125)
$nombres = @('dotnet.exe', 'LavaFacil.Web.exe', 'LavaFacil.GraphQL.exe')

function Linea([string]$texto, [string]$color = 'Gray') { Write-Host $texto -ForegroundColor $color }

Linea ''
Linea '=== LavaFacil - detener servicios ===' 'Cyan'
Linea ''

# --- 1. Procesos del proyecto ------------------------------------------------
$encontrados = @()
try {
    $encontrados = @(Get-CimInstance Win32_Process -ErrorAction Stop | Where-Object {
        $nombres -contains $_.Name -and (
            ($_.CommandLine -and $_.CommandLine -match 'LavaFacil') -or
            ($_.ExecutablePath -and $_.ExecutablePath -match 'LavaFacil')
        )
    })
} catch {
    Linea 'Aviso: no se pudo leer la lista de procesos (CIM). Se intentara por puerto.' 'Yellow'
}

if ($encontrados.Count -eq 0) {
    Linea 'No hay procesos de LavaFacil en ejecucion.' 'DarkGray'
} else {
    $encontrados | Sort-Object { if ($_.Name -eq 'dotnet.exe') { 1 } else { 0 } } | ForEach-Object {
        $etiqueta = if ($_.Name -match 'GraphQL') { 'GraphQL' } elseif ($_.Name -eq 'dotnet.exe') { 'host dotnet' } else { 'sitio web' }
        try {
            Stop-Process -Id $_.ProcessId -Force -ErrorAction Stop
            Linea ('  Detenido: {0} (PID {1}) - {2}' -f $_.Name, $_.ProcessId, $etiqueta) 'Green'
        } catch {
            Linea ('  Aviso: no se pudo detener {0} (PID {1}): {2}' -f $_.Name, $_.ProcessId, $_.Exception.Message) 'Yellow'
        }
    }
}

Start-Sleep -Milliseconds 900

# --- 2. Puertos que hayan quedado escuchando ---------------------------------
foreach ($puerto in $puertos) {
    $conexiones = @()
    try { $conexiones = @(Get-NetTCPConnection -LocalPort $puerto -State Listen -ErrorAction Stop) } catch { }
    foreach ($conexion in $conexiones) {
        $proceso = Get-Process -Id $conexion.OwningProcess -ErrorAction SilentlyContinue
        $ruta = $null
        try { $ruta = $proceso.Path } catch { }
        if ($ruta -and $ruta -match 'LavaFacil') {
            Stop-Process -Id $conexion.OwningProcess -Force -ErrorAction SilentlyContinue
            Linea ('  Puerto {0} liberado (PID {1})' -f $puerto, $conexion.OwningProcess) 'Green'
        } else {
            $nombreProceso = if ($proceso) { $proceso.ProcessName } else { 'desconocido' }
            Linea ('  Puerto {0} sigue ocupado por {1} (PID {2}); no es de LavaFacil.' -f $puerto, $nombreProceso, $conexion.OwningProcess) 'Yellow'
        }
    }
}

# --- 3. SQL Server (solo con -DetenerSql) ------------------------------------
if ($DetenerSql) {
    Linea ''
    Linea '=== SQL Server ===' 'Cyan'

    $esAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
        [Security.Principal.WindowsBuiltInRole]::Administrator)

    if (-not $esAdmin) {
        Linea 'Se necesitan permisos de administrador para detener SQL Server.' 'Yellow'
        Linea 'Cierra esta ventana y ejecuta Detener.cmd sql como administrador.' 'Yellow'
    } else {
        $servicios = @(Get-Service -Name 'MSSQL*', 'SQLBrowser', 'SQLSERVERAGENT' -ErrorAction SilentlyContinue |
            Where-Object { $_.Status -eq 'Running' })

        if ($servicios.Count -eq 0) {
            Linea 'No hay servicios de SQL Server en ejecucion.' 'DarkGray'
        } else {
            foreach ($servicio in $servicios) {
                try {
                    Stop-Service -Name $servicio.Name -Force -ErrorAction Stop
                    Linea ('  Detenido: {0} ({1})' -f $servicio.Name, $servicio.DisplayName) 'Green'
                } catch {
                    Linea ('  Aviso: no se pudo detener {0}: {1}' -f $servicio.Name, $_.Exception.Message) 'Yellow'
                }
            }
        }
    }
}

Linea ''
$quedan = @()
foreach ($puerto in $puertos) {
    try { $quedan += @(Get-NetTCPConnection -LocalPort $puerto -State Listen -ErrorAction SilentlyContinue) } catch { }
}
if ($quedan.Count -eq 0) {
    Linea 'Listo: el sitio web y el backend GraphQL estan detenidos.' 'Green'
} else {
    Linea ('Aviso: siguen escuchando los puertos {0}.' -f (($quedan | ForEach-Object { $_.LocalPort } | Sort-Object -Unique) -join ', ')) 'Yellow'
}
