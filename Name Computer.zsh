#!/bin/zsh --no-rcs

####################################################################################################
#
# Name Computer
#
####################################################################################################
#
# Description
#
#   Prompts the tech for a computer name with an AppleScript dialog, then sets the
#   ComputerName, LocalHostName, and HostName with scutil and flushes the directory cache
#
####################################################################################################
#
# HISTORY
#
#   Version 1.0.0, 12.17.2026, Mike Fredette (@beatlemike)
#
####################################################################################################

####################################################################################################
#
# Global Variables
#
####################################################################################################

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Variable Types
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

# Dialog text
dialog_title="Computer Name"
dialog_message="Please insert computer name and click Submit."

# How many tries the tech gets before we give up
max_attempts=3

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# User
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

# Get the logged in user and their home folder
logged_in_user=$(/usr/bin/stat -f %Su /dev/console)
user_home=$(/usr/bin/dscl . -read "/Users/$logged_in_user" NFSHomeDirectory | /usr/bin/awk '{print $2}')

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Logging
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

# Use the user's Logs folder if someone's logged in, otherwise the system Logs folder
if [[ -z "$logged_in_user" || "$logged_in_user" == "root" || "$logged_in_user" == "loginwindow" ]]; then
	log_dir="/Library/Logs/ORG"
else
	log_dir="$user_home/Library/Logs/ORG"
fi
log_name="Name Computer $(/bin/date "+%Y-%m-%d %H.%M.%S").log"
logfile="$log_dir/$log_name"

####################################################################################################
#
# Functions
#
####################################################################################################

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Logging
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

# Logs a timestamped message to terminal
logMe() {
	local msg="$1"
	local notimestamp="$2"

	if [[ -z "$msg" || -n "$notimestamp" ]]; then
		echo "$msg"
		[[ -n "$logfile" ]] && echo "$msg" >> "$logfile"
		return
	fi

	local ts
	ts=$(date "+%b %e %T")

	echo "$ts $msg"
	[[ -n "$logfile" ]] && echo "$ts $msg" >> "$logfile"
}

# Logs a success message
logSuccess() {
	logMe "✅ $1"
}

# Logs a warning message
logWarn() {
	logMe "⚠️ $1"
}

# Logs an error message
logError() {
	logMe "❌ $1"
}

# Logs the closing banner and exits with the given code
exitScript() {
	logMe ""
	logMe "================================================================" "banner"
	if [[ "$1" -eq 0 ]]; then
		logMe " ✅ Name Computer Complete" "banner"
	else
		logMe " ❌ Name Computer Failed ($1)" "banner"
	fi
	logMe "================================================================" "banner"

	exit "$1"
}

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Naming
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

# Asks the tech for a computer name with an AppleScript dialog
promptForName() {
	/usr/bin/osascript <<-EOF 2>/dev/null
	tell application "SystemUIServer"
		activate
		text returned of (display dialog "$dialog_message" default answer "" with title "$dialog_title" buttons {"Submit"} default button "Submit" with icon caution)
	end tell
	EOF
}

# Sets one scutil name type and bails if it doesn't stick
setName() {
	local name_type="$1"

	if /usr/sbin/scutil --set "$name_type" "$computer_name"; then
		logSuccess "$name_type set to $computer_name"
	else
		logError "Couldn't set $name_type"
		exitScript 1
	fi
}

####################################################################################################
#
# Do The Thing
#
####################################################################################################

/bin/mkdir -p "$log_dir"
[[ "$log_dir" == "$user_home"* ]] && /usr/sbin/chown -R "$logged_in_user" "$log_dir"
logMe ""

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Begin Log
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

logMe "================================================================" "banner"
logMe " Name Computer" "banner"
logMe "================================================================" "banner"
logMe ""

# Make sure someone is actually logged in to see the dialog
if [[ -z "$logged_in_user" || "$logged_in_user" == "root" || "$logged_in_user" == "loginwindow" ]]; then
	logError "No user logged in"
	exitScript 1
fi

logSuccess "Logged in user: $logged_in_user"
logSuccess "User home: $user_home"
logMe ""

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Get Name
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

logMe "----------------------------------------------------------------" "banner"
logMe " Get Name" "banner"
logMe "----------------------------------------------------------------" "banner"
logMe ""

# Keep asking until we get a usable name or run out of tries
for attempt in {1..$max_attempts}; do
	logMe "Asking for a computer name (attempt $attempt of $max_attempts)"
	computer_name=$(promptForName)

	# Letters, numbers, and hyphens only, 63 characters max (LocalHostName rules)
	if [[ "$computer_name" =~ ^[A-Za-z0-9-]{1,63}$ ]]; then
		logSuccess "Name entered: $computer_name"
		break
	fi

	logWarn "\"$computer_name\" isn't a valid name"
	computer_name=""
done

# Out of tries, nothing to set
[[ -z "$computer_name" ]] && logError "No valid name entered" && exitScript 1
logMe ""

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Set Name
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

logMe "----------------------------------------------------------------" "banner"
logMe " Set Name" "banner"
logMe "----------------------------------------------------------------" "banner"
logMe ""

# Set all three names
setName "ComputerName"
setName "LocalHostName"
setName "HostName"

# Flush the directory cache so the new name takes
/usr/bin/dscacheutil -flushcache
logSuccess "Directory cache flushed"

# Confirm what macOS thinks the name is now
logSuccess "Computer name is now: $(/usr/sbin/scutil --get ComputerName)"

####################################################################################################
#
# Exit
#
####################################################################################################

exitScript 0
