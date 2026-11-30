#requires -Version 5.1
<#
Medical CMS Platform - Auditoria estatica integral (solo lectura)
Uso:
  1) Guardar este archivo como audit_medical_cms.ps1
  2) Abrir PowerShell.
  3) Ir a la raiz del repositorio:
       Set-Location "H:\Backup\04. Diseno\Diseno Grafico\Bondi Media\04. Sistemas y Apps\GitHub\medical-cms-platform"
  4) Ejecutar:
       powershell -NoProfile -ExecutionPolicy Bypass -File .\audit_medical_cms.ps1
     o, desde la raiz:
       .\audit_medical_cms.ps1

El script NO instala paquetes, NO ejecuta pruebas, NO inicia servicios, NO conecta a PostgreSQL,
NO ejecuta migraciones y NO modifica archivos del repositorio. Los reportes se guardan en TEMP.
Por seguridad, nunca imprime ni copia el contenido de archivos .env, llaves o certificados.
#>

[CmdletBinding()]
param(
    [string]$ProjectRoot = (Get-Location).Path,
    [string]$ReportBase = (Join-Path $env:TEMP 'MedicalCMS-Audit'),
    [switch]$IncludeVendorFolders
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$StartedAt = Get-Date
$Stamp = $StartedAt.ToString('yyyyMMdd_HHmmss')
$ReportDir = Join-Path $ReportBase $Stamp
$script:Findings = [System.Collections.Generic.List[object]]::new()
$script:Stats = [ordered]@{}
$script:TextExtensions = @('.py','.pyi','.js','.jsx','.ts','.tsx','.html','.htm','.css','.scss','.json','.yaml','.yml','.toml','.ini','.cfg','.conf','.md','.txt','.sql','.sh','.ps1','.dockerfile')
$script:SkipDirs = @('.git','.venv','venv','env','node_modules','__pycache__','.pytest_cache','.mypy_cache','.ruff_cache','dist','build','coverage','.next','.nuxt','site-packages','vendor')
if ($IncludeVendorFolders) { $script:SkipDirs = @('.git','.pytest_cache','__pycache__') }

function Add-Finding {
    param(
        [string]$Severity,
        [string]$Category,
        [string]$Path,
        [string]$Finding,
        [string]$Evidence = '',
        [string]$Recommendation = ''
    )
    $script:Findings.Add([pscustomobject]@{
        Severity = $Severity
        Category = $Category
        Path = $Path
        Finding = $Finding
        Evidence = $Evidence
        Recommendation = $Recommendation
    }) | Out-Null
}

function Get-RelativePath {
    param([string]$FullPath)
    try {
        $root = [IO.Path]::GetFullPath($ProjectRoot).TrimEnd('\','/')
        $full = [IO.Path]::GetFullPath($FullPath)
        if ($full.StartsWith($root, [StringComparison]::OrdinalIgnoreCase)) {
            return $full.Substring($root.Length).TrimStart('\','/')
        }
        return $full
    } catch { return $FullPath }
}

function Test-SkippedPath {
    param([string]$Path)
    $parts = $Path -split '[\\/]'
    foreach ($part in $parts) {
        if ($script:SkipDirs -contains $part) { return $true }
    }
    return $false
}

function Get-ProjectFiles {
    param([string]$Root)
    Get-ChildItem -LiteralPath $Root -File -Recurse -Force -ErrorAction SilentlyContinue |
        Where-Object {
            -not (Test-SkippedPath (Get-RelativePath $_.FullName)) -and
            $_.FullName -notlike "$ReportBase*"
        }
}

function Read-TextSafely {
    param([IO.FileInfo]$File)
    # Secret files and binary/large files are deliberately excluded.
    if ($File.Name -match '^(?i)\.env($|\.)' -or
        $File.Extension -match '^\.(pem|key|p12|pfx|crt|cer|der|db|sqlite|sqlite3|zip|7z|rar|pdf|png|jpg|jpeg|gif|ico|woff|woff2|ttf|eot|exe|dll|so|pyc)$' -or
        $File.Length -gt 2MB) { return $null }
    if ($File.Name -match '(?i)(secret|credential|private.?key|id_rsa|id_ed25519)') { return $null }
    try {
        return [IO.File]::ReadAllText($File.FullName)
    } catch { return $null }
}

function Add-PatternFindings {
    param(
        [IO.FileInfo]$File,
        [string]$Content,
        [string]$Pattern,
        [string]$Severity,
        [string]$Category,
        [string]$Finding,
        [string]$Recommendation,
        [int]$MaxMatches = 12
    )
    if ([string]::IsNullOrEmpty($Content)) { return }
    $matches = [regex]::Matches($Content, $Pattern, [Text.RegularExpressions.RegexOptions]::IgnoreCase -bor [Text.RegularExpressions.RegexOptions]::Multiline)
    $count = 0
    foreach ($m in $matches) {
        if ($count -ge $MaxMatches) { break }
        $lineNo = 1
        for ($i=0; $i -lt $m.Index; $i++) { if ($Content[$i] -eq "`n") { $lineNo++ } }
        $lineStart = $Content.LastIndexOf("`n", [Math]::Max(0, $m.Index - 1))
        $lineEnd = $Content.IndexOf("`n", $m.Index)
        if ($lineEnd -lt 0) { $lineEnd = $Content.Length }
        $line = $Content.Substring([Math]::Max(0,$lineStart + 1), [Math]::Max(0,$lineEnd - [Math]::Max(0,$lineStart + 1))).Trim()
        # Avoid printing possible secrets/tokens even if a pattern matched them.
        $line = $line -replace '(?i)(password|passwd|secret|token|api[_-]?key|authorization)\s*[:=]\s*["''][^"'']*["'']','$1=<REDACTADO>'
        $line = $line -replace '(?i)(postgres(?:ql)?://)[^@\s]+@','$1<REDACTADO>@'
        Add-Finding -Severity $Severity -Category $Category -Path "$(Get-RelativePath $File.FullName):$lineNo" -Finding $Finding -Evidence $line -Recommendation $Recommendation
        $count++
    }
}

function Write-Utf8 {
    param([string]$Path, [string]$Text)
    [IO.File]::WriteAllText($Path, $Text, [Text.UTF8Encoding]::new($true))
}

if (-not (Test-Path -LiteralPath $ProjectRoot -PathType Container)) {
    throw "No existe la carpeta del proyecto: $ProjectRoot"
}
$ProjectRoot = (Resolve-Path -LiteralPath $ProjectRoot).Path
New-Item -ItemType Directory -Path $ReportDir -Force | Out-Null

Write-Host "`n=== AUDITORIA ESTATICA INTEGRAL: MEDICAL CMS PLATFORM ===" -ForegroundColor Cyan
Write-Host "Proyecto: $ProjectRoot"
Write-Host "Reportes: $ReportDir"
Write-Host "Modo: solo lectura del proyecto; no se ejecuta codigo del proyecto.`n"

$files = @(Get-ProjectFiles -Root $ProjectRoot)
$script:Stats['Fecha'] = $StartedAt.ToString('yyyy-MM-dd HH:mm:ss')
$script:Stats['RaizProyecto'] = $ProjectRoot
$script:Stats['ArchivosDetectados'] = $files.Count
$script:Stats['ArchivosVacios'] = 0
$script:Stats['ArchivosTextoAnalizados'] = 0
$script:Stats['ArchivosOmitidosPorTamanoOBinario'] = 0

# 1. Inventario, vacios y archivos base
$emptyFiles = @($files | Where-Object { $_.Length -eq 0 })
$script:Stats['ArchivosVacios'] = $emptyFiles.Count
foreach ($f in $emptyFiles) {
    Add-Finding 'MEDIA' 'Estructura' (Get-RelativePath $f.FullName) 'Archivo vacio' '' 'Confirmar si es intencional, placeholder o funcionalidad pendiente.'
}
$expected = @(
    'README.md','CHANGELOG.md','docker-compose.yml','backend/requirements.txt',
    'backend/alembic.ini','backend/app/main.py'
)
foreach ($rel in $expected) {
    if (-not (Test-Path -LiteralPath (Join-Path $ProjectRoot $rel))) {
        Add-Finding 'MEDIA' 'Estructura' $rel 'No se encontro un archivo esperado' '' 'Confirmar si la estructura del repositorio cambio o si falta el archivo.'
    }
}
$importantEmpty = @($emptyFiles | Where-Object {
    $_.FullName -match '[\\/]backend[\\/]app[\\/](routes|services|repositories|models|schemas|api|security|middleware|dependencies)[\\/]' -or
    $_.Extension -match '^\.(py|js|jsx|ts|tsx|html|css)$'
})
foreach ($f in $importantEmpty) {
    Add-Finding 'ALTA' 'Estructura funcional' (Get-RelativePath $f.FullName) 'Archivo de codigo vacio' '' 'Verificar si esta conectado a la aplicacion y si la funcionalidad esta implementada en otro modulo.'
}

# 2. Inventario de rutas/archivos por extension
$extensionSummary = $files | Group-Object { if ($_.Extension) { $_.Extension.ToLowerInvariant() } else { '[sin extension]' } } |
    Sort-Object Count -Descending | ForEach-Object { [pscustomobject]@{ Extension=$_.Name; Cantidad=$_.Count } }
$extensionSummary | Export-Csv -LiteralPath (Join-Path $ReportDir 'inventario_extensiones.csv') -NoTypeInformation -Encoding UTF8
$inventory = foreach ($f in $files) {
    [pscustomobject]@{
        Ruta = Get-RelativePath $f.FullName
        Extension = $f.Extension.ToLowerInvariant()
        Bytes = $f.Length
        Vacio = ($f.Length -eq 0)
        Modificado = $f.LastWriteTime.ToString('yyyy-MM-dd HH:mm:ss')
    }
}
$inventory | Export-Csv -LiteralPath (Join-Path $ReportDir 'inventario_archivos.csv') -NoTypeInformation -Encoding UTF8

# 3. Git: solo consulta de estado/diff si git esta disponible
$gitCmd = Get-Command git -ErrorAction SilentlyContinue
if ($gitCmd -and (Test-Path (Join-Path $ProjectRoot '.git'))) {
    try {
        $gitStatus = & git -C $ProjectRoot status --short --branch 2>&1 | Out-String
        Write-Utf8 (Join-Path $ReportDir 'git_status.txt') $gitStatus
        $gitDiffStat = & git -C $ProjectRoot diff --stat 2>&1 | Out-String
        Write-Utf8 (Join-Path $ReportDir 'git_diff_stat.txt') $gitDiffStat
        $gitTracked = & git -C $ProjectRoot ls-files 2>&1
        Write-Utf8 (Join-Path $ReportDir 'git_archivos_tracked.txt') ($gitTracked -join "`r`n")
    } catch {
        Add-Finding 'BAJA' 'Git' '.git' 'No se pudo obtener el estado de Git' $_.Exception.Message 'Revisar manualmente el estado del repositorio.'
    }
} else {
    Add-Finding 'BAJA' 'Git' '.git' 'Git no esta disponible o no se detecto la carpeta .git' '' 'El resto de la auditoria estatica puede continuar.'
}

# 4. Analizar archivos de texto de forma estatica
$textFiles = @()
foreach ($f in $files) {
    if ($script:TextExtensions -contains $f.Extension.ToLowerInvariant() -or $f.Name -match '^(?i)(Dockerfile|Makefile|Procfile|\.gitignore|\.dockerignore|\.env\.example)$') {
        if ($f.Length -gt 2MB) {
            $script:Stats['ArchivosOmitidosPorTamanoOBinario']++
            continue
        }
        $textFiles += $f
    }
}
$contents = @{}
foreach ($f in $textFiles) {
    $content = Read-TextSafely $f
    if ($null -eq $content) {
        $script:Stats['ArchivosOmitidosPorTamanoOBinario']++
        continue
    }
    $script:Stats['ArchivosTextoAnalizados']++
    $contents[$f.FullName] = $content
}

# 5. Seguridad: patrones de alto valor, no prueba de vulnerabilidad
foreach ($f in $textFiles) {
    if (-not $contents.ContainsKey($f.FullName)) { continue }
    $c = $contents[$f.FullName]
    $rel = Get-RelativePath $f.FullName
    $isBackendPy = ($rel -match '^backend[\\/].*\.py$')
    $isConfig = ($rel -match '(?i)(docker-compose|requirements|\.ya?ml$|\.toml$|\.ini$|settings|config|main\.py|\.env\.example)')
    if ($isBackendPy) {
        Add-PatternFindings $f $c '(?m)^\s*(?:async\s+)?def\s+\w*(?:login|auth|token|register|password|permission|role|user)\w*\s*\(' 'INFO' 'Seguridad/Auth' 'Funcion con nombre relacionado con autenticacion o permisos detectada' 'Inspeccionar su implementacion y confirmar que valide identidad, permisos, expiracion y errores.'
        Add-PatternFindings $f $c '(?i)\b(?:OAuth2PasswordBearer|HTTPBearer|OAuth2PasswordRequestForm|JWT|jwt\.encode|jwt\.decode|passlib|bcrypt|argon2|Auth0|current_user|require_permission|check_permission|verify_password|get_current_user)\b' 'INFO' 'Seguridad/Auth' 'Indicador de mecanismo de autenticacion/autorizacion encontrado' 'Confirmar que el mecanismo se aplica a todas las rutas protegidas y que la configuracion es segura.'
        Add-PatternFindings $f $c '(?i)Depends\s*\(\s*get_db\s*\)' 'INFO' 'Seguridad/Rutas' 'Ruta o funcion que inyecta sesion de base de datos; esto no autentica por si solo' 'Revisar la firma completa del endpoint y confirmar controles de identidad y autorizacion donde corresponda.'
        Add-PatternFindings $f $c '(?i)\b(?:allow_origins\s*=\s*\[\s*["'']\*|allow_credentials\s*=\s*True|allow_methods\s*=\s*\[\s*["'']\*|allow_headers\s*=\s*\[\s*["'']\*)' 'MEDIA' 'Seguridad/CORS' 'Configuracion CORS amplia detectada' 'Restringir origenes, metodos y cabeceras a lo estrictamente necesario; validar interaccion con credenciales.'
        Add-PatternFindings $f $c '(?i)\b(?:subprocess\.(?:run|Popen|call)|os\.system|eval\s*\(|exec\s*\(|pickle\.loads|yaml\.load\s*\()' 'ALTA' 'Seguridad/Ejecucion' 'Uso de API sensible que requiere revision manual' 'Comprobar que no se ejecute entrada no confiable; preferir alternativas seguras y validacion explicita.'
        Add-PatternFindings $f $c '(?i)\b(?:debug\s*=\s*True|reload\s*=\s*True|verify\s*=\s*False|ssl\s*=\s*False)\b' 'MEDIA' 'Seguridad/Configuracion' 'Indicador de configuracion potencialmente insegura' 'Determinar si aplica solo a desarrollo y evitarla en produccion.'
        Add-PatternFindings $f $c '(?i)\b(?:except\s*:\s*$|except\s+Exception\s*:\s*$)' 'BAJA' 'Calidad/Errores' 'Captura de excepciones demasiado amplia detectada' 'Confirmar que se registren errores sin exponer informacion sensible y que no se oculten fallos.'
    }
    if ($rel -match '(?i)(docker-compose|Dockerfile|\.ya?ml$|\.toml$|\.ini$|requirements|settings|config|\.env\.example)') {
        Add-PatternFindings $f $c '(?i)(?:password|passwd|secret|api[_-]?key|access[_-]?token)\s*[:=]\s*["''][^"'']{3,}["'']' 'ALTA' 'Seguridad/Secretos' 'Posible secreto literal en configuracion o documentacion (evidencia redactada)' 'Verificar localmente sin copiar el valor; usar variables de entorno o un gestor de secretos y rotar credenciales si eran reales.'
        Add-PatternFindings $f $c '(?i)0\.0\.0\.0:|ports:\s*$|privileged:\s*true|network_mode:\s*host|read_only:\s*false' 'MEDIA' 'Seguridad/Contenedores' 'Configuracion de contenedor/red que requiere revision' 'Verificar exposicion de puertos, privilegios y necesidad de cada opcion.'
    }
    if ($rel -match '(?i)(^|[\\/])(frontend|templates|static|web|public)([\\/]|$)' -or $f.Extension -match '^\.(html|js|jsx|ts|tsx)$') {
        Add-PatternFindings $f $c '(?i)\b(?:innerHTML\s*=|document\.write\s*\(|dangerouslySetInnerHTML)\b' 'MEDIA' 'Seguridad/Frontend' 'Uso de insercion HTML dinamica detectado' 'Verificar escape/sanitizacion de contenido y evitar insertar texto de usuarios como HTML.'
        Add-PatternFindings $f $c '(?i)\b(?:localStorage|sessionStorage)\.(?:setItem|getItem)\s*\(' 'INFO' 'Seguridad/Frontend' 'Uso de almacenamiento del navegador detectado' 'No guardar contrasenas, secretos ni tokens sensibles en almacenamiento accesible desde JavaScript sin evaluar el riesgo.'
        Add-PatternFindings $f $c '(?i)https?://(?:localhost|127\.0\.0\.1|0\.0\.0\.0)(?::\d+)?' 'INFO' 'Frontend/API' 'URL local fija detectada' 'Confirmar si debe configurarse por entorno para despliegues.'
    }
}

# 6. FastAPI routers y rutas: inventario estatico de decoradores/registraciones
$routeRows = [System.Collections.Generic.List[object]]::new()
$routerIncludeRows = [System.Collections.Generic.List[object]]::new()
foreach ($f in $textFiles | Where-Object { $_.Extension -eq '.py' -and (Get-RelativePath $_.FullName) -match '^backend[\\/].*' }) {
    if (-not $contents.ContainsKey($f.FullName)) { continue }
    $c = $contents[$f.FullName]
    $rel = Get-RelativePath $f.FullName
    $lineNo = 0
    foreach ($line in ($c -split "`r?`n")) {
        $lineNo++
        if ($line -match '^\s*@(?:router|app)\.(get|post|put|patch|delete|options|head)\s*\((.*)$') {
            $method = $Matches[1].ToUpperInvariant()
            $route = ''
            if ($Matches[2] -match '["'']([^"'']+)["'']') { $route = $Matches[1] }
            $routeRows.Add([pscustomobject]@{ Archivo=$rel; Linea=$lineNo; Metodo=$method; Ruta=$route; Decorador=$line.Trim() }) | Out-Null
        }
        if ($line -match '\binclude_router\s*\(') {
            $routerIncludeRows.Add([pscustomobject]@{ Archivo=$rel; Linea=$lineNo; Registro=$line.Trim() }) | Out-Null
        }
    }
}
$routeRows | Export-Csv -LiteralPath (Join-Path $ReportDir 'inventario_rutas_fastapi.csv') -NoTypeInformation -Encoding UTF8
$routerIncludeRows | Export-Csv -LiteralPath (Join-Path $ReportDir 'registro_routers.csv') -NoTypeInformation -Encoding UTF8
$script:Stats['DecoradoresRutaDetectados'] = $routeRows.Count
$script:Stats['RegistrosIncludeRouterDetectados'] = $routerIncludeRows.Count
foreach ($r in $routeRows) {
    # A conservative hint only; a dependency may be applied at router/app level.
    $fileText = $contents[(Join-Path $ProjectRoot $r.Archivo)]
    if ($fileText -and $fileText -notmatch '(?i)(Depends\s*\(\s*(?:get_current_user|current_user|require_permission|verify_token|auth)|dependencies\s*=|Security\s*\()') {
        Add-Finding 'MEDIA' 'Seguridad/Rutas' "$($r.Archivo):$($r.Linea)" "Ruta $($r.Metodo) $($r.Ruta) sin indicador local obvio de autenticacion" 'La revision por archivo no descarta controles globales, dependencias en el router ni autorizacion en servicios.' 'Verificar manualmente la proteccion efectiva de esta ruta y los permisos por rol/recurso.'
    }
}

# 7. Alembic: parsear revision y down_revision sin ejecutar Alembic
$migrationFiles = @($files | Where-Object { (Get-RelativePath $_.FullName) -match '(?i)^backend[\\/]alembic[\\/]versions[\\/].*\.py$' })
$migrations = [System.Collections.Generic.List[object]]::new()
foreach ($f in $migrationFiles) {
    $c = if ($contents.ContainsKey($f.FullName)) { $contents[$f.FullName] } else { $null }
    if (-not $c) { continue }
    $revMatch = [regex]::Match($c, '(?m)^\s*revision\s*(?::[^=]+)?=\s*["'']([^"'']+)["'']')
    $downMatch = [regex]::Match($c, '(?m)^\s*down_revision\s*(?::[^=]+)?=\s*(None|["''][^"'']+["'']|\([^\r\n]*\))')
    $rev = if ($revMatch.Success) { $revMatch.Groups[1].Value } else { '' }
    $downRaw = if ($downMatch.Success) { $downMatch.Groups[1].Value.Trim() } else { '' }
    $downs = @()
    if ($downRaw -and $downRaw -ne 'None') {
        $downs = @([regex]::Matches($downRaw, '["'']([^"'']+)["'']') | ForEach-Object { $_.Groups[1].Value })
    }
    $migrations.Add([pscustomobject]@{ Archivo=(Get-RelativePath $f.FullName); Revision=$rev; DownRevisionRaw=$downRaw; DownRevisions=($downs -join ';') }) | Out-Null
    if (-not $rev) { Add-Finding 'MEDIA' 'Alembic' (Get-RelativePath $f.FullName) 'No se pudo extraer revision con el patron estatico' '' 'Revisar manualmente el formato de la migracion.' }
    if (-not $downMatch.Success) { Add-Finding 'BAJA' 'Alembic' (Get-RelativePath $f.FullName) 'No se pudo extraer down_revision con el patron estatico' '' 'Revisar manualmente si usa un formato alternativo o si falta la declaracion.' }
}
$migrations | Export-Csv -LiteralPath (Join-Path $ReportDir 'alembic_migraciones.csv') -NoTypeInformation -Encoding UTF8
$revisionGroups = @($migrations | Where-Object Revision | Group-Object Revision | Where-Object Count -gt 1)
foreach ($g in $revisionGroups) { Add-Finding 'ALTA' 'Alembic' ($g.Group.Archivo -join '; ') 'Revision duplicada' $g.Name 'Cada revision debe ser unica.' }
$known = @($migrations | Where-Object Revision | ForEach-Object Revision)
$parents = @($migrations | ForEach-Object { $_.DownRevisions -split ';' } | Where-Object { $_ })
foreach ($p in $parents) {
    if ($p -notin $known) { Add-Finding 'ALTA' 'Alembic' 'backend/alembic/versions' 'down_revision apunta a una revision no encontrada en los archivos examinados' $p 'Confirmar si la migracion padre existe en otra ubicacion o si la referencia esta rota.' }
}
$heads = @($migrations | Where-Object Revision | Where-Object { $_.Revision -notin $parents })
$roots = @($migrations | Where-Object { -not $_.DownRevisions })
$script:Stats['MigracionesDetectadas'] = $migrations.Count
$script:Stats['RevisionesDuplicadas'] = $revisionGroups.Count
$script:Stats['RaicesAlembic'] = $roots.Count
$script:Stats['HeadsAlembic'] = $heads.Count
if ($migrations.Count -gt 0 -and $roots.Count -ne 1) {
    Add-Finding 'MEDIA' 'Alembic' 'backend/alembic/versions' "Se detectaron $($roots.Count) raices de migracion" ($roots.Revision -join ', ') 'Confirmar si se espera una unica cadena o un grafo de ramas intencional.'
}
if ($migrations.Count -gt 0 -and $heads.Count -ne 1) {
    Add-Finding 'MEDIA' 'Alembic' 'backend/alembic/versions' "Se detectaron $($heads.Count) heads de migracion" ($heads.Revision -join ', ') 'Confirmar si hay ramas intencionales; no ejecutar upgrade como parte de esta auditoria.'
}

# 8. Requirements e imports de dependencias
$reqFiles = @($files | Where-Object { $_.Name -match '^(?i)(requirements.*\.txt|pyproject\.toml|Pipfile|poetry\.lock|uv\.lock)$' })
$reqRows = [System.Collections.Generic.List[object]]::new()
foreach ($f in $reqFiles) {
    $c = if ($contents.ContainsKey($f.FullName)) { $contents[$f.FullName] } else { $null }
    if (-not $c) { continue }
    foreach ($line in ($c -split "`r?`n")) {
        $trim = $line.Trim()
        if (-not $trim -or $trim.StartsWith('#') -or $trim.StartsWith('[')) { continue }
        if ($f.Name -match '^requirements.*\.txt$' -and $trim -match '^([A-Za-z0-9_.-]+)(?:\[[^\]]+\])?(.*)$') {
            $pkg = $Matches[1]
            $tail = $Matches[2].Trim()
            $reqRows.Add([pscustomobject]@{Archivo=(Get-RelativePath $f.FullName); Paquete=$pkg; Restriccion=$tail; Linea=$trim}) | Out-Null
            if ($pkg -match '(?i)^httpx2$') {
                Add-Finding 'MEDIA' 'Dependencias' (Get-RelativePath $f.FullName) 'Nombre de dependencia sospechoso: httpx2' $trim 'Verificar si es un paquete intencional o un error tipografico; comparar con imports y lockfile antes de cambiarlo.'
            }
            if ($pkg -notmatch '[<>=!~]' -and $pkg -notmatch '^(git\+|https?://|-)') {
                Add-Finding 'BAJA' 'Dependencias' (Get-RelativePath $f.FullName) 'Dependencia sin version fijada' $pkg 'Evaluar fijar versiones o usar lockfile reproducible segun la politica del proyecto.'
            }
        }
    }
}
$reqRows | Export-Csv -LiteralPath (Join-Path $ReportDir 'dependencias_declaradas.csv') -NoTypeInformation -Encoding UTF8
$script:Stats['ArchivosDependencias'] = $reqFiles.Count
$script:Stats['DependenciasRequirementsDetectadas'] = $reqRows.Count

# 9. Configuracion de DB y secretos: solo nombres/indicadores, jamas valores de .env
$envFiles = @($files | Where-Object { $_.Name -match '^(?i)\.env($|\.)' })
foreach ($f in $envFiles) {
    Add-Finding 'INFO' 'Configuracion/Secretos' (Get-RelativePath $f.FullName) 'Archivo de entorno detectado; contenido deliberadamente excluido' '' 'Confirmar que este ignorado por Git y que exista un .env.example sin credenciales reales.'
}
$gitignoreFiles = @($files | Where-Object { $_.Name -eq '.gitignore' -or $_.Name -eq '.dockerignore' })
foreach ($f in $gitignoreFiles) {
    $c = if ($contents.ContainsKey($f.FullName)) { $contents[$f.FullName] } else { $null }
    if ($c) {
        if ($c -notmatch '(?m)^\s*\.env(?:\.\*)?\s*$' -and $c -notmatch '(?m)^\s*\.env\*\s*$') {
            Add-Finding 'MEDIA' 'Configuracion/Secretos' (Get-RelativePath $f.FullName) 'No se detecto una regla simple que ignore archivos .env' '' 'Revisar si el ignore adecuado existe en otro nivel y verificar con git check-ignore sin mostrar el contenido de secretos.'
        }
    }
}
foreach ($f in $textFiles | Where-Object { (Get-RelativePath $_.FullName) -match '(?i)(settings|config|database|db|docker-compose|alembic\.ini|\.env\.example)' }) {
    if (-not $contents.ContainsKey($f.FullName)) { continue }
    $c = $contents[$f.FullName]
    Add-PatternFindings $f $c '(?i)\b(?:postgres|medical_cms|DATABASE_URL|SQLALCHEMY_DATABASE_URI|create_engine|asyncpg|psycopg2)\b' 'INFO' 'Base de datos' 'Referencia a configuracion o cliente de base de datos detectada' 'Confirmar que las herramientas de auditoria/pruebas nunca apunten accidentalmente a la base real; no ejecutar conexiones en esta revision.'
}

# 10. Calidad y marcadores pendientes
foreach ($f in $textFiles) {
    if (-not $contents.ContainsKey($f.FullName)) { continue }
    $c = $contents[$f.FullName]
    $rel = Get-RelativePath $f.FullName
    if ($rel -match '(^|[\\/])(docs|documentation|frontend|backend)([\\/]|$)') {
        Add-PatternFindings $f $c '(?i)\b(?:TODO|FIXME|XXX|HACK|NotImplementedError)\b' 'BAJA' 'Pendientes/Calidad' 'Marcador de trabajo pendiente detectado' 'Evaluar vigencia, prioridad e impacto; los comentarios historicos no implican necesariamente trabajo pendiente.'
    }
    if ($f.Extension -eq '.py') {
        Add-PatternFindings $f $c '(?m)^\s*pass\s*(?:#.*)?$' 'INFO' 'Python/Implementacion' 'Sentencia pass detectada' 'Distinguir clases de excepcion intencionalmente vacias de funciones aun sin implementar.'
    }
}

# 11. Frontend: formularios, llamadas API y senales de archivos vacios
$frontendFiles = @($files | Where-Object { (Get-RelativePath $_.FullName) -match '(?i)(^|[\\/])(frontend|templates|static|public|web)([\\/]|$)' })
$script:Stats['ArchivosFrontendDetectados'] = $frontendFiles.Count
$frontendSignals = [System.Collections.Generic.List[object]]::new()
foreach ($f in $frontendFiles) {
    if (-not $contents.ContainsKey($f.FullName)) { continue }
    $c = $contents[$f.FullName]
    foreach ($signal in @(
        @{Name='fetch'; Pattern='(?i)\bfetch\s*\('},
        @{Name='axios'; Pattern='(?i)\baxios(?:\.|\s*\()'},
        @{Name='XMLHttpRequest'; Pattern='(?i)\bXMLHttpRequest\b'},
        @{Name='formulario'; Pattern='(?i)<form\b'},
        @{Name='validacion'; Pattern='(?i)\brequired\b|\bpattern\s*='},
        @{Name='eventos'; Pattern='(?i)\baddEventListener\s*\('}
    )) {
        $count = [regex]::Matches($c, $signal.Pattern).Count
        if ($count -gt 0) { $frontendSignals.Add([pscustomobject]@{Archivo=(Get-RelativePath $f.FullName); Signal=$signal.Name; Coincidencias=$count}) | Out-Null }
    }
}
$frontendSignals | Export-Csv -LiteralPath (Join-Path $ReportDir 'signals_frontend.csv') -NoTypeInformation -Encoding UTF8

# 12. Resumen de hallazgos y archivos de salida
$severityOrder = @{ 'ALTA'=1; 'MEDIA'=2; 'BAJA'=3; 'INFO'=4 }
$sortedFindings = @($script:Findings | Sort-Object @{Expression={ $severityOrder[$_.Severity] }}, Category, Path)
$sortedFindings | Export-Csv -LiteralPath (Join-Path $ReportDir 'hallazgos.csv') -NoTypeInformation -Encoding UTF8

$counts = [ordered]@{
    ALTA = @($sortedFindings | Where-Object Severity -eq 'ALTA').Count
    MEDIA = @($sortedFindings | Where-Object Severity -eq 'MEDIA').Count
    BAJA = @($sortedFindings | Where-Object Severity -eq 'BAJA').Count
    INFO = @($sortedFindings | Where-Object Severity -eq 'INFO').Count
}
$summaryLines = [System.Collections.Generic.List[string]]::new()
$summaryLines.Add('# Informe de auditoria estatica  Medical CMS Platform')
$summaryLines.Add('')
$summaryLines.Add("- Fecha: $($StartedAt.ToString('yyyy-MM-dd HH:mm:ss'))")
$summaryLines.Add("- Raiz: ``$ProjectRoot``")
$summaryLines.Add('- Alcance: lectura estatica; no se ejecutaron pruebas, aplicaciones, migraciones ni conexiones a bases de datos.')
$summaryLines.Add('- Secretos: los archivos `.env`, llaves y certificados no se leyeron ni se copiaron al informe.')
$summaryLines.Add('')
$summaryLines.Add('## Resumen')
foreach ($k in $script:Stats.Keys) { $summaryLines.Add("- ${k}: $($script:Stats[$k])") }
foreach ($k in $counts.Keys) { $summaryLines.Add("- Hallazgos $k`: $($counts[$k])") }
$summaryLines.Add('')
$summaryLines.Add('## Hallazgos prioritarios')
$top = @($sortedFindings | Where-Object Severity -in @('ALTA','MEDIA') | Select-Object -First 100)
if ($top.Count -eq 0) {
    $summaryLines.Add('No se registraron hallazgos de prioridad ALTA o MEDIA mediante los patrones estaticos ejecutados. Esto no certifica ausencia de vulnerabilidades.')
} else {
    foreach ($h in $top) {
        $summaryLines.Add("### [$($h.Severity)] $($h.Category)  $($h.Finding)")
        $summaryLines.Add("- Archivo: ``$($h.Path)``")
        if ($h.Evidence) { $summaryLines.Add("- Evidencia (puede estar redactada): ``$($h.Evidence.Replace('`',''))``") }
        if ($h.Recommendation) { $summaryLines.Add("- Recomendacion: $($h.Recommendation)") }
        $summaryLines.Add('')
    }
}
$summaryLines.Add('## Archivos generados')
$summaryLines.Add('- `inventario_archivos.csv`: inventario completo.')
$summaryLines.Add('- `inventario_extensiones.csv`: recuento por extension.')
$summaryLines.Add('- `inventario_rutas_fastapi.csv`: decoradores de rutas detectados.')
$summaryLines.Add('- `registro_routers.csv`: llamadas `include_router` detectadas.')
$summaryLines.Add('- `alembic_migraciones.csv`: revision/down_revision parseadas sin ejecutar Alembic.')
$summaryLines.Add('- `dependencias_declaradas.csv`: dependencias declaradas en requirements.')
$summaryLines.Add('- `signals_frontend.csv`: senales de formularios y llamadas a API.')
$summaryLines.Add('- `hallazgos.csv`: hallazgos estaticos completos.')
$summaryLines.Add('- `git_status.txt`, `git_diff_stat.txt`, `git_archivos_tracked.txt`: solo si Git estuvo disponible.')
$summaryLines.Add('')
$summaryLines.Add('## Limites')
$summaryLines.Add('Los patrones pueden producir falsos positivos y falsos negativos. Una ruta sin dependencia local puede heredar controles desde la aplicacion/router o delegarlos a un servicio. No se validaron permisos en ejecucion, integridad real de la base, compatibilidad de migraciones, versiones vulnerables en fuentes externas ni comportamiento funcional.')
Write-Utf8 (Join-Path $ReportDir 'INFORME.md') ($summaryLines -join "`r`n")

# JSON summary for easy machine processing
$summaryObject = [ordered]@{
    generated_at = $StartedAt.ToString('o')
    project_root = $ProjectRoot
    report_directory = $ReportDir
    stats = $script:Stats
    severity_counts = $counts
    findings_total = $sortedFindings.Count
    scope = 'Static read-only analysis. No tests, app execution, DB connections, or migrations.'
}
Write-Utf8 (Join-Path $ReportDir 'resumen.json') ($summaryObject | ConvertTo-Json -Depth 6)

Write-Host "=== RESUMEN ===" -ForegroundColor Cyan
Write-Host ("Archivos detectados: {0}" -f $files.Count)
Write-Host ("Archivos vacios: {0}" -f $emptyFiles.Count)
Write-Host ("Rutas FastAPI detectadas por decorador: {0}" -f $routeRows.Count)
Write-Host ("Migraciones detectadas: {0} | raices: {1} | heads: {2} | revisiones duplicadas: {3}" -f $migrations.Count,$roots.Count,$heads.Count,$revisionGroups.Count)
Write-Host ("Hallazgos: ALTA={0} MEDIA={1} BAJA={2} INFO={3}" -f $counts.ALTA,$counts.MEDIA,$counts.BAJA,$counts.INFO)
Write-Host "`nReportes guardados fuera del repositorio en:"
Write-Host $ReportDir -ForegroundColor Green
Write-Host "`nAbrir primero INFORME.md y luego hallazgos.csv."
