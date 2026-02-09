# =====================================================
# TSPlus + Tally Automated Setup (LOCAL INSTALLERS)
# SAFE | NO DOWNLOADS | NO HANG
# =====================================================

Start-Transcript -Path C:\Setup\setupTally.log -Append

# ===============================
# VARIABLES
# ===============================
$S3Bucket = "projectname-prod-credentials"
$Users = @("Tally_User1","Tally_User2","Tally_User3","Tally_User4","Tally_User5")
$WorkDir = "C:\Setup"

$TSplusInstaller = "$WorkDir\tsplus.exe"
$TallyInstaller  = "$WorkDir\tally.exe"

# ===============================
# VALIDATE INSTALLERS
# ===============================
if (-not (Test-Path $TSplusInstaller)) {
    Write-Error "❌ TSPlus installer not found at $TSplusInstaller"
    Stop-Transcript
    exit 1
}

if (-not (Test-Path $TallyInstaller)) {
    Write-Error "❌ Tally installer not found at $TallyInstaller"
    Stop-Transcript
    exit 1
}

# ===============================
# SAFE PASSWORD GENERATOR
# ===============================
function New-RandomPassword {
    param ([int]$Length = 12)
    $chars = 'abcdefghijkmnopqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789@#$%'
    -join (1..$Length | ForEach-Object { $chars[(Get-Random -Max $chars.Length)] })
}

# Generate password per user
$UserPasswords = @{}
foreach ($user in $Users) {
    $UserPasswords[$user] = New-RandomPassword
}

# ===============================
# INSTALL TSPLUS
# ===============================
Write-Output "Installing TSPlus..."

Start-Process $TSplusInstaller `
  -ArgumentList "/VERYSILENT /SUPPRESSMSGBOXES /NORESTART" `
  -Wait

Start-Sleep -Seconds 30

# ===============================
# INSTALL TALLY (NON-BLOCKING)
# ===============================
Write-Output "Installing Tally Prime..."

Start-Process cmd.exe `
  -ArgumentList "/c `"$TallyInstaller`"" `
  -WindowStyle Hidden

Write-Output "Waiting for Tally installation..."
Start-Sleep -Seconds 180

if (-not (Test-Path "C:\Program Files\TallyPrime\tally.exe")) {
    Write-Error "❌ Tally installation failed"
    Stop-Transcript
    exit 1
}

# ===============================
# CREATE RDP USERS - SKIP (DONE BY SSM)
# ===============================
# Users already created by SSM document

# ===============================
# CONFIGURE TSPLUS APPLICATION MODE
# ===============================
$TsAdmin = "C:\Program Files\TSplus\Application Server\tsadmin.exe"
$TallyExe = "C:\Program Files\TallyPrime\tally.exe"

if (Test-Path $TsAdmin) {

    & $TsAdmin /addapp /name:"TallyPrime" /path:$TallyExe

    foreach ($user in $Users) {
        & $TsAdmin /assign /app:"TallyPrime" /user:$user
    }
}

# ===============================
# EC2 METADATA (IMDSv2)
# ===============================
$token = Invoke-RestMethod `
  -Method PUT `
  -Uri http://169.254.169.254/latest/api/token `
  -Headers @{ "X-aws-ec2-metadata-token-ttl-seconds" = "21600" }

$InstanceId = Invoke-RestMethod `
  -Headers @{ "X-aws-ec2-metadata-token" = $token } `
  -Uri http://169.254.169.254/latest/meta-data/instance-id

$PrivateIP = Invoke-RestMethod `
  -Headers @{ "X-aws-ec2-metadata-token" = $token } `
  -Uri http://169.254.169.254/latest/meta-data/local-ipv4

# ===============================
# WRITE ACCESS DETAILS
# ===============================
$OutputFile = "$WorkDir\rdp-access-$InstanceId.txt"

$UserDetails = $UserPasswords.GetEnumerator() | ForEach-Object {
    "$($_.Key) : $($_.Value)"
}

@"
PRIVATE WINDOWS RDP SERVER (TSPLUS + TALLY)
=========================================

Instance ID : $InstanceId
Private IP  : $PrivateIP

ACCESS METHOD:
1. Connect to VPN
2. RDP to private IP
3. Login using TSplus (Application Mode)

USERS & PASSWORDS:
------------------
Administrator : k0mls2_86uo@987
$($UserDetails -join "`n")

Application: TallyPrime

NOTE:
- Server is in PRIVATE subnet
- No public access enabled
- Passwords are system generated
"@ | Out-File $OutputFile -Encoding UTF8

# ===============================
# UPLOAD TO S3
# ===============================
aws s3 cp $OutputFile s3://$S3Bucket/customer/Tally_Users_Credentials.txt

Stop-Transcript
