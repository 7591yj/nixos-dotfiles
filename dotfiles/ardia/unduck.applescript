on run {engineName, searchUrl}
    tell application "Ardia" to activate
    tell application "System Events" to tell process "Ardia"
        if exists window "Settings" then error "Close Ardia Settings before configuring Unduck."
        click menu item "Settings…" of menu "Ardia" of menu bar 1
        repeat 40 times
            if exists window "Settings" then exit repeat
            delay 0.1
        end repeat
        tell group 1 of window "Settings"
            delay 0.3
            click button "Search"
            delay 0.3
            click button "Other search engines"
            delay 0.3
            if engineName is "" then
                set engineName to "Unduck"
                if exists button "Edit Unduck" then error "An unrelated engine is already named Unduck."
                click button "Add…"
                delay 0.3
                if not (focused of text field "Name") then error "Ardia's search engine form is not focused."
                keystroke engineName
                key code 48
                keystroke "unduck"
                key code 48
                keystroke searchUrl
                delay 0.3
                if value of text field "Name" is not engineName or value of text field "Shortcut" is not "unduck" or value of text field "URL with %s in place of the query" is not searchUrl then error "Could not fill Ardia's search engine form."
                click button "Add"
                delay 0.3
            end if
            set labels to name of buttons
            repeat with i from 1 to ((count labels) - 1)
                if item i of labels is ("Edit " & engineName) and item (i + 1) of labels is "Make Default" then
                    click button (i + 1)
                    delay 0.3
                    exit repeat
                end if
            end repeat
        end tell
        click (first button of window "Settings" whose subrole is "AXCloseButton")
    end tell
end run
