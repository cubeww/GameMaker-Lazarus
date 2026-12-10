unit Support_OS;

{$mode delphi}{$H+}

interface

uses
  Classes, LCLType;

const
  {$IFDEF DARWIN}
  SYS_UNDOKEY: Word = VK_Z;
  SYS_UNDOSHIFT: TShiftState = [ssMeta];
  SYS_REDOKEY: Word = VK_Z;
  SYS_REDOSHIFT: TShiftState = [ssShift, ssMeta];
  SYS_PASTEKEY: Word = VK_V;
  SYS_PASTESHIFT: TShiftState = [ssMeta];
  SYS_CUTKEY: Word = VK_X;
  SYS_CUTSHIFT: TShiftState = [ssMeta];
  SYS_COPYKEY: Word = VK_C;
  SYS_COPYSHIFT: TShiftState = [ssMeta];
  SYS_SELECTALL: Word = VK_A;
  SYS_SELECTALLSHIFT: TShiftState = [ssMeta];
  {$ELSE}
  SYS_UNDOKEY: Word = VK_Z;
  SYS_UNDOSHIFT: TShiftState = [ssCtrl];
  SYS_REDOKEY: Word = VK_Z;
  SYS_REDOSHIFT: TShiftState = [ssShift, ssCtrl];
  SYS_PASTEKEY: Word = VK_V;
  SYS_PASTESHIFT: TShiftState = [ssCtrl];
  SYS_CUTKEY: Word = VK_X;
  SYS_CUTSHIFT: TShiftState = [ssCtrl];
  SYS_COPYKEY: Word = VK_C;
  SYS_COPYSHIFT: TShiftState = [ssCtrl];
  SYS_SELECTALL: Word = VK_A;
  SYS_SELECTALLSHIFT: TShiftState = [ssCtrl];
  {$ENDIF}

implementation

end.
