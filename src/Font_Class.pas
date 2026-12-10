unit Font_Class;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Graphics, IntfGraphics, FPImage, Support_Stream;

type
  CFont = class(TObject)
  private
    ffirst: Integer;
    flast: Integer;
    dx: array[0..255] of Integer;
    dy: array[0..255] of Integer;
    dw: array[0..255] of Integer;
    dh: array[0..255] of Integer;
    ds: array[0..255] of Integer;
    doff: array[0..255] of Integer;
    mapw: Integer;
    maph: Integer;
    map: array of Byte;
    procedure CreateFont;
    procedure SetFirst(val: Integer);
    procedure SetLast(val: Integer);
  public
    name: string;
    size: Integer;
    bold: Boolean;
    italic: Boolean;
    property first: Integer read ffirst write SetFirst;
    property last: Integer read flast write SetLast;
    constructor Create;
    destructor Destroy; override;
    procedure Clear;
    procedure Assign(fnt: CFont);
    function GetFont: TFont;
    function LoadFromStream(str: CStream): Boolean;
    function SaveToStream(str: CStream; exe: Boolean): Boolean;
  end;

implementation

procedure CFont.CreateFont;
var
  bmp: TBitmap;
  f: TFont;
  img: TLazIntfImage;
  x, y, h, i: Integer;
{$IFDEF DARWIN}
  p: PByte;
{$ELSE}
  c: TFPColor;
  val: Integer;
{$ENDIF}
begin
  bmp := TBitmap.Create;
  bmp.PixelFormat := pf24bit;
  f := GetFont;
  bmp.Canvas.Font.Assign(f);
  f.Free;

  mapw := 64;
  repeat
    mapw := mapw * 2;
    x := 0;
    y := 0;
    h := bmp.Canvas.TextHeight('Ag');
    for i := ffirst to flast do
    begin
      dw[i] := bmp.Canvas.TextWidth(Chr(i));
      if italic then
        dw[i] := dw[i] + (h div 2) + 1;
      ds[i] := dw[i];
      doff[i] := 0;
      dh[i] := h;
      if (x > 0) and (x + dw[i] >= mapw) then
      begin
        x := 0;
        y := y + h + 4;
      end;
      dx[i] := x;
      dy[i] := y;
      x := x + dw[i] + 8;
    end;
    maph := y + h;
  until maph <= mapw;

  SetLength(map, mapw * maph);
  bmp.Width := mapw;
  bmp.Height := maph;

  // Pass 1: White text on black background
  bmp.Canvas.Brush.Color := clBlack;
  bmp.Canvas.Brush.Style := bsSolid;
  bmp.Canvas.FillRect(Rect(0, 0, mapw, maph));
  bmp.Canvas.Font.Color := clWhite;
  bmp.Canvas.Brush.Style := bsClear;
  for i := ffirst to flast do
    bmp.Canvas.TextOut(dx[i], dy[i], Chr(i));

  img := bmp.CreateIntfImage;
  for y := 0 to maph - 1 do
  begin
{$IFDEF DARWIN}
    p := PByte(img.GetDataLineStart(y));
    for x := 0 to mapw - 1 do
      map[x + y * mapw] :=
        (Integer(p[4 * x + 1]) + Integer(p[4 * x + 2]) + Integer(p[4 * x + 3])) div 3;
{$ELSE}
    for x := 0 to mapw - 1 do
    begin
      c := img.Colors[x, y];
      map[x + y * mapw] :=
        (Integer(c.red shr 8) + Integer(c.green shr 8) + Integer(c.blue shr 8)) div 3;
    end;
{$ENDIF}
  end;
  img.Free;

  // Pass 2: Black text on white background, averaged with Pass 1
  bmp.Canvas.Brush.Color := clWhite;
  bmp.Canvas.Brush.Style := bsSolid;
  bmp.Canvas.FillRect(Rect(0, 0, mapw, maph));
  bmp.Canvas.Font.Color := clBlack;
  bmp.Canvas.Brush.Style := bsClear;
  for i := ffirst to flast do
    bmp.Canvas.TextOut(dx[i], dy[i], Chr(i));

  img := bmp.CreateIntfImage;
  for y := 0 to maph - 1 do
  begin
{$IFDEF DARWIN}
    p := PByte(img.GetDataLineStart(y));
    for x := 0 to mapw - 1 do
      map[x + y * mapw] :=
        (Integer(map[x + y * mapw]) + 255 -
        ((Integer(p[4 * x + 1]) + Integer(p[4 * x + 2]) + Integer(p[4 * x + 3])) div 3)) div 2;
{$ELSE}
    for x := 0 to mapw - 1 do
    begin
      c := img.Colors[x, y];
      val := (Integer(c.red shr 8) + Integer(c.green shr 8) + Integer(c.blue shr 8)) div 3;
      map[x + y * mapw] := (Integer(map[x + y * mapw]) + 255 - val) div 2;
    end;
{$ENDIF}
  end;
  img.Free;
  bmp.Free;
end;

function CFont.GetFont: TFont;
begin
  Result := TFont.Create;
  Result.Name := name;
  Result.Size := size;
  Result.Style := [];
  if bold then
    Result.Style := Result.Style + [fsBold];
  if italic then
    Result.Style := Result.Style + [fsItalic];
end;

procedure CFont.SetFirst(val: Integer);
begin
  if val <= 0 then
    ffirst := 0
  else
    ffirst := val;
end;

procedure CFont.SetLast(val: Integer);
begin
  if val >= 255 then
    flast := 255
  else
    flast := val;
end;

constructor CFont.Create;
begin
  Clear;
end;

procedure CFont.Clear;
begin
  name := 'Arial';
  size := 12;
  bold := False;
  italic := False;
  ffirst := 32;
  flast := 127;
end;

procedure CFont.Assign(fnt: CFont);
begin
  Clear;
  if fnt = nil then
    Exit;
  name := fnt.name;
  size := fnt.size;
  bold := fnt.bold;
  italic := fnt.italic;
  ffirst := fnt.ffirst;
  flast := fnt.flast;
end;

function CFont.LoadFromStream(str: CStream): Boolean;
begin
  Result := False;
  Clear;
  if str.ReadInteger <> 540 then
    Exit;
  name := str.ReadString;
  size := str.ReadInteger;
  bold := str.ReadBoolean;
  italic := str.ReadBoolean;
  ffirst := str.ReadInteger;
  flast := str.ReadInteger;
  Result := True;
end;

function CFont.SaveToStream(str: CStream; exe: Boolean): Boolean;
var
  i: Integer;
  mem: TMemoryStream;
begin
  str.WriteInteger(540);
  str.WriteString(name);
  str.WriteInteger(size);
  str.WriteBoolean(bold);
  str.WriteBoolean(italic);
  str.WriteInteger(ffirst);
  str.WriteInteger(flast);
  if exe then
  begin
    CreateFont;
    for i := 0 to 255 do
    begin
      str.WriteInteger(dx[i]);
      str.WriteInteger(dy[i]);
      str.WriteInteger(dw[i]);
      str.WriteInteger(dh[i]);
      str.WriteInteger(ds[i]);
      str.WriteInteger(doff[i]);
    end;
    str.WriteInteger(mapw);
    str.WriteInteger(maph);
    mem := TMemoryStream.Create;
    mem.WriteBuffer(map[0], mapw * maph);
    str.WriteStreamC(mem);
    mem.Free;
    SetLength(map, 0);
  end;
  Result := True;
end;

destructor CFont.Destroy;
begin
  inherited Destroy;
end;

end.
