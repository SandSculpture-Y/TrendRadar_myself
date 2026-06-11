# TrendRadar GitHub Actions 一键部署脚本
# 使用前请先完成: gh auth login

param(
    [Parameter(Mandatory = $true)]
    [string]$GitHubUser,

    [Parameter(Mandatory = $true)]
    [string]$FeishuWebhookUrl,

    [string]$RepoName = "TrendRadar_myself",
    [switch]$SkipCreateRepo
)

$ErrorActionPreference = "Stop"
$ProjectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $ProjectRoot

function Require-Gh {
    if (-not (Get-Command gh -ErrorAction SilentlyContinue)) {
        throw "未找到 gh 命令，请先安装 GitHub CLI: winget install GitHub.cli"
    }
    gh auth status *> $null
    if ($LASTEXITCODE -ne 0) {
        throw "请先登录 GitHub: gh auth login"
    }
}

Require-Gh

# 避免把 webhook 写进仓库
if (Test-Path "docker/.env") {
    git restore docker/.env 2>$null
}

if (-not $SkipCreateRepo) {
    Write-Host "创建 GitHub 仓库 $GitHubUser/$RepoName ..."
    gh repo create "$GitHubUser/$RepoName" --public --source . --remote origin --push
} else {
    $remote = "https://github.com/$GitHubUser/$RepoName.git"
    Write-Host "设置远程仓库: $remote"
    git remote remove origin 2>$null
    git remote add origin $remote
    git push -u origin master
}

Write-Host "配置 GitHub Secret: FEISHU_WEBHOOK_URL"
gh secret set FEISHU_WEBHOOK_URL --body $FeishuWebhookUrl --repo "$GitHubUser/$RepoName"

Write-Host "触发首次运行: Get Hot News"
gh workflow run "Get Hot News" --repo "$GitHubUser/$RepoName"

Write-Host ""
Write-Host "部署完成。请在浏览器查看:"
Write-Host "  https://github.com/$GitHubUser/$RepoName/actions"
Write-Host ""
Write-Host "提醒: 每 7 天在 Actions 中运行一次 'Check In' 续期。"
