# Azure DevOps Task Implementation Guide

This directory contains example files needed to create an Azure DevOps task extension from the IIS Deploy GitHub Action.

## Files in this directory

### Configuration Files
- **vss-extension.json** - Extension manifest (defines the extension metadata)
- **task.json** - Task definition (defines task inputs, outputs, and execution)
- **package.json** - Node.js package file for build automation
- **.vscodeignore** - Files to exclude from the packaged extension

### Script Files
- **deploy.ps1** - Main deployment script adapted for Azure DevOps (using VstsTaskSdk)
- **deploy-simple.ps1** - Alternative deployment script without SDK dependency (using environment variables)

### Example Files
- **azure-pipelines-example.yml** - Example Azure Pipeline using the IIS Deploy task

## Implementation Steps

### 1. Prerequisites

Install required tools:
```bash
# Install Node.js (if not already installed)
# Download from https://nodejs.org/

# Install TFX CLI globally
npm install -g tfx-cli
```

### 2. Directory Structure

Create the following structure in your repository:

```
iis-deploy/
├── vss-extension.json          # Copy from examples/azure-devops/vss-extension.json
├── .vscodeignore               # Copy from examples/azure-devops/.vscodeignore
├── package.json                # Copy from examples/azure-devops/package.json
├── images/
│   ├── extension-icon.png      # Create 128x128 PNG icon
│   └── task-icon.png           # Create 32x32 PNG icon
└── IisDeployTask/
    ├── task.json               # Copy from examples/azure-devops/task.json
    ├── icon.png                # Copy task-icon.png here
    ├── deploy.ps1              # Choose deploy.ps1 or deploy-simple.ps1
    └── IisDeploy.psm1          # Copy from scripts/IisDeploy.psm1
```

### 3. Configuration

#### Update vss-extension.json
1. Change `publisher` to your Azure DevOps publisher ID
2. Update version number as needed
3. Verify links and branding

#### Update task.json
1. The `id` field contains a GUID that uniquely identifies this task
2. Verify the version number
3. Update `author` field if needed

### 4. Icons

Create two icons:
- **Extension icon**: 128x128 pixels, saved as `images/extension-icon.png`
- **Task icon**: 32x32 pixels, saved as `images/task-icon.png` and copied to `IisDeployTask/icon.png`

Suggested icon style: Cloud upload or deployment icon (consistent with GitHub Action branding)

### 5. Choose Deployment Script Approach

You have two options for the deployment script:

**Option A: Using VstsTaskSdk (Recommended)**
- Copy `deploy.ps1` to `IisDeployTask/deploy.ps1`
- Provides better integration with Azure Pipelines
- Requires including VstsTaskSdk module in the task folder
- Download SDK: https://github.com/microsoft/azure-pipelines-task-lib

**Option B: Using Environment Variables (Simpler)**
- Copy `deploy-simple.ps1` to `IisDeployTask/deploy.ps1`
- No external dependencies
- Uses environment variables directly
- Easier to maintain

### 6. Copy PowerShell Module

Copy the deployment module to the task folder:
```bash
cp scripts/IisDeploy.psm1 IisDeployTask/IisDeploy.psm1
```

### 7. Build the Extension

Install dependencies:
```bash
npm install
```

Package the extension:
```bash
npm run package
```

This creates a `.vsix` file (e.g., `your-publisher-id.iis-versioned-deploy-1.0.0.vsix`)

### 8. Test the Extension

#### Local Testing (Optional)
You can test the PowerShell scripts locally before packaging:
```powershell
cd IisDeployTask
$env:INPUT_WEBSITENAME = "TestSite"
$env:INPUT_SOURCEPATH = "C:\path\to\source"
$env:INPUT_DESTINATIONPATH = "C:\path\to\destination"
$env:INPUT_NUMBERTOKEEP = "4"
.\deploy.ps1
```

#### Upload to Azure DevOps Marketplace

1. Go to https://marketplace.visualstudio.com/manage
2. Create a publisher account (if you don't have one)
3. Click "New extension" → "Azure DevOps"
4. Upload the `.vsix` file
5. Fill in the required information
6. Publish as "Private" initially for testing

#### Share with Your Organization

1. In the marketplace management page, find your extension
2. Click "Share/Unshare"
3. Enter your Azure DevOps organization name
4. The extension will now be available in your organization

#### Install in Azure DevOps

1. Go to your Azure DevOps organization
2. Organization Settings → Extensions
3. Click "Shared" tab
4. Find "IIS Versioned Deploy" and click "Install"

### 9. Use in Azure Pipelines

Add the task to your pipeline YAML:

```yaml
steps:
- task: IisVersionedDeploy@1
  inputs:
    websiteName: 'MyWebsite'
    sourcePath: '$(Build.ArtifactStagingDirectory)/website'
    destinationPath: 'C:\inetpub\website-releases'
    numberToKeep: '3'
```

Or use the visual designer to add the "IIS Versioned Deploy" task.

### 10. Publishing to Public Marketplace

Once you've tested the extension:

1. Update the extension to "Public" in the marketplace
2. Add screenshots and detailed description
3. Add proper tags for discoverability
4. Respond to user feedback and issues

## Troubleshooting

### Extension validation fails
- Ensure all required fields in `vss-extension.json` are filled
- Check that icon files exist and are the correct size
- Verify the `task.json` has a valid GUID

### Task not found after installation
- Refresh the Azure DevOps page
- Check that the extension is installed in your organization
- Verify the task name and version in the YAML

### PowerShell errors during execution
- Check agent logs for detailed error messages
- Ensure the agent has PowerShell and WebAdministration module
- Verify IIS is installed on the agent
- Check that the website exists in IIS

### Permission issues
- Ensure the agent service account has permissions to:
  - Read from source path
  - Write to destination path
  - Modify IIS configuration

## Maintaining Both GitHub Action and Azure DevOps Task

To maintain both platforms from the same repository:

1. Keep the original `action.yml` and `scripts/` directory for GitHub Actions
2. Create the Azure DevOps structure alongside (not replacing)
3. Share the `IisDeploy.psm1` module between both
4. Keep tests in `scripts/deploy.tests.ps1`
5. Update both when making changes to core functionality

## Version Management

When releasing updates:

1. Update version in `vss-extension.json`
2. Update version in `IisDeployTask/task.json`
3. Update version in `package.json`
4. Run `npm run package` to create new `.vsix`
5. Upload new version to marketplace
6. Users will be prompted to update

## Resources

- [Azure DevOps Extension Documentation](https://docs.microsoft.com/en-us/azure/devops/extend/)
- [Task Schema Reference](https://raw.githubusercontent.com/Microsoft/azure-pipelines-task-lib/master/tasks.schema.json)
- [Extension Manifest Reference](https://docs.microsoft.com/en-us/azure/devops/extend/develop/manifest)
- [TFX CLI Documentation](https://github.com/Microsoft/tfs-cli)
- [Azure Pipelines Task SDK (PowerShell)](https://github.com/microsoft/azure-pipelines-task-lib/tree/master/powershell)

## Summary

This guide provides all the necessary files and instructions to create an Azure DevOps extension from the IIS Deploy GitHub Action. The main steps are:

1. Set up directory structure
2. Copy and adapt configuration files
3. Create icons
4. Copy PowerShell scripts
5. Package with TFX CLI
6. Upload to marketplace
7. Install and test

The extension can coexist with the GitHub Action in the same repository, allowing users on both platforms to benefit from the deployment functionality.
