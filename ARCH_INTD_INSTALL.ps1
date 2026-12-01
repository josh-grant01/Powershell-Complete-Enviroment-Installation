<# .DOCUMENTATION This script is to check and install the Arch/Intd services and
    applications from a scratch stick install and after joining the STUDENTI domain

    Made by: Josh Grant
    Created on:  2026.08.30
    Modified on: 2026.11.30

    Architecture x64
    OS: Windows 11 26H2
    Manufactor: Dell
    Model: Precision T5820

#>

# --- Start self-elevation check ---
$IsAdmin = ([Security.Principal.WindowsPrincipal] `
    [Security.Principal.WindowsIdentity]::GetCurrent()
).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $IsAdmin) {
    Start-Process powershell.exe `
        -Verb RunAs `
        -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`""
    exit
}
# --- End self-elevation block ---

$global:Nprograms = @(
    #===========================   Nvidia Latest Version Stuff   ============================
    @{Name = "Nvidia App";
        ExeName = "nvidia app.exe";
        Loc = "\\ucsarch\apps`$\Drivers\InsNVApp.bat";
        Para = "-Verbose -Edition Enterprise -Force";
        ExePath = 'C:\Program Files\NVIDIA Corporation\NVIDIA App\CEF\NVIDIA App.exe';
        RequiresRestart = $false;
        AlwaysInstall = $true},
    @{Name = "Nvidia Driver";
        ExeName = "nvdisplay.container.exe";
        Loc = "\\ucsarch\apps`$\Drivers\NVDriver.lnk";
        Para = "-n -passive -nosplash -nofinish -noeula -clean";
        ExePath = '';
        RequiresRestart = $false;
        AlwaysInstall = $true},
    #==========================   Adobe CC Latest Version Full Package   =========================================
    @{Name = "Creative Cloud Suite";
        ExeName = "Creative Cloud.exe";
        Loc = "\\ucsarch\apps`$\Adobe\Install2.cmd.lnk";
        Para = "/c";
        ExePath = '$env:ProgramFiles\Adobe\Adobe Creative Cloud\ACC\Creative Cloud.exe';
        RequiresRestart = $false;
        AlwaysInstall = $false},
    # =========================   Autodesk Latest Version Full Package   ==========================================
    @{Name = "Autodesk Suite";
        ExeName = "acad.exe";
        Loc = "\\ucsarch\apps`$\Autodesk\Install 2027_Everything - Silent.bat.lnk";
        Para = "--offline_mode -q -o -W";
        ExePath = '$env:ProgramFiles\Autodesk\Revit *\Revit.exe';
        RequiresRestart = $false;
        AlwaysInstall = $false},
    #==========================   SketchUp Full Latest Version   ================================
    @{Name = "SketchUp";
        ExeName = "SketchUp*.exe";
        Loc = "\\ucsarch\apps`$\Sketchup\SketchUp.lnk";
        Para = "/silent,/FEATURES=fr,de,es,it,ja,scan_essentials,revit_importer";
        ExePath = '$env:ProgramFiles\SketchUp\SketchUp *\SketchUp\SketchUp.exe';
        RequiresRestart = $false;
        AlwaysInstall = $false},
    @{Name = "SketchUp License"; Loc = "\\ucsarch\apps`$\Sketchup\Install_License.bat"; Para = ""; ExePath = ''; RequiresRestart = $false},
    
    #Lumion Student Latest Version
    @{Name = "Lumion"; Loc = "\\ucsarch\apps`$\Lumion\Lumion.lnk"; Para = "--silent --silentautoexit"; ExePath = '$env:ProgramFiles\Lumion *\Lumion.exe'; RequiresRestart = $false},
    
    #Lumion Plugin for Revit Latest Version
    @{Name = "Lumion Plugin for Revit 2027"; Loc = "\\ucsarch\apps`$\Lumion\Revit_LiveSync_Plugin_Installation.bat"; Para = ""; ExePath = ''; RequiresRestart = $false}
)
$global:Pprograms = @(
    @{Name = "Prusa Software"; Loc = "\\ucsarch\apps$\3DPrint\Prusa\PrusaSlicer-2.9.6-setup.exe"; Para = ""; RequiresRestart = $false},
    #@{Name = "Steam"; Loc = "\\ucsarch\apps`$\VR_VivePro2 Software\Steam\Steam-Install.bat"; Para = ""; ExePath = ''; RequiresRestart = $false},
    @{Name = "ViveConsole"; Loc = "\\ucsarch\apps`$\VR_VivePro2 Software\VivePro2Setup.exe"; Para = ""; ExePath = '${env:ProgramFiles(x86)}\Steam\steamapps\common\VIVEDriver\App\ViveConsole\ViveConsole.exe'; RequiresRestart = $false},
    @{Name = "EpicGames"; Loc = "\\ucsarch\apps`$\Twinmotion\Epic Games Launcher_1.3.210.0_Machine_X64_wix_en-US.msi"; Para = "/qn"; ExePath = "$env:ProgramFiles\Epic Games\Launcher\*\*\*\EpicGames*.exe"; RequiresRestart = $false}
)

$global:Wprograms = @(
    @{ID = "Microsoft.Edge"; Para = "--scope machine -s winget -a x64 -h --accept-package-agreements --accept-source-agreements --force --verbose --disable-interactivity"},
    @{ID = "Google.Chrome"; Para = "--scope machine -s winget -a x64 -h --accept-package-agreements --accept-source-agreements --force --verbose --disable-interactivity"},
    @{ID = "Mozilla.Firefox"; Para = "--scope machine -s winget -a x64 -h --accept-package-agreements --accept-source-agreements --force --verbose --disable-interactivity"},
    @{ID = "Parallels.Parallels"; Para = "--scope machine -s winget -a x64 -h --accept-package-agreements --accept-source-agreements --force --verbose --disable-interactivity"},
    @{ID = "Microsoft.OneDrive"; Para = "--scope machine -s winget -a x64 -h --accept-package-agreements --accept-source-agreements --force --verbose --disable-interactivity"},
    @{ID = "Notepad++.Notepad++"; Para = "--scope machine -s winget -a x64 -h --accept-package-agreements --accept-source-agreements --force --verbose --disable-interactivity"},
    @{ID = "Zoom.Zoom"; Para = "--scope machine -s winget -a x64 -h --accept-package-agreements --accept-source-agreements --force --verbose --disable-interactivity"},
    @{ID = "Zoom.ZoomOutlookPlugin"; Para = "--scope machine -s winget -h --accept-package-agreements --accept-source-agreements --force --verbose --disable-interactivity"},
    @{ID = "Zoom.ZoomSkypeForBusinessPlugin"; Para = "--scope machine -s winget -h --accept-package-agreements --accept-source-agreements --force --verbose --disable-interactivity"},
    @{ID = "Zoom.ZoomRemoteControl"; Para = "--scope machine -s winget -h --accept-package-agreements --accept-source-agreements --force --verbose --disable-interactivity"},
    @{ID = "Zoom.ZoomRooms"; Para = "--scope machine -s winget -a x64 -h --accept-package-agreements --accept-source-agreements --force --verbose --disable-interactivity"},
    @{ID = "Microsoft.Teams"; Para = "--scope machine -s winget -a x64 -h --accept-package-agreements --accept-source-agreements --force --verbose --disable-interactivity"},
    @{ID = "Google.EarthPro"; Para = "--scope machine -s winget -a x64 -h --accept-package-agreements --accept-source-agreements --force --verbose --disable-interactivity"},
    @{ID = "VideoLAN.VLC"; Para = "--scope machine -s winget -h --accept-package-agreements --accept-source-agreements --force --verbose --disable-interactivity"},
    @{ID = "Microsoft.DotNet.Framework.DeveloperPack_4"; Para = "--scope machine -s winget -h --accept-package-agreements --accept-source-agreements --force --verbose --disable-interactivity"},
    @{ID = "Microsoft.DotNet.Framework.Runtime"; Para = "--scope machine -s winget -h --accept-package-agreements --accept-source-agreements --force --verbose --disable-interactivity"},
    @{ID = "Microsoft.DotNet.AspNetCore.Preview"; Para = "--scope machine -s winget -a x64 -h --accept-package-agreements --accept-source-agreements --force --verbose --disable-interactivity"},
    @{ID = "Microsoft.DotNet.AspNetCore.8"; Para = "--scope machine -s winget -a x64 -h --accept-package-agreements --accept-source-agreements --force --verbose --disable-interactivity"},
    @{ID = "Microsoft.DotNet.AspNetCore.8"; Para = "--scope machine -s winget -a x86 -h --accept-package-agreements --accept-source-agreements --force --verbose --disable-interactivity"},
    @{ID = "Microsoft.DotNet.AspNetCore.9"; Para = "--scope machine -s winget -a x64 -h --accept-package-agreements --accept-source-agreements --force --verbose --disable-interactivity"},
    @{ID = "Microsoft.DotNet.AspNetCore.9"; Para = "--scope machine -s winget -a x86 -h --accept-package-agreements --accept-source-agreements --force --verbose --disable-interactivity"},
    @{ID = "Microsoft.DotNet.AspNetCore.10"; Para = "--scope machine -s winget -a x64 -h --accept-package-agreements --accept-source-agreements --force --verbose --disable-interactivity"},
    @{ID = "Microsoft.DotNet.AspNetCore.10"; Para = "--scope machine -s winget -a x86 -h --accept-package-agreements --accept-source-agreements --force --verbose --disable-interactivity"},
    @{ID = "Microsoft.DotNet.DesktopRuntime.Preview"; Para = "--scope machine -s winget -a x64 -h --accept-package-agreements --accept-source-agreements --force --verbose --disable-interactivity"},
    @{ID = "Microsoft.DotNet.DesktopRuntime.8"; Para = "--scope machine -s winget -a x64 -h --accept-package-agreements --accept-source-agreements --force --verbose --disable-interactivity"},
    @{ID = "Microsoft.DotNet.DesktopRuntime.8"; Para = "--scope machine -s winget -a x86 -h --accept-package-agreements --accept-source-agreements --force --verbose --disable-interactivity"},
    @{ID = "Microsoft.DotNet.DesktopRuntime.9"; Para = "--scope machine -s winget -a x64 -h --accept-package-agreements --accept-source-agreements --force --verbose --disable-interactivity"},
    @{ID = "Microsoft.DotNet.DesktopRuntime.9"; Para = "--scope machine -s winget -a x86 -h --accept-package-agreements --accept-source-agreements --force --verbose --disable-interactivity"},
    @{ID = "Microsoft.DotNet.DesktopRuntime.10"; Para = "--scope machine -s winget -a x64 -h --accept-package-agreements --accept-source-agreements --force --verbose --disable-interactivity"},
    @{ID = "Microsoft.DotNet.DesktopRuntime.10"; Para = "--scope machine -s winget -a x86 -h --accept-package-agreements --accept-source-agreements --force --verbose --disable-interactivity"},
    @{ID = "Microsoft.VCRedist.2010.x64"; Para = "--scope machine -s winget -a x64 -h --accept-package-agreements --accept-source-agreements --force --verbose --disable-interactivity"},
    @{ID = "Microsoft.VCRedist.2010.x86"; Para = "--scope machine -s winget -a x86 -h --accept-package-agreements --accept-source-agreements --force --verbose --disable-interactivity"},
    @{ID = "Microsoft.VCRedist.2012.x64"; Para = "--scope machine -s winget -a x64 -h --accept-package-agreements --accept-source-agreements --force --verbose --disable-interactivity"},
    @{ID = "Microsoft.VCRedist.2012.x86"; Para = "--scope machine -s winget -a x86 -h --accept-package-agreements --accept-source-agreements --force --verbose --disable-interactivity"},
    @{ID = "Microsoft.VCRedist.2013.x64"; Para = "--scope machine -s winget -a x64 -h --accept-package-agreements --accept-source-agreements --force --verbose --disable-interactivity"},
    @{ID = "Microsoft.VCRedist.2013.x86"; Para = "--scope machine -s winget -a x86 -h --accept-package-agreements --accept-source-agreements --force --verbose --disable-interactivity"},
    @{ID = "Microsoft.VCRedist.2015+.x64"; Para = "--scope machine -s winget -a x64 -h --accept-package-agreements --accept-source-agreements --force --verbose --disable-interactivity"},
    @{ID = "Microsoft.VCRedist.2015+.x86"; Para = "--scope machine -s winget -a x86 -h --accept-package-agreements --accept-source-agreements --force --verbose --disable-interactivity"},
    @{ID = "7zip.7zip"; Para = "--scope machine -s winget -a x86 -h --accept-package-agreements --accept-source-agreements --force --verbose --disable-interactivity"}
)

class AppInstallation {

    [string]$AppName
    [string]$InstallerPath
    [string]$InstallerArgs
    [string]$InstallerExe
    [bool]$RequiresRestart = $false
    [bool]$WasFreshInstall = $false

    # Constructor
    AppInstallation($AppName,$InstallerPath,$InstallerArgs,$InstallerExe) {
        $this.AppName = $AppName
        $this.InstallerPath = $InstallerPath
        $this.InstallerArgs = $InstallerArgs
        $this.InstallerExe = $InstallerExe
    }

    # Checker
    [void]Checker() {
        $this.Logs("App Checker started for $($this.AppName)")
        Write-Host "Checking for previous installations of $($this.AppName):"
        $prog64checker = [bool](Get-ChildItem -Path $env:ProgramFiles -Filter "*$($this.AppName)*" -Recurse -Directory -ErrorAction SilentlyContinue)
        $prog86checker = [bool](Get-ChildItem -Path ${env:ProgramFiles(x86)} -Filter "*$($this.AppName)*" -Recurse -Directory -ErrorAction SilentlyContinue)
        $progdatachecker = [bool](Get-ChildItem -Path $env:ProgramData -Filter "*$($this.AppName)*" -Recurse -Directory -ErrorAction SilentlyContinue)
        $this.Logs("Results - Program Files check = $prog64checker, Program Files (x86) check = $prog86checker, Program Data check = $progdatachecker")

        if ($prog64checker -or $prog86checker) {
            $verified = $this.Verifier()
            if ($verified) {
                $this.ReturnResult('AlreadyInstalled')
            }
            else {
                $this.Logs("Matching folder found but no matching executable - treating as not installed.")
                $this.Installer($this.AppName, $this.InstallerPath, $this.InstallerArgs, $this.InstallerExe)
            }
        }
        elseif (-not $prog64checker -and -not $prog86checker -and -not $progdatachecker) {
            $this.Installer($this.AppName, $this.InstallerPath, $this.InstallerArgs, $this.InstallerExe)
        }
        else {
            $progdataPath = Join-Path $env:ProgramData $this.AppName
            Write-Host "Found existing data for $($this.AppName) in ProgramData:"
            $this.Installer($this.AppName, $this.InstallerPath, $this.InstallerArgs, $this.InstallerExe)
        }
    }

    # Verifier
    [bool]Verifier() {
        $exeMatch = Get-ChildItem -Path $env:ProgramFiles, ${env:ProgramFiles(x86)} -Filter "$($this.AppName)*.exe" -Recurse -File -ErrorAction SilentlyContinue
        return [bool]$exeMatch
    }

    # Installer
    [void]Installer([string]$name, [string]$loc, [string]$para, [string]$expectedExe) {
        $timeamount = 240
        $exitCode = 0
        $this.Logs("Installer started for $name ($loc $para)")
        $verified = $this.Verifier()
        $process = $null

        try {
            if ($name -eq "Nvidia App") {
                $this.Logs("Running Nvidia App installer with elevated privileges.")
                $process = Start-Process -FilePath $loc -ArgumentList $para -Wait -PassThru -Verbose -ErrorAction Stop
            }
            elseif ($name -eq "Nvidia Driver") {
                $gpu = Get-WmiObject Win32_VideoController | Where-Object {$_.Name -like 'NVIDIA *'}
                if ($gpu -like 'NVIDIA') {
                    $result = $gpu.Name.Substring('NVIDIA '.Length)
                    if ($result -like 'RTX A5000') {
                    $this.Logs("Running installer for $name.")
                    $process = Start-Process -FilePath $loc -ArgumentList $para -WorkingDirectory (Split-Path -Path $loc -Parent) -Wait -PassThru -Verbose -ErrorAction Stop
                    } else {
                        $this.Logs("This GPU Model is not an A5000 card.  Exiting installer with error code 43279562.")
                        Write-Host "Machine does not have an A5000 GPU.  Exiting installer.  Starting next installer."
                        $LASTEXITCODE = 43279562
                    }
                } else {
                    $this.Logs("This is not a NVIDIA Graphics Card.  Exiting installer with error code 432545886.")
                    Write-Host "Machine does not have a NVIDIA GPU.  Exiting installer.  Starting next installer."
                    $LASTEXITCODE = 432545886
                }
            }
            elseif ($loc -like "*.bat") {
                $this.Logs("Running batch installer for $name.")
                $process = Start-Process -FilePath "cmd.exe" -ArgumentList "/c `"$loc`"" -WorkingDirectory (Split-Path -Path $loc -Parent) -Wait -PassThru -Verbose -ErrorAction Stop
            }
            elseif ($name -eq "Revit" -or $name -eq "Acad") {
                $this.Logs("Running Autodesk installer for $name with elevated privileges and wait command.")
                $helpers = 'AdskAccessService','AdskAccessServiceHost','AdskAccessCore','AdskAccessUIHost','AdskIdentityManager',
                           'AdSSO','AdskLicensingService','cer_service','GenuineService','FlowDesktopClient','Autodesk_AM_Static_Service',
                           'RevitAccelerator','Autodesk_AM_Service','FileSystemMonitor.WindowsService','DesktopConnector.Applications.Tray'
                $stray = Get-CimInstance Win32_Process | Where-Object {
                    $_.Name -in 'Installer.exe','install_manager.exe','DownloadManager.exe' -and
                    $_.ExecutablePath -match 'Autodesk|ODIS'
                }
                if ($stray) {throw "Autodesk installer already running (PID $($stray.ProcessId -join ', ')). Not starting a second one."}
                $launchTime = Get-Date
                $launchParams = @{FilePath = $loc; ArgumentList = $para; WorkingDirectory = (Split-Path -Path $loc -Parent)}
                $job = Start-Job -ScriptBlock {param($p) Start-Process @p -Wait -Verbose -PassThru} -ArgumentList $launchParams
                $active = $null
                $quiet = 0
                $deadline = (Get-Date).AddMinutes($timeamount)
                $totalSec = $timeamount * 60

                Write-Progress -Activity "Installing $name" -Status "Starting..." -PercentComplete 0
                while ($quiet -lt 4 -and (Get-Date) -lt $deadline) {
                    Start-Sleep -Seconds 15
                    $active = Get-CimInstance Win32_Process | Where-Object {
                        $_.CreationDate -gt $launchTime -and
                        ($_.Name -replace '\.exe$') -notin $helpers -and
                        ($_.ExecutablePath -match 'Autodesk|ODIS' -or
                        $_.CommandLine -match 'Collection\.xml' -or
                        ($_.Name -eq 'msiexec.exe' -and $_.CommandLine -notmatch '/V'))
                    }
                    if ((Test-Path $expectedExe) -and -not $active) {$quiet++} else {$quiet = 0}
                    $elapsed = ((Get-Date) - $launchTime).TotalSeconds
                    $left = [timespan]::FromSeconds([math]::Max(0, $totalSec - $elapsed))
                    Write-Progress -Activity "Installing $name" `
                        -Status ("Time left {0:hh\:mm\:ss} | quiet checks $quiet/4" -f $left) `
                        -PercentComplete ([math]::Min(100, [math]::Max(0, 100 * $elapsed / $totalSec)))
                }
                Write-Progress -Activity "Installing $name" -Completed
                if ($quiet -lt 4) {throw "Autodesk install not finished at timeout.  Still running: $($active.Name -join ', ')"}
                if ($job.State -eq 'Completed') {
                    $exitCode = (Reveice-Job $job).ExitCode
                    if ($exitCode -notin 0,3010) {throw "Autodesk exit code $exitCode"}
                }
                Remove-Job $job -Force -Verbose
                $process = [pscustomobject]@{ExitCode = $exitCode}
            }
            elseif ($loc -like "*.msi") {
                $this.Logs("Running MSI installer for $name.")
                $process = Start-Process -FilePath "msiexec.exe" -ArgumentList "/i `"$loc`" $para" -WorkingDirectory (Split-Path -Path $loc -Parent) -Wait -PassThru -Verbose -ErrorAction Stop
            }
            else {
                $this.Logs("Running installer for $name.")
                $process = Start-Process -FilePath $loc -ArgumentList $para -WorkingDirectory (Split-Path -Path $loc -Parent) -Wait -PassThru -Verbose -ErrorAction Stop
            }
            if ($LASTEXITCODE -eq 432545886) {
                $this.Logs("No NVIDIA Graphics Card found (exit code $($process.ExitCode))")
                Write-Host "No NVIDIA Graphics Card found (exit code $($process.ExitCode)). $name cannot be installed on this machine.  Please insert a NVIDIA Graphics card and try again or install on machine with NVIDIA Graphics Card."
                $this.ReturnResult('CannotInstall')
            }
            elseif ($LASTEXITCODE -eq 43279562) {
                $this.Logs("Installed Graphics card is not a NVIDIA A5000. The $name cannot be installed.")
                Write-Host "Installed Graphics card is not a NVIDIA A5000. The $name cannot be installed."
                $this.ReturnResult('CannotInstall')
            }
            elseif ($process.ExitCode -eq 3010) {
                $this.Logs("$name installed successfully (exit code 3010 - restart required).")
                Write-Host "App: $name installed successfully.  Restart required to continue script."
                $this.RequiresRestart = $true
                $this.ReturnResult('InstallSuccess')
            }
            elseif ($process.ExitCode -ne 0) {
                throw "Installer exited with code $($process.ExitCode)"
            }
            else {
                $this.Logs("$name installed successfully (exit code 0).")
                $this.ReturnResult('InstallSuccess')
            }
        }
        catch {
            Write-Progress -Activity "Installing $name" -Completed
            $this.Logs("ERROR installing $name : $($_.Exception.Message)")
            $this.ReturnResult('InstallFailed')
            throw
        }
    }

    # Logs
    [void]Logs([string]$message) {
        $logDir = Join-Path $env:ProgramData "Logs\$($this.AppName)"
        if (-not (Test-Path $logDir)) {
            New-Item -Path $logDir -ItemType Directory -Force | Out-Null
        }
        $logFile = Join-Path $logDir "install.log"
        $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
        "$timestamp - $message" | Out-File -FilePath $logFile -Append -Encoding utf8
    }

    # Return Result
    [void]ReturnResult([string]$status) {
        $message = switch ($status) {
            'AlreadyInstalled' {"$($this.AppName) is already installed and verified."}
            'InstallSuccess' {"$($this.AppName) was installed successfully."}
            'InstallFailed' {"$($this.AppName) installation failed."}
            'CannotInstall' {"$($this.AppName) cannot be installed on this machine."}
            default {"$($this.AppName): unrecognized status '$status'."}
        }
        if ($status -eq 'InstallSuccess') {
            $this.WasFreshInstall = $true
        }
        Write-Host $message
        $this.Logs($message)
    }

    # Progress Bar
    <#[void]ProgressBar([string]$activity) {
        $start = (Get-Date)
        $lastLog = $start
        Write-Progress -Activity "Installing $activty" `
        -PercentComplete ([math]::Min(100, 100 * ((Get-Date) - $start).TotalSeconds / ($this.timeamount * 60)))

        Write-Progress -Activity "Installing $activity" -Completed
    }#>
}

class WingetInstallation {
    
    [string]$AppId
    [string]$IdArgs
    [bool]$RequiresRestart = $false
    [bool]$WasFreshInstall = $false

    # Constructor
    WingetInstallation($AppId,$IdArgs) {
        $this.AppId = $AppId
        $this.IdArgs = $IdArgs
    }

    <#
        .DOCUMENTATION This checker method will scan the machine using the 'winget' command to search to packages installed.  It will then compare the '--id' of the package to a given list and will do
        one of three things.
            1. It will find no package installed on the machine and install it from the winget repositories.
            2. It will find the package installed and will update it to the lastest version.
            3. It will find the package installed and it will see that it is to the latest version and move onto the next package in the list.
    #>
    #Winget Checker
    [void]WingetChecker([string]$AppId, [string]$IdArgs) {
        $this.Logs("App Checker started for $($this.AppId)")
        Write-Host "Checking for previous installations of $($this.AppId):"

        Foreach ($app in $AppId) {
            #check if the app is already installed
            winget list --exact -q $app -s winget --accept-source-agreements | Out-Null
            $listCode = $LASTEXITCODE
            $this.Logs("winget list --exact -q $app -s winget --accept-source-agreements")
            $this.Logs("winget list exit code for $app = $listCode")

            if ($listCode -ne 0) {
                Write-host "Installing:" $this.AppId
                $this.Logs("App: $app is not installed. Installing now.")

                $wingetArgs = @('install', '-e', '--id', $app) +
                    ($IdArgs -split '\s+' | Where-Object {$_})

                $this.Logs("Winget $($wingetArgs -join '')")

                & winget @wingetArgs | Out-Host
                $this.Logs("Winget install exit code = $LASTEXITCODE")

                Write-Host ""
                Write-Host ""
            }
            else {
                Write-Host "$app is already installed. Checking for updates..."
                $this.Logs("App: $app is already installed. Checking for updates.")
                Write-Host ""
                winget list -e --id $app --upgrade-available -s winget --accept-source-agreements | Out-Null
                $upgradeCheck = $LASTEXITCODE
                $this.Logs("Winget upgrade-available check exit code for $app = $upgradeCheck")

                if ($upgradeCheck -eq 0) {
                    Write-Host "Update available for $app.  Upgrading..."
                    $this.Logs("Update availabe for $app. Upgrading now.")
                    $upgradeArgs = @('upgrade', '-e', '--id', $app) +
                        ($IdArgs -split '\s+' | Where-Object { $_ })
                    $this.Logs("Winget $($upgradeArgs -join ' ')")

                    & winget @upgradeArgs | Out-Host
                    $this.Logs("Winget upgrade exit code = $LASTEXITCODE")
                }
                else {
                    Write-Host "$app is already up to date."
                    $this.Logs("App: $app is up to date.")
                    Write-Host ""
                    Write-Host ""
                }
            }
        }
    }

    # Logs
    [void]Logs([string]$message) {
        $logDir = Join-Path $env:ProgramData "Logs\$($this.AppId)"
        if (-not (Test-Path $logDir)) {
            New-Item -Path $logDir -ItemType Directory -Force | Out-Null
        }
        $logFile = Join-Path $logDir "install.log"
        $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
        "$timestamp - $message" | Out-File -FilePath $logFile -Append -Encoding utf8
    }

    # Return Result
    [void]ReturnResult([string]$status) {
        $message = switch ($status) {
            'AlreadyInstalled' {"$($this.AppId) is already installed and verified."}
            'InstallSuccess' {"$($this.AppId) was installed successfully."}
            'InstallFailed' {"$($this.AppId) installation failed."}
            default {"$($this.AppId): unrecognized status '$status'."}
        }
        if ($status -eq 'InstallSuccess') {
            $this.WasFreshInstall = $true
        }
        Write-Host $message
        $this.Logs($message)
    }
}

class WingetInstallQueue {
    [System.Collections.Generic.List[WingetInstallation]]$Apps
    [string]$ScriptPath

    WingetInstallQueue([array]$appDefinitions, [string]$ScriptPath) {
        # Write-Host "Going to WingetInstallQueue Method"
        $this.ScriptPath = $ScriptPath
        $this.Apps = [System.Collections.Generic.List[WingetInstallation]]::new()

        foreach ($def in $appDefinitions) {
            $app = [WingetInstallation]::new($def.ID, $def.Para)
            $this.Apps.Add($app)
        }
    }

    [void]Run() {
        foreach ($app in $this.Apps)  {
            Write-Host ""
            Write-Host ""
            Write-Host "==================== Processing $($app.AppId) ===================="
            try {
                #Write-Host "In Run Method calling WingetChecker"
                $app.WingetChecker($app.AppId, $app.IdArgs)
            }
            catch {
                Write-Host "Queue stopped - $($app.AppId) failed: $($_.Exception.Message)"
                throw
            }
        }
        Write-Host ""
        Write-Host "============================================================="
        Write-Host "=========  All Winget apps installed successfully!  ========="
        Write-Host "============================================================="
        Write-Host ""
    }
}

<#
    .DOCUMENTATION AppInstallQueue relies on prior declaration of AppInstallation class.
#>
class AppInstallQueue {
    [System.Collections.Generic.List[AppInstallation]]$Apps
    [string]$ScriptPath

    # 300 = 5 minutes.
    [int]$RestartDelaySeconds = 20
    AppInstallQueue([array]$appDefinitions, [string]$ScriptPath) {
        $this.ScriptPath = $ScriptPath
        $this.Apps = [System.Collections.Generic.List[AppInstallation]]::new()

        foreach ($def in $appDefinitions) {
            $app = [AppInstallation]::new($def.Name, $def.Loc, $def.Para, $def.ExePath)
            if ($def.ContainsKey('RequiresRestart')) {
                $app.RequiresRestart = [bool]$def.RequiresRestart
            }
            $this.Apps.Add($app)
        }
    }

    [void]Run() {
        foreach ($app in $this.Apps) {
        Write-Host ""
        Write-Host ""    
        Write-Host "==================== Processing $($app.AppName) ===================="
            try {
                $app.Checker()
            }
            catch {
                Write-Host "Queue stopped - $($app.AppName) failed: $($_.Exception.Message)"
                $this.RemoveResumeTask()
                throw
            }
            if ($app.RequiresRestart -and $app.WasFreshInstall) {
                Write-Host "$($app.AppName) requires a restart before the installation queue can continue."
                $this.ScheduleRestartAndResume()
                return
            }
        }
        $this.RemoveResumeTask()
        Write-Host ""
        Write-Host "================================================================="
        Write-Host "========  All apps in the queue completed successfully!  ========"
        Write-Host "================================================================="
        pause
    }

    [void]ScheduleRestartAndResume() {
        $action = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-ExecutionPolicy Bypass -File `"$($this.ScriptPath)`""
        $trigger = New-ScheduledTaskTrigger -AtStartup
        $principal = New-ScheduledTaskPrincipal -UserId "SYSTEM" -LogonType ServiceAccount -RunLevel Highest
        $settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit ([TimeSpan]::Zero)

        Register-ScheduledTask -TaskName "ResumeAppInstallationQueue" -Action $action -Trigger $trigger -Principal $principal -Settings $settings -Force | Out-Null
        Write-Host "Restart required - restarting in $($this.RestartDelaySeconds) seconds..."
        shutdown.exe -r -t $this.RestartDelaySeconds /c "Installation requires a restart to continue.  Your computer will restart automatically."
    }

    [void]RemoveResumeTask() {
        Unregister-ScheduledTask -TaskName "ResumeAppInstallationQueue" -Confirm:$false -ErrorAction SilentlyContinue
    }

}

# Checks to see if a NVIDIA GPU is installed and if so what kind it is
$gpu = Get-WmiObject Win32_VideoController | Where-Object {$_.Name -like 'NVIDIA *'}


# Does the intial check to see if computer is added to STUDENTI domain
[bool]$partOfDomain = (Get-WmiObject -Class Win32_ComputerSystem).PartOfDomain
if ($partOfDomain) {
    $domainName = (Get-WmiObject Win32_ComputerSystem).Domain
    if ($domainName -like 'STUDENT.SLCC.int') {
        $chkdomstat = $true
    }
}
if ($chkdomstat) {
    #Write-Host "Going to WingetInstallQueue Class"
    $queue1 = [WingetInstallQueue]::new($Wprograms, $PSCommandPath)
    $queue2 = [AppInstallQueue]::new($Nprograms, $PSCommandPath)
    $queue1.Run()
    $queue2.Run()
}
else {
    Write-Host "Please join a SLCC domain first before running this script."
    throw
}

[string]$CompName = (Get-WmiObject -Class Win32_ComputerSystem).Name
if ($CompName -like 'LTB305C*') {
    $queue3 = [AppInstallQueue]::new($Pprograms, $PSCommandPath)
    $queue3.Run()
}
else {
    Write-Verbose "Computer: $CompName does not require Pruse software"
}