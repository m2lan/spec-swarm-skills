<#
.SYNOPSIS
    一键安装 Spec + Swarm Skills 到 Antigravity/Gemini 全局配置目录（Windows）。
.DESCRIPTION
    将本目录 skills/ 下的全部 spec* skill 复制到 $env:USERPROFILE\.gemini\config\skills\。
    若目标目录已存在旧版 spec* skill，会自动备份到 $env:USERPROFILE\.gemini\config\skills-backup\spec-<时间戳>\（不会干扰 skill 扫描）。
.EXAMPLE
    .\install.ps1
    .\install.ps1 -TargetProject "D:\work\my-app"   # 安装到指定项目的 .agents\skills\（随项目 Git 同步）
#>

param(
    [string]$TargetProject = ""
)

$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$SourceSkillsDir = Join-Path $ScriptDir "skills"

if (-not (Test-Path $SourceSkillsDir)) {
    Write-Error "未找到源目录: $SourceSkillsDir"
    exit 1
}

if ([string]::IsNullOrWhiteSpace($TargetProject)) {
    $ConfigRoot = Join-Path $env:USERPROFILE ".gemini\config"
    $DestSkillsDir = Join-Path $ConfigRoot "skills"
    $BackupBaseDir = Join-Path $ConfigRoot "skills-backup"
    $ScopeLabel = "全局目录"
} else {
    $DestSkillsDir = Join-Path $TargetProject ".agents\skills"
    $BackupBaseDir = Join-Path $TargetProject ".agents\skills-backup"
    $ScopeLabel = "项目目录"
}

New-Item -ItemType Directory -Path $DestSkillsDir -Force | Out-Null

# 自动备份已存在的 spec* 目录（放在 skills/ 之外，避免被重复加载）
$ExistingSpecs = Get-ChildItem -Path $DestSkillsDir -Directory -Filter "spec*" -ErrorAction SilentlyContinue
if ($ExistingSpecs) {
    $Timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $BackupDir = Join-Path $BackupBaseDir "spec-$Timestamp"
    New-Item -ItemType Directory -Path $BackupDir -Force | Out-Null
    foreach ($dir in $ExistingSpecs) {
        Copy-Item -Path $dir.FullName -Destination $BackupDir -Recurse -Force
    }
    Write-Host "[备份] 已将原有 spec skills 备份至: $BackupDir" -ForegroundColor Yellow
}

# 安装最新 skills
$SourceDirs = Get-ChildItem -Path $SourceSkillsDir -Directory
foreach ($dir in $SourceDirs) {
    $TargetDir = Join-Path $DestSkillsDir $dir.Name
    if (Test-Path $TargetDir) {
        Remove-Item -Path $TargetDir -Recurse -Force
    }
    Copy-Item -Path $dir.FullName -Destination $TargetDir -Recurse -Force
    Write-Host "[安装] $($dir.Name) -> $TargetDir" -ForegroundColor Green
}

Write-Host ""
Write-Host "完成！已将 $($SourceDirs.Count) 个 Skill 安装到${ScopeLabel}：$DestSkillsDir" -ForegroundColor Cyan
Write-Host "请新开一个 Antigravity/Gemini 对话以加载最新 Skill。" -ForegroundColor Cyan
