' QA bridge: lets Claude read the screen and act ONLY inside APP_PACKAGE.
' Stop: Claude sends "stopbridge", or end wscript.exe in Task Manager.
Option Explicit
Const APP_PACKAGE = "com.example.app"   ' <-- your app's package name
Dim sh, fso, here, root, bridge, outDir, adb, req, doneF, logF, lastFocus, stopping
Set sh = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")
here = fso.GetParentFolderName(WScript.ScriptFullName)          ' ...\Downloads\qa-bridge
root = fso.GetParentFolderName(here)                            ' ...\Downloads
bridge = root & "\qa-evidence"
If Not fso.FolderExists(bridge) Then fso.CreateFolder bridge
outDir = bridge & "\out"
If Not fso.FolderExists(outDir) Then fso.CreateFolder outDir
adb = """" & here & "\adb.exe"""
req = bridge & "\req.txt": doneF = bridge & "\done.txt": logF = bridge & "\bridge_log.txt"
stopping = False

Sub WriteText(p, t)
  Dim f: Set f = fso.CreateTextFile(p, True): f.Write t: f.Close
End Sub
Sub AppendLog(t)
  Dim f: Set f = fso.OpenTextFile(logF, 8, True): f.WriteLine Now & "  " & t: f.Close
End Sub
Function ReadText(p)
  Dim f: ReadText = ""
  If fso.FileExists(p) Then
    If fso.GetFile(p).Size > 0 Then Set f = fso.OpenTextFile(p, 1): ReadText = f.ReadAll: f.Close
  End If
End Function
' Outer quotes are required: cmd /c strips the first and last quote of the line.
Function RunCmd(c)
  RunCmd = sh.Run("cmd /c """ & c & """", 0, True)
End Function
Function Rx(pat, s)
  Dim re: Set re = New RegExp: re.Pattern = pat: Rx = re.Test(s)
End Function
Function SafeName(n)
  Dim re: Set re = New RegExp: re.Pattern = "[^A-Za-z0-9_\-]": re.Global = True
  SafeName = re.Replace(n, ""): If SafeName = "" Then SafeName = "x"
End Function
Function AppInFront()
  Dim tmp: tmp = bridge & "\focus.tmp"
  RunCmd adb & " shell ""dumpsys window | grep -E 'mCurrentFocus|mFocusedApp'"" > """ & tmp & """ 2>&1"
  lastFocus = Replace(Replace(ReadText(tmp), vbCr, " "), vbLf, " ")
  AppInFront = (InStr(lastFocus, APP_PACKAGE & "/") > 0) And (InStr(lastFocus, "permissioncontroller") = 0)
End Function

Function Handle(line)
  Dim p, cmd, nm, k, t, n
  p = Split(line, " "): cmd = LCase(p(0)): n = UBound(p)
  ' Everything except focus/info/start/wait/recpull/log requires the app to be on screen.
  If Rx("^(shot|ui|tap|swipe|text|key|recstart)$", cmd) Then
    If Not AppInFront() Then Handle = "REFUSED (app not on screen): " & lastFocus: Exit Function
  End If
  Select Case cmd
    Case "shot"
      If n < 1 Then Handle = "ERR shot name": Exit Function
      nm = SafeName(p(1)): RunCmd adb & " exec-out screencap -p > """ & outDir & "\" & nm & ".png"""
      Handle = "OK shot " & nm
    Case "ui"
      If n < 1 Then Handle = "ERR ui name": Exit Function
      nm = SafeName(p(1))
      RunCmd adb & " shell uiautomator dump /sdcard/qa_ui.xml"
      RunCmd adb & " pull /sdcard/qa_ui.xml """ & outDir & "\" & nm & ".xml"""
      Handle = "OK ui " & nm
    Case "log"
      If n < 1 Then Handle = "ERR log name": Exit Function
      nm = SafeName(p(1))
      RunCmd adb & " shell ""logcat -d -t 600 --pid=$(pidof " & APP_PACKAGE & ")"" > """ & outDir & "\" & nm & ".txt"" 2>&1"
      Handle = "OK log " & nm
    Case "info"
      RunCmd adb & " shell ""getprop ro.product.manufacturer; getprop ro.product.model; getprop ro.build.version.release; getprop ro.build.version.sdk; wm size; wm density; dumpsys package " & APP_PACKAGE & " | grep -E 'versionName|granted='"" > """ & outDir & "\info.txt"" 2>&1"
      Handle = "OK info"
    Case "focus"
      AppInFront: Handle = "focus: " & lastFocus
    Case "start"
      RunCmd adb & " shell monkey -p " & APP_PACKAGE & " -c android.intent.category.LAUNCHER 1"
      Handle = "OK start"
    Case "wait"
      If n >= 1 Then
        If Rx("^[0-9]{1,5}$", p(1)) Then WScript.Sleep CLng(p(1))
      End If
      Handle = "OK wait"
    Case "recstart"
      If n < 2 Then Handle = "ERR recstart name secs": Exit Function
      If Not Rx("^[0-9]{1,3}$", p(2)) Then Handle = "ERR secs": Exit Function
      If CLng(p(2)) > 180 Then Handle = "ERR max 180": Exit Function
      sh.Run "cmd /c """ & adb & " shell screenrecord --time-limit " & p(2) & " /sdcard/qa_rec_" & SafeName(p(1)) & ".mp4""", 0, False
      Handle = "OK recstart " & SafeName(p(1))
    Case "recpull"
      If n < 1 Then Handle = "ERR recpull name": Exit Function
      nm = SafeName(p(1))
      RunCmd adb & " pull /sdcard/qa_rec_" & nm & ".mp4 """ & outDir & "\rec_" & nm & ".mp4"""
      Handle = "OK recpull " & nm
    Case "tap"
      If n < 2 Then Handle = "ERR tap x y": Exit Function
      If Not (Rx("^[0-9]{1,4}$", p(1)) And Rx("^[0-9]{1,4}$", p(2))) Then Handle = "ERR coords": Exit Function
      RunCmd adb & " shell input tap " & p(1) & " " & p(2): Handle = "OK tap " & p(1) & "," & p(2)
    Case "swipe"
      If n < 5 Then Handle = "ERR swipe x1 y1 x2 y2 ms": Exit Function
      For k = 1 To 5
        If Not Rx("^[0-9]{1,4}$", p(k)) Then Handle = "ERR swipe nums": Exit Function
      Next
      RunCmd adb & " shell input swipe " & p(1) & " " & p(2) & " " & p(3) & " " & p(4) & " " & p(5): Handle = "OK swipe"
    Case "key"
      If n < 1 Then Handle = "ERR key name": Exit Function
      k = UCase(p(1))
      If Not Rx("^(BACK|ENTER|DEL|TAB|ESCAPE|MOVE_END|MOVE_HOME|DPAD_DOWN|DPAD_UP)$", k) Then Handle = "REFUSED key " & k: Exit Function
      RunCmd adb & " shell input keyevent KEYCODE_" & k: Handle = "OK key " & k
    Case "text"
      t = Mid(line, 6)
      If Not Rx("^[A-Za-z0-9@._+\- ]{1,120}$", t) Then Handle = "REFUSED text (letters, digits, @ . _ + - space only)": Exit Function
      RunCmd adb & " shell input text """ & Replace(t, " ", "%s") & """": Handle = "OK text"
    Case Else
      Handle = "ERR unknown " & cmd
  End Select
End Function

Dim content, l, piece, out
AppendLog "bridge started for " & APP_PACKAGE
WriteText bridge & "\bridge_running.txt", "started " & Now
Do
  If fso.FileExists(req) Then
    WScript.Sleep 150
    content = ReadText(req)
    On Error Resume Next: fso.DeleteFile req, True: On Error GoTo 0
    out = ""
    For Each l In Split(Replace(content, vbCrLf, vbLf), vbLf)
      l = Trim(l)
      If Left(l, 1) = "#" Then
        out = out & l & vbCrLf
      ElseIf l <> "" Then
        For Each piece In Split(l, ";")
          piece = Trim(piece)
          If LCase(piece) = "stopbridge" Then
            stopping = True: out = out & "OK stopping" & vbCrLf
          ElseIf piece <> "" Then
            out = out & Handle(piece) & vbCrLf
          End If
        Next
      End If
    Next
    AppendLog Replace(out, vbCrLf, " | ")
    WriteText doneF, out
    If stopping Then Exit Do
  End If
  WScript.Sleep 300
Loop
AppendLog "bridge stopped"
WriteText bridge & "\bridge_running.txt", "stopped " & Now
