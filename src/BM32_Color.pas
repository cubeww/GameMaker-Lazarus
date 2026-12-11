unit BM32_Color;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Math, Graphics;

type
  TColor32 = record
    b, g, r, a: Byte;
  end;
  PColor32 = ^TColor32;

  TColor32Array = array[0..$0FFFFFFE] of TColor32;
  PColor32Array = ^TColor32Array;

  TRGBA = TColor32;
  PRGBA = PColor32;

  THSV = record
    h, s, v, a: Byte;
  end;

const
  // Blend modes matching GM 8.1 BM32_Color / TBitmap32
  bmReplace  = 0;
  bmBlend    = 1;
  bmErase    = 2;
  bmAddAlpha = 3;
  bmHue      = 4;
  bmDarken   = 5;
  bmLighten  = 6;
  bmSaturate = 7;

  // Standard 32-bit BGRA color constants matching GM 8.1 .data (0x0077CFD0..0x0077CFE4)
  c32Transparent: TColor32 = (b: 0;   g: 0;   r: 0;   a: 0);
  c32None:        TColor32 = (b: 0;   g: 0;   r: 0;   a: 0);
  c32Black:       TColor32 = (b: 0;   g: 0;   r: 0;   a: 255);
  c32LtGray:      TColor32 = (b: 192; g: 192; r: 192; a: 255);
  c32Silver:      TColor32 = (b: 192; g: 192; r: 192; a: 255);
  c32Gray:        TColor32 = (b: 128; g: 128; r: 128; a: 255);
  c32DkGray:      TColor32 = (b: 64;  g: 64;  r: 64;  a: 255);
  c32White:       TColor32 = (b: 255; g: 255; r: 255; a: 255);
  c32Red:         TColor32 = (b: 0;   g: 0;   r: 255; a: 255);
  c32Green:       TColor32 = (b: 0;   g: 255; r: 0;   a: 255);
  c32Blue:        TColor32 = (b: 255; g: 0;   r: 0;   a: 255);
  c32Yellow:      TColor32 = (b: 0;   g: 255; r: 255; a: 255);
  c32Cyan:        TColor32 = (b: 255; g: 255; r: 0;   a: 255);
  c32Magenta:     TColor32 = (b: 255; g: 0;   r: 255; a: 255);

// Core GM 8.1 BM32_Color functions (0x005A540C .. 0x005A5C3C)
function ColorToColor32(col: TColor; alpha: Byte = 255): TColor32;
function Color32ToColor(col: TColor32): TColor;
procedure Color32ToHSV(col: TColor32; var h, s, v, a: Byte);
function MakeColor32(r, g, b, a: Byte): TColor32;
function RGBA(r, g, b, a: Byte): TColor32;
function HSVToColor32(h, s, v, a: Byte): TColor32;
function HSVToColor(h, s, v: Byte): TColor;
function BlendColor32(dst, src: TColor32; blendmode: Integer): TColor32;
function MergeColor32(col1, col2: TColor32; val: Double): TColor32;

// Additional color utility helpers
function Color32Equal(c1, c2: TColor32): Boolean;
function PremultiplyColor32(col: TColor32): TColor32;
function UnpremultiplyColor32(col: TColor32): TColor32;

implementation

function ClampByte(v: Integer): Byte; inline;
begin
  if v < 0 then
    Result := 0
  else if v > 255 then
    Result := 255
  else
    Result := Byte(v);
end;

function ColorToColor32(col: TColor; alpha: Byte): TColor32;
var
  rgb: LongInt;
begin
  if col < 0 then
    rgb := ColorToRGB(col)
  else
    rgb := LongInt(col);
  Result.r := Byte(rgb and $FF);
  Result.g := Byte((rgb shr 8) and $FF);
  Result.b := Byte((rgb shr 16) and $FF);
  Result.a := alpha;
end;

function Color32ToColor(col: TColor32): TColor;
begin
  Result := TColor(Integer(col.r) + (Integer(col.g) shl 8) + (Integer(col.b) shl 16));
end;

procedure Color32ToHSV(col: TColor32; var h, s, v, a: Byte);
var
  rr, gg, bb: Double;
  maxc, minc, delta: Double;
  sat, hue: Double;
begin
  rr := col.r / 255.0;
  gg := col.g / 255.0;
  bb := col.b / 255.0;

  maxc := Max(rr, Max(gg, bb));
  minc := Min(rr, Min(gg, bb));
  delta := maxc - minc;

  if maxc = 0.0 then
    sat := 0.0
  else
    sat := delta / maxc;

  if sat = 0.0 then
    hue := 0.0
  else if rr = maxc then
    hue := (gg - bb) * 60.0 / delta
  else if gg = maxc then
    hue := (bb - rr) * 60.0 / delta + 120.0
  else
    hue := (rr - gg) * 60.0 / delta + 240.0;

  if hue < 0.0 then
    hue := hue + 360.0;

  v := ClampByte(Trunc(maxc * 255.0));
  s := ClampByte(Trunc(sat * 255.0));
  h := ClampByte(Trunc(hue * 255.0 / 360.0));
  a := col.a;
end;

function MakeColor32(r, g, b, a: Byte): TColor32;
begin
  Result.b := b;
  Result.g := g;
  Result.r := r;
  Result.a := a;
end;

function RGBA(r, g, b, a: Byte): TColor32;
begin
  Result.b := b;
  Result.g := g;
  Result.r := r;
  Result.a := a;
end;

function HSVToColor32(h, s, v, a: Byte): TColor32;
var
  hh, ss, vv: Double;
  f, p, q, t: Double;
  rr, gg, bb: Double;
  sector: Integer;
begin
  hh := (360.0 * h) / 255.0;
  if hh = 360.0 then
    hh := 0.0;
  ss := s / 255.0;
  vv := v / 255.0;

  if ss = 0.0 then
  begin
    rr := vv;
    gg := vv;
    bb := vv;
  end
  else
  begin
    hh := hh / 60.0;
    sector := Trunc(hh);
    f := hh - sector;
    p := (1.0 - ss) * vv;
    q := (1.0 - ss * f) * vv;
    t := (1.0 - (1.0 - f) * ss) * vv;
    case sector of
      0:
        begin
          rr := vv;
          gg := t;
          bb := p;
        end;
      1:
        begin
          rr := q;
          gg := vv;
          bb := p;
        end;
      2:
        begin
          rr := p;
          gg := vv;
          bb := t;
        end;
      3:
        begin
          rr := p;
          gg := q;
          bb := vv;
        end;
      4:
        begin
          rr := t;
          gg := p;
          bb := vv;
        end;
    else
      rr := vv;
      gg := p;
      bb := q;
    end;
  end;

  Result.r := ClampByte(Trunc(rr * 255.0));
  Result.g := ClampByte(Trunc(gg * 255.0));
  Result.b := ClampByte(Trunc(bb * 255.0));
  Result.a := a;
end;

function HSVToColor(h, s, v: Byte): TColor;
begin
  Result := Color32ToColor(HSVToColor32(h, s, v, 255));
end;

function BlendColor32(dst, src: TColor32; blendmode: Integer): TColor32;
var
  inv, da, na, step: Integer;
  h1, s1, v1, a1: Byte;
  h2, s2, v2, a2: Byte;
begin
  Result := dst;
  case blendmode of
    bmReplace:
      Result := src;

    bmBlend:
      begin
        if src.a = 0 then
          Result := dst
        else if src.a = 255 then
          Result := src
        else if dst.a = 255 then
        begin
          inv := 256 - src.a;
          Result.r := Byte((inv * dst.r + src.a * src.r) shr 8);
          Result.g := Byte((inv * dst.g + src.a * src.g) shr 8);
          Result.b := Byte((inv * dst.b + src.a * src.b) shr 8);
          Result.a := 255;
        end
        else
        begin
          da := (Integer(dst.a) * (255 - src.a)) div 255;
          na := da + src.a;
          Result.r := Byte((da * dst.r + src.a * src.r) div na);
          Result.g := Byte((da * dst.g + src.a * src.g) div na);
          Result.b := Byte((da * dst.b + src.a * src.b) div na);
          Result.a := Byte(na);
        end;
      end;

    bmErase:
      begin
        Result := dst;
        if src.a <> 0 then
        begin
          if dst.a >= src.a then
            Result.a := dst.a - src.a
          else
            Result.a := 0;
        end;
      end;

    bmAddAlpha:
      begin
        Result := dst;
        if src.a <> 0 then
        begin
          if Integer(dst.a) + Integer(src.a) <= 255 then
            Result.a := dst.a + src.a
          else
            Result.a := 255;
        end;
      end;

    bmHue:
      begin
        if src.a <> 0 then
        begin
          Color32ToHSV(dst, h1, s1, v1, a1);
          Color32ToHSV(src, h2, s2, v2, a2);
          Result := HSVToColor32(h2, s1, v1, a1);
        end
        else
          Result := dst;
      end;

    bmDarken:
      begin
        if src.a <> 0 then
        begin
          step := (src.a shr 4) + 1;
          Result.r := ClampByte(Integer(dst.r) - step);
          Result.g := ClampByte(Integer(dst.g) - step);
          Result.b := ClampByte(Integer(dst.b) - step);
          Result.a := dst.a;
        end
        else
          Result := dst;
      end;

    bmLighten:
      begin
        if src.a <> 0 then
        begin
          step := (src.a shr 4) + 1;
          Result.r := ClampByte(Integer(dst.r) + step);
          Result.g := ClampByte(Integer(dst.g) + step);
          Result.b := ClampByte(Integer(dst.b) + step);
          Result.a := dst.a;
        end
        else
          Result := dst;
      end;

    bmSaturate:
      begin
        if src.a <> 0 then
        begin
          step := (src.a shr 4) + 1;
          Color32ToHSV(dst, h1, s1, v1, a1);
          if s1 <> 0 then
            Result := HSVToColor32(h1, ClampByte(Integer(s1) + step), v1, a1)
          else
            Result := dst;
        end
        else
          Result := dst;
      end;
  end;
end;

function MergeColor32(col1, col2: TColor32; val: Double): TColor32;
var
  inv: Double;
begin
  inv := 1.0 - val;
  Result.r := ClampByte(Round(inv * col1.r + val * col2.r));
  Result.g := ClampByte(Round(inv * col1.g + val * col2.g));
  Result.b := ClampByte(Round(inv * col1.b + val * col2.b));
  Result.a := ClampByte(Round(inv * col1.a + val * col2.a));
end;

function Color32Equal(c1, c2: TColor32): Boolean;
begin
  Result := LongWord(c1) = LongWord(c2);
end;

function PremultiplyColor32(col: TColor32): TColor32;
begin
  Result.r := Byte((Integer(col.r) * col.a) div 255);
  Result.g := Byte((Integer(col.g) * col.a) div 255);
  Result.b := Byte((Integer(col.b) * col.a) div 255);
  Result.a := col.a;
end;

function UnpremultiplyColor32(col: TColor32): TColor32;
begin
  if col.a = 0 then
    Result := c32Transparent
  else if col.a = 255 then
    Result := col
  else
  begin
    Result.r := ClampByte((Integer(col.r) * 255) div col.a);
    Result.g := ClampByte((Integer(col.g) * 255) div col.a);
    Result.b := ClampByte((Integer(col.b) * 255) div col.a);
    Result.a := col.a;
  end;
end;

end.
