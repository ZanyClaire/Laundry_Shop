# One-command deploy to Vercel from Windows PowerShell
# Usage: .\scripts\deploy_vercel.ps1 [-Preview]
param(
  [switch]$Preview
)
$ErrorActionPreference = "Stop"

Write-Host "1/2 Building Tide & Fold Flutter Web release..." -ForegroundColor Cyan
flutter pub get
flutter build web --release --no-wasm-dry-run `
  "--dart-define=BACKEND_MODE=$(if ($env:BACKEND_MODE) { $env:BACKEND_MODE } else { 'local' })" `
  "--dart-define=REST_BASE_URL=$env:REST_BASE_URL" `
  "--dart-define=SUPABASE_URL=$env:SUPABASE_URL" `
  "--dart-define=SUPABASE_ANON_KEY=$env:SUPABASE_ANON_KEY" `
  "--dart-define=FIREBASE_PROJECT_ID=$env:FIREBASE_PROJECT_ID" `
  "--dart-define=FIREBASE_API_KEY=$env:FIREBASE_API_KEY" `
  "--dart-define=PAYMONGO_PUBLIC_KEY=$env:PAYMONGO_PUBLIC_KEY" `
  "--dart-define=DEMO_MODE=$(if ($env:DEMO_MODE) { $env:DEMO_MODE } else { 'true' })"

Write-Host "2/2 Deploying build/web to Vercel..." -ForegroundColor Cyan
Copy-Item -Path "scripts/vercel_static.json" -Destination "build/web/vercel.json" -Force
$vercelArgs = @("--yes", "vercel")
if (-not $Preview) { $vercelArgs += "--prod" }
if ($env:VERCEL_TOKEN) {
  $vercelArgs += @("--yes", "--token", $env:VERCEL_TOKEN)
}
$vercelArgs += "build/web"
& npx @vercelArgs
