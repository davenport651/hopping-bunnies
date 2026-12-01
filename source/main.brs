' Hopping Bunnies — 8-bit bunny screensaver (STARTER SCAFFOLD)
' Marcus / Davenport household project, Nov 2026.
'
' This channel is a screensaver ONLY. Roku rules for screensavers:
'   - Entry point must be RunScreenSaver() (no Main / RunUserInterface).
'   - No ads, no purchases, no video/audio nodes, no user input handling
'     (any remote press exits the screensaver automatically).
'
' Status: scaffold written from Roku's documented screensaver pattern.
' NOT YET TESTED ON HARDWARE. First sideload will likely need fixes;
' watch the BrightScript debug console (telnet <roku-ip> 8085) on install.

sub RunScreenSaver()
    screen = CreateObject("roSGScreen")
    port = CreateObject("roMessagePort")
    screen.setMessagePort(port)
    screen.CreateScene("BunnySaverScene")
    screen.show()

    while true
        msg = wait(0, port)
        if type(msg) = "roSGScreenEvent" then
            if msg.isScreenClosed() then return
        end if
    end while
end sub
