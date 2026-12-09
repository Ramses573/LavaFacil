#requires -Version 5.1
<#
.SYNOPSIS
  Aplica un script SQL (lotes separados por GO) a la base LavaFacil usando la
  conexion cifrada de LavaFacil.Web/Data/connection.dpapi.
.EXAMPLE
  powershell -NoProfile -ExecutionPolicy Bypass -File .\Tools\Aplicar-Sql.ps1 -Archivo .\SQL\14_Estacionalidad_Proyeccion.sql
#>
param(
    [Parameter(Mandatory = $true)][string]$Archivo,
    [string]$Conexion = ''
)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Security

if (-not $Conexion) {
    $raiz = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
    $Conexion = Join-Path $raiz '..\LavaFacil.Web\Data\connection.dpapi'
}
$Conexion = (Resolve-Path $Conexion).Path
$cs = [Text.Encoding]::UTF8.GetString(
    [Security.Cryptography.ProtectedData]::Unprotect(
        [IO.File]::ReadAllBytes($Conexion), $null,
        [Security.Cryptography.DataProtectionScope]::CurrentUser))
# El cliente viejo (System.Data.SqlClient de PS 5.1) no conoce el alias moderno.
$cs = $cs -replace 'Trust Server Certificate', 'TrustServerCertificate'

$sql = [IO.File]::ReadAllText((Resolve-Path $Archivo).Path)
$lotes = [regex]::Split($sql, '(?im)^\s*GO\s*$')

$cn = New-Object System.Data.SqlClient.SqlConnection $cs
$cn.Open()
try {
    $version = $cn.DataSource
    $cmd = $cn.CreateCommand()
    foreach ($lote in $lotes) {
        if ([string]::IsNullOrWhiteSpace($lote)) { continue }
        $cmd.CommandText = $lote
        [void]$cmd.ExecuteNonQuery()
    }
    Write-Host "Actualizacion confirmada: $Archivo aplicado en [$($cn.Database)] de $version." -ForegroundColor Green
} catch {
    Write-Host "ERROR aplicando ${Archivo}: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
} finally {
    $cn.Close()
}
