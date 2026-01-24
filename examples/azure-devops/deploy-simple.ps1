# Alternative deploy.ps1 without VstsTaskSdk dependency
# This version uses environment variables directly instead of the SDK

#Requires -Modules WebAdministration

[CmdletBinding()]
param()

try {
    # Get task inputs from environment variables
    # Azure Pipelines sets INPUT_<INPUTNAME> environment variables
    $websiteName = $env:INPUT_WEBSITENAME
    $sourcePath = $env:INPUT_SOURCEPATH
    $destinationPath = $env:INPUT_DESTINATIONPATH
    $numberToKeep = if ($env:INPUT_NUMBERTOKEEP) { [int]$env:INPUT_NUMBERTOKEEP } else { 4 }

    # Validate required inputs
    if (-not $websiteName) {
        throw "websiteName input is required"
    }
    if (-not $sourcePath) {
        throw "sourcePath input is required"
    }
    if (-not $destinationPath) {
        throw "destinationPath input is required"
    }

    # Import the deployment module from the same directory
    $modulePath = Join-Path $PSScriptRoot "IisDeploy.psm1"
    Import-Module $modulePath -Force

    Write-Host "Starting deployment for site '$websiteName'"
    Write-Host "Source path: $sourcePath"
    Write-Host "Destination path: $destinationPath"
    Write-Host "Number to keep: $numberToKeep"
    
    $nextFolderName = Get-NextFolderName -targetFolder $destinationPath
    $newReleaseDir = Join-Path $destinationPath $nextFolderName
    
    Write-Host "Deploying to versioned directory: $nextFolderName"
    
    Deploy-Files -sourceDir $sourcePath -destinationDir $newReleaseDir
    
    Move-Site -siteName $websiteName -newPath $newReleaseDir
    
    Cleanup-OldDirectories -targetFolder $destinationPath -keep $numberToKeep
    
    Write-Host "##[section]Deployment completed successfully."
    Write-Host "Website '$websiteName' is now pointing to: $newReleaseDir"
}
catch {
    Write-Error "An error occurred during deployment: $_"
    Write-Host "##vso[task.logissue type=error]$_"
    Write-Host "##vso[task.complete result=Failed;]"
    exit 1
}
