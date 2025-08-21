# Test Private ALB using AWS Session Manager

Write-Host "=== Testing Private ALB ===" -ForegroundColor Green
Write-Host ""

Write-Host "Your ALB is PRIVATE (secure!)" -ForegroundColor Yellow
Write-Host "Here's how to test it:" -ForegroundColor Yellow
Write-Host ""

Write-Host "Option 1: Use AWS Session Manager (Easiest)" -ForegroundColor Cyan
Write-Host "1. Install AWS Session Manager plugin:" -ForegroundColor White
Write-Host "   Download: https://s3.amazonaws.com/session-manager-downloads/plugin/latest/windows/SessionManagerPluginSetup.exe" -ForegroundColor White
Write-Host ""
Write-Host "2. Connect to jump host:" -ForegroundColor White
Write-Host "   aws ssm start-session --target i-0e9295597070c2085 --region us-east-1" -ForegroundColor White
Write-Host ""
Write-Host "3. Test your app (once connected):" -ForegroundColor White
Write-Host "   curl http://internal-3tier-ecs-alb-1054659601.us-east-1.elb.amazonaws.com" -ForegroundColor White
Write-Host "   curl http://internal-3tier-ecs-alb-1054659601.us-east-1.elb.amazonaws.com/health" -ForegroundColor White
Write-Host "   curl http://internal-3tier-ecs-alb-1054659601.us-east-1.elb.amazonaws.com/api/data" -ForegroundColor White
Write-Host ""

Write-Host "Option 2: Use Git Bash or WSL" -ForegroundColor Cyan
Write-Host "1. Open Git Bash or WSL" -ForegroundColor White
Write-Host "2. SSH: ssh -i jump-key.pem ec2-user@3.87.36.32" -ForegroundColor White
Write-Host "3. Test your app from there" -ForegroundColor White
Write-Host ""

Write-Host "Your Application URLs:" -ForegroundColor Green
Write-Host "Home: http://internal-3tier-ecs-alb-1054659601.us-east-1.elb.amazonaws.com" -ForegroundColor White
Write-Host "Health: http://internal-3tier-ecs-alb-1054659601.us-east-1.elb.amazonaws.com/health" -ForegroundColor White
Write-Host "API: http://internal-3tier-ecs-alb-1054659601.us-east-1.elb.amazonaws.com/api/data" -ForegroundColor White
Write-Host ""

Write-Host "Press any key to continue..." -ForegroundColor Gray
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
