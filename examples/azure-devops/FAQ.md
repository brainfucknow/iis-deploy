# Frequently Asked Questions (FAQ)

Common questions about creating an Azure DevOps task from this GitHub Action.

## General Questions

### Q: Can I use both the GitHub Action and Azure DevOps Task in the same repository?
**A:** Yes! They can coexist. The GitHub Action uses `action.yml` and `scripts/`, while the Azure DevOps Task uses `vss-extension.json` and `IisDeployTask/`. They can share the same `IisDeploy.psm1` core logic.

### Q: How much effort is required to convert the GitHub Action to an Azure DevOps Task?
**A:** Approximately 6-11 hours for a complete implementation:
- File setup: 1-2 hours
- Testing: 2-4 hours
- Documentation: 1-2 hours
- Publishing: 1-2 hours

The core deployment logic doesn't need changes.

### Q: Do I need to be a developer to create this extension?
**A:** Basic knowledge is helpful but not required. You need to:
- Copy/modify JSON configuration files
- Run command-line tools (npm, tfx-cli)
- Upload files to the marketplace
- Test in Azure DevOps

The provided examples have everything you need.

### Q: What's the difference between the GitHub Action and Azure DevOps Task?
**A:** 
- **GitHub Action**: Runs in GitHub Actions workflows, configured via `action.yml`, distributed via git
- **Azure DevOps Task**: Runs in Azure Pipelines, configured via `task.json` + `vss-extension.json`, distributed via marketplace

The deployment logic is identical.

## Technical Questions

### Q: Which deployment script should I use - deploy.ps1 or deploy-simple.ps1?
**A:** 
- **deploy.ps1** (with VstsTaskSdk): Better integration, more features, but requires SDK
- **deploy-simple.ps1** (env variables): Simpler, no dependencies, easier to maintain

For most users, **deploy-simple.ps1** is recommended. It's easier and works perfectly.

### Q: What is the task.json GUID and can I change it?
**A:** The GUID (`ba04148c-1732-4f46-b3b3-7fc57add9bf9`) uniquely identifies this task in Azure DevOps. 
- Keep it as-is if publishing publicly
- Generate a new one only if forking for private use: `[guid]::NewGuid()`

### Q: Why do I need both vss-extension.json and task.json?
**A:**
- **vss-extension.json**: Defines the extension (the package you publish)
- **task.json**: Defines the task (what runs in the pipeline)

One extension can contain multiple tasks. In our case, it contains one task.

### Q: Do I need Node.js if the task uses PowerShell?
**A:** Yes, but only for packaging. Node.js is needed for:
- Installing TFX CLI (the packaging tool)
- Running `npm run package`

The actual task runs PowerShell only - Node.js is not needed on the agent.

### Q: What PowerShell version is required?
**A:** PowerShell 3.0 or higher (specified in task.json). Most Windows servers have PowerShell 5.1+.

### Q: Do I need the WebAdministration module?
**A:** Yes, it's required to interact with IIS. It comes pre-installed with IIS on Windows Server.

## Publishing Questions

### Q: How much does it cost to publish an extension?
**A:** Publishing to the Azure DevOps Marketplace is **free**. You just need a Microsoft account.

### Q: Can I make the extension private?
**A:** Yes! You can:
1. Publish as "Private" (only you see it)
2. Share with specific organizations
3. Make it "Public" (everyone can install)

Start with Private for testing.

### Q: How do I create a publisher account?
**A:** 
1. Go to https://marketplace.visualstudio.com/manage
2. Click "Create Publisher"
3. Choose a unique publisher ID (e.g., "yourcompany")
4. This ID goes in the `publisher` field of vss-extension.json

### Q: How long does marketplace approval take?
**A:** Private extensions are instant. Public extensions may need review (usually 1-2 days).

### Q: Can I update an existing extension?
**A:** Yes! Just:
1. Update version numbers in vss-extension.json and task.json
2. Repackage: `npm run package`
3. Upload new .vsix file to marketplace
4. Users will be notified of updates

### Q: What if my publisher ID changes?
**A:** You'll need to:
1. Update `publisher` in vss-extension.json
2. Repackage and republish
3. Users will need to uninstall old and install new

Publisher ID should be permanent - choose carefully!

## Icon Questions

### Q: What icon should I use?
**A:** The GitHub Action uses an "upload-cloud" icon. You can:
- Create a similar icon
- Use a free icon from sites like flaticon.com (check license)
- Design your own
- Use IIS logo (check Microsoft's trademark guidelines)

### Q: What are the exact icon requirements?
**A:**
- **Extension icon**: 128x128 pixels, PNG format
- **Task icon**: 32x32 pixels, PNG format
- Transparent background recommended
- Simple, recognizable design

### Q: Where can I find free icons?
**A:**
- [Flaticon](https://www.flaticon.com/) (check license)
- [Noun Project](https://thenounproject.com/)
- [Icons8](https://icons8.com/)
- [Feather Icons](https://feathericons.com/)

Search for: "cloud upload", "deploy", "server", "IIS"

### Q: Can I skip the icons?
**A:** No, they're required. Use placeholder icons initially:
- Create solid color squares
- Add text "IIS" in center
- Refine later

## Testing Questions

### Q: How do I test the extension before publishing?
**A:** 
1. Package as private extension
2. Share with test organization
3. Install in test organization
4. Create test pipeline
5. Run and verify
6. Fix issues and repackage

### Q: Do I need a test IIS server?
**A:** Yes, for full testing. You need:
- Windows Server with IIS
- Self-hosted Azure Pipelines agent
- Test website in IIS
- Test source files to deploy

### Q: Can I test the PowerShell scripts without Azure DevOps?
**A:** Yes! See the CHECKLIST.md "Local Script Testing" section. Set environment variables and run `deploy.ps1` manually.

### Q: What if the task fails in Azure Pipelines?
**A:** Check:
1. Agent logs (detailed error messages)
2. PowerShell execution policy
3. IIS permissions for agent account
4. Source and destination paths exist
5. Website exists in IIS

## Maintenance Questions

### Q: How do I handle user issues/bugs?
**A:** 
1. Enable GitHub Issues for bug reports
2. Monitor marketplace reviews
3. Provide clear reproduction steps
4. Fix and release new version
5. Notify users of fix

### Q: Should I version both files together?
**A:** Yes! Keep versions in sync:
- vss-extension.json: "1.0.0"
- task.json: { Major: 1, Minor: 0, Patch: 0 }
- package.json: "1.0.0"

### Q: What's the versioning strategy?
**A:** Use Semantic Versioning:
- **Major (1.x.x)**: Breaking changes
- **Minor (x.1.x)**: New features (backward compatible)
- **Patch (x.x.1)**: Bug fixes

Users specify major version in YAML: `IisVersionedDeploy@1`

### Q: How do users get updates?
**A:** When you publish a new version with the same major version, Azure DevOps automatically uses it. Users don't need to change their YAML.

Example: User has `@1`, you publish 1.0.1 → 1.0.2 → 1.1.0, they automatically get all updates.

### Q: Can I maintain both GitHub Action and Azure DevOps Task?
**A:** Yes, it's recommended:
1. Share core logic (`IisDeploy.psm1`)
2. Keep separate entry points (`action.yml` vs `task.json`)
3. Test both platforms
4. Document both in README

## Advanced Questions

### Q: Can I add more tasks to the same extension?
**A:** Yes! Create additional task folders (e.g., `IisBackupTask/`, `IisRollbackTask/`) and reference them in vss-extension.json `contributions` array.

### Q: Can I add UI for the task?
**A:** The basic UI is generated from task.json inputs. For custom UI, you need to create an HTML/TypeScript custom UI (more complex).

### Q: How do I add telemetry/analytics?
**A:** 
- Azure DevOps provides basic usage stats
- For custom telemetry, integrate Application Insights in PowerShell
- Be transparent about data collection

### Q: Can I monetize the extension?
**A:** Azure DevOps Marketplace supports paid extensions, but it's complex. Most deployment extensions are free.

### Q: How do I support multiple languages?
**A:** Create `task.loc.json` files for each language. See [Azure DevOps localization docs](https://docs.microsoft.com/en-us/azure/devops/extend/develop/localization).

### Q: Can the task run on Linux agents?
**A:** No, this task requires:
- Windows operating system
- IIS (Windows-only)
- PowerShell (works on Linux, but IIS doesn't)

Specify `platforms: ["windows"]` in task.json execution section.

### Q: How do I debug the task during development?
**A:** 
1. Add verbose logging: `Write-Host "##vso[task.debug]message"`
2. Test scripts locally with env variables
3. Use PowerShell debugger: `Set-PSBreakpoint`
4. Check agent diagnostic logs in Azure DevOps

### Q: Can I use TypeScript/Node.js instead of PowerShell?
**A:** Yes, Azure DevOps supports Node-based tasks. However, IIS interaction requires PowerShell/C#, so PowerShell is the natural choice.

## Comparison Questions

### Q: Why choose Azure DevOps Task over GitHub Action?
**A:** Choose Azure DevOps Task if:
- You use Azure Pipelines
- You need marketplace distribution
- You want centralized extension management
- Your organization is on Azure DevOps

### Q: Can I convert back from Azure DevOps Task to GitHub Action?
**A:** You don't need to convert. Both can exist simultaneously in the same repository.

### Q: Is the deployment functionality identical?
**A:** Yes, they share the same `IisDeploy.psm1` module with identical deployment logic.

## Troubleshooting

### Q: "Could not find publisher" error
**A:** Create a publisher at https://marketplace.visualstudio.com/manage first.

### Q: "Invalid extension manifest" error
**A:** 
- Validate JSON syntax (use a JSON validator)
- Check all required fields are present
- Verify file paths exist

### Q: "Task not found" in pipeline
**A:** 
- Refresh Azure DevOps page
- Check extension is installed: Organization Settings → Extensions
- Verify task name and version

### Q: PowerShell script doesn't run
**A:** 
- Check PowerShell execution policy: `Get-ExecutionPolicy`
- Verify script path in task.json
- Check agent has PowerShell 3+

### Q: Permission errors
**A:** 
- Agent service account needs IIS admin rights
- Check file system permissions (read source, write destination)
- Run agent as administrator (not recommended for production)

### Q: Icons not showing
**A:** 
- Verify icon paths in vss-extension.json
- Check icon files exist and are PNG
- Verify icon dimensions (128x128 and 32x32)
- Clear browser cache

## Getting Help

### Q: Where can I get help?
**A:**
1. Read the documentation in this repository
2. Check [Azure DevOps Extension Docs](https://docs.microsoft.com/en-us/azure/devops/extend/)
3. Search [Stack Overflow](https://stackoverflow.com/questions/tagged/azure-devops-extensions)
4. Open an issue in the GitHub repository

### Q: Can I contribute to this project?
**A:** Yes! The project is open source (MIT License). You can:
- Report issues
- Suggest improvements
- Submit pull requests
- Share your experience

### Q: Is there a community for Azure DevOps extension developers?
**A:** Yes:
- [Azure DevOps Extensions on GitHub](https://github.com/microsoft/azure-pipelines-extensions)
- Stack Overflow: [azure-devops-extensions] tag
- Microsoft Tech Community forums

---

**Don't see your question?** Open an issue in the GitHub repository or check the detailed documentation in AZURE_DEVOPS_TASK_PLAN.md.
