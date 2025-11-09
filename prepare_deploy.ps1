<#
PowerShell script to prepare, test and initialize repo for the Flask app.
Run:
  PowerShell -ExecutionPolicy Bypass -File .\prepare_deploy.ps1
#>

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Definition
Set-Location $root

Write-Host "Project root: $root"

# 1) Create virtualenv
if (-not (Test-Path ".venv")) {
    Write-Host "Creating virtual environment .venv..."
    python -m venv .venv
} else {
    Write-Host "Virtual environment .venv already exists."
}

$py = Join-Path $root ".venv\Scripts\python.exe"
$pip = Join-Path $root ".venv\Scripts\pip.exe"

if (-not (Test-Path $py)) {
    Write-Host "ERROR: Python venv not found at $py. Ensure 'python' is on PATH and venv creation succeeded." -ForegroundColor Red
    exit 1
}

# 2) Install runtime & test deps
Write-Host "Upgrading pip and installing dependencies..."
& $py -m pip install --upgrade pip
& $py -m pip install flask pytest gunicorn | Out-Null

# 3) Freeze requirements
Write-Host "Writing requirements.txt..."
& $py -m pip freeze | Out-File -FilePath requirements.txt -Encoding utf8

# 4) Ensure project files exist (create if missing)
if (-not (Test-Path ".gitignore")) {
    @'
# Byte-compiled / cache
__pycache__/
*.py[cod]
*.pyo

# Virtual env
.venv/
env/
venv/

# Test / coverage
.pytest_cache/
.coverage

# Editor
.vscode/
*.swp
'@ | Out-File -FilePath .gitignore -Encoding utf8
    Write-Host "Created .gitignore"
} else { Write-Host ".gitignore exists" }

if (-not (Test-Path "Procfile")) {
    @'
web: gunicorn app:app --bind 0.0.0.0:$PORT
'@ | Out-File -FilePath Procfile -Encoding utf8
    Write-Host "Created Procfile"
} else { Write-Host "Procfile exists" }

if (-not (Test-Path "Dockerfile")) {
    @'
FROM python:3.11-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
ENV PYTHONUNBUFFERED=1
CMD ["gunicorn", "app:app", "--bind", "0.0.0.0:8000"]
'@ | Out-File -FilePath Dockerfile -Encoding utf8
    Write-Host "Created Dockerfile"
} else { Write-Host "Dockerfile exists" }

if (-not (Test-Path "README.md")) {
    @'
# Task Manager

Simple Flask app to manage tasks.

Run locally:

1. python -m venv .venv
2. .\.venv\Scripts\activate
3. pip install -r requirements.txt
4. python app.py

Open http://127.0.0.1:8001/tasks
'@ | Out-File -FilePath README.md -Encoding utf8
    Write-Host "Created README.md"
} else { Write-Host "README.md exists" }

# 5) Move test to tests/ if present at root
if (Test-Path "test_app.py") {
    if (-not (Test-Path "tests")) { New-Item -ItemType Directory -Path tests | Out-Null }
    Move-Item -Path "test_app.py" -Destination "tests\test_app.py" -Force
    Write-Host "Moved test_app.py to tests\test_app.py"
} else {
    Write-Host "No test_app.py at project root (maybe already in tests/)."
}

# 6) Run tests
Write-Host "Running pytest..."
& $py -m pytest -q
$pytestExit = $LASTEXITCODE
if ($pytestExit -eq 0) {
    Write-Host "Tests passed." -ForegroundColor Green
} else {
    Write-Host "Some tests failed (exit code $pytestExit)." -ForegroundColor Yellow
}

# 7) Initialize git repo and commit if git available and no repo yet
if (Get-Command git -ErrorAction SilentlyContinue) {
    Write-Host "git found. Checking for existing .git directory..."
    if (-not (Test-Path ".git")) {
        Write-Host 'No .git directory found — initializing repository...'
        try {
            & git init > $null 2>&1
            if ($LASTEXITCODE -ne 0) {
                Write-Host "git init failed (exit code $LASTEXITCODE). Skipping git steps." -ForegroundColor Yellow
            } else {
                # suppress noisy output/errors from subsequent commands
                & git add . > $null 2>&1
                & git commit -m "Initial commit: app, tests and project files" > $null 2>&1
                if ($LASTEXITCODE -ne 0) {
                    Write-Host "Git commit failed (maybe username/email not set). You can run 'git commit' manually." -ForegroundColor Yellow
                } else {
                    Write-Host "Repository initialized and initial commit created."
                }
                Write-Host "Add a remote and push to GitHub if desired."
            }
        } catch {
            Write-Host "An unexpected error occurred while running git commands. Skipping git steps." -ForegroundColor Yellow
        }
    } else {
        Write-Host ".git directory exists. Skipping initialization."
    }
} else {
    Write-Host "git not found on PATH. Skipping git init. Install git to enable repository initialization."
}

Write-Host ''
Write-Host 'Done. Next steps:'
Write-Host ' - To run locally: .\.venv\Scripts\activate  ;  python app.py'
Write-Host ' - To run flask CLI on a different port: python -m flask run --port 8001'
Write-Host ' - To deploy: create a GitHub repo and push, then choose Render/Heroku/Azure.'