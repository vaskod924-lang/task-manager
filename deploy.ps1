# create repo and push current folder (safer checks)
Set-Location 'C:\Users\vk345\task-manager'

# ensure git user config is correct
git config user.name "vaskod924"
git config user.email "vaskod924@gmail.com"   # fixed typo

# init repo if needed
if (-not (Test-Path ".git")) {
    Write-Host 'Initializing git repository...'
    & git init
} else {
    Write-Host '.git directory already exists'
}

# add & commit (if nothing to commit, skip)
& git add .
& git commit -m "Initial commit" 2>$null
if ($LASTEXITCODE -ne 0) {
    Write-Host 'No new changes to commit (or commit failed).'
}

# ensure gh is installed and authenticated
if (-not (Get-Command gh -ErrorAction SilentlyContinue)) {
    Write-Host 'gh CLI not found. Install GitHub CLI: https://cli.github.com/' -ForegroundColor Yellow
    exit 1
}

# check auth; if not authenticated prompt user
& gh auth status > $null 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host 'You are not authenticated with gh. Run: gh auth login' -ForegroundColor Yellow
    exit 1
}

# create repo under the authenticated user (omit explicit owner to avoid 404)
$repoName = 'task-manager'
Write-Host "Creating GitHub repo: $repoName (under authenticated user)..."
& gh repo create $repoName --public --source=. --remote=origin --push
if ($LASTEXITCODE -ne 0) {
    Write-Host 'gh repo create failed. Check output above for details.' -ForegroundColor Yellow
} else {
    Write-Host 'Repository created and pushed.'
}