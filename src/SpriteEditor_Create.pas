unit SpriteEditor_Create;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Math,
  BM32_Color, BM32_Bitmap, BM32_Effect, SpriteEditor_Class;

function Create_SetLength(sp: TEditSprite; numb: Integer): TEditSprite;
function Create_Stretch(sp: TEditSprite; numb: Integer): TEditSprite;
function Create_Reverse(sp: TEditSprite): TEditSprite;
function Create_AddReverse(sp: TEditSprite): TEditSprite;
function Create_Translate(sp: TEditSprite; numb, dx, dy: Integer): TEditSprite;
function Create_Rotate(sp: TEditSprite; numb, angle, quality: Integer): TEditSprite;
function Create_Colorize(sp: TEditSprite; numb: Integer; hue: Byte;
  shift: Boolean): TEditSprite;
function Create_FadeToColor(sp: TEditSprite; numb: Integer;
  col: TColor32): TEditSprite;
function Create_Shrink(sp: TEditSprite; numb, corner,
  quality: Integer): TEditSprite;
function Create_Grow(sp: TEditSprite; numb, corner,
  quality: Integer): TEditSprite;
function Create_Disappear(sp: TEditSprite; numb: Integer): TEditSprite;
function Create_Flatten(sp: TEditSprite; numb, corner,
  quality: Integer): TEditSprite;
function Create_Raise(sp: TEditSprite; numb, corner,
  quality: Integer): TEditSprite;
function Create_Overlay(sp1, sp2: TEditSprite; numb: Integer): TEditSprite;
function Create_Morph(sp1, sp2: TEditSprite; numb: Integer): TEditSprite;

implementation

function Create_SetLength(sp: TEditSprite; numb: Integer): TEditSprite;
var
  i: Integer;
begin
  Result := TEditSprite.Create;
  if (sp = nil) or (sp.number = 0) then
    Exit;
  Result.xorigin := sp.xorigin;
  Result.yorigin := sp.yorigin;
  for i := 0 to numb - 1 do
    Result.Add(sp.image[i mod sp.number]);
end;

function Create_Stretch(sp: TEditSprite; numb: Integer): TEditSprite;
var
  i, idx: Integer;
begin
  Result := TEditSprite.Create;
  if (sp = nil) or (sp.number = 0) or (numb <= 0) then
    Exit;
  Result.xorigin := sp.xorigin;
  Result.yorigin := sp.yorigin;
  for i := 0 to numb - 1 do
  begin
    idx := Floor((sp.number * i) / numb);
    if idx >= sp.number then
      idx := sp.number - 1;
    Result.Add(sp.image[idx]);
  end;
end;

function Create_Reverse(sp: TEditSprite): TEditSprite;
var
  i: Integer;
begin
  Result := TEditSprite.Create;
  if (sp = nil) or (sp.number = 0) then
    Exit;
  Result.xorigin := sp.xorigin;
  Result.yorigin := sp.yorigin;
  for i := sp.number - 1 downto 0 do
    Result.Add(sp.image[i]);
end;

function Create_AddReverse(sp: TEditSprite): TEditSprite;
var
  i: Integer;
begin
  Result := TEditSprite.Create;
  if (sp = nil) or (sp.number = 0) then
    Exit;
  Result.Assign(sp);
  for i := sp.number - 1 downto 0 do
    Result.Add(sp.image[i]);
end;

function Create_Translate(sp: TEditSprite; numb, dx, dy: Integer): TEditSprite;
var
  i: Integer;
begin
  Result := TEditSprite.Create;
  if (sp = nil) or (sp.number = 0) or (numb <= 0) then
    Exit;
  Result.xorigin := sp.xorigin;
  Result.yorigin := sp.yorigin;
  for i := 0 to numb - 1 do
  begin
    Result.Add(sp.image[i mod sp.number]);
    BM32_Shift(Result.image[i],
      Round((dx * i) / numb),
      Round((dy * i) / numb),
      c32Transparent, False, False);
  end;
end;

function Create_Rotate(sp: TEditSprite; numb, angle, quality: Integer): TEditSprite;
var
  i: Integer;
begin
  Result := TEditSprite.Create;
  if (sp = nil) or (sp.number = 0) or (numb <= 0) then
    Exit;
  Result.xorigin := sp.xorigin;
  Result.yorigin := sp.yorigin;
  for i := 0 to numb - 1 do
  begin
    Result.Add(sp.image[i mod sp.number]);
    BM32_Rotate(Result.image[i], (angle * i) / numb, False, False,
      quality, c32Transparent);
  end;
end;

function Create_Colorize(sp: TEditSprite; numb: Integer; hue: Byte;
  shift: Boolean): TEditSprite;
var
  i: Integer;
  tmp: TBitmap32;
  frac: Double;
begin
  Result := TEditSprite.Create;
  if (sp = nil) or (sp.number = 0) or (numb <= 0) then
    Exit;
  Result.xorigin := sp.xorigin;
  Result.yorigin := sp.yorigin;
  for i := 0 to numb - 1 do
  begin
    tmp := TBitmap32.Create(sp.image[i mod sp.number]);
    try
      if shift then
        BM32_ShiftHue(tmp, hue)
      else
        BM32_Colorize(tmp, hue);
      Result.Add(sp.image[i mod sp.number]);
      if numb > 1 then
        frac := i / (numb - 1)
      else
        frac := 1.0;
      BM32_Morph(Result.image[i], tmp, frac);
    finally
      tmp.Free;
    end;
  end;
end;

function Create_FadeToColor(sp: TEditSprite; numb: Integer;
  col: TColor32): TEditSprite;
var
  i, amt: Integer;
begin
  Result := TEditSprite.Create;
  if (sp = nil) or (sp.number = 0) or (numb <= 0) then
    Exit;
  Result.xorigin := sp.xorigin;
  Result.yorigin := sp.yorigin;
  for i := 0 to numb - 1 do
  begin
    Result.Add(sp.image[i mod sp.number]);
    if numb > 1 then
      amt := Round((255 * i) / (numb - 1))
    else
      amt := 255;
    BM32_Fade(Result.image[i], col, amt);
  end;
end;

function Create_Shrink(sp: TEditSprite; numb, corner,
  quality: Integer): TEditSprite;
var
  i: Integer;
  sc: Double;
begin
  Result := TEditSprite.Create;
  if (sp = nil) or (sp.number = 0) or (numb <= 0) then
    Exit;
  Result.xorigin := sp.xorigin;
  Result.yorigin := sp.yorigin;
  for i := 0 to numb - 1 do
  begin
    Result.Add(sp.image[i mod sp.number]);
    sc := 1.0 - (i / numb);
    BM32_Scale(Result.image[i], sc, sc, quality, corner, False, c32Transparent);
  end;
end;

function Create_Grow(sp: TEditSprite; numb, corner,
  quality: Integer): TEditSprite;
var
  i: Integer;
  sc: Double;
begin
  Result := TEditSprite.Create;
  if (sp = nil) or (sp.number = 0) or (numb <= 0) then
    Exit;
  Result.xorigin := sp.xorigin;
  Result.yorigin := sp.yorigin;
  for i := 0 to numb - 1 do
  begin
    Result.Add(sp.image[i mod sp.number]);
    sc := (i + 1) / numb;
    BM32_Scale(Result.image[i], sc, sc, quality, corner, False, c32Transparent);
  end;
end;

function Create_Disappear(sp: TEditSprite; numb: Integer): TEditSprite;
var
  i, val: Integer;
begin
  Result := TEditSprite.Create;
  if (sp = nil) or (sp.number = 0) or (numb <= 0) then
    Exit;
  Result.xorigin := sp.xorigin;
  Result.yorigin := sp.yorigin;
  for i := 0 to numb - 1 do
  begin
    Result.Add(sp.image[i mod sp.number]);
    val := 128 - Floor((128 * i) / numb);
    BM32_Opacity(Result.image[i], val, True);
  end;
end;

function Create_Flatten(sp: TEditSprite; numb, corner,
  quality: Integer): TEditSprite;
var
  i: Integer;
  sc: Double;
begin
  Result := TEditSprite.Create;
  if (sp = nil) or (sp.number = 0) or (numb <= 0) then
    Exit;
  Result.xorigin := sp.xorigin;
  Result.yorigin := sp.yorigin;
  for i := 0 to numb - 1 do
  begin
    Result.Add(sp.image[i mod sp.number]);
    sc := 1.0 - (i / numb);
    if (corner = 2) or (corner = 8) then
      BM32_Scale(Result.image[i], 1.0, sc, quality, corner, False, c32Transparent)
    else
      BM32_Scale(Result.image[i], sc, 1.0, quality, corner, False, c32Transparent);
  end;
end;

function Create_Raise(sp: TEditSprite; numb, corner,
  quality: Integer): TEditSprite;
var
  i: Integer;
  sc: Double;
begin
  Result := TEditSprite.Create;
  if (sp = nil) or (sp.number = 0) or (numb <= 0) then
    Exit;
  Result.xorigin := sp.xorigin;
  Result.yorigin := sp.yorigin;
  for i := 0 to numb - 1 do
  begin
    Result.Add(sp.image[i mod sp.number]);
    sc := (i + 1) / numb;
    if (corner = 2) or (corner = 8) then
      BM32_Scale(Result.image[i], 1.0, sc, quality, corner, False, c32Transparent)
    else
      BM32_Scale(Result.image[i], sc, 1.0, quality, corner, False, c32Transparent);
  end;
end;

function Create_Overlay(sp1, sp2: TEditSprite; numb: Integer): TEditSprite;
var
  i: Integer;
begin
  Result := TEditSprite.Create;
  if (sp1 = nil) or (sp2 = nil) or (sp1.number = 0) or (sp2.number = 0) or (numb <= 0) then
    Exit;
  Result.xorigin := sp1.xorigin;
  Result.yorigin := sp1.yorigin;
  for i := 0 to numb - 1 do
  begin
    Result.Add(sp1.image[i mod sp1.number]);
    Result.image[i].Draw(0, 0, sp2.image[i mod sp2.number], bmBlend);
  end;
end;

function Create_Morph(sp1, sp2: TEditSprite; numb: Integer): TEditSprite;
var
  i: Integer;
  frac: Double;
begin
  Result := TEditSprite.Create;
  if (sp1 = nil) or (sp2 = nil) or (sp1.number = 0) or (sp2.number = 0) or (numb <= 0) then
    Exit;
  Result.xorigin := sp1.xorigin;
  Result.yorigin := sp1.yorigin;
  for i := 0 to numb - 1 do
  begin
    Result.Add(sp1.image[i mod sp1.number]);
    if numb > 1 then
      frac := i / (numb - 1)
    else
      frac := 1.0;
    BM32_Morph(Result.image[i], sp2.image[i mod sp2.number], frac);
  end;
end;

end.
