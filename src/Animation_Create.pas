unit Animation_Create;

{$mode delphi}{$H+}

interface

uses
  Graphics, Math,
  Support_Bitmap24, Animation_Class;

function Animation_SetLength(ani: TAnimation; numb: Integer): TAnimation;
function Animation_Stretch(ani: TAnimation; numb: Integer): TAnimation;
function Animation_Reverse(ani: TAnimation): TAnimation;
function Animation_AddReverse(ani: TAnimation): TAnimation;
function Animation_Translate(ani: TAnimation; numb, dx, dy: Integer): TAnimation;
function Animation_Rotate(ani: TAnimation; numb, qual, angle: Integer): TAnimation;
function Animation_Colorize(ani: TAnimation; numb, hue: Integer): TAnimation;
function Animation_FadeToColor(ani: TAnimation; numb: Integer; col: TColor): TAnimation;
function Animation_Shrink(ani: TAnimation; numb, qual, corner: Integer): TAnimation;
function Animation_Grow(ani: TAnimation; numb, qual, corner: Integer): TAnimation;
function Animation_Disappear(ani: TAnimation; numb: Integer): TAnimation;
function Animation_Flatten(ani: TAnimation; numb, qual, corner: Integer): TAnimation;
function Animation_Raise(ani: TAnimation; numb, qual, corner: Integer): TAnimation;
function Animation_Overlay(ani1, ani2: TAnimation; numb: Integer): TAnimation;
function Animation_Morph(ani1, ani2: TAnimation; numb: Integer): TAnimation;

implementation

function Animation_SetLength(ani: TAnimation; numb: Integer): TAnimation;
var
  i: Integer;
begin
  Result := TAnimation.Create(ani.width, ani.height);
  Result.SetTransparent(ani.transparent);
  if ani.number = 0 then Exit;
  for i := 0 to numb - 1 do
    Result.Add(ani.GetBitmap(i mod ani.number));
end;

function Animation_Stretch(ani: TAnimation; numb: Integer): TAnimation;
var
  i: Integer;
begin
  Result := TAnimation.Create(ani.width, ani.height);
  Result.SetTransparent(ani.transparent);
  if ani.number = 0 then Exit;
  for i := 0 to numb - 1 do
    Result.Add(ani.GetBitmap(Floor((i * ani.number) / numb)));
end;

function Animation_Reverse(ani: TAnimation): TAnimation;
var
  i: Integer;
begin
  Result := TAnimation.Create(ani.width, ani.height);
  Result.SetTransparent(ani.transparent);
  if ani.number = 0 then Exit;
  for i := ani.number - 1 downto 0 do
    Result.Add(ani.GetBitmap(i));
end;

function Animation_AddReverse(ani: TAnimation): TAnimation;
var
  i: Integer;
begin
  Result := TAnimation.Create(ani.width, ani.height);
  Result.SetTransparent(ani.transparent);
  Result.Assign(ani);
  if ani.number = 0 then Exit;
  for i := ani.number - 1 downto 0 do
    Result.Add(ani.GetBitmap(i));
end;

function Animation_Translate(ani: TAnimation; numb, dx, dy: Integer): TAnimation;
var
  i: Integer;
  bmp: TBitmap;
begin
  Result := TAnimation.Create(ani.width, ani.height);
  Result.SetTransparent(ani.transparent);
  if ani.number = 0 then Exit;
  for i := 0 to numb - 1 do
  begin
    bmp := Bitmap24_Shift(ani.GetBitmap(i mod ani.number),
      Round((i * dx) / numb), Round((i * dy) / numb));
    Result.Add(bmp);
    bmp.Free;
  end;
end;

function Animation_Rotate(ani: TAnimation; numb, qual, angle: Integer): TAnimation;
var
  i: Integer;
  bmp: TBitmap;
begin
  Result := TAnimation.Create(ani.width, ani.height);
  Result.SetTransparent(ani.transparent);
  if ani.number = 0 then Exit;
  for i := 0 to numb - 1 do
  begin
    bmp := Bitmap24_Rotate(ani.GetBitmap(i mod ani.number),
      (i * angle) / numb, qual, ani.transparent);
    Result.Add(bmp);
    bmp.Free;
  end;
end;

function Animation_Colorize(ani: TAnimation; numb, hue: Integer): TAnimation;
var
  i: Integer;
  bmp1, bmp2: TBitmap;
begin
  Result := TAnimation.Create(ani.width, ani.height);
  Result.SetTransparent(ani.transparent);
  if ani.number = 0 then Exit;
  for i := 0 to numb - 1 do
  begin
    bmp1 := Bitmap24_SetHue(ani.GetBitmap(i mod ani.number), hue, ani.transparent);
    bmp2 := Bitmap24_Morph(ani.GetBitmap(i mod ani.number), bmp1,
      Round((256 * i) / (numb - 1)), ani.transparent);
    Result.Add(bmp2);
    bmp1.Free;
    bmp2.Free;
  end;
end;

function Animation_FadeToColor(ani: TAnimation; numb: Integer; col: TColor): TAnimation;
var
  i: Integer;
  bmp: TBitmap;
begin
  Result := TAnimation.Create(ani.width, ani.height);
  Result.SetTransparent(ani.transparent);
  if ani.number = 0 then Exit;
  for i := 0 to numb - 1 do
  begin
    bmp := Bitmap24_Fade(ani.GetBitmap(i mod ani.number), col,
      Round((256 * i) / (numb - 1)), ani.transparent);
    Result.Add(bmp);
    bmp.Free;
  end;
end;

function Animation_Shrink(ani: TAnimation; numb, qual, corner: Integer): TAnimation;
var
  i: Integer;
  bmp: TBitmap;
begin
  Result := TAnimation.Create(ani.width, ani.height);
  Result.SetTransparent(ani.transparent);
  if ani.number = 0 then Exit;
  for i := 0 to numb - 1 do
  begin
    bmp := Bitmap24_Scale(ani.GetBitmap(i mod ani.number),
      1 - i / numb, 1 - i / numb, qual, corner, False, ani.transparent);
    Result.Add(bmp);
    bmp.Free;
  end;
end;

function Animation_Grow(ani: TAnimation; numb, qual, corner: Integer): TAnimation;
var
  i: Integer;
  bmp: TBitmap;
begin
  Result := TAnimation.Create(ani.width, ani.height);
  Result.SetTransparent(ani.transparent);
  if ani.number = 0 then Exit;
  for i := 0 to numb - 1 do
  begin
    bmp := Bitmap24_Scale(ani.GetBitmap(i mod ani.number),
      (i + 1) / numb, (i + 1) / numb, qual, corner, False, ani.transparent);
    Result.Add(bmp);
    bmp.Free;
  end;
end;

function Animation_Disappear(ani: TAnimation; numb: Integer): TAnimation;
var
  i: Integer;
  bmp: TBitmap;
begin
  Result := TAnimation.Create(ani.width, ani.height);
  Result.SetTransparent(ani.transparent);
  if ani.number = 0 then Exit;
  for i := 0 to numb - 1 do
  begin
    bmp := Bitmap24_Transparency(ani.GetBitmap(i mod ani.number),
      Floor((256 * i) / numb));
    Result.Add(bmp);
    bmp.Free;
  end;
end;

function Animation_Flatten(ani: TAnimation; numb, qual, corner: Integer): TAnimation;
var
  i: Integer;
  bmp: TBitmap;
begin
  Result := TAnimation.Create(ani.width, ani.height);
  Result.SetTransparent(ani.transparent);
  if ani.number = 0 then Exit;
  for i := 0 to numb - 1 do
  begin
    if (corner = 2) or (corner = 8) then
      bmp := Bitmap24_Scale(ani.GetBitmap(i mod ani.number),
        1, 1 - i / numb, qual, corner, False, ani.transparent)
    else
      bmp := Bitmap24_Scale(ani.GetBitmap(i mod ani.number),
        1 - i / numb, 1, qual, corner, False, ani.transparent);
    Result.Add(bmp);
    bmp.Free;
  end;
end;

function Animation_Raise(ani: TAnimation; numb, qual, corner: Integer): TAnimation;
var
  i: Integer;
  bmp: TBitmap;
begin
  Result := TAnimation.Create(ani.width, ani.height);
  Result.SetTransparent(ani.transparent);
  if ani.number = 0 then Exit;
  for i := 0 to numb - 1 do
  begin
    if (corner = 2) or (corner = 8) then
      bmp := Bitmap24_Scale(ani.GetBitmap(i mod ani.number),
        1, (i + 1) / numb, qual, corner, False, ani.transparent)
    else
      bmp := Bitmap24_Scale(ani.GetBitmap(i mod ani.number),
        (i + 1) / numb, 1, qual, corner, False, ani.transparent);
    Result.Add(bmp);
    bmp.Free;
  end;
end;

function Animation_Overlay(ani1, ani2: TAnimation; numb: Integer): TAnimation;
var
  i: Integer;
  bmp: TBitmap;
begin
  Result := TAnimation.Create(ani1.width, ani1.height);
  Result.SetTransparent(ani1.transparent);
  if (ani1.number = 0) or (ani2.number = 0) then Exit;
  for i := 0 to numb - 1 do
  begin
    bmp := Bitmap24_Overlay(ani1.GetBitmap(i mod ani1.number),
      ani2.GetBitmap(i mod ani2.number), 0);
    Result.Add(bmp);
    bmp.Free;
  end;
end;

function Animation_Morph(ani1, ani2: TAnimation; numb: Integer): TAnimation;
var
  i: Integer;
  bmp: TBitmap;
begin
  Result := TAnimation.Create(ani1.width, ani1.height);
  Result.SetTransparent(ani1.transparent);
  if (ani1.number = 0) or (ani2.number = 0) then Exit;
  for i := 0 to numb - 1 do
  begin
    bmp := Bitmap24_Morph(ani1.GetBitmap(i mod ani1.number),
      ani2.GetBitmap(i mod ani2.number),
      Round((256 * i) / (numb - 1)), ani1.transparent);
    Result.Add(bmp);
    bmp.Free;
  end;
end;

end.
