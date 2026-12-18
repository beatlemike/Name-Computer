<img src="Name%20Computer%20Icon.png" alt="Name Computer" width="128">

# Name Computer
![platform][platform-Jamf-shield] ![language][language-zshell-shield] ![ui][ui-AppleScript-shield]

**macOS** script for use in **Jamf** that prompts for a computer name and sets it on the Mac computer.

---

## Overview

| Script | Prompts for Name | Validates Name | Sets ComputerName | Sets LocalHostName | Sets HostName | Flushes Directory Cache |
|--------|------------------|----------------|-------------------|--------------------|---------------|-------------------------|
| [Name Computer](Name%20Computer.zsh) | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |

---

## Table of Contents

- [What It Does](#what-it-does)
- [Where It Looks](#where-it-looks)
- [How It Works](#how-it-works)
- [Usage](#usage)
- [Notes for Developers](#notes-for-developers)

---

## What It Does

- Prompts the tech for a computer name with an AppleScript dialog
- Checks the name is letters, numbers, and hyphens only (63 characters max) and re-prompts up to 3 times
- Sets the ComputerName, LocalHostName, and HostName with `scutil`
- Flushes the directory cache so the new name takes effect

---

## Where It Looks

**Binaries:**
- `/usr/bin/osascript`
- `/usr/sbin/scutil`
- `/usr/bin/dscacheutil`

**Log file:**
```
~/Library/Logs/ORG/Name Computer <date>.log
```

---

## How It Works

1. **Check for a logged-in user**
   - Exits with an error if nobody is at the login window, since the dialog needs someone to see it

2. **Get Name**
   - Shows a "Computer Name" dialog through SystemUIServer
   - Validates the entry and re-prompts on anything blank or invalid
   - Exits with an error after 3 bad attempts

3. **Set Name**
   - Sets ComputerName, LocalHostName, and HostName to the entered name
   - Exits with an error if any of them fail to set

4. **Flush and confirm**
   - Flushes the directory cache with `dscacheutil`
   - Logs the final ComputerName reported by `scutil`

---

## Usage

Intended to be deployed as a Jamf policy:

- Must be run as root
- Self Service (Software Center) only, or run by a tech on the Mac computer
- Requires a logged-in user

---

## Notes for Developers

- Name validation follows LocalHostName rules, which are the strictest of the three names
- The dialog only has a Submit button, so the tech can't cancel; the 3-attempt limit keeps it from looping forever if the dialog can't show
- Dialog title, message, and attempt limit are set in the Variable Types section

[platform-Jamf-shield]: https://img.shields.io/badge/platform-Jamf-blue
[language-zshell-shield]: https://img.shields.io/badge/language-zshell-green
[ui-AppleScript-shield]: https://img.shields.io/badge/ui-AppleScript-yellow
