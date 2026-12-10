unit Graphics_Bitmap32;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Graphics, IntfGraphics, FPImage, Math, Support_Stream;

type
  TLongWordArray = array[0..(MaxInt div 4) - 1] of LongWord;
  PLongWordArray = ^TLongWordArray;

  CBitmap32 = class(TObject)
  public
    exists: Boolean;
    width: Integer;
    height: Integer;
    bits: PLongWordArray;
    constructor CreateFromBitmap(bmp: TBitmap; trans, smooth: Boolean);
    constructor CreateFromBitmap24(bmp: TBitmap; trans, smooth: Boolean);
    constructor CreateFromBitmap32(bmp: TBitmap; trans, smooth: Boolean);
    destructor Destroy; override;
    procedure RemoveBackground;
    procedure SmoothEdges;
    procedure ImproveBoundary;
    function SaveToStream(str: CStream): Boolean;
  end;

implementation

constructor CBitmap32.CreateFromBitmap(bmp: TBitmap; trans, smooth: Boolean);
var
  tmp: TBitmap;
begin
  exists := False;
  if bmp <> nil then
  begin
    if bmp.PixelFormat = pf24bit then
      CreateFromBitmap24(bmp, trans, smooth)
    else if bmp.PixelFormat = pf32bit then
      CreateFromBitmap32(bmp, trans, smooth)
    else
    begin
      tmp := TBitmap.Create;
      tmp.Assign(bmp);
      tmp.PixelFormat := pf24bit;
      CreateFromBitmap24(tmp, trans, smooth);
      tmp.Free;
    end;
  end;
end;

constructor CBitmap32.CreateFromBitmap24(bmp: TBitmap; trans, smooth: Boolean);
var
  img: TLazIntfImage;
  x, y: Integer;
{$IFDEF DARWIN}
  p: PByte;
{$ELSE}
  c: TFPColor;
{$ENDIF}
begin
  exists := False;
  if (bmp <> nil) and (bmp.PixelFormat = pf24bit) then
  begin
    exists := True;
    width := bmp.Width;
    height := bmp.Height;
    GetMem(bits, 4 * width * height);
    img := bmp.CreateIntfImage;
    for y := 0 to height - 1 do
    begin
{$IFDEF DARWIN}
      p := PByte(img.GetDataLineStart(y));
      for x := 0 to width - 1 do
        bits^[x + y * width] :=
          LongWord(p[4 * x + 3]) +
          (LongWord(p[4 * x + 2]) shl 8) +
          (LongWord(p[4 * x + 1]) shl 16) +
          $FF000000;
{$ELSE}
      for x := 0 to width - 1 do
      begin
        c := img.Colors[x, y];
        bits^[x + y * width] :=
          LongWord(c.blue shr 8) +
          (LongWord(c.green shr 8) shl 8) +
          (LongWord(c.red shr 8) shl 16) +
          $FF000000;
      end;
{$ENDIF}
    end;
    img.Free;
    if trans then
    begin
      RemoveBackground;
      if smooth then
        SmoothEdges;
    end;
  end;
end;

constructor CBitmap32.CreateFromBitmap32(bmp: TBitmap; trans, smooth: Boolean);
var
  img: TLazIntfImage;
  x, y: Integer;
{$IFDEF DARWIN}
  p: PByte;
{$ELSE}
  c: TFPColor;
{$ENDIF}
begin
  exists := False;
  if (bmp <> nil) and (bmp.PixelFormat = pf32bit) then
  begin
    exists := True;
    width := bmp.Width;
    height := bmp.Height;
    GetMem(bits, 4 * width * height);
    img := bmp.CreateIntfImage;
    for y := 0 to height - 1 do
    begin
{$IFDEF DARWIN}
      p := PByte(img.GetDataLineStart(y));
      for x := 0 to width - 1 do
        bits^[x + y * width] :=
          LongWord(p[4 * x + 3]) +
          (LongWord(p[4 * x + 2]) shl 8) +
          (LongWord(p[4 * x + 1]) shl 16) +
          (LongWord(p[4 * x]) shl 24);
{$ELSE}
      for x := 0 to width - 1 do
      begin
        c := img.Colors[x, y];
        bits^[x + y * width] :=
          LongWord(c.blue shr 8) +
          (LongWord(c.green shr 8) shl 8) +
          (LongWord(c.red shr 8) shl 16) +
          (LongWord(c.alpha shr 8) shl 24);
      end;
{$ENDIF}
    end;
    img.Free;
    if trans then
    begin
      RemoveBackground;
      if smooth then
        SmoothEdges;
    end;
  end;
end;

procedure CBitmap32.RemoveBackground;
var
  col: LongWord;
  i: Integer;
begin
  if (not exists) or (height = 0) or (width = 0) then
    Exit;
  col := bits^[width * (height - 1)] and $00FFFFFF;
  for i := 0 to width * height - 1 do
    if (bits^[i] and $00FFFFFF) = col then
      bits^[i] := bits^[i] and $00FFFFFF;
  ImproveBoundary;
end;

procedure CBitmap32.SmoothEdges;
var
  x, y, xx, yy: Integer;
begin
  if (not exists) or (height = 0) or (width = 0) then
    Exit;
  for y := 0 to height - 1 do
    for x := 0 to width - 1 do
      if (bits^[x + y * width] and $FF000000) = 0 then
      begin
        for yy := Max(0, y - 1) to Min(height - 1, y + 1) do
          for xx := Max(0, x - 1) to Min(width - 1, x + 1) do
            if bits^[xx + yy * width] >= $20000000 then
              bits^[xx + yy * width] := bits^[xx + yy * width] - $20000000;
      end;
end;

procedure CBitmap32.ImproveBoundary;
var
  x, y: Integer;
begin
  if (not exists) or (height = 0) or (width = 0) then
    Exit;
  for y := 0 to height - 1 do
    for x := 0 to width - 1 do
      if (bits^[x + y * width] and $FF000000) = 0 then
      begin
        if (x > 0) and ((bits^[x - 1 + y * width] and $FF000000) <> 0) then
          bits^[x + y * width] := bits^[x - 1 + y * width] and $00FFFFFF
        else if (x < width - 1) and ((bits^[x + 1 + y * width] and $FF000000) <> 0) then
          bits^[x + y * width] := bits^[x + 1 + y * width] and $00FFFFFF
        else if (y > 0) and ((bits^[x + (y - 1) * width] and $FF000000) <> 0) then
          bits^[x + y * width] := bits^[x + (y - 1) * width] and $00FFFFFF
        else if (y < height - 1) and ((bits^[x + (y + 1) * width] and $FF000000) <> 0) then
          bits^[x + y * width] := bits^[x + (y + 1) * width] and $00FFFFFF;
      end;
end;

function CBitmap32.SaveToStream(str: CStream): Boolean;
var
  mem: TMemoryStream;
begin
  str.WriteInteger(540);
  str.WriteBoolean(exists);
  if exists then
  begin
    str.WriteInteger(width);
    str.WriteInteger(height);
    mem := TMemoryStream.Create;
    mem.WriteBuffer(bits^, 4 * width * height);
    str.WriteStreamC(mem);
    mem.Free;
  end;
  Result := True;
end;

destructor CBitmap32.Destroy;
begin
  if exists then
    FreeMem(bits);
  inherited Destroy;
end;

end.
