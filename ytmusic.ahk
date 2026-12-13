;-----------------------------------
; YT Music Quick Picks Auto-Play
; Default browser version
; Simple & reliable with pre-click verification
;-----------------------------------

; Open YouTube Music in default browser
Run, https://music.youtube.com/
WinWaitActive, YouTube Music
Sleep, 7000  ; wait for page load

ButtonWidth := 120
ButtonHeight := 40
LogFile := A_ScriptDir "\YTMusicLog.txt"
FileDelete, %LogFile%
WriteLog("Script started")

MaxScrolls := 7
ScrollCount := 0
SleepTime := 50
MaxWait := 20000
StartTime := A_TickCount
VerificationRetries := 3  ; pre-click position verification

Loop
{
    ; Master timeout check
    if (A_TickCount - StartTime > MaxWait)
    {
        WriteLog("Timeout reached - exiting script")
        ExitApp
    }

    ; Search for the Play All button
    ImageSearch, ButtonX, ButtonY, 0, 0, A_ScreenWidth, A_ScreenHeight, %A_ScriptDir%\assets\PlayAll.png
    if (ErrorLevel = 0)
    {
        ; Pre-click verification loop
        Loop, %VerificationRetries%
        {
            StepX := ButtonX + (ButtonWidth // 2)
            StepY := ButtonY + (ButtonHeight // 2)
            Random, OffsetX, -2, 2
            Random, OffsetY, -2, 2
            FinalX := StepX + OffsetX
            FinalY := StepY + OffsetY

            MouseMove, %FinalX%, %FinalY%, 5
            Sleep, 50  ; short pause before verifying

            ; Recheck button position
            ImageSearch, NewX, NewY, 0, 0, A_ScreenWidth, A_ScreenHeight, %A_ScriptDir%\assets\PlayAll.png
            if (ErrorLevel = 0)
            {
                ButtonX := NewX
                ButtonY := NewY
            }
        }

        ; Final click at verified position
        StepX := ButtonX + (ButtonWidth // 2)
        StepY := ButtonY + (ButtonHeight // 2)
        Random, OffsetX, -2, 2
        Random, OffsetY, -2, 2
        FinalX := StepX + OffsetX
        FinalY := StepY + OffsetY

        MouseMove, %FinalX%, %FinalY%, 5
        Sleep, 30
        Click
        WriteLog("Button clicked at X:" ButtonX " Y:" ButtonY)
        ExitApp
    }
    else
    {
        ; Scroll small step if button not found
        if (ScrollCount < MaxScrolls)
        {
            Send, {WheelDown 1}
            Sleep, 150  ; give the page time to render after each scroll
            ScrollCount++
            WriteLog("Scrolled down, count: " ScrollCount)
        }
        else
        {
            Send, {Home}
            Sleep, 200
            ScrollCount := 0
            WriteLog("Reached max scrolls, returning to top")
        }
    }

    Sleep, %SleepTime%
}

return

;-----------------------
WriteLog(Text)
{
    global LogFile
    FileAppend, %A_Now% - %Text%`n, %LogFile%
}
