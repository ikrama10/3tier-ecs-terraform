# Easy Access Solution - No SSH Keys Needed!

Write-Host "=== EASY ACCESS SOLUTION ===" -ForegroundColor Green
Write-Host ""

Write-Host "SSH key permissions are tricky on Windows." -ForegroundColor Yellow
Write-Host "Let's use AWS Session Manager instead - it's easier and more secure!" -ForegroundColor Yellow
Write-Host ""

Write-Host "=== STEP 1: Install AWS Session Manager Plugin ===" -ForegroundColor Cyan
Write-Host "1. Download the plugin:" -ForegroundColor White
Write-Host "   https://s3.amazonaws.com/session-manager-downloads/plugin/latest/windows/SessionManagerPluginSetup.exe" -ForegroundColor Yellow
Write-Host ""
Write-Host "2. Run the installer and follow the prompts" -ForegroundColor White
Write-Host ""

Write-Host "=== STEP 2: Connect to Jump Host ===" -ForegroundColor Cyan
Write-Host "3. Open PowerShell or Command Prompt" -ForegroundColor White
Write-Host "4. Run this command:" -ForegroundColor White
Write-Host "   aws ssm start-session --target i-0e9295597070c2085 --region us-east-1" -ForegroundColor Yellow
Write-Host ""

Write-Host "=== STEP 3: Test Your App ===" -ForegroundColor Cyan
Write-Host "5. Once connected, test your app:" -ForegroundColor White
Write-Host "   curl http://internal-3tier-ecs-alb-1054659601.us-east-1.elb.amazonaws.com" -ForegroundColor Yellow
Write-Host "   curl http://internal-3tier-ecs-alb-1054659601.us-east-1.elb.amazonaws.com/health" -ForegroundColor Yellow
Write-Host "   curl http://internal-3tier-ecs-alb-1054659601.us-east-1.elb.amazonaws.com/api/data" -ForegroundColor Yellow
Write-Host ""

Write-Host "=== Alternative: Make ALB Public (Easiest) ===" -ForegroundColor Cyan
Write-Host "If you want direct internet access (less secure but easier):" -ForegroundColor White
Write-Host ""
Write-Host "1. Open PowerShell" -ForegroundColor White
Write-Host "2. Navigate: cd C:\Users\ikram\3tier-ecs-terraform\terraform" -ForegroundColor White
Write-Host "3. Run: terraform apply -var='alb_internal=false'" -ForegroundColor Yellow
Write-Host "4. Wait for completion" -ForegroundColor White
Write-Host "5. Test directly in browser:" -ForegroundColor White
Write-Host "   http://internal-3tier-ecs-alb-1054659601.us-east-1.elb.amazonaws.com" -ForegroundColor Yellow
Write-Host ""

Write-Host "=== Your Choice ===" -ForegroundColor Green
Write-Host "Option 1: AWS Session Manager (Recommended - Secure)" -ForegroundColor White
Write-Host "Option 2: Make ALB Public (Easiest - Less Secure)" -ForegroundColor White
Write-Host ""

Write-Host "Press any key to continue..." -ForegroundColor Gray
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
