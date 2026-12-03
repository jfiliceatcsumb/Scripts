#!/bin/sh

# Jason Filice
# jfilice@csumb.edu
# Technology Support Services in IT
# California State University, Monterey Bay
# http://it.csumb.edu



# Allows any user to set DVD region initially
# This should be included to every loadset workflow.
# Postponed script execution in DeployStudio. Commands must run as root.

# Change History:
# 3/17/2014: Modified to work with OS 10.9. /etc/authorization no longer works in 10.9. 
# It has been deprecated and moved to /etc/authorization.deprecated
# Use security command instead for 10.5 and newer.
#


SCRIPTNAME=`/usr/bin/basename "$0"`
SCRIPTPATH=`/usr/bin/dirname "$0"`

echo "***Begin $SCRIPTNAME script***"
/bin/date

# This works up through Mac OS 10.8
/usr/libexec/PlistBuddy -c "Set :rights:system.device.dvd.setregion.initial:class allow" /private/etc/authorization


# Do the remainder for Mac OS 10.9. Security command works for 10.5 and newer.

# Print out current authorizationdb for system.device.dvd.setregion.initial
echo "Print out current authorizationdb for system.device.dvd.setregion.initial"
/usr/bin/security authorizationdb read system.device.dvd.setregion.initial

# Export current system.device.dvd.setregion.initial to /tmp/system.device.dvd.setregion.initial.plist
sudo /usr/bin/security authorizationdb read system.device.dvd.setregion.initial > "/tmp/system.device.dvd.setregion.initial.plist"
# Modify /tmp/system.device.dvd.setregion.initial.plist to change 'class' from "user" to "allow"
sudo /usr/libexec/PlistBuddy -c "Set :class allow" "/tmp/system.device.dvd.setregion.initial.plist"
# Import /tmp/system.device.dvd.setregion.initial.plist into system.device.dvd.setregion.initial
sudo /usr/bin/security authorizationdb write system.device.dvd.setregion.initial < "/tmp/system.device.dvd.setregion.initial.plist"

# Print out modified authorizationdb for system.device.dvd.setregion.initial
echo "Print out modified authorizationdb for system.device.dvd.setregion.initial"
/usr/bin/security authorizationdb read system.device.dvd.setregion.initial


echo "***End $SCRIPTNAME script***"
/bin/date


exit 0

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

# I tried this, but it didn't work:
##printf '<?xml version="1.0" encoding="UTF-8"?> <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd"> <plist version="1.0"> <dict> <key>rights</key> <dict> <key>system.device.dvd.setregion.initial</key> <dict> <key>class</key> <string>allow</string> <key>comment</key> <string>Used by the DVD player to set the region code the first time.  Note that changing the region code after it has been set requires a different right (system.device.dvd.setregion.change).</string> </dict> </dict> </dict> </plist>' | security authorizationdb merge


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
