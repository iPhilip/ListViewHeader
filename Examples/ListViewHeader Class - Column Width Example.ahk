; Example demonstrating the OnNotify method to display the width of a ListView column after dragging it.

#Requires AutoHotkey v2.0
#Include ..\Lib\ListViewHeader Class.ahk

MyGui := Gui()
LV := MyGui.Add('ListView', 'r10', ['Column 1', 'Column 2', 'Column 3'])
Loop 10
   LV.Add( , A_Index, 10 - A_Index, A_Index)
Header := ListViewHeader(LV)
Header.OnNotify(HDN_ENDTRACK := -327, OnEndTrack)
MyGui.Show()

OnEndTrack(this, lParam) {
   Column := NumGet(lParam, 3 * A_PtrSize, 'Int') + 1
   SetTimer MsgBox.Bind('Column ' Column ' is now ' this.Width[Column] ' pixels wide.'), -1
}
