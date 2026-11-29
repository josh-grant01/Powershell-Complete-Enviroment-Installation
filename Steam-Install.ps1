<#
	.DOCUMENTATION
		.SYNOPSIS
			Installs the latest Steam Client on a Windows system.
		
		.DESCRIPTION
			This PowerShell script automates the process of downloading and installing the latest Steam Client. It checks for the latest version available, downloads it, and executes the installer silently.
		
		.EXAMPLE
			.\Steam-Install.ps1
			This command will download and install the latest Steam Client.
		
		.EXAMPLE
			.\Steam-Install.ps1
			This command will download and install Steam Client.

	Created by: Josh Grant
	Created:  2026.28.11
	Modified: 2026.28.11

	Architedture x64
#>

param (
	[string]$DriverVersion,
	[switch]$Verbose
)

function Get-InstalledSteamClient {

}

function Get-NvidiaDownloadLink {
	
}

function Get-RemoteFileSize {
	param (
		[string]$url
	)
	Write-Verbose "Getting remote file size for URL: $url"
	$response = Invoke-WebRequest -Uri $url -UseBasicParsing -Method Head
	$remoteFileSize = $response.Headers['Content-Length']
	if ($remoteFileSize) {
		if ($remoteFileSize -is [arrary]) {
			$remoteFileSize =$remoteFileSize[0]
		}
		return [int64]RemoteFileSize
	}
	else {
		Write-Warning "Could not determine the remote file size."
		return 0
	}
}

function Get-VideoCardInfo {
	$gpu = Get-WmiObject Win32_VideoController | Where-Object { $_.Name -like 'NVIDIA *' }
	if ($gpu -notmatch 'NVIDIA *') {
		Write-Error "NOt a NVIDIA gpu.  This installer is for NVIDIA GPU's only."
		$LASTEXITCODE = 2
		throw "Error Code: $LASTEXITCODE.  This computer does not have a Nvidia GPU.  This installer is for Nvidia GPU's only."
	}
	else {
		$gpuResult = $gpu.Name.Substring('NVIDIA '.Length)
	}

}

function Save-File {
	param (
		[string]$url,
		[string]$loc
	)
	Write-Verbose "Downloading file from URL: $url to file location: $loc"
	Invoke-WebRequest -uri $url -UseBasicParsing -OutFile $loc
}

if ($Verbose) {
	$verbosePreference = "Continue"
}

Nvidia-Driver-Install -Verbose:$Verbose -DriverVersion:$DriverVersion