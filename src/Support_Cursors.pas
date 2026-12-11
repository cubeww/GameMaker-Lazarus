unit Support_Cursors;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Controls, Forms, Graphics, LResources, InterfaceBase;

const
  crPaint    = 5;
  crText     = 6;
  crPick     = 7;
  crSpray    = 8;
  crRect     = 9;
  crRRect    = 10;
  crCirc     = 11;
  crLine     = 12;
  crFill     = 13;
  crMove     = 14;
  crPolyLine = 15;
  crPolygon  = 16;
  crErase    = 17;
  crSRect    = 18;
  crSRectP   = 19;
  crSRectM   = 20;
  crSWand    = 21;
  crSWandP   = 22;
  crSWandM   = 23;
  crSSpray   = 24;
  crSSprayP  = 25;
  crSSprayM  = 26;
  crChange   = 27;

procedure LoadCursors;

implementation

var
  FCursorsLoaded: Boolean = False;

procedure LoadSingleCursor(ACursorID: TCursor; const AResName: string);
begin
  try
    if LazarusResources.Find(AResName) <> nil then
      Screen.Cursors[ACursorID] := LoadCursorFromLazarusResource(AResName);
  except
  end;
end;

procedure LoadCursors;
begin
  if FCursorsLoaded then
    Exit;
  if (Screen = nil) or (WidgetSet = nil) then
    Exit;

  LoadSingleCursor(crPaint,    'PAINT_CURSOR');
  LoadSingleCursor(crText,     'TEXT_CURSOR');
  LoadSingleCursor(crPick,     'PICK_CURSOR');
  LoadSingleCursor(crSpray,    'SPRAY_CURSOR');
  LoadSingleCursor(crRect,     'RECT_CURSOR');
  LoadSingleCursor(crRRect,    'RRECT_CURSOR');
  LoadSingleCursor(crCirc,     'CIRC_CURSOR');
  LoadSingleCursor(crLine,     'LINE_CURSOR');
  LoadSingleCursor(crFill,     'FILL_CURSOR');
  LoadSingleCursor(crMove,     'MOVE_CURSOR');
  LoadSingleCursor(crPolyLine, 'POLYLINE_CURSOR');
  LoadSingleCursor(crPolygon,  'POLYGON_CURSOR');
  LoadSingleCursor(crErase,    'ERASE_CURSOR');
  LoadSingleCursor(crSRect,    'SRECT_CURSOR');
  LoadSingleCursor(crSRectP,   'SRECT_CURSOR_P');
  LoadSingleCursor(crSRectM,   'SRECT_CURSOR_M');
  LoadSingleCursor(crSWand,    'SWAND_CURSOR');
  LoadSingleCursor(crSWandP,   'SWAND_CURSOR_P');
  LoadSingleCursor(crSWandM,   'SWAND_CURSOR_M');
  LoadSingleCursor(crSSpray,   'SSPRAY_CURSOR');
  LoadSingleCursor(crSSprayP,  'SSPRAY_CURSOR_P');
  LoadSingleCursor(crSSprayM,  'SSPRAY_CURSOR_M');
  LoadSingleCursor(crChange,   'CHANGE_CURSOR');

  FCursorsLoaded := True;
end;

initialization
  {$I Support_Cursors_Res.lrs}
  LoadCursors;

end.
