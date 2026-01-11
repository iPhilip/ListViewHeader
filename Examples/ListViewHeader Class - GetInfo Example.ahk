; Example demonstrating the GetInfo method to display the location of the cursor relative to the ListView header.

#Requires AutoHotkey v2.0
#Include ..\Lib\ListViewHeader Class.ahk

MyGui := Gui()
LV := MyGui.Add('ListView', 'r10', ['Column 1', 'Hidden Column', 'Column 3', 'Column 4'])
Loop 10
   LV.Add( , A_Index, A_Index, 10 - A_Index, A_Index)
LV.ModifyCol(2, 0)
Header := ListViewHeader(LV)
OnMessage WM_MOUSEMOVE := 0x0200, OnMouseMove
MyGui.Show()

OnMouseMove(wParam, lParam, msg, hwnd) {
   X := lParam & 0xFFFF
   Y := lParam >> 16
   if hwnd = MyGui.Hwnd || hwnd = LV.Hwnd {
      NumPut 'Int', X, 'Int', Y, POINT := Buffer(8), 0
      if !DllCall('User32.dll\ClientToScreen', 'Ptr', hwnd, 'Ptr', POINT, 'Int')
         throw OSError('ClientToScreen failed.', -1)
      if !DllCall('User32.dll\ScreenToClient', 'Ptr', Header.hwnd, 'Ptr', POINT, 'Int')
         throw OSError('ScreenToClient failed.', -1)
      X := NumGet(POINT, 0, 'Int'), Y := NumGet(POINT, 4, 'Int')
   }
   Info := Header.GetInfo(X, Y)
   ToolTip 'The cursor is ' GetLocation(Info.Flags) (Info.Item ? ' (Column ' Info.Item ')' : '') '.'
}

GetLocation(Flags) {
   static Where := Map(HHT.HHT_NOWHERE, 'not over a header item'
                     , HHT.HHT_ONHEADER, 'on the header'
                     , HHT.HHT_ONDIVIDER, 'on the divider'
                     , HHT.HHT_ONDIVOPEN, 'on the divider of a column of zero width'
                     , HHT.HHT_ONFILTER, 'over the filter area'
                     , HHT.HHT_ONFILTERBUTTON, 'on the filter button'
                     , HHT.HHT_ABOVE, 'above the header'
                     , HHT.HHT_BELOW, 'below the header'
                     , HHT.HHT_TORIGHT, 'to the right of the header'
                     , HHT.HHT_TOLEFT, 'to the left of the header'
                     , HHT.HHT_ONITEMSTATEICON, 'over the icon'
                     , HHT.HHT_ONDROPDOWN, 'on the split button'
                     , HHT.HHT_ONOVERFLOW, 'on the overflow button')
   
   Location := ''
   for Flag, Description in Where {
      if Flags & Flag {
         Location .= Description '/'
         Flags &= ~Flag
         if !Flags
            break
      }
   }
   return SubStr(Location, 1, -1)
}
