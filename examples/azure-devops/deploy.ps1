#Requires -Modules WebAdministration

[CmdletBinding()]
param()

Trace-VstsEnteringInvocation $MyInvocation

try {
    # Import VstsTaskSdk for Azure Pipelines integration
    # Note: This module is automatically available in Azure Pipelines agents
    Import-Module $PSScriptRoot\ps_modules\VstsTaskSdk -ErrorAction Stop

    # Get task inputs from Azure DevOps
    [string]$websiteName = Get-VstsInput -Name 'websiteName' -Require
    [string]$sourcePath = Get-VstsInput -Name 'sourcePath' -Require
    [string]$destinationPath = Get-VstsInput -Name 'destinationPath' -Require
    [int]$numberToKeep = Get-VstsInput -Name 'numberToKeep' -AsInt -Default 4

    # Import the deployment module from the same directory
    $modulePath = Join-Path $PSScriptRoot "IisDeploy.psm1"
    Import-Module $modulePath -Force

    Write-Host "##vso[task.debug]Starting deployment for site '$websiteName'"
    Write-Host "##vso[task.debug]Source path: $sourcePath"
    Write-Host "##vso[task.debug]Destination path: $destinationPath"
    Write-Host "##vso[task.debug]Number to keep: $numberToKeep"
    
    Write-Host "Starting deployment for site '$websiteName'"
    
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
    Write-VstsTaskError -Message "An error occurred during deployment: $_"
    Write-Host "##vso[task.logissue type=error]$_"
    Write-Host "##vso[task.complete result=Failed;]"
    throw
}
finally {
    Trace-VstsLeavingInvocation $MyInvocation
}
