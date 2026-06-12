# TrendRadar AI 智能分析 — GitHub Secrets 配置脚本
# 用法:
#   $env:GITHUB_TOKEN = "ghp_xxx"
#   .\setup-ai-analysis.ps1 -AiApiKey "sk-xxx"
#
# 或在一条命令中传入:
#   .\setup-ai-analysis.ps1 -GitHubToken "ghp_xxx" -AiApiKey "sk-xxx"

param(
    [Parameter(Mandatory = $true)]
    [string]$AiApiKey,

    [string]$GitHubToken = $env:GITHUB_TOKEN,
    [string]$Owner = "SandSculpture-Y",
    [string]$Repo = "TrendRadar_myself",
    [string]$AiModel = "deepseek/deepseek-v4-flash",
    [string]$AiApiBase = "",
    [string]$Proxy = "http://127.0.0.1:7890",
    [string]$Branch = "main",
    [switch]$SkipWorkflowRun
)

$ErrorActionPreference = "Stop"
Set-Location (Split-Path -Parent $MyInvocation.MyCommand.Path)

if (-not $GitHubToken) {
    throw "需要 GitHub Token。请设置环境变量 GITHUB_TOKEN，或用 -GitHubToken 参数传入。"
}

if (-not (Get-Command gh -ErrorAction SilentlyContinue)) {
    throw "未找到 gh 命令，请先安装: winget install GitHub.cli"
}

$env:GH_TOKEN = $GitHubToken
$env:HTTPS_PROXY = $Proxy
$env:HTTP_PROXY = $Proxy

$repoFull = "$Owner/$Repo"
Write-Host "配置 AI Secrets -> $repoFull"

gh secret set AI_ANALYSIS_ENABLED --body "true" --repo $repoFull
gh secret set AI_TRANSLATION_ENABLED --body "true" --repo $repoFull
gh secret set AI_TRANSLATION_LANGUAGE --body "中文" --repo $repoFull
gh secret set AI_API_KEY --body $AiApiKey --repo $repoFull
gh secret set AI_MODEL --body $AiModel --repo $repoFull

if ($AiApiBase) {
    gh secret set AI_API_BASE --body $AiApiBase --repo $repoFull
}

Write-Host ""
Write-Host "AI 配置完成:"
Write-Host "  AI_ANALYSIS_ENABLED = true"
Write-Host "  AI_MODEL            = $AiModel"
if ($AiApiBase) {
    Write-Host "  AI_API_BASE         = $AiApiBase"
}
Write-Host ""

if (-not $SkipWorkflowRun) {
    Write-Host "触发工作流: Get Hot News ..."
    gh workflow run "Get Hot News" --repo $repoFull --ref $Branch
    Write-Host "请在浏览器查看运行结果:"
    Write-Host "  https://github.com/$repoFull/actions"
}
