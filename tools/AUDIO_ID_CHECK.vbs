' AUDIO_ID_CHECK.vbs - double-click me on the Windows XP machine.
' Writes IDS_RESULT.TXT (next to this script) listing all hardware IDs,
' with sound/multimedia and problem devices called out at the top.

On Error Resume Next

Set fso = CreateObject("Scripting.FileSystemObject")
scriptDir = fso.GetParentFolderName(WScript.ScriptFullName)
outPath = scriptDir & "\IDS_RESULT.TXT"
Set out = fso.CreateTextFile(outPath, True)

Set wmi = GetObject("winmgmts:\\.\root\cimv2")

out.WriteLine "=== AUDIO / MULTIMEDIA DEVICES ==="
Set devs = wmi.ExecQuery("SELECT * FROM Win32_PnPEntity")
For Each d In devs
    nm = "" : nm = d.Name
    id = "" : id = d.DeviceID
    lnm = LCase(nm & " " & id)
    If InStr(lnm, "audio") > 0 Or InStr(lnm, "sound") > 0 Or InStr(lnm, "multimedia") > 0 _
       Or InStr(lnm, "media") > 0 Or InStr(id, "VEN_1039") > 0 Then
        out.WriteLine nm & "  -->  " & id
    End If
Next
out.WriteLine ""

out.WriteLine "=== PROBLEM DEVICES (yellow ? or ! in Device Manager) ==="
Set devs2 = wmi.ExecQuery("SELECT * FROM Win32_PnPEntity WHERE ConfigManagerErrorCode <> 0")
For Each d In devs2
    out.WriteLine d.Name & "  -->  " & d.DeviceID & "  [error code " & d.ConfigManagerErrorCode & "]"
Next
out.WriteLine ""

out.WriteLine "=== ALL PCI DEVICES ==="
Set devs3 = wmi.ExecQuery("SELECT * FROM Win32_PnPEntity")
For Each d In devs3
    id = "" : id = d.DeviceID
    If Left(id, 4) = "PCI\" Then
        out.WriteLine d.Name & "  -->  " & id
    End If
Next

out.WriteLine ""
out.WriteLine "=== SYSTEM ==="
Set sys = wmi.ExecQuery("SELECT * FROM Win32_ComputerSystem")
For Each s In sys
    out.WriteLine "Manufacturer: " & s.Manufacturer & "   Model: " & s.Model
Next

out.Close
MsgBox "Done! Results saved to:" & vbCrLf & outPath, vbInformation, "Audio ID Check"
