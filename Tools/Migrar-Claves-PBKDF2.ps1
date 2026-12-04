# Migra las contraseñas en texto plano de dbo.Usuarios a hash PBKDF2-SHA256.
# Mismo formato que el backend: PBKDF2-SHA256$210000$<salt>$<hash>
#
# Uso:
#   .\Tools\Migrar-Claves-PBKDF2.ps1                       # solo muestra el plan
#   .\Tools\Migrar-Claves-PBKDF2.ps1 -Apply                # aplica la migración
#   .\Tools\Migrar-Claves-PBKDF2.ps1 -Apply -Instance "madrenzo.tail8f3798.ts.net,1433"
#
# Requiere sqlcmd y autenticación de Windows (-E) o SQL (-U/-P vía -SqlUser/-SqlPassword).

param(
    [string]$Instance    = '127.0.0.1,1433',
    [string]$Database    = 'LavaFacil',
    [string]$SqlUser     = '',
    [string]$SqlPassword = '',
    [switch]$Apply
)

$ErrorActionPreference = 'Stop'

function New-Pbkdf2Hash([string]$password) {
    $salt = New-Object byte[] 16
    $rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
    $rng.GetBytes($salt)
    $kdf = New-Object System.Security.Cryptography.Rfc2898DeriveBytes($password, $salt, 210000, [System.Security.Cryptography.HashAlgorithmName]::SHA256)
    return 'PBKDF2-SHA256$210000$' + [Convert]::ToBase64String($salt) + '$' + [Convert]::ToBase64String($kdf.GetBytes(32))
}

function Test-Pbkdf2Hash([string]$password, [string]$stored) {
    $p = $stored.Split('$')
    if ($p.Length -ne 4) { return $false }
    $kdf = New-Object System.Security.Cryptography.Rfc2898DeriveBytes($password, [Convert]::FromBase64String($p[2]), [int]$p[1], [System.Security.Cryptography.HashAlgorithmName]::SHA256)
    return [System.Linq.Enumerable]::SequenceEqual([byte[]]$kdf.GetBytes(32), [byte[]][Convert]::FromBase64String($p[3]))
}

$auth = @('-E')
if ($SqlUser) { $auth = @('-U', $SqlUser, '-P', $SqlPassword) }

function Invoke-Sql([string]$query) {
    & sqlcmd -S $Instance -d $Database @auth -C -I -b -h -1 -W -s '|' -Q $query
}

$lines = Invoke-Sql "SET NOCOUNT ON; SELECT IdUsuario, NombreUsuario, Clave FROM dbo.Usuarios WHERE ClaveHash IS NULL OR ClaveHash='' ORDER BY IdUsuario;"
$usuarios = @()
foreach ($l in $lines) {
    if ([string]::IsNullOrWhiteSpace($l)) { continue }
    $p = $l.Split('|')
    if ($p.Count -lt 3) { continue }
    $usuarios += [pscustomobject]@{ Id = [int]$p[0].Trim(); Usuario = $p[1].Trim(); Clave = $p[2] }
}

Write-Host ("Usuarios con contraseña en texto plano: " + $usuarios.Count)
if ($usuarios.Count -eq 0) { Write-Host 'Nada por migrar.'; return }
if (-not $Apply) {
    $usuarios | ForEach-Object { Write-Host ("  - {0} (IdUsuario {1})" -f $_.Usuario, $_.Id) }
    Write-Host 'Modo simulación. Ejecute con -Apply para migrar.'
    return
}

$sql = New-Object System.Text.StringBuilder
[void]$sql.AppendLine('SET NOCOUNT ON;')
[void]$sql.AppendLine('SET XACT_ABORT ON;')
[void]$sql.AppendLine('BEGIN TRANSACTION;')
$esperado = @()
foreach ($u in $usuarios) {
    $hash = New-Pbkdf2Hash $u.Clave
    if (-not (Test-Pbkdf2Hash $u.Clave $hash)) { throw "No se pudo verificar el hash de $($u.Usuario)" }
    $esperado += [pscustomobject]@{ Id = $u.Id; Usuario = $u.Usuario; Clave = $u.Clave }
    [void]$sql.AppendLine("UPDATE dbo.Usuarios SET ClaveHash = N'$hash', Clave = CONVERT(VARCHAR(255), NEWID()), ClaveVersion = ClaveVersion + 1 WHERE IdUsuario = $($u.Id) AND (ClaveHash IS NULL OR ClaveHash='');")
}
[void]$sql.AppendLine('COMMIT TRANSACTION;')

$tmp = Join-Path $env:TEMP ("migrar_claves_{0}.sql" -f ([guid]::NewGuid().ToString('N')))
[System.IO.File]::WriteAllText($tmp, $sql.ToString(), (New-Object System.Text.UTF8Encoding($true)))
try {
    & sqlcmd -S $Instance -d $Database @auth -C -I -f 65001 -b -i $tmp | Out-Null
} finally {
    Remove-Item $tmp -Force -ErrorAction SilentlyContinue
}

$ok = 0
foreach ($e in $esperado) {
    $h = (Invoke-Sql "SET NOCOUNT ON; SELECT ClaveHash FROM dbo.Usuarios WHERE IdUsuario=$($e.Id);" | Where-Object { $_ -match 'PBKDF2' }).Trim()
    if ($h -and (Test-Pbkdf2Hash $e.Clave $h)) { $ok++ } else { Write-Warning "El hash de $($e.Usuario) no valida la clave original." }
}

Write-Host ("Migrados y verificados: {0} de {1}" -f $ok, $esperado.Count)
Write-Host 'Las cuentas conservan su contraseña actual; ahora se guarda como hash.'
