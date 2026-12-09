<#
.SYNOPSIS
    Exports a clean Markdown audit snapshot of the Godot 4 Space Fleet RTT project
    into docs/PROJECT_AUDIT_SNAPSHOT.md using dynamic script-relative path resolution.
.DESCRIPTION
    Resolves $ProjectRoot dynamically via Split-Path -Parent $PSScriptRoot (never hardcoded).
    Bundles project.godot, docs/*.md (excluding PROJECT_AUDIT_SNAPSHOT.md),
    data/**/*.tres, all **/*.gd, and scenes/**/*.tscn while strictly skipping
    .godot/, .git/, and *.import files.
#>

$ErrorActionPreference = "Stop"

$ProjectRoot = Split-Path -Parent $PSScriptRoot
$OutputPath = Join-Path $ProjectRoot "docs\PROJECT_AUDIT_SNAPSHOT.md"

function Get-RelativePath([string]$FullPath) {
    $rel = $FullPath.Substring($ProjectRoot.Length).TrimStart('\', '/')
    return $rel -replace '\\', '/'
}

function Get-CodeFenceLang([string]$Path) {
    switch ([System.IO.Path]::GetExtension($Path).ToLowerInvariant()) {
        ".gd" { return "gdscript" }
        ".tscn" { return "ini" }
        ".tres" { return "ini" }
        ".godot" { return "ini" }
        ".cfg" { return "ini" }
        ".md" { return "markdown" }
        default { return "text" }
    }
}

function Test-NotExcluded([System.IO.FileInfo]$File) {
    return (
        $File.FullName -notmatch '[\\/]\.godot([\\/]|$)' -and
        $File.FullName -notmatch '[\\/]\.git([\\/]|$)' -and
        $File.Extension -ne ".import"
    )
}

$files = New-Object System.Collections.Generic.List[string]
$seen = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)

function Add-UniqueFile([string]$FullPath) {
    if ((Test-Path -LiteralPath $FullPath) -and $seen.Add($FullPath)) {
        $files.Add($FullPath)
    }
}

$projectGodot = Join-Path $ProjectRoot "project.godot"
Add-UniqueFile $projectGodot

$docsDir = Join-Path $ProjectRoot "docs"
if (Test-Path -LiteralPath $docsDir) {
    Get-ChildItem -LiteralPath $docsDir -Filter "*.md" -File |
        Where-Object { $_.Name -ne "PROJECT_AUDIT_SNAPSHOT.md" -and (Test-NotExcluded $_) } |
        Sort-Object Name |
        ForEach-Object { Add-UniqueFile $_.FullName }
}

$dataDir = Join-Path $ProjectRoot "data"
if (Test-Path -LiteralPath $dataDir) {
    Get-ChildItem -LiteralPath $dataDir -Recurse -File -Filter "*.tres" |
        Where-Object { Test-NotExcluded $_ } |
        Sort-Object FullName |
        ForEach-Object { Add-UniqueFile $_.FullName }
}

$assetsDir = Join-Path $ProjectRoot "assets"
if (Test-Path -LiteralPath $assetsDir) {
    Get-ChildItem -LiteralPath $assetsDir -Recurse -File -Filter "*.tres" |
        Where-Object { Test-NotExcluded $_ } |
        Sort-Object FullName |
        ForEach-Object { Add-UniqueFile $_.FullName }
}

Get-ChildItem -LiteralPath $ProjectRoot -Recurse -File -Filter "*.gd" |
    Where-Object { Test-NotExcluded $_ } |
    Sort-Object FullName |
    ForEach-Object { Add-UniqueFile $_.FullName }

$scenesDir = Join-Path $ProjectRoot "scenes"
if (Test-Path -LiteralPath $scenesDir) {
    Get-ChildItem -LiteralPath $scenesDir -Recurse -File -Filter "*.tscn" |
        Where-Object { Test-NotExcluded $_ } |
        Sort-Object FullName |
        ForEach-Object { Add-UniqueFile $_.FullName }
}

$addonsDir = Join-Path $ProjectRoot "addons"
if (Test-Path -LiteralPath $addonsDir) {
    Get-ChildItem -LiteralPath $addonsDir -Recurse -File |
        Where-Object { ($_.Extension -in @(".gd", ".cfg", ".tscn")) -and (Test-NotExcluded $_) } |
        Sort-Object FullName |
        ForEach-Object { Add-UniqueFile $_.FullName }
}

$sb = New-Object System.Text.StringBuilder
$timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss zzz"
[void]$sb.AppendLine("# Project Audit Snapshot - Space Fleet RTT (Godot 4)")
[void]$sb.AppendLine("")
[void]$sb.AppendLine("- Generated: $timestamp")
[void]$sb.AppendLine("- Project Root: $ProjectRoot")
[void]$sb.AppendLine("- Total Files Bundled: $($files.Count)")
[void]$sb.AppendLine("")
[void]$sb.AppendLine("## Table of Contents")
foreach ($file in $files) {
    $rel = Get-RelativePath $file
    [void]$sb.AppendLine("- ``$rel``")
}
[void]$sb.AppendLine("")

foreach ($file in $files) {
    $rel = Get-RelativePath $file
    $lang = Get-CodeFenceLang $file
    $content = Get-Content -LiteralPath $file -Raw -Encoding UTF8
    [void]$sb.AppendLine("---")
    [void]$sb.AppendLine("")
    [void]$sb.AppendLine("## ``$rel``")
    [void]$sb.AppendLine("")
    [void]$sb.AppendLine("``````$lang")
    [void]$sb.AppendLine($content.TrimEnd())
    [void]$sb.AppendLine("``````")
    [void]$sb.AppendLine("")
}

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($OutputPath, $sb.ToString(), $utf8NoBom)
Write-Host "Audit Snapshot Path: $OutputPath"
Write-Host "Total Bundled Files: $($files.Count)"
