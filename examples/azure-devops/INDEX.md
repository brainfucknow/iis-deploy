# Azure DevOps Task - Documentation Index

This directory contains comprehensive documentation and examples for converting the IIS Deploy GitHub Action into an Azure DevOps Task.

## 📚 Documentation Overview

Total documentation: **50,000+ words** across 7 documents

### Quick Navigation

| Document | Purpose | Words | Time to Read |
|----------|---------|-------|--------------|
| [QUICKSTART.md](QUICKSTART.md) | Fast implementation path | ~3,700 | 10 min |
| [CHECKLIST.md](CHECKLIST.md) | Complete implementation checklist | ~8,200 | 20 min |
| [README.md](README.md) | Detailed implementation guide | ~7,500 | 25 min |
| [ARCHITECTURE.md](ARCHITECTURE.md) | Visual architecture & flows | ~14,000 | 35 min |
| [FAQ.md](FAQ.md) | 40+ questions answered | ~11,300 | 30 min |
| [../AZURE_DEVOPS_TASK_PLAN.md](../AZURE_DEVOPS_TASK_PLAN.md) | Master implementation plan | ~10,700 | 30 min |

## 🎯 Start Here Based on Your Goal

### "I want to get started quickly"
👉 Start with [QUICKSTART.md](QUICKSTART.md)
- Fast overview of steps
- Quick command reference
- 10-minute read

### "I want step-by-step instructions"
👉 Start with [CHECKLIST.md](CHECKLIST.md)
- Complete implementation checklist
- Nothing will be missed
- Track your progress

### "I want to understand the architecture"
👉 Start with [ARCHITECTURE.md](ARCHITECTURE.md)
- Visual diagrams
- Flow charts
- Comparison with GitHub Action

### "I want detailed implementation guide"
👉 Start with [README.md](README.md)
- Prerequisites and tools
- Complete setup instructions
- Troubleshooting

### "I have questions"
👉 Start with [FAQ.md](FAQ.md)
- 40+ common questions
- Technical and non-technical
- Quick answers

### "I want the complete plan"
👉 Start with [../AZURE_DEVOPS_TASK_PLAN.md](../AZURE_DEVOPS_TASK_PLAN.md)
- Comprehensive analysis
- Requirements breakdown
- Implementation strategy

## 📁 Example Files Provided

Ready-to-use configuration files:

| File | Description |
|------|-------------|
| `vss-extension.json` | Extension manifest template |
| `task.json` | Task definition with pre-generated GUID |
| `deploy.ps1` | PowerShell script (VstsTaskSdk approach) |
| `deploy-simple.ps1` | Simplified PowerShell script (recommended) |
| `package.json` | Build configuration for npm/tfx-cli |
| `.vscodeignore` | Files to exclude from package |
| `azure-pipelines-example.yml` | Complete example pipeline |

## 🚀 Implementation Phases

### Phase 1: Understanding (1-2 hours)
- [ ] Read QUICKSTART.md
- [ ] Review ARCHITECTURE.md
- [ ] Check FAQ.md for questions

### Phase 2: Setup (1-2 hours)
- [ ] Install prerequisites (Node.js, TFX CLI)
- [ ] Create publisher account
- [ ] Prepare icons
- [ ] Copy example files

### Phase 3: Configuration (30-60 min)
- [ ] Update vss-extension.json
- [ ] Review task.json
- [ ] Choose deployment script approach
- [ ] Follow CHECKLIST.md

### Phase 4: Testing (2-4 hours)
- [ ] Package extension
- [ ] Upload to marketplace (private)
- [ ] Install in test organization
- [ ] Test in Azure Pipeline
- [ ] Validate deployment

### Phase 5: Publishing (1-2 hours)
- [ ] Update documentation
- [ ] Add screenshots
- [ ] Make public (optional)
- [ ] Announce release

**Total Estimated Time: 6-11 hours**

## 🎓 Learning Path

### Beginner (Never created Azure DevOps extension)
1. Read QUICKSTART.md (overview)
2. Read FAQ.md (understand basics)
3. Read ARCHITECTURE.md (see how it works)
4. Follow CHECKLIST.md (implementation)
5. Reference README.md (detailed help)

### Intermediate (Have created extensions before)
1. Read QUICKSTART.md
2. Copy example files
3. Follow CHECKLIST.md
4. Reference FAQ.md as needed

### Advanced (Just want the files)
1. Copy files from examples/azure-devops/
2. Update publisher ID in vss-extension.json
3. Run `tfx extension create`
4. Done

## 🔑 Key Concepts

### What You're Creating

```
Azure DevOps Extension
├─ Contains one Task
└─ Task deploys to IIS with versioning
```

### Two Approaches

1. **VstsTaskSdk** (deploy.ps1)
   - Uses Azure DevOps SDK
   - More features
   - Requires dependency

2. **Environment Variables** (deploy-simple.ps1)
   - No dependencies
   - Simpler
   - **Recommended**

### Core Files

```
Repository Root:
├─ vss-extension.json      ← Extension metadata
├─ package.json            ← Build config
└─ IisDeployTask/
   ├─ task.json            ← Task definition
   ├─ deploy.ps1           ← Entry point
   └─ IisDeploy.psm1       ← Core logic (shared)
```

## 📊 Documentation Statistics

- **Total Files**: 7 comprehensive documents
- **Total Words**: ~50,000 words
- **Code Examples**: 20+ complete examples
- **Diagrams**: 10+ ASCII diagrams
- **FAQs**: 40+ questions answered
- **Checklists**: 100+ checklist items
- **Configuration Files**: 7 ready-to-use templates

## 🛠️ Tools Required

| Tool | Purpose | Installation |
|------|---------|--------------|
| Node.js | Run TFX CLI | https://nodejs.org/ |
| TFX CLI | Package extension | `npm install -g tfx-cli` |
| PowerShell | Script development | Pre-installed on Windows |
| Git | Version control | https://git-scm.com/ |
| Text Editor | Edit config files | VS Code recommended |

## 🎯 Success Criteria

You'll know you're done when:
- ✅ Extension packages without errors
- ✅ Extension installs in Azure DevOps
- ✅ Task appears in pipeline editor
- ✅ Task successfully deploys to IIS
- ✅ All inputs work correctly
- ✅ Error handling works
- ✅ Documentation is clear

## 💡 Tips for Success

1. **Start Small**: Publish privately first
2. **Test Thoroughly**: Use test environment
3. **Read the Docs**: Don't skip the reading phase
4. **Follow Checklist**: Use CHECKLIST.md religiously
5. **Ask Questions**: Check FAQ.md first
6. **Keep It Simple**: Use deploy-simple.ps1 unless you need SDK features

## 🔗 External Resources

- [Azure DevOps Extension Docs](https://docs.microsoft.com/en-us/azure/devops/extend/)
- [Task Schema Reference](https://raw.githubusercontent.com/Microsoft/azure-pipelines-task-lib/master/tasks.schema.json)
- [TFX CLI Documentation](https://github.com/Microsoft/tfs-cli)
- [Azure DevOps Marketplace](https://marketplace.visualstudio.com/azuredevops)
- [PowerShell Task SDK](https://github.com/microsoft/azure-pipelines-task-lib/tree/master/powershell)

## 🤝 Getting Help

If you get stuck:

1. **Check FAQ.md** - Most questions are answered there
2. **Review ARCHITECTURE.md** - Understand how it works
3. **Consult CHECKLIST.md** - Ensure you didn't skip a step
4. **Read README.md** - Detailed troubleshooting section
5. **Search Stack Overflow** - Tag: [azure-devops-extensions]
6. **Open GitHub Issue** - For bugs or unclear documentation

## 📝 Contributing

Found an error? Have a suggestion?
- Open an issue in the GitHub repository
- Submit a pull request
- Share your experience

## ⚖️ License

All documentation and examples are released under the MIT License.

## 🎉 Final Checklist

Before you start implementation:
- [ ] I've read QUICKSTART.md
- [ ] I understand the architecture (ARCHITECTURE.md)
- [ ] I have all prerequisites installed
- [ ] I've created a publisher account
- [ ] I've reviewed the example files
- [ ] I have CHECKLIST.md ready
- [ ] I have time allocated (6-11 hours)
- [ ] I have a test environment ready

**Ready? Let's build it! Start with [QUICKSTART.md](QUICKSTART.md) 🚀**

---

*Documentation created for the IIS Deploy project to enable Azure DevOps Task implementation.*
