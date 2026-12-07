# Publishing

VS Code Marketplace (Azure DevOps PAT with Marketplace > Manage, publisher `nbkdevs`):

```bash
VSCE_PAT=... npx --yes @vscode/vsce publish --no-dependencies
```

Open VSX (token from https://open-vsx.org/user-settings/tokens; namespace `nbkdevs` must exist once):

```bash
npx --yes ovsx publish massar-moyenne-calculator-1.0.0.vsix -p "$OVSX_PAT"
```
