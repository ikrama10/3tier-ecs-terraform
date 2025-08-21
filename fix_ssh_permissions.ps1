# Fix SSH Permissions and Access Private ALB

Write-Host "=== Fixing SSH Permissions ===" -ForegroundColor Green
Write-Host ""

Write-Host "The SSH key has wrong permissions. Let's fix this!" -ForegroundColor Yellow
Write-Host ""

Write-Host "=== STEP 1: Fix SSH Key Permissions ===" -ForegroundColor Cyan
Write-Host "In Git Bash, run these commands:" -ForegroundColor White
Write-Host ""
Write-Host "1. Navigate to your project:" -ForegroundColor White
Write-Host "   cd /c/Users/ikram/3tier-ecs-terraform" -ForegroundColor Yellow
Write-Host ""
Write-Host "2. Fix SSH key permissions:" -ForegroundColor White
Write-Host "   chmod 400 jump-key.pem" -ForegroundColor Yellow
Write-Host ""
Write-Host "3. Verify the key exists:" -ForegroundColor White
Write-Host "   ls -la jump-key.pem" -ForegroundColor Yellow
Write-Host ""

Write-Host "=== STEP 2: SSH to Jump Host ===" -ForegroundColor Cyan
Write-Host "4. SSH to jump host:" -ForegroundColor White
Write-Host "   ssh -i jump-key.pem ec2-user@3.87.36.32" -ForegroundColor Yellow
Write-Host ""

Write-Host "=== STEP 3: Test Your App ===" -ForegroundColor Cyan
Write-Host "5. Once connected, test your app:" -ForegroundColor White
Write-Host "   curl http://internal-3tier-ecs-alb-1054659601.us-east-1.elb.amazonaws.com" -ForegroundColor Yellow
Write-Host "   curl http://internal-3tier-ecs-alb-1054659601.us-east-1.elb.amazonaws.com/health" -ForegroundColor Yellow
Write-Host "   curl http://internal-3tier-ecs-alb-1054659601.us-east-1.elb.amazonaws.com/api/data" -ForegroundColor Yellow
Write-Host ""

Write-Host "=== Complete Commands to Copy/Paste ===" -ForegroundColor Green
Write-Host "Copy and paste these commands in Git Bash:" -ForegroundColor White
Write-Host ""
Write-Host "cd /c/Users/ikram/3tier-ecs-terraform" -ForegroundColor Yellow
Write-Host "chmod 400 jump-key.pem" -ForegroundColor Yellow
Write-Host "ls -la jump-key.pem" -ForegroundColor Yellow
Write-Host "ssh -i jump-key.pem ec2-user@3.87.36.32" -ForegroundColor Yellow
Write-Host ""

Write-Host "=== Expected Output ===" -ForegroundColor Green
Write-Host "After chmod 400, you should see:" -ForegroundColor White
Write-Host "-r-------- 1 user user 6590 Aug 20 16:22 jump-key.pem" -ForegroundColor Gray
Write-Host ""

Write-Host "Press any key to continue..." -ForegroundColor Gray
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
