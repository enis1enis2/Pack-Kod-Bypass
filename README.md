# Pack-Kod-Bypass (Portable Edition)

Lightweight, portable Windows batch and PowerShell automation scripts for capturing launch commands, joining servers directly, and bypassing launcher menus on **any** Windows PC.

---

## Repository Contents

| File | Description |
| :--- | :--- |
| `Kodland - 1 Capture Game Command.bat` / `.ps1` | Captures and saves the underlying game launch arguments and command-line parameters. |
| `Kodland - 2 Join Server.bat` / `.ps1` | Launches the client directly into the target server using the captured parameters. |
| `Kodland - 3 Open Main Menu.bat` / `.ps1` | Opens the game straight into the main menu without running the standard launcher sequence. |
| `Kodland - Join della-implants.bat` | Direct-connect shortcut configured for the `della-implants` server instance. |

---

## Portable Path Resolution

All scripts dynamically resolve paths at runtime—no hardcoded usernames or drive letters:

1. **Launcher Data Directory (`join-template.txt` & `join-address.txt`):**
   - Uses `%KODLAND_DATA_DIR%` if set.
   - Uses a portable `join-template.txt` in the script folder (`%PSScriptRoot%`) if present.
   - Automatically checks `%APPDATA%\KodlandLauncher`, `%LOCALAPPDATA%\KodlandLauncher`, and `%USERPROFILE%\AppData\Roaming\KodlandLauncher`.
   - Falls back to inspecting the running `java.exe` / `javaw.exe` command line or storing alongside the scripts (`%PSScriptRoot%`).
2. **Game Working Directory:**
   - Extracts `--gameDir` directly from the captured launch command.
   - Falls back to `instances\kodland-course-default`, the first folder inside `instances\`, `%APPDATA%\KodlandLauncher`, or the script folder.
3. **Batch Launchers:**
   - Use `pushd "%~dp0"` and `%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe` so scripts run reliably from any folder, drive, UNC share, or elevated prompt.

---

## Prerequisites

* **OS:** Windows 10 / 11
* **Shell:** PowerShell 5.1+ (built into Windows)
* **Permissions:** Standard user privileges; if PowerShell blocks local scripts, allow execution for the current user:

  ```powershell
  Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned
  ```
