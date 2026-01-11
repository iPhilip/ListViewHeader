; Example demonstrating the OnNotify method to freeze a ListView column.

#Requires AutoHotkey v2.0
#Include ..\Lib\ListViewHeader Class.ahk

FrozenColumn := 2

MyGui := Gui()
LV := MyGui.Add('ListView', 'r10', ['Column 1', 'Column 2', 'Column 3'])
Loop 10
   LV.Add( , A_Index, 10 - A_Index, A_Index)
Header := ListViewHeader(LV)
Header.OnNotify(HDN_BEGINTRACKW := -326, OnBeginTrack)
MyGui.Show()

OnBeginTrack(this, lParam) {
   Column := NumGet(lParam, 3 * A_PtrSize, 'Int') + 1
   return Column = FrozenColumn
}
