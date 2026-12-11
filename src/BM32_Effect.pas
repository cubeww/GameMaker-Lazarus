unit BM32_Effect;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Types, Math, Graphics, BM32_Color, BM32_Bitmap;

// Geometric transforms (0x005AF828 .. 0x005B0044)
procedure BM32_Shift(bm: TBitmap32; dx, dy: Integer; backCol: TColor32; wrapH, wrapV: Boolean);
procedure BM32_Mirror(bm: TBitmap32);
procedure BM32_Flip(bm: TBitmap32);
procedure BM32_Rotate180(bm: TBitmap32);
procedure BM32_Rotate90(bm: TBitmap32; clockwise, resize: Boolean; backCol: TColor32);
procedure BM32_Rotate(bm: TBitmap32; angle: Double; clockwise, resize: Boolean;
  quality: Integer; backCol: TColor32);
procedure BM32_ScaleToSize(bm: TBitmap32; neww, newh, quality, corner: Integer;
  resize: Boolean; backCol: TColor32);
procedure BM32_Scale(bm: TBitmap32; xscale, yscale: Double; quality, corner: Integer;
  resize: Boolean; backCol: TColor32);
procedure BM32_Skew(bm: TBitmap32; skewx, skewy: Double; quality: Integer; backCol: TColor32);
procedure BM32_Resize(bm: TBitmap32; neww, newh, corner: Integer; backCol: TColor32);
procedure BM32_Stretch(bm: TBitmap32; neww, newh, quality: Integer);
procedure BM32_Crop(bm: TBitmap32; bound: Integer = 0);

// Color adjustments (0x005B02D4 .. 0x005B0804)
procedure BM32_BlackAndWhite(bm: TBitmap32);
procedure BM32_Invert(bm: TBitmap32);
procedure BM32_Colorize(bm: TBitmap32; hue: Byte);
procedure BM32_ShiftHue(bm: TBitmap32; shift: Byte);
procedure BM32_ColorizePartial(bm: TBitmap32; minHue, maxHue: Integer; newHue: Byte);
procedure BM32_ShiftHuePartial(bm: TBitmap32; minHue, maxHue: Integer; shift: Byte);
procedure BM32_ChangeHue(bm: TBitmap32; hue: Byte; shiftMode: Boolean = False);
procedure BM32_ChangeValue(bm: TBitmap32; val: Integer);
procedure BM32_ChangeSaturation(bm: TBitmap32; val: Integer);
procedure BM32_Intensity(bm: TBitmap32; val, sat: Integer);
procedure BM32_Fade(bm: TBitmap32; col: TColor32; amount: Integer);
procedure BM32_ChangeColor(bm: TBitmap32; oldCol, newCol: TColor32; tolerance: Integer;
  checkAlpha, changeAlpha: Boolean);

// Transparency & alpha effects (0x005B08D0 .. 0x005B0C74)
procedure BM32_RemoveTransparency(bm: TBitmap32);
procedure BM32_Opacity(bm: TBitmap32; val: Integer; relative: Boolean);
procedure BM32_ChangeOpacity(bm: TBitmap32; val: Integer);
procedure BM32_AlphaFromBitmap(bm, alphabm: TBitmap32);
procedure BM32_SetAlpha(bm, alphabm: TBitmap32);
procedure BM32_EraseColor(bm: TBitmap32; col: TColor32; tolerance: Integer);
procedure BM32_RemoveBackground(bm: TBitmap32; tolerance: Integer = 0);
procedure BM32_SmoothEdges(bm: TBitmap32);
procedure BM32_FixTransparentColors(bm: TBitmap32);

// Stylistic & convolution effects (0x005B0DC4 .. 0x005B2614)
procedure BM32_Outline(bm: TBitmap32; col: TColor32; tolerance, thick: Integer;
  inside, removeOrig, smooth: Boolean);
procedure BM32_Glow(bm: TBitmap32; col: TColor32; size: Integer; inside: Boolean);
procedure BM32_Shadow(bm: TBitmap32; col: TColor32; dx, dy: Integer; smooth: Boolean);
procedure BM32_Buttonize(bm: TBitmap32; col: TColor32; size: Integer; smooth: Boolean);
procedure BM32_Morph(bm, bm2: TBitmap32; val: Double);
procedure BM32_Overlay(bm, ov: TBitmap32; tiled, replace, changeAlpha: Boolean);
procedure BM32_Convolve(bm: TBitmap32; kw, kh: Integer; const kernel: array of Integer;
  doColor, doAlpha: Boolean);
procedure BM32_Blur(bm: TBitmap32; amount: Integer; gaussian, doColor, doAlpha: Boolean);
procedure BM32_Sharpen(bm: TBitmap32; amount: Integer; doColor, doAlpha: Boolean);
procedure BM32_Emboss(bm: TBitmap32; doColor: Boolean = True; doAlpha: Boolean = False);

implementation

function ClampByte(v: Integer): Byte; inline;
begin
  if v < 0 then Result := 0
  else if v > 255 then Result := 255
  else Result := Byte(v);
end;

function HueInRange(h: Byte; minHue, maxHue: Integer): Boolean;
var
  lo, hi: Integer;
begin
  if (maxHue - minHue) >= 255 then
  begin
    Result := True;
    Exit;
  end;
  lo := ((minHue mod 256) + 256) mod 256;
  hi := ((maxHue mod 256) + 256) mod 256;
  if lo <= hi then
    Result := (h >= lo) and (h <= hi)
  else
    Result := (h >= lo) or (h <= hi);
end;

{ Geometric transforms }

procedure BM32_Shift(bm: TBitmap32; dx, dy: Integer; backCol: TColor32; wrapH, wrapV: Boolean);
var
  tmp: TBitmap32;
begin
  if (bm = nil) or bm.IsEmpty then
    Exit;

  tmp := TBitmap32.Create(bm);
  try
    bm.Fill(backCol, bmReplace);
    if wrapH then
    begin
      dx := dx mod bm.Width;
      if dx < 0 then dx := dx + bm.Width;
    end;
    if wrapV then
    begin
      dy := dy mod bm.Height;
      if dy < 0 then dy := dy + bm.Height;
    end;
    bm.Draw(dx, dy, tmp, bmReplace);
    if wrapH then
      bm.Draw(dx - bm.Width, dy, tmp, bmReplace);
    if wrapV then
      bm.Draw(dx, dy - bm.Height, tmp, bmReplace);
    if wrapH and wrapV then
      bm.Draw(dx - bm.Width, dy - bm.Height, tmp, bmReplace);
  finally
    tmp.Free;
  end;
end;

procedure BM32_Mirror(bm: TBitmap32);
var
  tmp: TBitmap32;
  x, y, w, h: Integer;
begin
  if (bm = nil) or bm.IsEmpty then
    Exit;
  w := bm.Width;
  h := bm.Height;
  tmp := TBitmap32.Create(bm);
  try
    for y := 0 to h - 1 do
      for x := 0 to w - 1 do
        bm.Data[y * w + x] := tmp.Data[y * w + (w - 1 - x)];
  finally
    tmp.Free;
  end;
end;

procedure BM32_Flip(bm: TBitmap32);
var
  tmp: TBitmap32;
  x, y, w, h: Integer;
begin
  if (bm = nil) or bm.IsEmpty then
    Exit;
  w := bm.Width;
  h := bm.Height;
  tmp := TBitmap32.Create(bm);
  try
    for y := 0 to h - 1 do
      for x := 0 to w - 1 do
        bm.Data[y * w + x] := tmp.Data[(h - 1 - y) * w + x];
  finally
    tmp.Free;
  end;
end;

procedure BM32_Rotate180(bm: TBitmap32);
var
  tmp: TBitmap32;
  x, y, w, h: Integer;
begin
  if (bm = nil) or bm.IsEmpty then
    Exit;
  w := bm.Width;
  h := bm.Height;
  tmp := TBitmap32.Create(bm);
  try
    for y := 0 to h - 1 do
      for x := 0 to w - 1 do
        bm.Data[y * w + x] := tmp.Data[(h - 1 - y) * w + (w - 1 - x)];
  finally
    tmp.Free;
  end;
end;

procedure BM32_Rotate90(bm: TBitmap32; clockwise, resize: Boolean; backCol: TColor32);
var
  tmp: TBitmap32;
  ow, oh, nw, nh: Integer;
  x, y, sx, sy: Integer;
begin
  if (bm = nil) or bm.IsEmpty then
    Exit;

  tmp := TBitmap32.Create(bm);
  try
    if resize then
      bm.Resize(tmp.Height, tmp.Width);
    bm.Fill(backCol, bmReplace);

    ow := tmp.Width - 1;
    oh := tmp.Height - 1;
    nw := bm.Width - 1;
    nh := bm.Height - 1;

    for y := 0 to bm.Height - 1 do
    begin
      for x := 0 to bm.Width - 1 do
      begin
        if clockwise then
        begin
          sx := (ow + 2 * y - nh) div 2;
          sy := (oh - (2 * x - nw)) div 2;
        end
        else
        begin
          sx := (ow - (2 * y - nh)) div 2;
          sy := (oh + 2 * x - nw) div 2;
        end;
        if (sx >= 0) and (sx < tmp.Width) and (sy >= 0) and (sy < tmp.Height) then
          bm.Data[y * bm.Width + x] := tmp.Data[sy * tmp.Width + sx];
      end;
    end;
  finally
    tmp.Free;
  end;
end;

procedure BM32_Rotate(bm: TBitmap32; angle: Double; clockwise, resize: Boolean;
  quality: Integer; backCol: TColor32);
var
  tmp: TBitmap32;
  rad, sinA, cosA: Double;
  nw, nh, x, y, i, j, sx, sy, q2, idx: Integer;
  dx, dy, sr, sg, sb, sa: Double;
  px: TColor32;
begin
  if (bm = nil) or bm.IsEmpty then
    Exit;

  if clockwise then
    angle := 360.0 - angle;

  // Normalize angle to [0, 360)
  while angle < 0.0 do angle := angle + 360.0;
  while angle >= 360.0 do angle := angle - 360.0;

  if angle = 0.0 then
    Exit;
  if angle = 90.0 then
  begin
    BM32_Rotate90(bm, False, resize, backCol);
    Exit;
  end;
  if angle = 180.0 then
  begin
    BM32_Rotate180(bm);
    Exit;
  end;
  if angle = 270.0 then
  begin
    BM32_Rotate90(bm, True, resize, backCol);
    Exit;
  end;

  if quality < 1 then
    quality := 1;
  q2 := quality * quality;

  tmp := TBitmap32.Create(bm);
  try
    rad := Pi * angle / 180.0;
    sinA := Sin(rad);
    cosA := Cos(rad);

    nw := Ceil(Abs(tmp.Width * cosA) + Abs(tmp.Height * sinA));
    nh := Ceil(Abs(tmp.Height * cosA) + Abs(tmp.Width * sinA));
    if resize then
      bm.Resize(nw, nh);
    bm.Fill(backCol, bmReplace);

    for y := 0 to bm.Height - 1 do
    begin
      for x := 0 to bm.Width - 1 do
      begin
        sr := 0.0;
        sg := 0.0;
        sb := 0.0;
        sa := 0.0;
        for j := 0 to quality - 1 do
        begin
          dy := (j / quality) + y - (bm.Height / 2.0);
          for i := 0 to quality - 1 do
          begin
            dx := (i / quality) + x - (bm.Width / 2.0);
            sx := Round(dx * cosA - dy * sinA + tmp.Width / 2.0);
            sy := Round(dx * sinA + dy * cosA + tmp.Height / 2.0);
            if (sx >= 0) and (sx < tmp.Width) and (sy >= 0) and (sy < tmp.Height) then
              px := tmp.Data[sy * tmp.Width + sx]
            else
              px := backCol;
            if px.a <> 0 then
            begin
              sr := sr + px.r;
              sg := sg + px.g;
              sb := sb + px.b;
              sa := sa + px.a;
            end;
          end;
        end;
        idx := y * bm.Width + x;
        bm.Data[idx].r := ClampByte(Round(sr / q2));
        bm.Data[idx].g := ClampByte(Round(sg / q2));
        bm.Data[idx].b := ClampByte(Round(sb / q2));
        bm.Data[idx].a := ClampByte(Round(sa / q2));
      end;
    end;
  finally
    tmp.Free;
  end;
end;

procedure BM32_ScaleToSize(bm: TBitmap32; neww, newh, quality, corner: Integer;
  resize: Boolean; backCol: TColor32);
var
  oldw, oldh: Integer;
begin
  if (bm = nil) or bm.IsEmpty then
    Exit;
  oldw := bm.Width;
  oldh := bm.Height;
  bm.Stretch(neww, newh, quality);
  if not resize then
    bm.Resize(oldw, oldh, corner, backCol);
end;

procedure BM32_Scale(bm: TBitmap32; xscale, yscale: Double; quality, corner: Integer;
  resize: Boolean; backCol: TColor32);
begin
  if (bm = nil) or bm.IsEmpty then
    Exit;
  BM32_ScaleToSize(bm, Round(bm.Width * xscale), Round(bm.Height * yscale),
    quality, corner, resize, backCol);
end;

procedure BM32_Skew(bm: TBitmap32; skewx, skewy: Double; quality: Integer; backCol: TColor32);
var
  tmp: TBitmap32;
  x, y, i, j, sx, sy, q2, idx, hw, hh: Integer;
  dx, dy, sr, sg, sb, sa: Double;
  px: TColor32;
begin
  if (bm = nil) or bm.IsEmpty then
    Exit;
  if quality < 1 then
    quality := 1;
  q2 := quality * quality;

  tmp := TBitmap32.Create(bm);
  try
    bm.Fill(backCol, bmReplace);
    hw := bm.Width div 2;
    hh := bm.Height div 2;

    for y := 0 to bm.Height - 1 do
    begin
      for x := 0 to bm.Width - 1 do
      begin
        sr := 0.0;
        sg := 0.0;
        sb := 0.0;
        sa := 0.0;
        for j := 0 to quality - 1 do
        begin
          dy := (j / quality) + y - hh;
          for i := 0 to quality - 1 do
          begin
            dx := (i / quality) + x - hw;
            sx := Round(dx + hw + dy * skewx);
            sy := Round(dy + hh + dx * skewy);
            if (sx >= 0) and (sx < tmp.Width) and (sy >= 0) and (sy < tmp.Height) then
              px := tmp.Data[sy * tmp.Width + sx]
            else
              px := backCol;
            if px.a <> 0 then
            begin
              sr := sr + px.r;
              sg := sg + px.g;
              sb := sb + px.b;
              sa := sa + px.a;
            end;
          end;
        end;
        idx := y * bm.Width + x;
        bm.Data[idx].r := ClampByte(Round(sr / q2));
        bm.Data[idx].g := ClampByte(Round(sg / q2));
        bm.Data[idx].b := ClampByte(Round(sb / q2));
        bm.Data[idx].a := ClampByte(Round(sa / q2));
      end;
    end;
  finally
    tmp.Free;
  end;
end;

procedure BM32_Resize(bm: TBitmap32; neww, newh, corner: Integer; backCol: TColor32);
begin
  if bm <> nil then
    bm.Resize(neww, newh, corner, backCol);
end;

procedure BM32_Stretch(bm: TBitmap32; neww, newh, quality: Integer);
begin
  if bm <> nil then
    bm.Stretch(neww, newh, quality);
end;

procedure BM32_Crop(bm: TBitmap32; bound: Integer);
begin
  if bm <> nil then
    bm.Crop(bound);
end;

{ Color adjustments }

procedure BM32_BlackAndWhite(bm: TBitmap32);
var
  i, n: Integer;
  gray: Byte;
begin
  if (bm = nil) or bm.IsEmpty then
    Exit;
  n := bm.Width * bm.Height;
  for i := 0 to n - 1 do
  begin
    gray := Byte((Integer(bm.Data[i].r) + Integer(bm.Data[i].g) + Integer(bm.Data[i].b)) div 3);
    bm.Data[i].r := gray;
    bm.Data[i].g := gray;
    bm.Data[i].b := gray;
  end;
end;

procedure BM32_Invert(bm: TBitmap32);
var
  i, n: Integer;
begin
  if (bm = nil) or bm.IsEmpty then
    Exit;
  n := bm.Width * bm.Height;
  for i := 0 to n - 1 do
  begin
    bm.Data[i].r := 255 - bm.Data[i].r;
    bm.Data[i].g := 255 - bm.Data[i].g;
    bm.Data[i].b := 255 - bm.Data[i].b;
  end;
end;

procedure BM32_Colorize(bm: TBitmap32; hue: Byte);
var
  i, n: Integer;
  h, s, v, a: Byte;
begin
  if (bm = nil) or bm.IsEmpty then
    Exit;
  n := bm.Width * bm.Height;
  for i := 0 to n - 1 do
  begin
    Color32ToHSV(bm.Data[i], h, s, v, a);
    bm.Data[i] := HSVToColor32(hue, s, v, a);
  end;
end;

procedure BM32_ShiftHue(bm: TBitmap32; shift: Byte);
var
  i, n: Integer;
  h, s, v, a: Byte;
begin
  if (bm = nil) or bm.IsEmpty then
    Exit;
  n := bm.Width * bm.Height;
  for i := 0 to n - 1 do
  begin
    Color32ToHSV(bm.Data[i], h, s, v, a);
    bm.Data[i] := HSVToColor32(Byte(h + shift), s, v, a);
  end;
end;

procedure BM32_ColorizePartial(bm: TBitmap32; minHue, maxHue: Integer; newHue: Byte);
var
  i, n: Integer;
  h, s, v, a: Byte;
begin
  if (bm = nil) or bm.IsEmpty then
    Exit;
  n := bm.Width * bm.Height;
  for i := 0 to n - 1 do
  begin
    Color32ToHSV(bm.Data[i], h, s, v, a);
    if HueInRange(h, minHue, maxHue) then
      bm.Data[i] := HSVToColor32(newHue, s, v, a);
  end;
end;

procedure BM32_ShiftHuePartial(bm: TBitmap32; minHue, maxHue: Integer; shift: Byte);
var
  i, n: Integer;
  h, s, v, a: Byte;
begin
  if (bm = nil) or bm.IsEmpty then
    Exit;
  n := bm.Width * bm.Height;
  for i := 0 to n - 1 do
  begin
    Color32ToHSV(bm.Data[i], h, s, v, a);
    if HueInRange(h, minHue, maxHue) then
      bm.Data[i] := HSVToColor32(Byte(h + shift), s, v, a);
  end;
end;

procedure BM32_ChangeHue(bm: TBitmap32; hue: Byte; shiftMode: Boolean);
begin
  if shiftMode then
    BM32_ShiftHue(bm, hue)
  else
    BM32_Colorize(bm, hue);
end;

procedure BM32_ChangeValue(bm: TBitmap32; val: Integer);
var
  i, n, d: Integer;
  h, s, v, a: Byte;
begin
  if (bm = nil) or bm.IsEmpty then
    Exit;
  if val < 0 then val := 0;
  if val > 255 then val := 255;
  d := 2 * (val - 128) + 1;
  n := bm.Width * bm.Height;
  for i := 0 to n - 1 do
  begin
    Color32ToHSV(bm.Data[i], h, s, v, a);
    if d > 0 then
      v := ClampByte(v + (d * (255 - v)) div 255)
    else
      v := ClampByte(((d + 255) * v) div 255);
    bm.Data[i] := HSVToColor32(h, s, v, a);
  end;
end;

procedure BM32_ChangeSaturation(bm: TBitmap32; val: Integer);
var
  i, n, d: Integer;
  h, s, v, a: Byte;
begin
  if (bm = nil) or bm.IsEmpty then
    Exit;
  if val < 0 then val := 0;
  if val > 255 then val := 255;
  d := 2 * (val - 128) + 1;
  n := bm.Width * bm.Height;
  for i := 0 to n - 1 do
  begin
    Color32ToHSV(bm.Data[i], h, s, v, a);
    if d > 0 then
      s := ClampByte(s + (d * (255 - s)) div 255)
    else
      s := ClampByte(((d + 255) * s) div 255);
    bm.Data[i] := HSVToColor32(h, s, v, a);
  end;
end;

procedure BM32_Intensity(bm: TBitmap32; val, sat: Integer);
begin
  BM32_ChangeValue(bm, val);
  BM32_ChangeSaturation(bm, sat);
end;

procedure BM32_Fade(bm: TBitmap32; col: TColor32; amount: Integer);
var
  i, n, inv, na: Integer;
begin
  if (bm = nil) or bm.IsEmpty then
    Exit;
  if amount < 0 then amount := 0;
  if amount > 255 then amount := 255;
  inv := 255 - amount;
  n := bm.Width * bm.Height;
  for i := 0 to n - 1 do
  begin
    bm.Data[i].r := Byte((amount * col.r + inv * bm.Data[i].r) div 255);
    bm.Data[i].g := Byte((amount * col.g + inv * bm.Data[i].g) div 255);
    bm.Data[i].b := Byte((amount * col.b + inv * bm.Data[i].b) div 255);
    na := (Integer(bm.Data[i].a) * Integer(col.a)) div 255;
    if na > 255 then na := 255;
    bm.Data[i].a := Byte(na);
  end;
end;

procedure BM32_ChangeColor(bm: TBitmap32; oldCol, newCol: TColor32; tolerance: Integer;
  checkAlpha, changeAlpha: Boolean);
var
  i, n: Integer;
begin
  if (bm = nil) or bm.IsEmpty then
    Exit;
  n := bm.Width * bm.Height;
  for i := 0 to n - 1 do
  begin
    if (Abs(Integer(bm.Data[i].r) - Integer(oldCol.r)) <= tolerance) and
       (Abs(Integer(bm.Data[i].g) - Integer(oldCol.g)) <= tolerance) and
       (Abs(Integer(bm.Data[i].b) - Integer(oldCol.b)) <= tolerance) and
       ((not checkAlpha) or (Abs(Integer(bm.Data[i].a) - Integer(oldCol.a)) <= tolerance)) then
    begin
      bm.Data[i].r := newCol.r;
      bm.Data[i].g := newCol.g;
      bm.Data[i].b := newCol.b;
      if changeAlpha then
        bm.Data[i].a := newCol.a;
    end;
  end;
end;

{ Transparency & alpha effects }

procedure BM32_RemoveTransparency(bm: TBitmap32);
var
  i, n: Integer;
begin
  if (bm = nil) or bm.IsEmpty then
    Exit;
  n := bm.Width * bm.Height;
  for i := 0 to n - 1 do
    bm.Data[i].a := 255;
end;

procedure BM32_Opacity(bm: TBitmap32; val: Integer; relative: Boolean);
var
  i, n: Integer;
begin
  if (bm = nil) or bm.IsEmpty then
    Exit;
  n := bm.Width * bm.Height;
  if relative then
  begin
    for i := 0 to n - 1 do
      bm.Data[i].a := ClampByte((val * Integer(bm.Data[i].a)) div 127);
  end
  else
  begin
    for i := 0 to n - 1 do
      if bm.Data[i].a <> 0 then
        bm.Data[i].a := ClampByte(val);
  end;
end;

procedure BM32_ChangeOpacity(bm: TBitmap32; val: Integer);
var
  i, n: Integer;
  factor: Double;
begin
  if (bm = nil) or bm.IsEmpty then
    Exit;
  if val >= 255 then
    factor := 255.0
  else if val >= 128 then
    factor := Sqr((val - 128) / 40.0) + 1.0
  else if val > 0 then
    factor := val / 128.0
  else
    factor := 0.0;

  n := bm.Width * bm.Height;
  for i := 0 to n - 1 do
    bm.Data[i].a := ClampByte(Round(bm.Data[i].a * factor));
end;

procedure BM32_AlphaFromBitmap(bm, alphabm: TBitmap32);
var
  w, h, x, y, lum: Integer;
  apx: TColor32;
begin
  if (bm = nil) or bm.IsEmpty or (alphabm = nil) or alphabm.IsEmpty then
    Exit;
  w := Min(bm.Width, alphabm.Width);
  h := Min(bm.Height, alphabm.Height);
  for y := 0 to h - 1 do
  begin
    for x := 0 to w - 1 do
    begin
      apx := alphabm.Data[y * alphabm.Width + x];
      lum := Integer(apx.r) + Integer(apx.g) + Integer(apx.b);
      bm.Data[y * bm.Width + x].a :=
        Byte((lum * Integer(bm.Data[y * bm.Width + x].a)) div 765);
    end;
  end;
end;

procedure BM32_SetAlpha(bm, alphabm: TBitmap32);
begin
  BM32_AlphaFromBitmap(bm, alphabm);
end;

procedure BM32_EraseColor(bm: TBitmap32; col: TColor32; tolerance: Integer);
var
  transCol: TColor32;
begin
  if (bm = nil) or bm.IsEmpty then
    Exit;
  transCol := col;
  transCol.a := 0;
  BM32_ChangeColor(bm, col, transCol, tolerance, False, True);
end;

procedure BM32_RemoveBackground(bm: TBitmap32; tolerance: Integer);
var
  col: TColor32;
begin
  if (bm = nil) or bm.IsEmpty then
    Exit;
  col := bm.GetPixel(0, bm.Height - 1);
  BM32_EraseColor(bm, col, tolerance);
end;

procedure BM32_SmoothEdges(bm: TBitmap32);
var
  x, y, xx, yy, idx: Integer;
begin
  if (bm = nil) or bm.IsEmpty then
    Exit;
  for y := 0 to bm.Height - 1 do
  begin
    for x := 0 to bm.Width - 1 do
    begin
      if bm.Data[y * bm.Width + x].a = 0 then
      begin
        for yy := Max(0, y - 1) to Min(bm.Height - 1, y + 1) do
          for xx := Max(0, x - 1) to Min(bm.Width - 1, x + 1) do
          begin
            idx := yy * bm.Width + xx;
            if bm.Data[idx].a >= 32 then
              Dec(bm.Data[idx].a, 32);
          end;
      end;
    end;
  end;
end;

procedure BM32_FixTransparentColors(bm: TBitmap32);
var
  x, y, idx, w, h: Integer;
begin
  if (bm = nil) or bm.IsEmpty then
    Exit;
  w := bm.Width;
  h := bm.Height;
  for y := 0 to h - 1 do
  begin
    for x := 0 to w - 1 do
    begin
      idx := y * w + x;
      if bm.Data[idx].a = 0 then
      begin
        if (x > 0) and (bm.Data[idx - 1].a <> 0) then
          bm.Data[idx] := bm.Data[idx - 1]
        else if (x < w - 1) and (bm.Data[idx + 1].a <> 0) then
          bm.Data[idx] := bm.Data[idx + 1]
        else if (y > 0) and (bm.Data[idx - w].a <> 0) then
          bm.Data[idx] := bm.Data[idx - w]
        else if (y < h - 1) and (bm.Data[idx + w].a <> 0) then
          bm.Data[idx] := bm.Data[idx + w];
        bm.Data[idx].a := 0;
      end;
    end;
  end;
end;

{ Stylistic & convolution effects }

procedure BM32_Outline(bm: TBitmap32; col: TColor32; tolerance, thick: Integer;
  inside, removeOrig, smooth: Boolean);
var
  tmp: TBitmap32;
  x, y, xx, yy, cntIn, cntOut, t2: Integer;
begin
  if (bm = nil) or bm.IsEmpty then
    Exit;
  if thick < 0 then
    thick := 0;
  t2 := thick * thick;

  tmp := TBitmap32.Create(bm);
  try
    if removeOrig then
      bm.Fill(c32Transparent, bmReplace);

    for y := 0 to bm.Height - 1 do
    begin
      for x := 0 to bm.Width - 1 do
      begin
        cntOut := 0;
        cntIn := 0;
        for yy := Max(0, y - thick) to Min(tmp.Height - 1, y + thick) do
        begin
          for xx := Max(0, x - thick) to Min(tmp.Width - 1, x + thick) do
          begin
            if Sqr(xx - x) + Sqr(yy - y) <= t2 then
            begin
              if tmp.Data[yy * tmp.Width + xx].a > tolerance then
                Inc(cntIn)
              else
                Inc(cntOut);
            end;
          end;
        end;

        if inside and (tmp.Data[y * tmp.Width + x].a > tolerance) and (cntOut > 0) then
          bm.Data[y * bm.Width + x] := col
        else if (not inside) and (tmp.Data[y * tmp.Width + x].a <= tolerance) and (cntIn > 0) then
          bm.Data[y * bm.Width + x] := col;
      end;
    end;

    if smooth then
      BM32_SmoothEdges(bm);
  finally
    tmp.Free;
  end;
end;

procedure BM32_Glow(bm: TBitmap32; col: TColor32; size: Integer; inside: Boolean);
var
  tmp, glowBm: TBitmap32;
  rad, r2, r4sq, r2sq, r1sq: Integer;
  x, y, xx, yy, d2, maxA, aVal, cand: Integer;
begin
  if (bm = nil) or bm.IsEmpty then
    Exit;

  rad := size + 2;
  r2 := rad * rad;
  if rad > 4 then r4sq := Sqr(rad - 4) else r4sq := 0;
  if rad > 2 then r2sq := Sqr(rad - 2) else r2sq := 0;
  if rad > 1 then r1sq := Sqr(rad - 1) else r1sq := 0;

  if inside then
  begin
    glowBm := TBitmap32.Create(bm.Width, bm.Height, col);
    tmp := TBitmap32.Create(bm);
    try
      for y := 0 to glowBm.Height - 1 do
      begin
        for x := 0 to glowBm.Width - 1 do
        begin
          maxA := 0;
          for yy := y - rad to y + rad do
          begin
            for xx := x - rad to x + rad do
            begin
              if maxA = 255 then Break;
              d2 := Sqr(xx - x) + Sqr(yy - y);
              if d2 <= r2 then
              begin
                if (yy >= 0) and (yy < bm.Height) and (xx >= 0) and (xx < bm.Width) then
                  aVal := 255 - bm.Data[yy * bm.Width + xx].a
                else
                  aVal := 255;
                if aVal <> 0 then
                begin
                  if d2 < r4sq then
                    cand := aVal
                  else if d2 < r2sq then
                    cand := aVal div 2
                  else if d2 < r1sq then
                    cand := aVal div 8
                  else
                    cand := aVal div 16;
                  if cand > maxA then maxA := cand;
                end;
              end;
            end;
          end;
          glowBm.Data[y * glowBm.Width + x].a := Byte((maxA * Integer(col.a)) div 255);
        end;
      end;

      BM32_Blur(glowBm, rad div 4, False, False, True);
      bm.Draw(0, 0, glowBm, bmBlend);
      // Restore original alpha mask
      for y := 0 to bm.Height - 1 do
        for x := 0 to bm.Width - 1 do
          bm.Data[y * bm.Width + x].a := tmp.Data[y * tmp.Width + x].a;
    finally
      glowBm.Free;
      tmp.Free;
    end;
  end
  else
  begin
    tmp := TBitmap32.Create(bm);
    try
      bm.Fill(col, bmReplace);
      for y := 0 to bm.Height - 1 do
      begin
        for x := 0 to bm.Width - 1 do
        begin
          maxA := 0;
          for yy := Max(0, y - rad) to Min(tmp.Height - 1, y + rad) do
          begin
            for xx := Max(0, x - rad) to Min(tmp.Width - 1, x + rad) do
            begin
              if maxA = 255 then Break;
              aVal := tmp.Data[yy * tmp.Width + xx].a;
              if aVal <> 0 then
              begin
                d2 := Sqr(xx - x) + Sqr(yy - y);
                if d2 <= r2 then
                begin
                  if d2 < r4sq then
                    cand := aVal
                  else if d2 < r2sq then
                    cand := aVal shr 1
                  else if d2 < r1sq then
                    cand := aVal shr 3
                  else
                    cand := aVal shr 4;
                  if cand > maxA then maxA := cand;
                end;
              end;
            end;
          end;
          bm.Data[y * bm.Width + x].a := Byte((maxA * Integer(col.a)) div 255);
        end;
      end;

      BM32_Blur(bm, rad div 4, False, False, True);
      bm.Draw(0, 0, tmp, bmBlend);
    finally
      tmp.Free;
    end;
  end;
end;

procedure BM32_Shadow(bm: TBitmap32; col: TColor32; dx, dy: Integer; smooth: Boolean);
var
  tmp: TBitmap32;
  x, y, xx, yy, d2, maxA, aVal, cand: Integer;
begin
  if (bm = nil) or bm.IsEmpty then
    Exit;

  tmp := TBitmap32.Create(bm);
  try
    bm.Fill(col, bmReplace);
    if smooth then
    begin
      for y := 0 to bm.Height - 1 do
      begin
        for x := 0 to bm.Width - 1 do
        begin
          maxA := 0;
          for yy := y - dy - 2 to y - dy + 2 do
          begin
            for xx := x - dx - 2 to x - dx + 2 do
            begin
              if (yy >= 0) and (yy < tmp.Height) and (xx >= 0) and (xx < tmp.Width) then
              begin
                if maxA = 255 then Break;
                aVal := tmp.Data[yy * tmp.Width + xx].a;
                if aVal <> 0 then
                begin
                  d2 := Sqr(dx + xx - x) + Sqr(dy + yy - y);
                  if d2 <= 9 then
                  begin
                    if d2 = 0 then
                      cand := aVal
                    else if d2 <= 1 then
                      cand := aVal div 3
                    else
                      cand := aVal div 9;
                    if cand > maxA then maxA := cand;
                  end;
                end;
              end;
            end;
          end;
          bm.Data[y * bm.Width + x].a := Byte((maxA * Integer(col.a)) div 255);
        end;
      end;
      BM32_Blur(bm, 1, False, False, True);
    end
    else
    begin
      for y := 0 to bm.Height - 1 do
      begin
        for x := 0 to bm.Width - 1 do
        begin
          if (x - dx < 0) or (x - dx >= tmp.Width) or (y - dy < 0) or (y - dy >= tmp.Height) then
            bm.Data[y * bm.Width + x].a := 0
          else
            bm.Data[y * bm.Width + x].a :=
              Byte((Integer(col.a) * Integer(tmp.Data[(y - dy) * tmp.Width + (x - dx)].a)) div 255);
        end;
      end;
    end;
    bm.Draw(0, 0, tmp, bmBlend);
  finally
    tmp.Free;
  end;
end;

procedure BM32_Buttonize(bm: TBitmap32; col: TColor32; size: Integer; smooth: Boolean);
var
  btn: TBitmap32;
  midCol, darkCol, cTop, cBot, cLeft, cRight: TColor32;
  i, x, y, w, h: Integer;
begin
  if (bm = nil) or bm.IsEmpty then
    Exit;
  w := bm.Width;
  h := bm.Height;
  if size > w div 2 then size := w div 2;
  if size > h div 2 then size := h div 2;
  if size <= 0 then
    Exit;

  btn := TBitmap32.Create(w, h, c32Transparent);
  try
    midCol.r := col.r shr 1;
    midCol.g := col.g shr 1;
    midCol.b := col.b shr 1;
    midCol.a := col.a;

    darkCol := c32Black;
    darkCol.a := col.a;

    // Top & bottom borders
    for i := 0 to size - 1 do
    begin
      cTop := MergeColor32(midCol, col, i / size);
      if smooth then
        cTop.a := Byte(((size - i) * Integer(col.a)) div size);
      for x := i to w - i - 1 do
        btn.Data[i * w + x] := cTop;

      cBot := MergeColor32(darkCol, midCol, i / size);
      if smooth then
        cBot.a := Byte(((size - i) * Integer(col.a)) div size);
      for x := i to w - i - 1 do
        btn.Data[(h - i - 1) * w + x] := cBot;
    end;

    // Left & right borders
    for i := 0 to size - 1 do
    begin
      cLeft := MergeColor32(midCol, col, i / size);
      if smooth then
        cLeft.a := Byte(((size - i) * Integer(col.a)) div size);
      for y := i to h - i - 1 do
        btn.Data[y * w + i] := cLeft;

      cRight := MergeColor32(darkCol, midCol, i / size);
      if smooth then
        cRight.a := Byte(((size - i) * Integer(col.a)) div size);
      for y := i to h - i - 1 do
        btn.Data[y * w + (w - i - 1)] := cRight;
    end;

    bm.Draw(0, 0, btn, bmBlend);
  finally
    btn.Free;
  end;
end;

procedure BM32_Morph(bm, bm2: TBitmap32; val: Double);
var
  x, y, di, si: Integer;
  inv: Double;
begin
  if (bm = nil) or bm.IsEmpty or (bm2 = nil) or bm2.IsEmpty then
    Exit;
  inv := 1.0 - val;
  for y := 0 to bm.Height - 1 do
  begin
    for x := 0 to bm.Width - 1 do
    begin
      if (x < bm2.Width) and (y < bm2.Height) then
      begin
        di := y * bm.Width + x;
        si := y * bm2.Width + x;
        bm.Data[di].r := ClampByte(Round(inv * bm.Data[di].r + val * bm2.Data[si].r));
        bm.Data[di].g := ClampByte(Round(inv * bm.Data[di].g + val * bm2.Data[si].g));
        bm.Data[di].b := ClampByte(Round(inv * bm.Data[di].b + val * bm2.Data[si].b));
        bm.Data[di].a := ClampByte(Round(inv * bm.Data[di].a + val * bm2.Data[si].a));
      end;
    end;
  end;
end;

procedure BM32_Overlay(bm, ov: TBitmap32; tiled, replace, changeAlpha: Boolean);
var
  tmp: TBitmap32;
  x, y, di, si: Integer;
begin
  if (bm = nil) or bm.IsEmpty or (ov = nil) or ov.IsEmpty then
    Exit;

  tmp := TBitmap32.Create(ov);
  try
    if not tiled then
      tmp.Stretch(bm.Width, bm.Height, 3);

    for y := 0 to bm.Height - 1 do
    begin
      for x := 0 to bm.Width - 1 do
      begin
        di := y * bm.Width + x;
        si := (y mod tmp.Height) * tmp.Width + (x mod tmp.Width);
        if replace then
        begin
          bm.Data[di].r := tmp.Data[si].r;
          bm.Data[di].g := tmp.Data[si].g;
          bm.Data[di].b := tmp.Data[si].b;
          if changeAlpha then
            bm.Data[di].a := tmp.Data[si].a;
        end
        else
        begin
          bm.Data[di].r := Byte((Integer(tmp.Data[si].r) * Integer(bm.Data[di].r)) div 255);
          bm.Data[di].g := Byte((Integer(tmp.Data[si].g) * Integer(bm.Data[di].g)) div 255);
          bm.Data[di].b := Byte((Integer(tmp.Data[si].b) * Integer(bm.Data[di].b)) div 255);
          if changeAlpha then
            bm.Data[di].a := Byte((Integer(tmp.Data[si].a) * Integer(bm.Data[di].a)) div 255);
        end;
      end;
    end;
  finally
    tmp.Free;
  end;
end;

procedure BM32_Convolve(bm: TBitmap32; kw, kh: Integer; const kernel: array of Integer;
  doColor, doAlpha: Boolean);
var
  buf: PColor32Array;
  ksum, i, x, y, xx, yy, hkw, hkh, si, di: Integer;
  w, h, wt, sumR, sumG, sumB, sumA, sumW: Integer;
begin
  if (bm = nil) or bm.IsEmpty then
    Exit;
  if ((kw and 1) = 0) or (kw <= 0) or ((kh and 1) = 0) or (kh <= 0) then
    Exit;
  if kw * kh <> Length(kernel) then
    Exit;

  ksum := 0;
  for i := 0 to kw * kh - 1 do
    Inc(ksum, kernel[i]);

  w := bm.Width;
  h := bm.Height;
  hkw := kw div 2;
  hkh := kh div 2;

  GetMem(buf, 4 * w * h);
  try
    Move(bm.Data^, buf^, 4 * w * h);
    for y := 0 to h - 1 do
    begin
      for x := 0 to w - 1 do
      begin
        sumR := 0;
        sumG := 0;
        sumB := 0;
        sumA := 0;
        sumW := 0;
        for yy := y - hkh to y + hkh do
        begin
          if (yy >= 0) and (yy < h) then
          begin
            for xx := x - hkw to x + hkw do
            begin
              if (xx >= 0) and (xx < w) then
              begin
                si := yy * w + xx;
                wt := Integer(buf[si].a) * kernel[(yy - y + hkh) * kw + (xx - x + hkw)];
                Inc(sumR, wt * Integer(buf[si].r));
                Inc(sumG, wt * Integer(buf[si].g));
                Inc(sumB, wt * Integer(buf[si].b));
                Inc(sumA, wt);
                Inc(sumW, wt);
              end;
            end;
          end;
        end;

        di := y * w + x;
        if doColor and (sumW > 0) then
        begin
          bm.Data[di].r := ClampByte(Round(sumR / sumW));
          bm.Data[di].g := ClampByte(Round(sumG / sumW));
          bm.Data[di].b := ClampByte(Round(sumB / sumW));
        end;
        if doAlpha and (bm.Data[di].a <> 0) and (ksum > 0) then
          bm.Data[di].a := ClampByte(Round(sumA / ksum));
      end;
    end;
  finally
    FreeMem(buf);
  end;
end;

procedure BM32_Blur(bm: TBitmap32; amount: Integer; gaussian, doColor, doAlpha: Boolean);
const
  G3: array[0..2] of Integer = (1, 2, 1);
  G5: array[0..4] of Integer = (1, 4, 6, 4, 1);
  G7: array[0..6] of Integer = (1, 6, 15, 20, 15, 6, 1);
  B3: array[0..2] of Integer = (1, 1, 1);
  B5: array[0..4] of Integer = (1, 1, 1, 1, 1);
  B9: array[0..8] of Integer = (1, 1, 1, 1, 1, 1, 1, 1, 1);
begin
  if (bm = nil) or bm.IsEmpty then
    Exit;

  if gaussian then
  begin
    if amount <= 1 then
    begin
      BM32_Convolve(bm, 3, 1, G3, doColor, doAlpha);
      BM32_Convolve(bm, 1, 3, G3, doColor, doAlpha);
    end
    else if amount = 2 then
    begin
      BM32_Convolve(bm, 5, 1, G5, doColor, doAlpha);
      BM32_Convolve(bm, 1, 5, G5, doColor, doAlpha);
    end
    else
    begin
      BM32_Convolve(bm, 7, 1, G7, doColor, doAlpha);
      BM32_Convolve(bm, 1, 7, G7, doColor, doAlpha);
    end;
  end
  else
  begin
    if amount <= 1 then
    begin
      BM32_Convolve(bm, 3, 1, B3, doColor, doAlpha);
      BM32_Convolve(bm, 1, 3, B3, doColor, doAlpha);
    end
    else if amount = 2 then
    begin
      BM32_Convolve(bm, 5, 1, B5, doColor, doAlpha);
      BM32_Convolve(bm, 1, 5, B5, doColor, doAlpha);
    end
    else
    begin
      BM32_Convolve(bm, 9, 1, B9, doColor, doAlpha);
      BM32_Convolve(bm, 1, 9, B9, doColor, doAlpha);
    end;
  end;
end;

procedure BM32_Sharpen(bm: TBitmap32; amount: Integer; doColor, doAlpha: Boolean);
const
  S1: array[0..8] of Integer = (-1, -1, -1, -1, 16, -1, -1, -1, -1);
  S2: array[0..8] of Integer = (-1, -1, -1, -1,  9, -1, -1, -1, -1);
  S3: array[0..8] of Integer = ( 1,  1,  1,  1, -7,  1,  1,  1,  1);
begin
  if (bm = nil) or bm.IsEmpty then
    Exit;
  if amount <= 1 then
    BM32_Convolve(bm, 3, 3, S1, doColor, doAlpha)
  else if amount = 2 then
    BM32_Convolve(bm, 3, 3, S2, doColor, doAlpha)
  else
    BM32_Convolve(bm, 3, 3, S3, doColor, doAlpha);
end;

procedure BM32_Emboss(bm: TBitmap32; doColor, doAlpha: Boolean);
const
  E3: array[0..8] of Integer = (-2, -1, 0, -1, 1, 1, 0, 1, 2);
begin
  if (bm = nil) or bm.IsEmpty then
    Exit;
  BM32_Convolve(bm, 3, 3, E3, doColor, doAlpha);
end;

end.
