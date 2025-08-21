# Step-by-Step Guide: Access Your Private ALB

Write-Host "=== STEP-BY-STEP: Access Your Private ALB ===" -ForegroundColor Green
Write-Host ""

Write-Host "Your app is running perfectly! Here's how to access it:" -ForegroundColor Yellow
Write-Host ""

Write-Host "=== STEP 1: Open Git Bash ===" -ForegroundColor Cyan
Write-Host "1. Press Windows key" -ForegroundColor White
Write-Host "2. Type 'Git Bash'" -ForegroundColor White
Write-Host "3. Click on 'Git Bash' to open it" -ForegroundColor White
Write-Host ""

Write-Host "=== STEP 2: Navigate to Your Project ===" -ForegroundColor Cyan
Write-Host "In Git Bash, type this command:" -ForegroundColor White
Write-Host "cd /c/Users/ikram/3tier-ecs-terraform" -ForegroundColor Yellow
Write-Host ""

Write-Host "=== STEP 3: SSH to Jump Host ===" -ForegroundColor Cyan
Write-Host "In Git Bash, type this command:" -ForegroundColor White
Write-Host "ssh -i jump-key.pem ec2-user@3.87.36.32" -ForegroundColor Yellow
Write-Host ""

Write-Host "=== STEP 4: Test Your App ===" -ForegroundColor Cyan
Write-Host "Once connected to jump host, test these URLs:" -ForegroundColor White
Write-Host ""
Write-Host "Test Home Page:" -ForegroundColor White
Write-Host "curl http://internal-3tier-ecs-alb-1054659601.us-east-1.elb.amazonaws.com" -ForegroundColor Yellow
Write-Host ""
Write-Host "Test Health Check:" -ForegroundColor White
Write-Host "curl http://internal-3tier-ecs-alb-1054659601.us-east-1.elb.amazonaws.com/health" -ForegroundColor Yellow
Write-Host ""
Write-Host "Test API Data:" -ForegroundColor White
Write-Host "curl http://internal-3tier-ecs-alb-1054659601.us-east-1.elb.amazonaws.com/api/data" -ForegroundColor Yellow
Write-Host ""

Write-Host "=== STEP 5: Exit Jump Host ===" -ForegroundColor Cyan
Write-Host "When done testing, type 'exit' to leave jump host" -ForegroundColor White
Write-Host ""

Write-Host "=== Expected Results ===" -ForegroundColor Green
Write-Host "✅ Home page: Should show HTML with 'Welcome to 3-Tier ECS Application'" -ForegroundColor White
Write-Host "✅ Health check: Should show JSON with status 'healthy'" -ForegroundColor White
Write-Host "✅ API data: Should show JSON with database data" -ForegroundColor White
Write-Host ""

Write-Host "=== Troubleshooting ===" -ForegroundColor Yellow
Write-Host "If SSH fails:" -ForegroundColor White
Write-Host "1. Make sure you're in the right directory" -ForegroundColor Gray
Write-Host "2. Check that jump-key.pem exists: ls jump-key.pem" -ForegroundColor Gray
Write-Host "3. Set permissions: chmod 400 jump-key.pem" -ForegroundColor Gray
Write-Host ""

Write-Host "Press any key to continue..." -ForegroundColor Gray
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
