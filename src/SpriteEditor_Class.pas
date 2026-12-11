unit SpriteEditor_Class;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Types, Math,
  BM32_Color, BM32_Bitmap, BM32_Effect, BM32_Misc, Sprite_Class;

type
  TEditSprite = class(TObject)
  private
    function GetWidth: Integer;
    function GetHeight: Integer;
    function GetImage(ind: Integer): TBitmap32;
  public
    number: Integer;
    images: array of TBitmap32;
    xorigin: Integer;
    yorigin: Integer;

    property width: Integer read GetWidth;
    property height: Integer read GetHeight;
    property image[ind: Integer]: TBitmap32 read GetImage;

    constructor Create; overload;
    constructor Create(w, h: Integer); overload;
    constructor Create(sp: CSprite); overload;
    constructor Create(const fname: string); overload;
    destructor Destroy; override;

    procedure Clear;
    procedure Assign(sp: TEditSprite);
    function SaveAsPNG(const fname: string): Boolean;

    procedure AddEmpty;
    procedure InsertEmpty(ind: Integer);
    procedure Add(bm: TBitmap32);
    procedure Insert(ind: Integer; bm: TBitmap32);
    procedure Replace(ind: Integer; bm: TBitmap32);
    procedure Delete(ind: Integer);
    procedure Move(oldind, newind: Integer);

    procedure Shift(dx, dy: Integer; wrapH, wrapV: Boolean; ind: Integer = -1);
    procedure Resize(neww, newh, corner: Integer);
    procedure Stretch(neww, newh, quality: Integer);
    function Crop(bound: Integer): TRect;
    procedure Mirror(ind: Integer = -1);
    procedure Flip(ind: Integer = -1);
    procedure Erase(col: TColor32; ind: Integer = -1);
    procedure BW(ind: Integer = -1);
    procedure Invert(ind: Integer = -1);
    procedure Fade(col: TColor32; amount: Integer; ind: Integer = -1);
    procedure Transparency(val: Integer; relative: Boolean; ind: Integer = -1);
    procedure SetHue(hue: Byte; ind: Integer = -1);
    procedure SetHuePartial(minHue, maxHue: Integer; newHue: Byte; ind: Integer = -1);
    procedure ShiftHue(shift: Byte; ind: Integer = -1);
    procedure ShiftHuePartial(minHue, maxHue: Integer; shift: Byte; ind: Integer = -1);
    procedure ChangeValue(val: Integer; ind: Integer = -1);
    procedure ChangeSaturation(val: Integer; ind: Integer = -1);
    procedure RemoveBackground(col: TColor32; tolerance: Integer; ind: Integer = -1);
    procedure Blur(amount: Integer; doColor, doAlpha: Boolean; ind: Integer = -1);
    procedure Sharpen(amount: Integer; doColor, doAlpha: Boolean; ind: Integer = -1);
    procedure Rotate(angle: Integer; ind: Integer = -1);
    procedure Scale(xscale, yscale: Double; ind: Integer = -1);
    procedure Skew(skewx, skewy: Double; ind: Integer = -1);
    procedure Outline(col: TColor32; thick: Integer;
      inside, removeOrig, smooth: Boolean; ind: Integer = -1);
    procedure Glow(col: TColor32; size: Integer; inside: Boolean; ind: Integer = -1);
    procedure Buttonize(col: TColor32; size: Integer; smooth: Boolean; ind: Integer = -1);
    procedure Shadow(col: TColor32; dx, dy: Integer; smooth: Boolean; ind: Integer = -1);
    procedure Gradient(col1, col2: TColor32; kind: Integer;
      replace, changeAlpha: Boolean; ind: Integer = -1);
    procedure SmoothEdges(ind: Integer = -1);
    procedure Solid(ind: Integer = -1);
  end;

implementation

{ TEditSprite }

function TEditSprite.GetWidth: Integer;
begin
  if (number > 0) and (images[0] <> nil) then
    Result := images[0].Width
  else
    Result := 32;
end;

function TEditSprite.GetHeight: Integer;
begin
  if (number > 0) and (images[0] <> nil) then
    Result := images[0].Height
  else
    Result := 32;
end;

function TEditSprite.GetImage(ind: Integer): TBitmap32;
begin
  Result := nil;
  if (ind >= 0) and (ind < number) then
    Result := images[ind];
end;

constructor TEditSprite.Create;
begin
  inherited Create;
  images := nil;
  number := 0;
  xorigin := 0;
  yorigin := 0;
  Clear;
end;

constructor TEditSprite.Create(w, h: Integer);
begin
  inherited Create;
  images := nil;
  number := 0;
  xorigin := 0;
  yorigin := 0;
  Clear;
  SetLength(images, 1);
  number := 1;
  images[0] := TBitmap32.Create(w, h, c32Transparent);
end;

constructor TEditSprite.Create(sp: CSprite);
var
  i: Integer;
begin
  inherited Create;
  images := nil;
  number := 0;
  xorigin := 0;
  yorigin := 0;
  Clear;
  if sp = nil then
    Exit;
  number := sp.number;
  SetLength(images, number);
  xorigin := sp.xorigin;
  yorigin := sp.yorigin;
  for i := 0 to number - 1 do
    images[i] := TBitmap32.Create(sp.image[i]);
end;

constructor TEditSprite.Create(const fname: string);
var
  sp: CSprite;
begin
  sp := CSprite.Create;
  try
    if sp.LoadFromFile(fname) then
      Create(sp)
    else
      Create;
  finally
    sp.Free;
  end;
end;

destructor TEditSprite.Destroy;
begin
  Clear;
  inherited Destroy;
end;

procedure TEditSprite.Clear;
var
  i: Integer;
begin
  for i := 0 to number - 1 do
    FreeAndNil(images[i]);
  SetLength(images, 0);
  number := 0;
  xorigin := 0;
  yorigin := 0;
end;

procedure TEditSprite.Assign(sp: TEditSprite);
var
  i: Integer;
begin
  Clear;
  if sp = nil then
    Exit;
  number := sp.number;
  SetLength(images, number);
  for i := 0 to number - 1 do
    images[i] := TBitmap32.Create(sp.images[i]);
  xorigin := sp.xorigin;
  yorigin := sp.yorigin;
end;

function TEditSprite.SaveAsPNG(const fname: string): Boolean;
var
  w, h, i: Integer;
  strip: TBitmap32;
begin
  Result := False;
  if (number <= 0) or (images[0] = nil) then
    Exit;
  w := images[0].Width;
  h := images[0].Height;
  strip := TBitmap32.Create(number * w, h);
  try
    for i := 0 to number - 1 do
      strip.Draw(i * w, 0, images[i], bmReplace);
    Result := strip.SaveToImageFile(fname);
  finally
    strip.Free;
  end;
end;

procedure TEditSprite.AddEmpty;
begin
  if Length(images) = number then
    SetLength(images, number + 5);
  images[number] := TBitmap32.Create(width, height, c32Transparent);
  Inc(number);
end;

procedure TEditSprite.InsertEmpty(ind: Integer);
begin
  AddEmpty;
  Move(number - 1, ind);
end;

procedure TEditSprite.Add(bm: TBitmap32);
begin
  if Length(images) = number then
    SetLength(images, number + 5);
  images[number] := TBitmap32.Create(bm);
  Inc(number);
end;

procedure TEditSprite.Insert(ind: Integer; bm: TBitmap32);
begin
  Add(bm);
  Move(number - 1, ind);
end;

procedure TEditSprite.Replace(ind: Integer; bm: TBitmap32);
begin
  if (ind >= 0) and (ind < number) and (images[ind] <> nil) then
    images[ind].Assign(bm);
end;

procedure TEditSprite.Delete(ind: Integer);
var
  i: Integer;
begin
  if (ind >= 0) and (ind < number) then
  begin
    FreeAndNil(images[ind]);
    for i := ind to number - 2 do
      images[i] := images[i + 1];
    images[number - 1] := nil;
    Dec(number);
  end;
end;

procedure TEditSprite.Move(oldind, newind: Integer);
var
  tmp: TBitmap32;
  i: Integer;
begin
  if (oldind >= 0) and (oldind < number) and
     (newind >= 0) and (newind < number) and
     (oldind <> newind) then
  begin
    tmp := images[oldind];
    if oldind < newind then
    begin
      for i := oldind to newind - 1 do
        images[i] := images[i + 1];
    end
    else
    begin
      for i := oldind downto newind + 1 do
        images[i] := images[i - 1];
    end;
    images[newind] := tmp;
  end;
end;

procedure TEditSprite.Shift(dx, dy: Integer; wrapH, wrapV: Boolean; ind: Integer);
var
  i: Integer;
begin
  if (ind >= 0) and (ind < number) then
    BM32_Shift(images[ind], dx, dy, c32Transparent, wrapH, wrapV)
  else
    for i := 0 to number - 1 do
      BM32_Shift(images[i], dx, dy, c32Transparent, wrapH, wrapV);
end;

procedure TEditSprite.Resize(neww, newh, corner: Integer);
var
  i: Integer;
begin
  for i := 0 to number - 1 do
    images[i].Resize(neww, newh, corner, c32Transparent);
end;

procedure TEditSprite.Stretch(neww, newh, quality: Integer);
var
  i: Integer;
begin
  for i := 0 to number - 1 do
    images[i].Stretch(neww, newh, quality);
end;

function TEditSprite.Crop(bound: Integer): TRect;
var
  i, nw, nh, cw, ch: Integer;
  r, fr: TRect;
  tmp: TBitmap32;
begin
  r := Rect(width - 1, height - 1, 0, 0);
  for i := 0 to number - 1 do
  begin
    fr := images[i].BoundingBox(0);
    if fr.Left < r.Left then r.Left := fr.Left;
    if fr.Right > r.Right then r.Right := fr.Right;
    if fr.Top < r.Top then r.Top := fr.Top;
    if fr.Bottom > r.Bottom then r.Bottom := fr.Bottom;
  end;

  cw := r.Right - r.Left + 1;
  ch := r.Bottom - r.Top + 1;
  nw := cw + 2 * bound;
  nh := ch + 2 * bound;
  Result := Rect(0, 0, 0, 0);

  if (nw > 0) and (nh > 0) then
  begin
    for i := 0 to number - 1 do
    begin
      tmp := TBitmap32.Create(nw, nh, c32Transparent);
      tmp.DrawPart(bound, bound, images[i], r.Left, r.Top, cw, ch, bmReplace);
      images[i].Free;
      images[i] := tmp;
    end;
    Result := r;
  end;
end;

procedure TEditSprite.Mirror(ind: Integer);
var
  i: Integer;
begin
  if (ind >= 0) and (ind < number) then
    BM32_Mirror(images[ind])
  else
    for i := 0 to number - 1 do
      BM32_Mirror(images[i]);
end;

procedure TEditSprite.Flip(ind: Integer);
var
  i: Integer;
begin
  if (ind >= 0) and (ind < number) then
    BM32_Flip(images[ind])
  else
    for i := 0 to number - 1 do
      BM32_Flip(images[i]);
end;

procedure TEditSprite.Erase(col: TColor32; ind: Integer);
var
  i: Integer;
begin
  if (ind >= 0) and (ind < number) then
    images[ind].Fill(col, bmReplace)
  else
    for i := 0 to number - 1 do
      images[i].Fill(col, bmReplace);
end;

procedure TEditSprite.BW(ind: Integer);
var
  i: Integer;
begin
  if (ind >= 0) and (ind < number) then
    BM32_BlackAndWhite(images[ind])
  else
    for i := 0 to number - 1 do
      BM32_BlackAndWhite(images[i]);
end;

procedure TEditSprite.Invert(ind: Integer);
var
  i: Integer;
begin
  if (ind >= 0) and (ind < number) then
    BM32_Invert(images[ind])
  else
    for i := 0 to number - 1 do
      BM32_Invert(images[i]);
end;

procedure TEditSprite.Fade(col: TColor32; amount: Integer; ind: Integer);
var
  i: Integer;
begin
  if (ind >= 0) and (ind < number) then
    BM32_Fade(images[ind], col, amount)
  else
    for i := 0 to number - 1 do
      BM32_Fade(images[i], col, amount);
end;

procedure TEditSprite.Transparency(val: Integer; relative: Boolean; ind: Integer);
var
  i: Integer;
begin
  if (ind >= 0) and (ind < number) then
    BM32_Opacity(images[ind], val, relative)
  else
    for i := 0 to number - 1 do
      BM32_Opacity(images[i], val, relative);
end;

procedure TEditSprite.SetHue(hue: Byte; ind: Integer);
var
  i: Integer;
begin
  if (ind >= 0) and (ind < number) then
    BM32_Colorize(images[ind], hue)
  else
    for i := 0 to number - 1 do
      BM32_Colorize(images[i], hue);
end;

procedure TEditSprite.SetHuePartial(minHue, maxHue: Integer; newHue: Byte; ind: Integer);
var
  i: Integer;
begin
  if (ind >= 0) and (ind < number) then
    BM32_ColorizePartial(images[ind], minHue, maxHue, newHue)
  else
    for i := 0 to number - 1 do
      BM32_ColorizePartial(images[i], minHue, maxHue, newHue);
end;

procedure TEditSprite.ShiftHue(shift: Byte; ind: Integer);
var
  i: Integer;
begin
  if (ind >= 0) and (ind < number) then
    BM32_ShiftHue(images[ind], shift)
  else
    for i := 0 to number - 1 do
      BM32_ShiftHue(images[i], shift);
end;

procedure TEditSprite.ShiftHuePartial(minHue, maxHue: Integer; shift: Byte; ind: Integer);
var
  i: Integer;
begin
  if (ind >= 0) and (ind < number) then
    BM32_ShiftHuePartial(images[ind], minHue, maxHue, shift)
  else
    for i := 0 to number - 1 do
      BM32_ShiftHuePartial(images[i], minHue, maxHue, shift);
end;

procedure TEditSprite.ChangeValue(val: Integer; ind: Integer);
var
  i: Integer;
begin
  if (ind >= 0) and (ind < number) then
    BM32_ChangeValue(images[ind], val)
  else
    for i := 0 to number - 1 do
      BM32_ChangeValue(images[i], val);
end;

procedure TEditSprite.ChangeSaturation(val: Integer; ind: Integer);
var
  i: Integer;
begin
  if (ind >= 0) and (ind < number) then
    BM32_ChangeSaturation(images[ind], val)
  else
    for i := 0 to number - 1 do
      BM32_ChangeSaturation(images[i], val);
end;

procedure TEditSprite.RemoveBackground(col: TColor32; tolerance: Integer; ind: Integer);
var
  i: Integer;
begin
  if (ind >= 0) and (ind < number) then
    BM32_EraseColor(images[ind], col, tolerance)
  else
    for i := 0 to number - 1 do
      BM32_EraseColor(images[i], col, tolerance);
end;

procedure TEditSprite.Blur(amount: Integer; doColor, doAlpha: Boolean; ind: Integer);
var
  i: Integer;
begin
  if (ind >= 0) and (ind < number) then
    BM32_Blur(images[ind], amount, False, doColor, doAlpha)
  else
    for i := 0 to number - 1 do
      BM32_Blur(images[i], amount, False, doColor, doAlpha);
end;

procedure TEditSprite.Sharpen(amount: Integer; doColor, doAlpha: Boolean; ind: Integer);
var
  i: Integer;
begin
  if (ind >= 0) and (ind < number) then
    BM32_Sharpen(images[ind], amount, doColor, doAlpha)
  else
    for i := 0 to number - 1 do
      BM32_Sharpen(images[i], amount, doColor, doAlpha);
end;

procedure TEditSprite.Rotate(angle: Integer; ind: Integer);
var
  i: Integer;
begin
  if (ind >= 0) and (ind < number) then
    BM32_Rotate(images[ind], angle, False, False, 3, c32Transparent)
  else
    for i := 0 to number - 1 do
      BM32_Rotate(images[i], angle, False, False, 3, c32Transparent);
end;

procedure TEditSprite.Scale(xscale, yscale: Double; ind: Integer);
var
  i: Integer;
begin
  if (ind >= 0) and (ind < number) then
    BM32_Scale(images[ind], xscale, yscale, 3, 5, False, c32Transparent)
  else
    for i := 0 to number - 1 do
      BM32_Scale(images[i], xscale, yscale, 3, 5, False, c32Transparent);
end;

procedure TEditSprite.Skew(skewx, skewy: Double; ind: Integer);
var
  i: Integer;
begin
  if (ind >= 0) and (ind < number) then
    BM32_Skew(images[ind], skewx, skewy, 3, c32Transparent)
  else
    for i := 0 to number - 1 do
      BM32_Skew(images[i], skewx, skewy, 3, c32Transparent);
end;

procedure TEditSprite.Outline(col: TColor32; thick: Integer;
  inside, removeOrig, smooth: Boolean; ind: Integer);
var
  i: Integer;
begin
  if (ind >= 0) and (ind < number) then
    BM32_Outline(images[ind], col, 0, thick, inside, removeOrig, smooth)
  else
    for i := 0 to number - 1 do
      BM32_Outline(images[i], col, 0, thick, inside, removeOrig, smooth);
end;

procedure TEditSprite.Glow(col: TColor32; size: Integer; inside: Boolean; ind: Integer);
var
  i: Integer;
begin
  if (ind >= 0) and (ind < number) then
    BM32_Glow(images[ind], col, size, inside)
  else
    for i := 0 to number - 1 do
      BM32_Glow(images[i], col, size, inside);
end;

procedure TEditSprite.Buttonize(col: TColor32; size: Integer; smooth: Boolean; ind: Integer);
var
  i: Integer;
begin
  if (ind >= 0) and (ind < number) then
    BM32_Buttonize(images[ind], col, size, smooth)
  else
    for i := 0 to number - 1 do
      BM32_Buttonize(images[i], col, size, smooth);
end;

procedure TEditSprite.Shadow(col: TColor32; dx, dy: Integer; smooth: Boolean; ind: Integer);
var
  i: Integer;
begin
  if (ind >= 0) and (ind < number) then
    BM32_Shadow(images[ind], col, dx, dy, smooth)
  else
    for i := 0 to number - 1 do
      BM32_Shadow(images[i], col, dx, dy, smooth);
end;

procedure TEditSprite.Gradient(col1, col2: TColor32; kind: Integer;
  replace, changeAlpha: Boolean; ind: Integer);

  procedure ApplyOne(bm: TBitmap32);
  var
    grad: TBitmap32;
  begin
    if (bm = nil) or bm.IsEmpty then
      Exit;
    grad := BM32_CreateGradient(bm.Width, bm.Height,
      Color32ToColor(col1), Color32ToColor(col2), kind);
    try
      if col1.a <> 255 then
        BM32_Opacity(grad, col1.a, False);
      BM32_Overlay(bm, grad, False, replace, changeAlpha);
    finally
      grad.Free;
    end;
  end;

var
  i: Integer;
begin
  if (ind >= 0) and (ind < number) then
    ApplyOne(images[ind])
  else
    for i := 0 to number - 1 do
      ApplyOne(images[i]);
end;

procedure TEditSprite.SmoothEdges(ind: Integer);
var
  i: Integer;
begin
  if (ind >= 0) and (ind < number) then
    BM32_SmoothEdges(images[ind])
  else
    for i := 0 to number - 1 do
      BM32_SmoothEdges(images[i]);
end;

procedure TEditSprite.Solid(ind: Integer);
var
  i: Integer;
begin
  if (ind >= 0) and (ind < number) then
    BM32_RemoveTransparency(images[ind])
  else
    for i := 0 to number - 1 do
      BM32_RemoveTransparency(images[i]);
end;

end.
