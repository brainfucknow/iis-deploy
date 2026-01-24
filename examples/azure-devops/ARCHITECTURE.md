# Architecture Overview: Azure DevOps Task

This document explains the architecture and flow of the Azure DevOps task extension.

## Extension Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    Azure DevOps Extension                    │
│                   (Published to Marketplace)                 │
├─────────────────────────────────────────────────────────────┤
│                                                               │
│  vss-extension.json                                          │
│  ├─ Extension Metadata                                       │
│  ├─ Publisher Info                                           │
│  ├─ Version                                                  │
│  └─ References to Task                                       │
│                                                               │
│  ┌───────────────────────────────────────────────────────┐  │
│  │           IisDeployTask/ (Task Folder)                │  │
│  │                                                         │  │
│  │  task.json                                             │  │
│  │  ├─ Task ID (GUID)                                     │  │
│  │  ├─ Task Inputs Definition                            │  │
│  │  └─ Execution: PowerShell3                            │  │
│  │                                                         │  │
│  │  deploy.ps1 (Entry Point)                             │  │
│  │  ├─ Gets inputs from Azure DevOps                     │  │
│  │  ├─ Calls IisDeploy.psm1 functions                    │  │
│  │  └─ Handles errors and logging                        │  │
│  │                                                         │  │
│  │  IisDeploy.psm1 (Core Logic)                          │  │
│  │  ├─ Get-NextFolderName                                │  │
│  │  ├─ Deploy-Files                                      │  │
│  │  ├─ Move-Site                                         │  │
│  │  └─ Cleanup-OldDirectories                            │  │
│  │                                                         │  │
│  │  icon.png (32x32)                                      │  │
│  └───────────────────────────────────────────────────────┘  │
│                                                               │
│  images/                                                     │
│  ├─ extension-icon.png (128x128)                            │
│  └─ task-icon.png (32x32)                                   │
└─────────────────────────────────────────────────────────────┘
```

## Runtime Flow

```
┌─────────────────────────────────────────────────────────────┐
│                    Azure Pipeline Execution                  │
└─────────────────────────────────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────┐
│  Pipeline YAML                                               │
│  - task: IisVersionedDeploy@1                               │
│    inputs:                                                   │
│      websiteName: 'MyWebsite'                               │
│      sourcePath: '$(Build.ArtifactStagingDirectory)'       │
│      destinationPath: 'C:\inetpub\releases'                │
│      numberToKeep: '3'                                      │
└─────────────────────────────────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────┐
│  Azure Pipelines Agent (Windows)                            │
│  - Resolves task by ID                                      │
│  - Downloads task from marketplace                          │
│  - Sets environment variables from inputs                   │
│  - Executes: powershell.exe deploy.ps1                     │
└─────────────────────────────────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────┐
│  deploy.ps1                                                  │
│  1. Get-VstsInput (or read env vars)                        │
│  2. Import-Module IisDeploy.psm1                           │
│  3. Call deployment functions                               │
└─────────────────────────────────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────┐
│  IisDeploy.psm1                                             │
│                                                              │
│  ┌────────────────────────────────────────────────┐        │
│  │ 1. Get-NextFolderName                          │        │
│  │    └─> Determines next version (r_X)          │        │
│  └────────────────────────────────────────────────┘        │
│                   │                                         │
│                   ▼                                         │
│  ┌────────────────────────────────────────────────┐        │
│  │ 2. Deploy-Files                                │        │
│  │    ├─> Creates new directory                  │        │
│  │    └─> Copies files                           │        │
│  └────────────────────────────────────────────────┘        │
│                   │                                         │
│                   ▼                                         │
│  ┌────────────────────────────────────────────────┐        │
│  │ 3. Move-Site                                   │        │
│  │    └─> Updates IIS physical path              │        │
│  └────────────────────────────────────────────────┘        │
│                   │                                         │
│                   ▼                                         │
│  ┌────────────────────────────────────────────────┐        │
│  │ 4. Cleanup-OldDirectories                      │        │
│  │    └─> Removes old versions                   │        │
│  └────────────────────────────────────────────────┘        │
└─────────────────────────────────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────┐
│  IIS Server                                                  │
│  C:\inetpub\releases\                                       │
│  ├─ r_3/                                                    │
│  ├─ r_4/                                                    │
│  └─ r_5/  ◄── IIS website points here                      │
└─────────────────────────────────────────────────────────────┘
```

## Comparison: GitHub Action vs Azure DevOps Task

### File Structure

```
GitHub Action                    Azure DevOps Task
─────────────────                ──────────────────
action.yml                       vss-extension.json
                                 ├─ IisDeployTask/
                                 │  ├─ task.json
                                 │  ├─ deploy.ps1
                                 │  ├─ IisDeploy.psm1
                                 │  └─ icon.png
                                 └─ images/
                                    ├─ extension-icon.png
                                    └─ task-icon.png
scripts/
├─ deploy.ps1
└─ IisDeploy.psm1
```

### Input Handling

```
┌────────────────────────────────────────────────────────────┐
│                      GitHub Action                          │
├────────────────────────────────────────────────────────────┤
│ YAML:                                                       │
│   inputs:                                                   │
│     website-name: 'MyWebsite'                              │
│                                                             │
│ Script Access:                                             │
│   ${{ github.action_path }}/scripts/deploy.ps1            │
│   -siteName ${{ inputs.website-name }}                    │
└────────────────────────────────────────────────────────────┘

┌────────────────────────────────────────────────────────────┐
│                   Azure DevOps Task                         │
├────────────────────────────────────────────────────────────┤
│ YAML:                                                       │
│   inputs:                                                   │
│     websiteName: 'MyWebsite'                               │
│                                                             │
│ Script Access:                                             │
│   Option A: Get-VstsInput -Name 'websiteName'            │
│   Option B: $env:INPUT_WEBSITENAME                        │
└────────────────────────────────────────────────────────────┘
```

### Distribution Flow

```
GitHub Action:
User → GitHub Repo → action.yml → scripts/

Azure DevOps Task:
Developer → Package (.vsix) → Marketplace → User installs → Task available
```

## Two Implementation Approaches

### Option A: Using VstsTaskSdk

```
┌─────────────────────────────────────────────────┐
│  deploy.ps1                                      │
│                                                  │
│  Import-Module VstsTaskSdk                      │
│  $input = Get-VstsInput -Name 'websiteName'    │
│                                                  │
│  Pros:                                          │
│  ✓ Better Azure DevOps integration             │
│  ✓ Helper functions for logging                │
│  ✓ Consistent with Microsoft examples          │
│                                                  │
│  Cons:                                          │
│  ✗ Additional dependency to include            │
│  ✗ Slightly larger package size                │
└─────────────────────────────────────────────────┘
```

### Option B: Using Environment Variables

```
┌─────────────────────────────────────────────────┐
│  deploy.ps1                                      │
│                                                  │
│  $input = $env:INPUT_WEBSITENAME                │
│                                                  │
│  Pros:                                          │
│  ✓ No external dependencies                    │
│  ✓ Simpler to maintain                         │
│  ✓ Smaller package size                        │
│                                                  │
│  Cons:                                          │
│  ✗ Manual error handling                       │
│  ✗ Less integrated with Azure DevOps          │
└─────────────────────────────────────────────────┘
```

## Deployment Scenario Example

```
1. Developer commits code
   ├─> Azure Pipeline triggered
   │
2. Build stage
   ├─> Code compiled
   ├─> Tests run
   └─> Artifacts created
   │
3. Deploy stage (IIS Versioned Deploy task)
   │
   ├─> Download artifacts
   │
   ├─> IisVersionedDeploy@1 executes
   │   │
   │   ├─> Current state: C:\inetpub\releases\
   │   │   ├─ r_1/  (old)
   │   │   ├─ r_2/  (old)
   │   │   └─ r_3/  ◄── IIS currently points here
   │   │
   │   ├─> Create r_4/
   │   ├─> Copy new files to r_4/
   │   ├─> Update IIS to point to r_4/
   │   │
   │   └─> New state: C:\inetpub\releases\
   │       ├─ r_2/
   │       ├─ r_3/
   │       └─ r_4/  ◄── IIS now points here
   │
   └─> Deployment complete (r_1 removed, kept only 3)
```

## Security Considerations

```
┌──────────────────────────────────────────────────┐
│  Required Permissions                             │
├──────────────────────────────────────────────────┤
│                                                   │
│  Agent Service Account needs:                    │
│  • Read access to source path                   │
│  • Write access to destination path             │
│  • IIS administration permissions               │
│  • WebAdministration module                     │
│                                                   │
│  Best Practice:                                  │
│  • Use dedicated service account                │
│  • Principle of least privilege                 │
│  • Audit access regularly                       │
└──────────────────────────────────────────────────┘
```

## Versioning Strategy

```
vss-extension.json:     task.json:
version: "1.2.3"        version: {
                          Major: 1,
                          Minor: 2,
                          Patch: 3
                        }

Used in YAML as:
- task: IisVersionedDeploy@1    ← Major version only
  inputs: ...

Azure DevOps automatically uses the latest patch/minor
within the specified major version.
```

## Error Handling Flow

```
┌─────────────────────────────────────────────────┐
│  deploy.ps1                                      │
│                                                  │
│  try {                                          │
│    Deploy-Files                                 │
│  }                                              │
│  catch {                                        │
│    Write-VstsTaskError (Option A)              │
│    Write-Host "##vso[task.logissue]" (Option B)│
│    Exit 1                                       │
│  }                                              │
└─────────────────────────────────────────────────┘
         │
         ▼
┌─────────────────────────────────────────────────┐
│  Azure Pipelines                                 │
│  • Marks task as failed                         │
│  • Stops pipeline execution                     │
│  • Displays error in logs                       │
│  • Sends notifications (if configured)          │
└─────────────────────────────────────────────────┘
```

## Summary

The Azure DevOps task is architecturally similar to the GitHub Action but with:
- Different packaging format (.vsix vs git repository)
- Different input mechanism (environment variables vs action inputs)
- Additional metadata files (vss-extension.json, task.json)
- Marketplace distribution vs repository reference

The core deployment logic in `IisDeploy.psm1` remains **unchanged** and is shared between both implementations.
