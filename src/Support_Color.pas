unit Support_Color;

{$mode delphi}{$H+}

interface

uses
  Graphics, Math;

type
  TRGB = packed record
    r, g, b: Byte;
  end;

  TARGB = packed record
    a, r, g, b: Byte;
  end;

  THSV = packed record
    h, s, v: Byte;
  end;

  TRGBArray = array[0..32767] of TRGB;
  PRGBArray = ^TRGBArray;

  TARGBArray = array[0..32767] of TARGB;
  PARGBArray = ^TARGBArray;

function Color_HSV(h, s, v: Integer): THSV;
function Color_ColorToRGB(col: TColor): TRGB;
function Color_ColorToARGB(col: TColor): TARGB;
function Color_RGBToColor(rgb: TRGB): TColor;
function Color_ARGBToColor(argb: TARGB): TColor;
function Color_HSVToColor(hsv: THSV): TColor;
function Color_HSVToRGB(hsv: THSV): TRGB;
function Color_ARGBToHSV(argb: TARGB): THSV;
function Color_HSVToARGB(hsv: THSV): TARGB;
function Color_DD(col: TColor): TColor;
function Color_Merge(col1, col2: TColor; val: Real): TColor;
function Color_MergeRGB(rgb1, rgb2: TRGB; val: Real): TRGB;

implementation

function Color_HSV(h, s, v: Integer): THSV;
begin
  Result.h := h mod 256;
  Result.s := s mod 256;
  Result.v := v mod 256;
end;

function Color_ColorToRGB(col: TColor): TRGB;
begin
  Result.b := (col mod $1000000) div $10000;
  Result.g := (col mod $10000) div $100;
  Result.r := col mod $100;
end;

function Color_ColorToARGB(col: TColor): TARGB;
begin
  Result.g := (col mod $10000) div $100;
  Result.r := col mod $100;
  Result.a := (col shr 24) and $FF;
  Result.b := (col mod $1000000) div $10000;
end;

function Color_RGBToColor(rgb: TRGB): TColor;
begin
  Result := rgb.r + (rgb.g shl 8) + (rgb.b shl 16);
end;

function Color_ARGBToColor(argb: TARGB): TColor;
begin
  Result := argb.r + (argb.g shl 8) + (argb.b shl 16) + (argb.a shl 24);
end;

function Color_HSVToColor(hsv: THSV): TColor;
begin
  Result := Color_RGBToColor(Color_HSVToRGB(hsv));
end;

function Color_HSVToRGB(hsv: THSV): TRGB;
var
  h, s, v, f, p, q, t: Double;
  r, g, b: Double;
  i: Integer;
begin
  h := (360 * hsv.h) / 255;
  if h = 360 then
    h := 0;
  s := hsv.s / 255;
  v := hsv.v / 255;

  if s = 0 then
  begin
    r := v;
    g := v;
    b := v;
  end
  else
  begin
    h := h / 60;
    i := Trunc(h);
    f := h - i;
    p := v * (1 - s);
    q := v * (1 - (s * f));
    t := v * (1 - (s * (1 - f)));
    case i of
      0: begin r := v; g := t; b := p; end;
      1: begin r := q; g := v; b := p; end;
      2: begin r := p; g := v; b := t; end;
      3: begin r := p; g := q; b := v; end;
      4: begin r := t; g := p; b := v; end;
    else
      begin r := v; g := p; b := q; end;
    end;
  end;

  Result.r := Trunc(255 * r);
  Result.g := Trunc(255 * g);
  Result.b := Trunc(255 * b);
end;

function Color_ARGBToHSV(argb: TARGB): THSV;
var
  r, g, b: Double;
  minv, v, delta, s, h: Double;
begin
  r := argb.r / 255;
  g := argb.g / 255;
  b := argb.b / 255;

  minv := MinValue([r, g, b]);
  v := MaxValue([r, g, b]);
  delta := v - minv;

  if v = 0 then
    s := 0
  else
    s := delta / v;

  if s = 0 then
    h := 0
  else if r = v then
    h := 60 * (g - b) / delta
  else if g = v then
    h := 120 + 60 * (b - r) / delta
  else
    h := 240 + 60 * (r - g) / delta;

  if h < 0 then
    h := h + 360;

  Result.v := Trunc(255 * v);
  Result.s := Trunc(255 * s);
  Result.h := Trunc(255 * h / 360);
end;

function Color_HSVToARGB(hsv: THSV): TARGB;
var
  h, s, v, f, p, q, t: Double;
  r, g, b: Double;
  i: Integer;
begin
  h := (360 * hsv.h) / 255;
  if h = 360 then
    h := 0;
  s := hsv.s / 255;
  v := hsv.v / 255;

  if s = 0 then
  begin
    r := v;
    g := v;
    b := v;
  end
  else
  begin
    h := h / 60;
    i := Trunc(h);
    f := h - i;
    p := v * (1 - s);
    q := v * (1 - (s * f));
    t := v * (1 - (s * (1 - f)));
    case i of
      0: begin r := v; g := t; b := p; end;
      1: begin r := q; g := v; b := p; end;
      2: begin r := p; g := v; b := t; end;
      3: begin r := p; g := q; b := v; end;
      4: begin r := t; g := p; b := v; end;
    else
      begin r := v; g := p; b := q; end;
    end;
  end;

  Result.a := 255;
  Result.r := Trunc(255 * r);
  Result.g := Trunc(255 * g);
  Result.b := Trunc(255 * b);
end;

function Color_DD(col: TColor): TColor;
var
  bmp: TBitmap;
begin
  bmp := TBitmap.Create;
  bmp.Width := 1;
  bmp.Height := 1;
  bmp.Canvas.Pixels[0, 0] := col;
  Result := bmp.Canvas.Pixels[0, 0];
  bmp.Free;
end;

function Color_Merge(col1, col2: TColor; val: Real): TColor;
var
  rgb1, rgb2: TRGB;
begin
  rgb1 := Color_ColorToRGB(col1);
  rgb2 := Color_ColorToRGB(col2);
  Result := Color_RGBToColor(Color_MergeRGB(rgb1, rgb2, val));
end;

function Color_MergeRGB(rgb1, rgb2: TRGB; val: Real): TRGB;
begin
  Result.r := Round((1 - val) * rgb1.r + val * rgb2.r);
  Result.g := Round((1 - val) * rgb1.g + val * rgb2.g);
  Result.b := Round((1 - val) * rgb1.b + val * rgb2.b);
end;

end.
