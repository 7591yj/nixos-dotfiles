on run missingApps
    tell application "Ardia"
        activate
        if (count windows) is 0 then make new window
        set browserWindow to front window
        if active profile of browserWindow is missing value then error "Open a regular Ardia window first."
        if id of active profile of browserWindow is not "default" then error "Open the default Ardia profile first."
        set originalTab to id of active tab of browserWindow
        repeat with i from 1 to (count missingApps) by 2
            set sitePrefix to item i of missingApps
            set pinnedId to item (i + 1) of missingApps
            set targetTab to missing value
            repeat with candidate in tabs of browserWindow
                if id of candidate is pinnedId or URL of candidate starts with sitePrefix then
                    set targetTab to contents of candidate
                    if isPinned of candidate then exit repeat
                end if
            end repeat
            if targetTab is missing value then
                set targetTab to make new tab at end of tabs of browserWindow with properties {URL:sitePrefix}
            end if
            set targetId to id of targetTab
            focus targetTab
            delay 0.3
            if id of active tab of front window is not targetId then error "Ardia changed tabs."
            tell application "System Events" to tell process "Ardia"
                tell menu "Tabs" of menu bar 1
                    if not (exists menu item "Unpin from Top Apps") then
                        click menu item "Move to Top Apps"
                        delay 0.3
                        if not (exists menu item "Unpin from Top Apps") then error "Could not add the tab to Top Apps."
                    end if
                end tell
            end tell
        end repeat
        focus tab id originalTab of browserWindow
    end tell
end run
