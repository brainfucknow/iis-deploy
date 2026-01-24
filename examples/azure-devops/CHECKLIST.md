# Azure DevOps Task Implementation Checklist

Use this checklist when implementing the Azure DevOps task extension.

## Prerequisites
- [ ] Node.js installed (for TFX CLI)
- [ ] TFX CLI installed: `npm install -g tfx-cli`
- [ ] Azure DevOps account with permissions to publish extensions
- [ ] Publisher account created at https://marketplace.visualstudio.com/manage
- [ ] Access to Windows machine with IIS for testing

## 1. Publisher Setup
- [ ] Create publisher account on Azure DevOps Marketplace
- [ ] Note your publisher ID (you'll need this in vss-extension.json)
- [ ] Verify publisher account is active

## 2. File Preparation

### Icons
- [ ] Create extension icon: 128x128 PNG
- [ ] Create task icon: 32x32 PNG
- [ ] Save extension icon as `images/extension-icon.png`
- [ ] Save task icon as `images/task-icon.png`
- [ ] Copy task icon to `IisDeployTask/icon.png`

### Directory Structure
- [ ] Create `images/` directory
- [ ] Create `IisDeployTask/` directory
- [ ] Copy example files from `examples/azure-devops/`

### Configuration Files
- [ ] Copy `vss-extension.json` to root
  - [ ] Update `publisher` field with your publisher ID
  - [ ] Update version if needed
  - [ ] Verify all links point to correct repository
- [ ] Copy `task.json` to `IisDeployTask/`
  - [ ] Keep the existing GUID (ba04148c-1732-4f46-b3b3-7fc57add9bf9)
  - [ ] Update `author` if desired
  - [ ] Verify version matches vss-extension.json
- [ ] Copy `package.json` to root
  - [ ] Update publisher name in scripts if needed
- [ ] Copy `.vscodeignore` to root

### Scripts
- [ ] Choose deployment script approach:
  - [ ] **Option A**: Use `deploy.ps1` (with VstsTaskSdk)
    - [ ] Download VstsTaskSdk module
    - [ ] Place in `IisDeployTask/ps_modules/VstsTaskSdk/`
  - [ ] **Option B**: Use `deploy-simple.ps1` (no dependencies)
    - [ ] Copy as `IisDeployTask/deploy.ps1`
- [ ] Copy `IisDeploy.psm1` to `IisDeployTask/`
  - `cp scripts/IisDeploy.psm1 IisDeployTask/`

## 3. Build and Package

### Install Dependencies
- [ ] Run `npm install` in root directory
- [ ] Verify TFX CLI is available: `tfx --version`

### Package Extension
- [ ] Run `npm run package` or `tfx extension create --manifest-globs vss-extension.json`
- [ ] Verify `.vsix` file is created
- [ ] Check the file size (should be < 50MB)

## 4. Testing

### Local Script Testing (Optional)
- [ ] Test PowerShell scripts locally:
  ```powershell
  cd IisDeployTask
  $env:INPUT_WEBSITENAME = "TestSite"
  $env:INPUT_SOURCEPATH = "C:\test\source"
  $env:INPUT_DESTINATIONPATH = "C:\test\destination"
  $env:INPUT_NUMBERTOKEEP = "4"
  .\deploy.ps1
  ```
- [ ] Verify deployment works as expected
- [ ] Test with various input combinations

### Extension Validation
- [ ] Validate extension manifest: `tfx extension validate --manifest-globs vss-extension.json`
- [ ] Check for any validation errors or warnings
- [ ] Review the extension contents

## 5. Publishing to Marketplace

### Upload Extension
- [ ] Go to https://marketplace.visualstudio.com/manage
- [ ] Click "New extension" → "Azure DevOps"
- [ ] Upload the `.vsix` file
- [ ] Fill in required information
- [ ] Mark as "Private" for initial testing

### Share with Organization
- [ ] In marketplace management, find your extension
- [ ] Click "Share/Unshare"
- [ ] Enter your Azure DevOps organization name
- [ ] Confirm the extension is shared

## 6. Installation in Azure DevOps

### Install Extension
- [ ] Go to Azure DevOps organization settings
- [ ] Navigate to Extensions → Shared tab
- [ ] Find "IIS Versioned Deploy"
- [ ] Click Install
- [ ] Select organization/project
- [ ] Confirm installation

### Verify Installation
- [ ] Refresh Azure DevOps
- [ ] Create or edit a pipeline
- [ ] Search for "IIS" in task search
- [ ] Verify "IIS Versioned Deploy" appears

## 7. Pipeline Testing

### Create Test Pipeline
- [ ] Create a new pipeline or use existing
- [ ] Add the IIS Versioned Deploy task:
  ```yaml
  - task: IisVersionedDeploy@1
    inputs:
      websiteName: 'TestWebsite'
      sourcePath: '$(Build.ArtifactStagingDirectory)/test'
      destinationPath: 'C:\test\releases'
      numberToKeep: '2'
  ```
- [ ] Use a test/dev environment first

### Run and Validate
- [ ] Run the pipeline
- [ ] Check task logs for errors
- [ ] Verify files are deployed correctly
- [ ] Verify IIS website points to new directory
- [ ] Check that old directories are cleaned up
- [ ] Test with different input values

### Edge Case Testing
- [ ] Test with non-existent source path (should fail)
- [ ] Test with non-existent IIS site (should fail)
- [ ] Test with numberToKeep = 1 (should keep only latest)
- [ ] Test with special characters in paths
- [ ] Test with very large deployments

## 8. Documentation

### Update Extension Description
- [ ] Add screenshots to marketplace listing
- [ ] Write detailed description
- [ ] Add usage examples
- [ ] List requirements (Windows, IIS, PowerShell)
- [ ] Add troubleshooting section

### Repository Documentation
- [ ] Update main README with Azure DevOps section (already done)
- [ ] Create CHANGELOG.md for version tracking
- [ ] Document known issues if any
- [ ] Add badges for marketplace link

## 9. Public Release (When Ready)

### Pre-release Checks
- [ ] Thoroughly tested in multiple environments
- [ ] Documentation is complete
- [ ] Screenshots are high quality
- [ ] Version number follows semantic versioning
- [ ] CHANGELOG is updated

### Make Public
- [ ] In marketplace, change visibility to "Public"
- [ ] Add appropriate tags for searchability
- [ ] Set pricing (free)
- [ ] Add support/contact information
- [ ] Submit for review (if required)

### Announcement
- [ ] Announce on relevant channels
- [ ] Update repository README with marketplace link
- [ ] Create GitHub release
- [ ] Share with community

## 10. Maintenance

### Version Updates
- [ ] When updating:
  - [ ] Update version in vss-extension.json
  - [ ] Update version in task.json
  - [ ] Update version in package.json
  - [ ] Update CHANGELOG.md
  - [ ] Repackage and republish

### Issue Tracking
- [ ] Set up issue tracker (GitHub Issues)
- [ ] Monitor marketplace reviews
- [ ] Respond to user feedback
- [ ] Fix bugs promptly
- [ ] Consider feature requests

### Testing Matrix
- [ ] Test on different Windows Server versions
- [ ] Test with different IIS versions
- [ ] Test with different PowerShell versions
- [ ] Test in different Azure DevOps deployment scenarios

## Troubleshooting Reference

Common issues and solutions:

| Issue | Solution |
|-------|----------|
| "Publisher not found" | Create publisher at marketplace.visualstudio.com/manage |
| "Invalid GUID in task.json" | Use the GUID provided in example: ba04148c-1732-4f46-b3b3-7fc57add9bf9 |
| "Task not found" | Refresh Azure DevOps, verify extension is installed |
| "Icon not found" | Ensure icons exist at specified paths and are correct size |
| "PowerShell script failed" | Check agent has IIS installed and proper permissions |
| "Module not found" | For Option A, ensure VstsTaskSdk is in task folder |
| "Permission denied" | Agent service account needs IIS admin permissions |

## Estimated Time

| Phase | Time |
|-------|------|
| Prerequisites & Setup | 30-60 min |
| File Preparation | 1-2 hours |
| Icon Creation | 30-60 min |
| Build & Package | 15-30 min |
| Testing | 2-4 hours |
| Publishing | 30-60 min |
| Documentation | 1-2 hours |
| **Total** | **6-11 hours** |

## Success Criteria

- [ ] Extension packages without errors
- [ ] Extension installs in Azure DevOps
- [ ] Task appears in pipeline editor
- [ ] Task successfully deploys to IIS
- [ ] All inputs work as expected
- [ ] Error handling works correctly
- [ ] Documentation is clear and complete
- [ ] Public marketplace listing (if applicable)

## Notes

- Start with private extension for testing
- Use a development/test Azure DevOps organization first
- Keep the GitHub Action and Azure DevOps Task in sync
- Consider setting up CI/CD for automatic extension updates
- Monitor marketplace analytics after release

---

**Remember**: This is a checklist for implementing the plan. The plan itself is complete - this is for execution.
