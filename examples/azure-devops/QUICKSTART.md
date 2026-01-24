# Quick Start: Azure DevOps Task

This is a quick reference for converting the IIS Deploy GitHub Action to an Azure DevOps task. For detailed information, see [AZURE_DEVOPS_TASK_PLAN.md](../AZURE_DEVOPS_TASK_PLAN.md).

## What You Need

1. **TFX CLI**: `npm install -g tfx-cli`
2. **Azure DevOps Publisher Account**: Create at https://marketplace.visualstudio.com/manage
3. **Icons**: 128x128 (extension) and 32x32 (task) PNG files

## Quick Setup

### 1. Create Directory Structure
```
iis-deploy/
├── vss-extension.json          # Extension manifest
├── .vscodeignore               # Exclusion list
├── images/
│   ├── extension-icon.png      # 128x128 icon
│   └── task-icon.png           # 32x32 icon
└── IisDeployTask/
    ├── task.json               # Task definition
    ├── icon.png                # 32x32 icon (copy)
    ├── deploy.ps1              # Deployment script
    └── IisDeploy.psm1          # PowerShell module
```

### 2. Copy Example Files
```bash
# From repository root
cp examples/azure-devops/vss-extension.json .
cp examples/azure-devops/.vscodeignore .
cp examples/azure-devops/package.json .

mkdir -p IisDeployTask
cp examples/azure-devops/task.json IisDeployTask/
cp examples/azure-devops/deploy-simple.ps1 IisDeployTask/deploy.ps1
cp scripts/IisDeploy.psm1 IisDeployTask/
```

### 3. Update Configuration

**vss-extension.json:**
- Change `publisher` to your publisher ID
- Update version if needed

**task.json:**
- The GUID is already unique
- Update `author` if desired

### 4. Create Icons
- Create or use existing icons
- Save as `images/extension-icon.png` (128x128)
- Save as `images/task-icon.png` (32x32)
- Copy task icon: `cp images/task-icon.png IisDeployTask/icon.png`

### 5. Package
```bash
npm install
tfx extension create --manifest-globs vss-extension.json
```

This creates a `.vsix` file.

### 6. Upload to Marketplace
1. Go to https://marketplace.visualstudio.com/manage
2. Upload the `.vsix` file
3. Share with your organization
4. Install in Azure DevOps organization

### 7. Use in Pipeline
```yaml
steps:
- task: IisVersionedDeploy@1
  inputs:
    websiteName: 'MyWebsite'
    sourcePath: '$(Build.ArtifactStagingDirectory)/website'
    destinationPath: 'C:\inetpub\website-releases'
    numberToKeep: '3'
```

## Key Files Explained

| File | Purpose |
|------|---------|
| `vss-extension.json` | Defines the extension (name, publisher, version) |
| `task.json` | Defines the task (inputs, execution) |
| `.vscodeignore` | Files to exclude from package |
| `deploy.ps1` | PowerShell script that runs the deployment |
| `IisDeploy.psm1` | Shared deployment logic |

## Differences from GitHub Action

| Aspect | GitHub Action | Azure DevOps Task |
|--------|---------------|-------------------|
| **Manifest** | `action.yml` | `vss-extension.json` + `task.json` |
| **Distribution** | Git repo | Marketplace (.vsix) |
| **Inputs** | `${{ inputs.name }}` | Environment variables |
| **Installation** | Reference repo | Install from marketplace |

## Troubleshooting

**"Publisher not found"**: Create publisher at https://marketplace.visualstudio.com/manage

**"Task not found"**: Refresh Azure DevOps, ensure extension is installed

**"Permission denied"**: Agent needs IIS admin permissions

**Packaging fails**: Check that all files exist, especially icons

## Next Steps

- Test thoroughly in dev environment
- Add screenshots to marketplace listing
- Consider adding telemetry
- Set up CI/CD for extension updates

## Resources

- 📖 [Detailed Plan](../AZURE_DEVOPS_TASK_PLAN.md)
- 📖 [Implementation Guide](README.md)
- 🔗 [Azure DevOps Extension Docs](https://docs.microsoft.com/en-us/azure/devops/extend/)
- 🔗 [TFX CLI Docs](https://github.com/Microsoft/tfs-cli)
