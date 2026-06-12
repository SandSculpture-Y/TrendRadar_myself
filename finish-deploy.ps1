param(
    [string]$GitHubToken = $env:GITHUB_TOKEN,
    [string]$Owner = "SandSculpture-Y",
    [string]$Repo = "TrendRadar_myself",
    [string]$FeishuWebhookUrl = "https://www.feishu.cn/flow/api/trigger-webhook/f23e870b2248abe68d550a87e78f7e69",
    [string]$AiApiKey = "",
    [string]$AiModel = "deepseek/deepseek-v4-flash",
    [string]$Proxy = "http://127.0.0.1:7890",
    [string]$Branch = "main"
)

$ErrorActionPreference = "Stop"
Set-Location (Split-Path -Parent $MyInvocation.MyCommand.Path)

if (-not $GitHubToken) {
    throw "GITHUB_TOKEN is required"
}

git config http.proxy $Proxy
git config https.proxy $Proxy

if ((git branch --show-current) -ne $Branch) {
    git branch -M $Branch
}

$remoteUrl = ('https://x-access-token:{0}@github.com/{1}/{2}.git' -f $GitHubToken, $Owner, $Repo)
Write-Host "Pushing to $Owner/$Repo ($Branch) ..."
git push $remoteUrl ('HEAD:' + $Branch)
git remote set-url origin ('https://github.com/{0}/{1}.git' -f $Owner, $Repo)

$env:GH_TOKEN = $GitHubToken
$env:HTTPS_PROXY = $Proxy
$env:HTTP_PROXY = $Proxy

if (-not (Get-Command gh -ErrorAction SilentlyContinue)) {
    throw "GitHub CLI (gh) is required"
}

Write-Host "Setting secret FEISHU_WEBHOOK_URL ..."
gh secret set FEISHU_WEBHOOK_URL --body $FeishuWebhookUrl --repo "$Owner/$Repo"

if ($AiApiKey) {
    Write-Host "Setting AI secrets ..."
    gh secret set AI_ANALYSIS_ENABLED --body "true" --repo "$Owner/$Repo"
    gh secret set AI_TRANSLATION_ENABLED --body "true" --repo "$Owner/$Repo"
    gh secret set AI_TRANSLATION_LANGUAGE --body "中文" --repo "$Owner/$Repo"
    gh secret set AI_API_KEY --body $AiApiKey --repo "$Owner/$Repo"
    gh secret set AI_MODEL --body $AiModel --repo "$Owner/$Repo"
}

Write-Host "Triggering workflow Get Hot News ..."
gh workflow run "Get Hot News" --repo "$Owner/$Repo" --ref $Branch

Write-Host "Done: https://github.com/$Owner/$Repo/actions"
