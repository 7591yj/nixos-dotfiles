on run extensionNames
    tell application "Ardia" to activate
    tell application "System Events" to tell process "Ardia"
        if exists window "Settings" then error "Close Ardia Settings before enabling extensions."
        click menu item "Manage Extensions…" of menu "Extensions" of menu bar 1
        repeat 50 times
            if exists window "Settings" then exit repeat
            delay 0.1
        end repeat
        tell window "Settings"
            set previousSize to size
            set size to {900, 1000}
            delay 0.5
            repeat with extensionName in extensionNames
                set matches to buttons whose description is (contents of extensionName)
                if (count matches) is 1 then
                    set toggle to item 1 of matches
                    if value of toggle is 0 then click toggle
                    delay 0.3
                end if
            end repeat
            set size to previousSize
            click (first button whose subrole is "AXCloseButton")
        end tell
        repeat with extensionName in extensionNames
            if not (exists menu item (contents of extensionName) of menu "Extensions" of menu bar 1) then error "Ardia did not enable " & extensionName
        end repeat
    end tell
end run
