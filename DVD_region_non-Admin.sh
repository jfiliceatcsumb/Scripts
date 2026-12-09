#!/bin/zsh --no-rcs

# Jason Filice
# jfilice@csumb.edu
# Technology Support Services in IT
# California State University, Monterey Bay
# https://csumb.edu/it



# Allows any user to set DVD region initially
# This should be included to every loadset workflow.
# This script requires Jamf Pro.
# Run it with no additional arguments from the Jamf Pro predefined parameters. 
# 
# Use as script in Jamf JSS. Commands must run as root.

# Change History:
# 3/17/2014: Modified to work with OS 10.9. /etc/authorization no longer works in 10.9. 
# It has been deprecated and moved to /etc/authorization.deprecated
# Use security command instead for 10.5 and newer.
#


SCRIPTNAME=$(/usr/bin/basename "$0")
SCRIPTPATH=$(/usr/bin/dirname "$0")

echo "***Begin $SCRIPTNAME script***"
/bin/date
# Jamf JSS Parameters 1 through 3 are predefined as mount point, computer name, and username

pathToScript=$0
mountPoint=$1
computerName=$2
userName=$3

shift 3
# Shift off the $1 $2 $3 parameters passed by the JSS so that parameter 4 is now $1

echo "pathToScript=$pathToScript"
echo "mountPoint=$mountPoint"
echo "computerName=$computerName"
echo "userName=$userName"

readonly TMP_DIR=$(/usr/bin/mktemp -d -t dvd-region) || exit 1
readonly TMP_SETREGION_INITIAL_PLIST="$TMP_DIR/initial.plist"
readonly TMP_SETREGION_CHANGE_PLIST="$TMP_DIR/change.plist"

# Clean up
trap '/bin/rm -rf "$TMP_DIR"' EXIT

# Security command works for 10.5 and newer.

# Used by the DVD player to set the region code the first time.  
# Note that changing the region code after it has been set requires a different right (system.device.dvd.setregion.change).


# Print out current authorizationdb for system.device.dvd.setregion.initial
echo "Print out current authorizationdb for system.device.dvd.setregion.initial"
/usr/bin/security authorizationdb read system.device.dvd.setregion.initial
# Export current system.device.dvd.setregion.initial to /tmp/system.device.dvd.setregion.initial.plist
if ! /usr/bin/security authorizationdb read system.device.dvd.setregion.initial > "${TMP_SETREGION_INITIAL_PLIST}" ; then
    echo "Warning: could not create $TMP_SETREGION_INITIAL_PLIST"
    echo "Using fallback to write option for the security authorizationdb command."
    if ! /usr/bin/security authorizationdb write system.device.dvd.setregion.initial <<-EndOfPlist ;then
			<?xml version="1.0" encoding="UTF-8"?>
			<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
			<plist version="1.0">
			<dict>
				<key>class</key>
				<string>allow</string>
				<key>comment</key>
				<string>Used by the DVD player to set the region code the first time.  Note that changing the region code after it has been set requires a different right (system.device.dvd.setregion.change).</string>
			</dict>
			</plist>
EndOfPlist
    	echo "Fatal error: could not write system.device.dvd.setregion.initial authorization" >&2
			exit 1
    fi
else
	# Modify /tmp/system.device.dvd.setregion.initial.plist to change 'class' from "user" to "allow"
	if ! /usr/libexec/PlistBuddy -c 'Set :class allow' "$TMP_SETREGION_INITIAL_PLIST"; then
			echo "Fatal error: could not modify $TMP_SETREGION_INITIAL_PLIST" >&2
			exit 1
	fi
	# Import /tmp/system.device.dvd.setregion.initial.plist into system.device.dvd.setregion.initial
	if ! /usr/bin/security authorizationdb write system.device.dvd.setregion.initial < "$TMP_SETREGION_INITIAL_PLIST"; then
			echo "Fatal error: could not write system.device.dvd.setregion.initial authorization" >&2
			exit 1
	fi
fi


# #######
# setregion.change
# Print out current authorizationdb for system.device.dvd.setregion.change
echo "Print out current authorizationdb for system.device.dvd.setregion.change"
/usr/bin/security authorizationdb read system.device.dvd.setregion.change
# Export current system.device.dvd.setregion.change to /tmp/system.device.dvd.setregion.change.plist
if ! /usr/bin/security authorizationdb read system.device.dvd.setregion.change > "${TMP_SETREGION_CHANGE_PLIST}" ; then
    echo "Warning: could not create $TMP_SETREGION_CHANGE_PLIST"
    echo "Using fallback to write option for the security authorizationdb command."
    if ! /usr/bin/security authorizationdb write system.device.dvd.setregion.change <<-EndOfPlist ;then
			<?xml version="1.0" encoding="UTF-8"?>
			<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
			<plist version="1.0">
			<dict>
				<key>class</key>
				<string>allow</string>
				<key>comment</key>
				<string>Used by the DVD player to change the region code after it has been set the first time.  Note that changing the region code the first time requires a different right (system.device.dvd.setregion.initial).</string>
			</dict>
			</plist>
EndOfPlist
    	echo "Fatal error: could not write system.device.dvd.setregion.change authorization" >&2
			exit 1
    fi
else
	# Modify /tmp/system.device.dvd.setregion.change.plist to change 'class' from "user" to "allow"
	if ! /usr/libexec/PlistBuddy -c 'Set :class allow' "$TMP_SETREGION_CHANGE_PLIST"; then
			echo "Fatal error: could not modify $TMP_SETREGION_CHANGE_PLIST" >&2
			exit 1
	fi
	# Import /tmp/system.device.dvd.setregion.change.plist into system.device.dvd.setregion.change
	if ! /usr/bin/security authorizationdb write system.device.dvd.setregion.change < "$TMP_SETREGION_CHANGE_PLIST"; then
			echo "Fatal error: could not write system.device.dvd.setregion.change authorization" >&2
			exit 1
	fi
fi

# Print out modified authorizationdb for system.device.dvd.setregion.initial
echo "Print out modified authorizationdb for system.device.dvd.setregion.initial"
if ! /usr/bin/security authorizationdb read system.device.dvd.setregion.initial; then
    echo "Fatal error: could not verify system.device.dvd.setregion.initial authorization" >&2
    exit 2
fi
# Print out modified authorizationdb for system.device.dvd.setregion.change
echo "Print out modified authorizationdb for system.device.dvd.setregion.change"
if ! /usr/bin/security authorizationdb read system.device.dvd.setregion.change; then
    echo "Fatal error: could not verify system.device.dvd.setregion.change authorization" >&2
    exit 2
fi


echo "***End $SCRIPTNAME script***"
/bin/date


exit 0

# Print out current authorizationdb for system.device.dvd.setregion.initial
# <?xml version="1.0" encoding="UTF-8"?>
# <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
# <plist version="1.0">
# <dict>
# 	<key>allow-root</key>
# 	<false/>
# 	<key>authenticate-user</key>
# 	<true/>
# 	<key>class</key>
# 	<string>user</string>
# 	<key>comment</key>
# 	<string>Used by the DVD player to set the region code the first time.  Note that changing the region code after it has been set requires a different right (system.device.dvd.setregion.change).</string>
# 	<key>created</key>
# 	<real>612638191.16823304</real>
# 	<key>group</key>
# 	<string>admin</string>
# 	<key>modified</key>
# 	<real>612638191.16823304</real>
# 	<key>session-owner</key>
# 	<false/>
# 	<key>shared</key>
# 	<true/>
# 	<key>timeout</key>
# 	<integer>2147483647</integer>
# 	<key>tries</key>
# 	<integer>10000</integer>
# 	<key>version</key>
# 	<integer>0</integer>
# </dict>
# </plist>
# 
# #########
# Print out modified authorizationdb for system.device.dvd.setregion.initial
# <?xml version="1.0" encoding="UTF-8"?>
# <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
# <plist version="1.0">
# <dict>
# 	<key>class</key>
# 	<string>allow</string>
# 	<key>comment</key>
# 	<string>Used by the DVD player to set the region code the first time.  Note that changing the region code after it has been set requires a different right (system.device.dvd.setregion.change).</string>
# 	<key>created</key>
# 	<real>612638191.16823304</real>
# 	<key>modified</key>
# 	<real>818380004.49391997</real>
# 	<key>version</key>
# 	<integer>0</integer>
# </dict>
# </plist>
# 
# Modifying the OS X Mavericks Authorization Database
# http://www.afp548.com/2013/10/22/modifying-the-os-x-mavericks-authorization-database/
# /etc/authorization no longer works in 10.9. It has been deprecated and moved to /etc/authorization.deprecated
# Use security command instead for 10.5 and newer.

# Managing the Authorization Database in OS X Mavericks
# http://derflounder.wordpress.com/2014/02/16/managing-the-authorization-database-in-os-x-mavericks/

# Cleaner Security Scripting
# http://themacadmin.com/cleaner-security-scripting/
# 
 
# Usage: authorizationdb read <right-name>
#        authorizationdb remove <right-name>
#        authorizationdb write <right-name> [allow|deny|<rulename>]
# If no rulename is specified, write will read a plist from stdin.
#        authorizationdb merge source [destination]
# If no destination path is specified, merge will merge to /etc/authorization.
#        authorizationdb smartcard <enable|disable|status>
# Enables/disables smartcard login support or report current status.
#         Make changes to the authorization policy database.
# 

# https://developer.apple.com/library/mac/documentation/Darwin/Reference/ManPages/man1/security.1.html
# 
# security authorizationdb
# 
#    authorizationdb read <right-name>
# 
#    authorizationdb write <right-name> [allow|deny|<rulename>]
# 
#    authorizationdb remove <right-name>
#           Read/Modify authorization policy database. Without a rulename write will read a dictionary as a
#           plist from stdin.
# 
#           Examples
# 
#           security> security authorizationdb read system.privilege.admin > /tmp/aewp-def
#                    Read definition of system.privilege.admin right.
# 
#           security> security authorizationdb write system.preferences < /tmp/aewp-def
#                    Set system.preferences to definition of system.privilege.admin right.
# 
#           security> security authorizationdb write system.preferences authenticate-admin
#                    Every change to preferences requires an Admin user to authenticate.
