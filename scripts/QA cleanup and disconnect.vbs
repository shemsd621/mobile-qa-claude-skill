' QA cleanup: removes the files the QA bridge created on the phone, logs what it
' removed to qa-evidence\cleanup_log.txt, and disconnects adb.
' Run once at the end of a session, with the phone still plugged in.
' Expects adb.exe in the same folder as this script (Downloads\qa-bridge).
Option Explicit
Dim sh, fso, here, logf, adb
Set sh = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")
here = fso.GetParentFolderName(WScript.ScriptFullName)
logf = fso.GetParentFolderName(here) & "\qa-evidence\cleanup_log.txt"
adb = """" & here & "\adb.exe"""

' List, delete, then confirm nothing named qa_* is left on the phone.
sh.Run "cmd /c """ & adb & " shell ""ls -la /sdcard/qa_ui.xml /sdcard/qa_rec_*.mp4"" > """ & logf & """ 2>&1""", 0, True
sh.Run "cmd /c """ & adb & " shell ""rm -f /sdcard/qa_ui.xml /sdcard/qa_rec_*.mp4"" >> """ & logf & """ 2>&1""", 0, True
sh.Run "cmd /c """ & adb & " shell ""echo AFTER; ls /sdcard/ | grep -i qa_; echo END"" >> """ & logf & """ 2>&1""", 0, True
sh.Run "cmd /c """ & adb & " kill-server >> """ & logf & """ 2>&1""", 0, True
MsgBox "QA cleanup finished. Phone files removed and adb disconnected. You can unplug the phone.", 64, "QA cleanup"
