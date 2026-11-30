<#
.SYNOPSIS
    Sincroniza ramas: Ramses -> dev -> main
.DESCRIPTION
    Flujo: Rama de trabajo (Ramses) -> Integración (dev) -> Producción (main)
    Hace merge con fast-forward cuando es posible, sino crea merge commit.
.NOTES
    Uso: .\sync-branches.ps1 [Ramses|dev|main|all]
    Ejemplos:
      .\sync-branches.ps1 Ramses   # Solo pushea Ramses
      .\sync-branches.ps1 dev      # Ramses -> dev
      .\sync-branches.ps1 main     # dev -> main
      .\sync-branches.ps1 all      # Ramses -> dev -> main (completo)
#>

param(
    [ValidateSet('Ramses','dev','main','all')]
    [string]$Target = 'all',
    
    [switch]$ForcePush,
    
    [switch]$NoPush
)

$repoRoot = "C:\Users\jm076\Desktop\LavaFacil"
Set-Location $repoRoot

function Write-Step { param($msg) Write-Host "=== $msg ===" -ForegroundColor Cyan }
function Write-Ok   { param($msg) Write-Host "[OK] $msg" -ForegroundColor Green }
function Write-Err  { param($msg) Write-Host "[ERR] $msg" -ForegroundColor Red }

function Git-Cmd {
    param($cmd)
    $result = git $cmd 2>&1
    if ($LASTEXITCODE -ne 0) { Write-Err "git $cmd failed: $result"; exit 1 }
    return $result
}

function Sync-Ramses {
    Write-Step "Sincronizando Ramses (rama actual)"
    $current = Git-Cmd "branch --show-current"
    if ($current.Trim() -ne 'Ramses') {
        Write-Err "No estás en Ramses. Ejecuta: git checkout Ramses"
        exit 1
    }
    
    # Commit si hay cambios
    $status = Git-Cmd "status --porcelain"
    if ($status.Trim()) {
        Write-Host "Hay cambios sin commitear:"
        Write-Host $status
        $msg = Read-Host "Mensaje de commit"
        if (-not $msg) { Write-Err "Commit cancelado"; exit 1 }
        Git-Cmd "add -A"
        Git-Cmd "commit -m $msg"
    }
    
    if (-not $NoPush) {
        Git-Cmd "push origin Ramses" + $(if ($ForcePush) { " --force" } else { "" })
    }
    Write-Ok "Ramses listo"
}

function Merge-RamsesToDev {
    Write-Step "Ramses -> dev"
    Git-Cmd "checkout dev"
    Git-Cmd "pull origin dev"
    
    try {
        Git-Cmd "merge Ramses --no-ff -m 'merge: Ramses -> dev'"
    }
    catch {
        Write-Err "Conflictos en merge. Resuélvelos y haz commit."
        exit 1
    }
    
    if (-not $NoPush) { Git-Cmd "push origin dev" }
    Write-Ok "dev actualizada"
}

function Merge-DevToMain {
    Write-Step "dev -> main"
    Git-Cmd "checkout main"
    Git-Cmd "pull origin main"
    
    try {
        Git-Cmd "merge dev --no-ff -m 'release: dev -> main'"
    }
    catch {
        Write-Err "Conflictos en merge. Resuélvelos y haz commit."
        exit 1
    }
    
    if (-not $NoPush) { Git-Cmd "push origin main" }
    Write-Ok "main actualizada (release)"
}

# === MAIN ===
switch ($Target) {
    'Ramses' { Sync-Ramses }
    'dev'    { Sync-Ramses; Merge-RamsesToDev }
    'main'   { Merge-DevToMain }
    'all'    { Sync-Ramses; Merge-RamsesToDev; Merge-DevToMain }
}

# Volver a Ramses al final
Git-Cmd "checkout Ramses"
Write-Host "`n=== FLUJO COMPLETO ===" -ForegroundColor Magenta
Write-Host "Estás en: $(git branch --show-current)" -ForegroundColor Yellow