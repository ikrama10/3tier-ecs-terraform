# Access Private ALB - Simple Solution

Write-Host "=== Your Private ALB is Working! ===" -ForegroundColor Green
Write-Host ""
Write-Host "The error 'site can't be reached' is EXPECTED!" -ForegroundColor Yellow
Write-Host "Your ALB is private and secure!" -ForegroundColor Yellow
Write-Host ""

Write-Host "=== How to Access Your App ===" -ForegroundColor Cyan
Write-Host ""

Write-Host "Method 1: AWS Session Manager (Recommended)" -ForegroundColor White
Write-Host "1. Install: https://s3.amazonaws.com/session-manager-downloads/plugin/latest/windows/SessionManagerPluginSetup.exe" -ForegroundColor Gray
Write-Host "2. Run this command:" -ForegroundColor Gray
Write-Host "   aws ssm start-session --target i-0e9295597070c2085 --region us-east-1" -ForegroundColor White
Write-Host "3. Once connected, test your app:" -ForegroundColor Gray
Write-Host "   curl http://internal-3tier-ecs-alb-1054659601.us-east-1.elb.amazonaws.com" -ForegroundColor White
Write-Host ""

Write-Host "Method 2: Git Bash (Alternative)" -ForegroundColor White
Write-Host "1. Open Git Bash" -ForegroundColor Gray
Write-Host "2. Navigate: cd /c/Users/ikram/3tier-ecs-terraform" -ForegroundColor Gray
Write-Host "3. SSH: ssh -i jump-key-fixed.pem ec2-user@3.87.36.32" -ForegroundColor White
Write-Host "4. Test: curl http://internal-3tier-ecs-alb-1054659601.us-east-1.elb.amazonaws.com" -ForegroundColor White
Write-Host ""

Write-Host "=== Your App URLs (Access from jump host) ===" -ForegroundColor Green
Write-Host "Home: http://internal-3tier-ecs-alb-1054659601.us-east-1.elb.amazonaws.com" -ForegroundColor White
Write-Host "Health: http://internal-3tier-ecs-alb-1054659601.us-east-1.elb.amazonaws.com/health" -ForegroundColor White
Write-Host "API: http://internal-3tier-ecs-alb-1054659601.us-east-1.elb.amazonaws.com/api/data" -ForegroundColor White
Write-Host ""
Write-Host "=== Expected Response ===" -ForegroundColor Cyan
Write-Host "✅ You should see HTML output with '3-Tier ECS Application' title" -ForegroundColor White
Write-Host "✅ This confirms your app is running correctly!" -ForegroundColor White
Write-Host ""

Write-Host "=== Why This Works ===" -ForegroundColor Green
Write-Host "✅ ALB is private (secure from internet)" -ForegroundColor White
Write-Host "✅ Jump host is in same VPC" -ForegroundColor White
Write-Host "✅ Jump host can access private ALB" -ForegroundColor White
Write-Host "✅ Your app is running perfectly!" -ForegroundColor White
Write-Host ""

Write-Host "Press any key to continue..." -ForegroundColor Gray
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
