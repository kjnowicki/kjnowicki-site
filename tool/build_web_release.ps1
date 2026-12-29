param(
    [string]$ChatApiUrl = "",
    [switch]$SkipTests
)

$ErrorActionPreference = "Stop"

Write-Host "==> 1/4 Validating single-source content (schema + zero-mock guard)..."
dart run tool/validate_content.dart
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host "==> 2/4 Compiling content/knowledge_base.json (schema v2.0)..."
dart run tool/sync_knowledge_base.dart --dry-run
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

if (-not $SkipTests) {
    Write-Host "==> 3/4 Running analyzer and tests..."
    flutter analyze
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    flutter test
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
} else {
    Write-Host "==> 3/4 Skipping tests (-SkipTests passed)."
}

Write-Host "==> 4/4 Building Flutter Web release bundle..."
$buildArgs = @("build", "web", "--release")
if ($ChatApiUrl.Trim().Length -gt 0) {
    $buildArgs += "--dart-define=CHAT_API_URL=$($ChatApiUrl.Trim())"
}

& flutter @buildArgs
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host ""
Write-Host "Release build ready in build/web/."
Write-Host "Upload the contents of build/web/ (including .htaccess) to your hosting public_html directory via SFTP or cPanel."
