# BraveNewWorld

Debloat Brave browser for Windows only

## Quick start

Open **PowerShell as Administrator** and run:

```powershell
iwr -useb https://raw.githubusercontent.com/npx64/BraveNewWorld/main/OzempicBrave.ps1 | iex
```

Restart Brave, open `brave://policy` to confirm the policies are active.

## Undo everything

```powershell
$env:BRAVE_DEBLOAT='revert'; iwr -useb https://raw.githubusercontent.com/npx64/BraveNewWorld/main/OzempicBrave.ps1 | iex
```
Revert removes only the values this script sets. See [policies.txt](policies.txt) for the full list of changes.
