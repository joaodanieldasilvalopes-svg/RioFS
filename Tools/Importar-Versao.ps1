param(
    [ValidateSet('HTML','Unreal','Legacy','Consoles/PS-Vita','Consoles/Outras')]
    [string]$Edicao = 'HTML',
    [string]$Versao,
    [string]$Arquivo
)
$ErrorActionPreference = 'Stop'
if (-not (Get-Command git -ErrorAction SilentlyContinue)) { throw 'Instale Git for Windows: https://git-scm.com/download/win' }
if (-not (Get-Command tar.exe -ErrorAction SilentlyContinue)) { throw 'O tar.exe do Windows e necessario. Atualize o Windows ou extraia o pacote manualmente.' }
if (-not $Versao) {
    $Versao = switch ($Edicao) { 'HTML' {'4.2.7.2.1'} 'Unreal' {'0.3-Alpha'} default {Read-Host 'Versao exata do pacote'} }
}
if ($Versao -notmatch '^[a-zA-Z0-9][a-zA-Z0-9._-]*$') { throw 'Nome de versao invalido.' }
if (-not $Arquivo) {
    Add-Type -AssemblyName System.Windows.Forms
    $dialog = New-Object System.Windows.Forms.OpenFileDialog
    $dialog.Title = 'Selecione o pacote completo da edicao RioFS'
    $dialog.Filter = 'Pacotes (*.tar.xz;*.zip;*.jar;*.vpk)|*.tar.xz;*.zip;*.jar;*.vpk|Todos os arquivos (*.*)|*.*'
    if ($dialog.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { return }
    $Arquivo = $dialog.FileName
}
$Arquivo = (Resolve-Path -LiteralPath $Arquivo).Path
Write-Host "Destino: RioFS/$Edicao/$Versao" -ForegroundColor Cyan
Write-Host 'O repositorio pode ser publico. Revise as licencas dos modelos, texturas, sons e marcas antes de publicar.'
if ((Read-Host 'Confirma a publicacao dos arquivos selecionados? Digite SIM') -ne 'SIM') { return }
$work = Join-Path ([System.IO.Path]::GetTempPath()) ('RioFS-import-' + [Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $work | Out-Null
function Run-Git {
    & git @args
    if ($LASTEXITCODE -ne 0) { throw "Falha do Git ($LASTEXITCODE)." }
}
try {
    $clone = Join-Path $work 'repo'
    Run-Git clone --depth 1 --branch main 'https://github.com/joaodanieldasilvalopes-svg/RioFS.git' $clone
    $relative = "RioFS/$Edicao/$Versao"
    $dest = Join-Path $clone $relative
    if (Test-Path -LiteralPath $dest) { throw 'A versao ja existe. Nenhum arquivo foi sobrescrito.' }
    New-Item -ItemType Directory -Path $dest | Out-Null
    if ($Arquivo -match '\.(jar|vpk)$') {
        Copy-Item -LiteralPath $Arquivo -Destination $dest
    } else {
        $extract = Join-Path $work 'extraido'
        New-Item -ItemType Directory -Path $extract | Out-Null
        & tar.exe -xf $Arquivo -C $extract
        if ($LASTEXITCODE -ne 0) { throw 'Falha ao extrair. Selecione o pacote completo, nao uma parte.' }
        $items = @(Get-ChildItem -LiteralPath $extract -Force)
        if ($items.Count -eq 1 -and $items[0].PSIsContainer) {
            $items = @(Get-ChildItem -LiteralPath $items[0].FullName -Force)
        }
        foreach ($item in $items) {
            if ($item.Name -eq '.git') { throw 'O pacote contem um repositorio Git interno.' }
            Copy-Item -LiteralPath $item.FullName -Destination $dest -Recurse -Force
        }
    }
    if ($Edicao -eq 'HTML' -and -not (Get-ChildItem -LiteralPath $dest -Filter '*.html' -Recurse -File)) {
        throw 'Nenhum HTML encontrado. Verifique se selecionou o pacote correto.'
    }
    if ($Edicao -eq 'Unreal' -and -not (Get-ChildItem -LiteralPath $dest -Filter '*.uproject' -Recurse -File)) {
        throw 'Nenhum projeto Unreal encontrado. Verifique o pacote.'
    }
    $large = @(Get-ChildItem -LiteralPath $dest -Recurse -File -Force | Where-Object {$_.Length -ge 100MB})
    if ($large.Count -gt 0) {
        $large | Select-Object FullName,Length | Format-Table
        throw 'Arquivos de 100 MiB ou mais exigem Git LFS ou GitHub Releases. Nada foi enviado.'
    }
    Run-Git -C $clone add -- $relative
    Run-Git -C $clone commit -m "Importa RioFS $Edicao $Versao"
    Run-Git -C $clone push origin main
    Write-Host "Versao enviada: https://github.com/joaodanieldasilvalopes-svg/RioFS/tree/main/$relative" -ForegroundColor Green
} catch {
    Write-Host "Importacao interrompida: $_" -ForegroundColor Red
    Write-Host "Arquivos de trabalho preservados em: $work"
    throw
}
