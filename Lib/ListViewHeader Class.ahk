#Requires AutoHotkey v2.0

; -----------------------------------------------------------------------------
; class ListViewHeader
;
; A class for dealing with ListView headers.
;
; Author: iPhilip
;
; User Properties:
;
; Width[Index]
; Height
; RECT[Index]
;
; User Methods:
;
; GetInfo(X, Y)
; OnNotify(NotifyCode, Callback, AddRemove?)
;
; See the specific property or method below for more details.
; -----------------------------------------------------------------------------

class ListViewHeader
{
   static WM_NOTIFY := 0x004E
   
   static __New() => this.Prototype.Class := this
   
   ; https://learn.microsoft.com/en-us/windows/win32/controls/lvm-getheader - LVM_GETHEADER message
   
   __New(LV) {
      static LVM_GETHEADER := 0x101F
      this.hwnd := SendMessage(LVM_GETHEADER, 0, 0, LV)
      this.NotifyMap := Map()
   }
   
   __Delete() {
      for , CallbackMap in this.NotifyMap {
         for , BoundFunc in CallbackMap {
            OnMessage this.Class.WM_NOTIFY, BoundFunc, 0
            ObjPtrAddRef(this)
         }
      }
      this.NotifyMap := UnSet
   }
   
   ; ---------------
   ; User Properties
   ; ---------------
   
   Width[Index] => (RECT := this.RECT[Index], NumGet(RECT, 8, 'Int') - NumGet(RECT, 0, 'Int'))
   
   Height => (RECT := this.RECT[1], NumGet(RECT, 12, 'Int') - NumGet(RECT, 4, 'Int'))
   
   ; https://learn.microsoft.com/en-us/windows/win32/controls/hdm-getitemrect - HDM_GETITEMRECT message
   
   RECT[Index]
   {
      get {
         static HDM_GETITEMRECT := 0x1207
         if !SendMessage(HDM_GETITEMRECT, Index - 1, RECT := Buffer(16), this.hwnd)
            throw OSError('HDM_GETITEMRECT failed.', -1)
         return RECT
      }
   }
   
   ; ------------
   ; User Methods
   ; ------------
   
   ; GetInfo(X, Y)
   ;
   ; Gets information about the position of the coordinates relative to the header control and,
   ; if the coordinates are inside the bounds of the header control, the column number.
   ;
   ; Parameters:
   ;   1. X - The x-coordinate of the point in client coordinates.
   ;   2. Y - The y-coordinate of the point in client coordinates.
   ;
   ; Return value:
   ;   An object literal with the following properties:
   ;     1. Flags - Value describing the position of the coordinates relative to the header control. See the HHT class.
   ;     2. Item - The column number or 0 if the coordinates are not inside the bounds of the header control.
   ;
   ; References:
   ;   1. https://learn.microsoft.com/en-us/windows/win32/controls/hdm-hittest - HDM_HITTEST message
   
   GetInfo(X, Y) {
      static HDM_HITTEST := 0x1206
      NumPut 'Int', X, 'Int', Y, HDHITTESTINFO := Buffer(16), 0
      SendMessage HDM_HITTEST, 0, HDHITTESTINFO, this.hwnd
      return {Flags: NumGet(HDHITTESTINFO, 8, 'UInt'), Item: NumGet(HDHITTESTINFO, 12, 'Int') + 1}
   }
   
   ; OnNotify(NotifyCode, Callback, AddRemove?)
   ;
   ; Registers a function or callable object to be called when a control notification is received via the WM_NOTIFY message.
   ; The parameters are the same as the GuiControl.OnNotify method. See the reference below.
   ;
   ; Callback is called with two parameters:
   ;   1. this - The class instance
   ;   2. lParam - The address of a notification structure derived from NMHDR
   ;
   ; Reference:
   ;   https://www.autohotkey.com/docs/v2/lib/GuiOnNotify.htm
   
   OnNotify(NotifyCode, Callback, AddRemove?) {
      if this.NotifyMap.Has(NotifyCode) && this.NotifyMap[NotifyCode].Has(Callback) {
         BoundFunc := this.NotifyMap[NotifyCode][Callback]
         if IsSet(AddRemove) && AddRemove = 0 {
            this.NotifyMap[NotifyCode].Delete(Callback)
            if not this.NotifyMap[NotifyCode].Count
               this.NotifyMap.Delete(NotifyCode)
            ObjPtrAddRef(this)
         }
      } else {
         BoundFunc := ObjBindMethod(this, 'ClassCallback', NotifyCode, Callback)
         if not this.NotifyMap.Has(NotifyCode)
            this.NotifyMap[NotifyCode] := Map()
         this.NotifyMap[NotifyCode][Callback] := BoundFunc
         ObjRelease(ObjPtr(this))
      }
      OnMessage this.Class.WM_NOTIFY, BoundFunc, AddRemove ?? 1
   }
   
   ; --------------
   ; Helper Methods
   ; --------------
   
   ClassCallback(NotifyCode, Callback, wParam, lParam, *) {
      Critical
      hwndFrom := NumGet(lParam, 0, 'Ptr')
      if hwndFrom = this.hwnd {
         Code := NumGet(lParam + 2 * A_PtrSize, 'Int')
         if Code = NotifyCode
            return Callback.Call(this, lParam)
      }
   }
   
   FormatError(ErrorNo) => RegExReplace(OSError(ErrorNo).Message, '^\([x[:xdigit:]]+\) ')
}

; -----------------------------------------------------------------------------
; class HHT
; Possible values of the Flags property of the object literal returned by the GetInfo() method.
; https://learn.microsoft.com/en-us/windows/win32/api/commctrl/ns-commctrl-hdhittestinfo - HDHITTESTINFO structure
; -----------------------------------------------------------------------------

class HHT
{
   static HHT_NOWHERE         := 0x0001
   static HHT_ONHEADER        := 0x0002
   static HHT_ONDIVIDER       := 0x0004
   static HHT_ONDIVOPEN       := 0x0008
   static HHT_ONFILTER        := 0x0010
   static HHT_ONFILTERBUTTON  := 0x0020
   static HHT_ABOVE           := 0x0100
   static HHT_BELOW           := 0x0200
   static HHT_TORIGHT         := 0x0400
   static HHT_TOLEFT          := 0x0800
   static HHT_ONITEMSTATEICON := 0x1000
   static HHT_ONDROPDOWN      := 0x2000
   static HHT_ONOVERFLOW      := 0x4000
}
