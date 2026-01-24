# Azure DevOps Task Implementation Plan

## Overview
This document outlines the requirements and steps needed to convert the IIS Deploy GitHub Action into an Azure DevOps Task/Extension.

## Current State
The repository contains:
- **GitHub Action** (`action.yml`) - Composite action configuration
- **PowerShell Scripts** (`scripts/deploy.ps1`, `scripts/IisDeploy.psm1`) - Core deployment logic
- **Tests** (`scripts/deploy.tests.ps1`) - Pester tests for PowerShell functions
- **Documentation** - README with usage examples

## Azure DevOps Task Requirements

### 1. Extension Manifest (`vss-extension.json`)
This is the main manifest file for the Azure DevOps extension.

**Location:** Root of repository

**Required fields:**
```json
{
  "manifestVersion": 1,
  "id": "iis-versioned-deploy",
  "name": "IIS Versioned Deploy",
  "version": "1.0.0",
  "publisher": "<your-publisher-id>",
  "targets": [
    {
      "id": "Microsoft.VisualStudio.Services"
    }
  ],
  "description": "Deploy websites to IIS with versioned directories for zero-downtime deployments",
  "categories": [
    "Azure Pipelines"
  ],
  "icons": {
    "default": "images/extension-icon.png"
  },
  "files": [
    {
      "path": "IisDeployTask"
    }
  ],
  "contributions": [
    {
      "id": "iis-deploy-task",
      "type": "ms.vss-distributed-task.task",
      "targets": [
        "ms.vss-distributed-task.tasks"
      ],
      "properties": {
        "name": "IisDeployTask"
      }
    }
  ]
}
```

### 2. Task Definition (`task.json`)
Defines the task inputs, outputs, and execution logic.

**Location:** `IisDeployTask/task.json`

**Required fields:**
```json
{
  "$schema": "https://raw.githubusercontent.com/Microsoft/azure-pipelines-task-lib/master/tasks.schema.json",
  "id": "<unique-guid>",
  "name": "IisVersionedDeploy",
  "friendlyName": "IIS Versioned Deploy",
  "description": "Deploy a website to IIS with versioned directories",
  "helpMarkDown": "",
  "category": "Deploy",
  "author": "<author-name>",
  "version": {
    "Major": 1,
    "Minor": 0,
    "Patch": 0
  },
  "instanceNameFormat": "Deploy $(websiteName) to IIS",
  "inputs": [
    {
      "name": "websiteName",
      "type": "string",
      "label": "Website Name",
      "required": true,
      "helpMarkDown": "IIS website name"
    },
    {
      "name": "sourcePath",
      "type": "filePath",
      "label": "Source Path",
      "required": true,
      "helpMarkDown": "The path to the source directory that will be deployed"
    },
    {
      "name": "destinationPath",
      "type": "string",
      "label": "Destination Path",
      "required": true,
      "helpMarkDown": "The path to the site directory that will be deployed"
    },
    {
      "name": "numberToKeep",
      "type": "string",
      "label": "Number to Keep",
      "required": false,
      "defaultValue": "4",
      "helpMarkDown": "Number of previous deployments to keep"
    }
  ],
  "execution": {
    "PowerShell3": {
      "target": "deploy.ps1"
    }
  }
}
```

### 3. Directory Structure
```
iis-deploy/
├── vss-extension.json          # Extension manifest
├── .vscodeignore               # Files to exclude from package
├── images/
│   └── extension-icon.png      # Extension icon (128x128)
│   └── task-icon.png           # Task icon (32x32)
├── IisDeployTask/              # Task folder
│   ├── task.json               # Task definition
│   ├── icon.png                # Task icon (copy of task-icon.png)
│   ├── deploy.ps1              # Main deployment script
│   └── IisDeploy.psm1          # PowerShell module
├── scripts/                    # Original scripts (can keep for GitHub Action)
│   ├── deploy.ps1
│   ├── IisDeploy.psm1
│   └── deploy.tests.ps1
├── action.yml                  # GitHub Action (unchanged)
└── README.md                   # Updated with Azure DevOps instructions
```

### 4. Task Script Adaptation
The PowerShell scripts need minor adjustments for Azure DevOps:

**Current (GitHub Action):**
```powershell
run: >
  ${{ github.action_path }}/scripts/deploy.ps1
  -sourceDir ${{ inputs.source-path }}
  -siteName ${{ inputs.website-name }}
  -releaseParentDir ${{ inputs.destination-path }}
  -keep ${{ inputs.number-to-keep }}
```

**Azure DevOps Task:**
```powershell
# In IisDeployTask/deploy.ps1
[CmdletBinding()]
param()

# Get task inputs from Azure DevOps
$websiteName = Get-VstsInput -Name 'websiteName' -Require
$sourcePath = Get-VstsInput -Name 'sourcePath' -Require
$destinationPath = Get-VstsInput -Name 'destinationPath' -Require
$numberToKeep = Get-VstsInput -Name 'numberToKeep' -AsInt -Default 4

# Import the module from the same directory
$modulePath = Join-Path $PSScriptRoot "IisDeploy.psm1"
Import-Module $modulePath -Force

try {
    Write-Host "Starting deployment for site '$websiteName'"
    
    $nextFolderName = Get-NextFolderName -targetFolder $destinationPath
    $newReleaseDir = Join-Path $destinationPath $nextFolderName
    
    Deploy-Files -sourceDir $sourcePath -destinationDir $newReleaseDir
    
    Move-Site -siteName $websiteName -newPath $newReleaseDir
    
    Cleanup-OldDirectories -targetFolder $destinationPath -keep $numberToKeep
    
    Write-Host "Deployment completed successfully."
}
catch {
    Write-VstsTaskError "An error occurred during deployment: $_"
    exit 1
}
```

### 5. Build Configuration Files

#### `.vscodeignore`
Files to exclude from the packaged extension:
```
.git
.gitignore
.vscode
scripts/
*.tests.ps1
sample-github-azure-deploy.yml
action.yml
node_modules/
*.vsix
```

#### `package.json` (optional, for packaging automation)
```json
{
  "name": "iis-deploy-azdo",
  "version": "1.0.0",
  "description": "Build scripts for IIS Deploy Azure DevOps extension",
  "scripts": {
    "package": "tfx extension create --manifest-globs vss-extension.json",
    "publish": "tfx extension publish --manifest-globs vss-extension.json"
  },
  "devDependencies": {
    "tfx-cli": "^0.15.0"
  }
}
```

### 6. Required Tools

#### TFX CLI (Extension Packaging Tool)
Install globally:
```bash
npm install -g tfx-cli
```

#### Azure Pipelines Task SDK (for PowerShell)
While not strictly required for simple PowerShell tasks, the SDK provides helper functions like `Get-VstsInput`:
```powershell
# Install in task folder
Install-Module -Name VstsTaskSdk -Force
```

Alternative: Use environment variables directly without SDK:
```powershell
$websiteName = $env:INPUT_WEBSITENAME
```

### 7. Icons and Branding

Required icon sizes:
- **Extension icon**: 128x128 PNG (`images/extension-icon.png`)
- **Task icon**: 32x32 PNG (`IisDeployTask/icon.png`)

Suggested icon: Cloud upload icon (matching GitHub Action branding)

### 8. Testing Steps

1. **Package the extension:**
   ```bash
   tfx extension create --manifest-globs vss-extension.json
   ```
   This creates a `.vsix` file.

2. **Upload to Azure DevOps:**
   - Go to https://marketplace.visualstudio.com/manage
   - Create a publisher account (if not exists)
   - Upload the `.vsix` file
   - Share with your Azure DevOps organization

3. **Install in Azure DevOps:**
   - Organization Settings → Extensions
   - Browse marketplace → Find your extension
   - Install it

4. **Test in a pipeline:**
   ```yaml
   steps:
   - task: IisVersionedDeploy@1
     inputs:
       websiteName: 'MyWebsite'
       sourcePath: '$(Build.ArtifactStagingDirectory)/website'
       destinationPath: 'C:\inetpub\website-releases'
       numberToKeep: '2'
   ```

### 9. Documentation Updates

#### README.md
Add a new section for Azure DevOps usage:
```markdown
## Azure DevOps Usage

### Installation
1. Install the extension from the [Azure DevOps Marketplace](link-to-marketplace)
2. Add it to your Azure DevOps organization

### Usage in Azure Pipelines
```yaml
steps:
- task: IisVersionedDeploy@1
  inputs:
    websiteName: 'MyWebsite'
    sourcePath: '$(Build.ArtifactStagingDirectory)/website'
    destinationPath: 'C:\inetpub\website-releases'
    numberToKeep: '2'
```
```

### 10. Publishing Checklist

Before publishing to Azure DevOps Marketplace:

- [ ] Create publisher account on https://marketplace.visualstudio.com
- [ ] Generate unique GUID for task ID (use PowerShell: `[guid]::NewGuid()`)
- [ ] Set proper version numbers
- [ ] Add comprehensive description
- [ ] Include screenshots/GIFs
- [ ] Add proper tags for discoverability
- [ ] Test thoroughly in development environment
- [ ] Review marketplace guidelines
- [ ] Prepare support/issue tracking process
- [ ] Consider adding telemetry/analytics

### 11. Versioning Strategy

Use semantic versioning:
- **Major**: Breaking changes
- **Minor**: New features (backward compatible)
- **Patch**: Bug fixes

Update version in both:
- `vss-extension.json`
- `IisDeployTask/task.json`

### 12. Maintenance Considerations

- **Dual Support**: Maintain both GitHub Action and Azure DevOps Task
- **Shared Code**: Keep PowerShell logic in one place
- **Testing**: Separate test suites for each platform
- **Documentation**: Clear docs for both platforms

## Key Differences: GitHub Actions vs Azure DevOps

| Aspect | GitHub Actions | Azure DevOps Task |
|--------|---------------|-------------------|
| Manifest | `action.yml` | `vss-extension.json` + `task.json` |
| Distribution | Git repository | Marketplace (.vsix package) |
| Inputs | `${{ inputs.name }}` | `Get-VstsInput -Name 'name'` or env vars |
| Script Path | `${{ github.action_path }}` | `$PSScriptRoot` |
| Installation | Reference repo | Install from marketplace |
| Updates | Pull latest from repo | Marketplace updates |

## Estimated Implementation Time

- **Basic setup** (manifest + task files): 2-3 hours
- **Script adaptation**: 1-2 hours
- **Testing**: 2-4 hours
- **Documentation**: 1-2 hours
- **Publishing setup**: 1-2 hours
- **Total**: 7-13 hours

## References

- [Azure DevOps Extension Documentation](https://docs.microsoft.com/en-us/azure/devops/extend/)
- [Build and release task schema](https://raw.githubusercontent.com/Microsoft/azure-pipelines-task-lib/master/tasks.schema.json)
- [Extension manifest reference](https://docs.microsoft.com/en-us/azure/devops/extend/develop/manifest)
- [TFX CLI Documentation](https://github.com/Microsoft/tfs-cli)
- [Azure DevOps Marketplace](https://marketplace.visualstudio.com/azuredevops)

## Conclusion

Converting this GitHub Action to an Azure DevOps Task is straightforward because:
1. The core PowerShell logic is already platform-agnostic
2. The required configuration files are well-documented
3. The extension structure is simple (single task)
4. Azure DevOps has good tooling support (tfx-cli)

The main effort is in creating the configuration files and adapting the input handling for Azure DevOps conventions.
