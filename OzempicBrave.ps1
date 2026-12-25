<#
  OzempicBrave - privacy + debloat policies for Brave (Windows)
  Run in an ADMIN PowerShell:
    Apply : iwr -useb https://raw.githubusercontent.com/npx64/BraveNewWorld/main/OzempicBrave.ps1 | iex
    Revert: $env:BRAVE_DEBLOAT='revert'; iwr -useb https://raw.githubusercontent.com/npx64/BraveNewWorld/main/OzempicBrave.ps1 | iex

  Only touches HKLM:\SOFTWARE\Policies\BraveSoftware\Brave.
  Does NOT block incognito, force SafeSearch, or disable Shields / Safe Browsing /
  password manager / DevTools.
#>

$ErrorActionPreference = 'Stop'

# --- Must be admin (HKLM) -------------------------------------------------
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
           ).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Host "Please run this in an Administrator PowerShell (right-click > Run as administrator)." -ForegroundColor Red
    return
}

$regPath = 'HKLM:\SOFTWARE\Policies\BraveSoftware\Brave'

# --- Policies to set (comment out any line you don't want) ----------------
# Name, Value, Type
$policies = @(
    # Telemetry & reporting
    @('MetricsReportingEnabled',                 0, 'DWord'),
    @('UrlKeyedAnonymizedDataCollectionEnabled', 0, 'DWord'),
    @('FeedbackSurveysEnabled',                  0, 'DWord'),
    @('BraveP3AEnabled',                         0, 'DWord'),   # Brave's anonymous usage analytics
    @('BraveStatsPingEnabled',                   0, 'DWord'),   # Brave's daily/monthly user count ping

    # Privacy
    @('BlockThirdPartyCookies',                  1, 'DWord'),
    @('WebRtcIPHandling', 'disable_non_proxied_udp', 'String'),
    @('BrowserSignin',                           0, 'DWord'),
    @('SyncDisabled',                            1, 'DWord'),   # remove if you want Brave Sync
    @('AutofillCreditCardEnabled',               0, 'DWord'),
    @('QuicAllowed',                             0, 'DWord'),   # remove if sites feel slower
    @('SearchSuggestEnabled',                    0, 'DWord'),
    @('DnsOverHttpsMode',              'automatic', 'String'),  # browser default, so DNS keeps working

    # Brave bloat
    @('BraveRewardsDisabled',                    1, 'DWord'),
    @('BraveWalletDisabled',                     1, 'DWord'),
    @('BraveVPNDisabled',                        1, 'DWord'),
    @('BraveAIChatEnabled',                      0, 'DWord'),

    # General bloat
    @('BackgroundModeEnabled',                   0, 'DWord'),
    @('MediaRecommendationsEnabled',             0, 'DWord'),
    @('ShoppingListEnabled',                     0, 'DWord'),
    @('PromotionsEnabled',                       0, 'DWord'),
    @('DefaultBrowserSettingEnabled',            0, 'DWord')
)

# --- Set by older versions of this script, but Brave ignores them ---------
# Cleaned up on both apply and revert.
$retired = @('SafeBrowsingExtendedReportingEnabled', 'EnableDoNotTrack', 'IPFSEnabled')

# --- Revert mode: remove only the values this script sets -----------------
if ($env:BRAVE_DEBLOAT -eq 'revert') {
    if (Test-Path $regPath) {
        foreach ($p in $policies) {
            Remove-ItemProperty -Path $regPath -Name $p[0] -ErrorAction SilentlyContinue
        }
        foreach ($name in $retired) {
            Remove-ItemProperty -Path $regPath -Name $name -ErrorAction SilentlyContinue
        }
        Write-Host "Reverted. Restart Brave." -ForegroundColor Green
    } else {
        Write-Host "Nothing to revert." -ForegroundColor Yellow
    }
    $env:BRAVE_DEBLOAT = $null
    return
}

# --- Backup existing policy key ------------------------------------------
if (Test-Path $regPath) {
    $backup = Join-Path ([Environment]::GetFolderPath('MyDocuments')) ("brave-policy-backup-{0:yyyyMMdd-HHmmss}.reg" -f (Get-Date))
    reg export 'HKLM\SOFTWARE\Policies\BraveSoftware\Brave' $backup /y | Out-Null
    Write-Host "Backed up existing policies to $backup" -ForegroundColor DarkGray
} else {
    New-Item -Path $regPath -Force | Out-Null
}

# --- Apply ---------------------------------------------------------------
foreach ($name in $retired) {
    Remove-ItemProperty -Path $regPath -Name $name -ErrorAction SilentlyContinue
}
foreach ($p in $policies) {
    try {
        Set-ItemProperty -Path $regPath -Name $p[0] -Value $p[1] -Type $p[2] -Force
        Write-Host ("  set  {0} = {1}" -f $p[0], $p[1])
    } catch {
        Write-Host ("  FAIL {0}: {1}" -f $p[0], $_) -ForegroundColor Red
    }
}

Write-Host "`nDone. Restart Brave, then check brave://policy to confirm." -ForegroundColor Green
