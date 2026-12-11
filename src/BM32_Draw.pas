unit BM32_Draw;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Types, Math, Graphics, BM32_Color, BM32_Bitmap;

var
  // Authentic GM 8.1 BM32_Draw global state (0x0078A0E4 .. 0x0078A0F4)
  DrawColor1: TColor32;
  DrawColor2: TColor32;
  DrawWidth: Integer = 1;
  DrawBlendMode: Integer = bmBlend;
  DrawAntiAlias: Boolean = False;

// Authentic GM 8.1 BM32_Draw primitives (0x0062F8E4 .. 0x006316A4)
function BM32_DrawLine(bm: TBitmap32; x1, y1, x2, y2: Integer; arrow: Integer = 0): TRect;
function BM32_DrawEllipse(bm: TBitmap32; x1, y1, x2, y2: Integer; fill: Boolean): TRect;
function BM32_DrawRect(bm: TBitmap32; x1, y1, x2, y2: Integer; fill: Boolean): TRect;
function BM32_DrawRectangle(bm: TBitmap32; x1, y1, x2, y2: Integer; fill: Boolean): TRect;
function BM32_DrawRoundRect(bm: TBitmap32; x1, y1, x2, y2: Integer; fill: Boolean): TRect;
function BM32_DrawPolygon(bm: TBitmap32; const pts: array of TPoint; count: Integer;
  open, fill: Boolean): TRect;
function BM32_DrawText(bm: TBitmap32; x, y: Integer; const text: string; font: TFont): TRect;
function BM32_FloodFill(bm: TBitmap32; x, y, tolerance: Integer; colorOnly: Boolean): TRect;

// Additional 32-bit drawing primitives
procedure BM32_DrawPixel(bm: TBitmap32; x, y: Integer; col: TColor32; blendmode: Integer = bmBlend);
procedure BM32_ChangeColorAt(bm: TBitmap32; x, y, tolerance: Integer; newCol: TColor32;
  checkAlpha, changeAlpha: Boolean);
function BM32_DrawSpray(bm: TBitmap32; x, y, radius, density: Integer; col: TColor32;
  blendmode: Integer = bmBlend): TRect;
function BM32_DrawBrush(bm, brush: TBitmap32; x, y: Integer; col: TColor32;
  blendmode: Integer = bmBlend): TRect;
function BM32_GradientFill(bm: TBitmap32; const r: TRect; col1, col2: TColor32;
  kind: Integer; blendmode: Integer = bmBlend): TRect;
function BM32_DrawBitmap(dst, src: TBitmap32; x, y: Integer; blendmode: Integer = bmBlend): TRect;

// Short-name convenience aliases
procedure DrawPixel(bm: TBitmap32; x, y: Integer; col: TColor32; blendmode: Integer = bmBlend);
function DrawLine(bm: TBitmap32; x1, y1, x2, y2: Integer; arrow: Integer = 0): TRect;
function DrawRect(bm: TBitmap32; x1, y1, x2, y2: Integer; fill: Boolean): TRect;
function DrawRoundRect(bm: TBitmap32; x1, y1, x2, y2: Integer; fill: Boolean): TRect;
function DrawEllipse(bm: TBitmap32; x1, y1, x2, y2: Integer; fill: Boolean): TRect;
function DrawPolygon(bm: TBitmap32; const pts: array of TPoint; count: Integer;
  open, fill: Boolean): TRect;
function FloodFill(bm: TBitmap32; x, y, tolerance: Integer; colorOnly: Boolean): TRect;
procedure ChangeColor(bm: TBitmap32; x, y, tolerance: Integer; newCol: TColor32;
  checkAlpha, changeAlpha: Boolean);
function DrawSpray(bm: TBitmap32; x, y, radius, density: Integer; col: TColor32;
  blendmode: Integer = bmBlend): TRect;
function DrawBrush(bm, brush: TBitmap32; x, y: Integer; col: TColor32;
  blendmode: Integer = bmBlend): TRect;
function DrawText(bm: TBitmap32; x, y: Integer; const text: string; font: TFont): TRect;
function GradientFill(bm: TBitmap32; const r: TRect; col1, col2: TColor32;
  kind: Integer; blendmode: Integer = bmBlend): TRect;
function DrawBitmap(dst, src: TBitmap32; x, y: Integer; blendmode: Integer = bmBlend): TRect;

implementation

uses
  BM32_Misc;

var
  ScratchBmp: TBitmap = nil;

procedure EnsureScratchSize(w, h: Integer);
var
  nw, nh: Integer;
begin
  if ScratchBmp = nil then
  begin
    ScratchBmp := TBitmap.Create;
    ScratchBmp.PixelFormat := pf32bit;
  end;
  nw := w;
  nh := h;
  if DrawAntiAlias then
  begin
    nw := 2 * w + 2;
    nh := 2 * h + 2;
  end;
  if nw < 1 then nw := 1;
  if nh < 1 then nh := 1;
  if (nw > ScratchBmp.Width) or (nh > ScratchBmp.Height) then
    ScratchBmp.SetSize(Max(nw, ScratchBmp.Width), Max(nh, ScratchBmp.Height));
end;

procedure ClearScratchArea(x1, y1, x2, y2: Integer);
var
  l, t, r, b: Integer;
begin
  l := Min(x1, x2) - DrawWidth - 2;
  t := Min(y1, y2) - DrawWidth - 2;
  r := Max(x1, x2) + DrawWidth + 2;
  b := Max(y1, y2) + DrawWidth + 2;
  if DrawAntiAlias then
  begin
    l := l * 2;
    t := t * 2;
    r := r * 2 + 2;
    b := b * 2 + 2;
  end;
  if l < 0 then l := 0;
  if t < 0 then t := 0;
  if r > ScratchBmp.Width then r := ScratchBmp.Width;
  if b > ScratchBmp.Height then b := ScratchBmp.Height;
  ScratchBmp.Canvas.Brush.Style := bsSolid;
  ScratchBmp.Canvas.Brush.Color := clBlack;
  ScratchBmp.Canvas.FillRect(Rect(l, t, r, b));
end;

procedure CopyScratchNormal(bm: TBitmap32; x1, y1, x2, y2: Integer);
var
  l, t, r, b: Integer;
  xx, yy, rowBase: Integer;
  scan: PColor32Array;
  spx, col: TColor32;
  inv, da, na: Integer;
begin
  l := Max(0, Min(x1, x2) - DrawWidth - 2);
  t := Max(0, Min(y1, y2) - DrawWidth - 2);
  r := Min(bm.Width, Max(x1, x2) + DrawWidth + 2);
  b := Min(bm.Height, Max(y1, y2) + DrawWidth + 2);

  ScratchBmp.BeginUpdate(False);
  try
    if DrawBlendMode = bmBlend then
    begin
      for yy := t to b - 1 do
      begin
        rowBase := yy * bm.Width;
        scan := PColor32Array(ScratchBmp.ScanLine[yy]);
        for xx := l to r - 1 do
        begin
          spx := scan[xx];
          if (spx.r <> 0) or (spx.g <> 0) then
          begin
            if spx.r <> 0 then
              col := DrawColor1
            else
              col := DrawColor2;
            if col.a <> 0 then
            begin
              if col.a = 255 then
                bm.Data[rowBase + xx] := col
              else if bm.Data[rowBase + xx].a = 255 then
              begin
                inv := 256 - col.a;
                bm.Data[rowBase + xx].r := Byte((inv * bm.Data[rowBase + xx].r + col.a * col.r) shr 8);
                bm.Data[rowBase + xx].g := Byte((inv * bm.Data[rowBase + xx].g + col.a * col.g) shr 8);
                bm.Data[rowBase + xx].b := Byte((inv * bm.Data[rowBase + xx].b + col.a * col.b) shr 8);
              end
              else
              begin
                da := (Integer(bm.Data[rowBase + xx].a) * (255 - col.a)) div 255;
                na := da + col.a;
                bm.Data[rowBase + xx].r := Byte((da * bm.Data[rowBase + xx].r + col.a * col.r) div na);
                bm.Data[rowBase + xx].g := Byte((da * bm.Data[rowBase + xx].g + col.a * col.g) div na);
                bm.Data[rowBase + xx].b := Byte((da * bm.Data[rowBase + xx].b + col.a * col.b) div na);
                bm.Data[rowBase + xx].a := Byte(na);
              end;
            end;
          end;
        end;
      end;
    end
    else
    begin
      for yy := t to b - 1 do
      begin
        rowBase := yy * bm.Width;
        scan := PColor32Array(ScratchBmp.ScanLine[yy]);
        for xx := l to r - 1 do
        begin
          spx := scan[xx];
          if (spx.r <> 0) or (spx.g <> 0) then
          begin
            if spx.r <> 0 then
              bm.Data[rowBase + xx] := BlendColor32(bm.Data[rowBase + xx], DrawColor1, DrawBlendMode)
            else
              bm.Data[rowBase + xx] := BlendColor32(bm.Data[rowBase + xx], DrawColor2, DrawBlendMode);
          end;
        end;
      end;
    end;
  finally
    ScratchBmp.EndUpdate(False);
  end;
end;

procedure CopyScratchAA(bm: TBitmap32; x1, y1, x2, y2: Integer);
var
  l, t, r, b: Integer;
  xx, yy, rowBase, c1, c2, tot: Integer;
  scan0, scan1: PColor32Array;
  col1, col2, mixCol, spx: TColor32;
begin
  l := Max(0, Min(x1, x2) - DrawWidth - 2);
  t := Max(0, Min(y1, y2) - DrawWidth - 2);
  r := Min(bm.Width, Max(x1, x2) + DrawWidth + 2);
  b := Min(bm.Height, Max(y1, y2) + DrawWidth + 2);

  col1 := DrawColor1;
  if DrawWidth = 1 then
    col1.a := col1.a shr 1;
  col2 := DrawColor2;

  ScratchBmp.BeginUpdate(False);
  try
    for yy := t to b - 1 do
    begin
      rowBase := yy * bm.Width;
      scan0 := PColor32Array(ScratchBmp.ScanLine[2 * yy]);
      scan1 := PColor32Array(ScratchBmp.ScanLine[2 * yy + 1]);
      for xx := l to r - 1 do
      begin
        c1 := 0;
        c2 := 0;

        spx := scan0[2 * xx];
        if spx.r <> 0 then Inc(c1) else if spx.g <> 0 then Inc(c2);
        spx := scan0[2 * xx + 1];
        if spx.r <> 0 then Inc(c1) else if spx.g <> 0 then Inc(c2);
        spx := scan1[2 * xx];
        if spx.r <> 0 then Inc(c1) else if spx.g <> 0 then Inc(c2);
        spx := scan1[2 * xx + 1];
        if spx.r <> 0 then Inc(c1) else if spx.g <> 0 then Inc(c2);

        tot := c1 + c2;
        if tot <> 0 then
        begin
          mixCol.r := Byte((c2 * col2.r) div tot + (c1 * col1.r) div tot);
          mixCol.g := Byte((c2 * col2.g) div tot + (c1 * col1.g) div tot);
          mixCol.b := Byte((c2 * col2.b) div tot + (c1 * col1.b) div tot);
          mixCol.a := Byte((c2 * col2.a) div 4 + (c1 * col1.a) div 4);
          if (tot >= 4) or (DrawBlendMode <> bmReplace) then
            bm.Data[rowBase + xx] := BlendColor32(bm.Data[rowBase + xx], mixCol, DrawBlendMode)
          else
            bm.Data[rowBase + xx] := BlendColor32(bm.Data[rowBase + xx], mixCol, bmBlend);
        end;
      end;
    end;
  finally
    ScratchBmp.EndUpdate(False);
  end;
end;

procedure CopyScratch(bm: TBitmap32; x1, y1, x2, y2: Integer);
begin
  if DrawAntiAlias then
    CopyScratchAA(bm, x1, y1, x2, y2)
  else
    CopyScratchNormal(bm, x1, y1, x2, y2);
end;

function BM32_DrawLine(bm: TBitmap32; x1, y1, x2, y2: Integer; arrow: Integer): TRect;
var
  arrowLen, ax, ay, pad: Integer;
  dist, denom: Double;
  arrPts: array[0..5] of TPoint;
  tri: array[0..2] of TPoint;
  linePts: array[0..1] of TPoint;
  i, minX, minY, maxX, maxY: Integer;
begin
  Result := Rect(0, 0, 0, 0);
  if (bm = nil) or bm.IsEmpty then
    Exit;

  arrowLen := 12 * (DrawWidth div 3 + 1);
  if arrow = 0 then
    arrowLen := 0;

  dist := Sqrt(Sqr(1.0 * (x2 - x1)) + Sqr(1.0 * (y2 - y1)));
  if dist >= 1.0 then denom := dist else denom := 1.0;

  ax := Trunc((arrowLen * (x2 - x1)) / denom);
  ay := Trunc((arrowLen * (y2 - y1)) / denom);

  // End arrowhead
  arrPts[0] := Point(x2 - ax - (ay div 3), y2 - ay + (ax div 3));
  arrPts[1] := Point(x2, y2);
  arrPts[2] := Point(x2 - ax + (ay div 3), y2 - ay - (ax div 3));

  // Start arrowhead
  arrPts[3] := Point(x1 + ax + (ay div 3), y1 + ay - (ax div 3));
  arrPts[4] := Point(x1, y1);
  arrPts[5] := Point(x1 + ax - (ay div 3), y1 + ay + (ax div 3));

  EnsureScratchSize(bm.Width, bm.Height);
  pad := arrowLen div 3;
  minX := Min(x1, x2);
  minY := Min(y1, y2);
  maxX := Max(x1, x2);
  maxY := Max(y1, y2);
  ClearScratchArea(minX - pad, minY - pad, maxX + pad, maxY + pad);

  ScratchBmp.Canvas.Pen.Style := psSolid;
  ScratchBmp.Canvas.Pen.Color := clRed;
  ScratchBmp.Canvas.Brush.Style := bsSolid;
  ScratchBmp.Canvas.Brush.Color := clRed;

  if DrawAntiAlias then
  begin
    for i := 0 to 5 do
    begin
      arrPts[i].x := arrPts[i].x * 2;
      arrPts[i].y := arrPts[i].y * 2;
    end;
    ScratchBmp.Canvas.Pen.Width := Max(1, 2 * DrawWidth);
    linePts[0] := Point(2 * x1, 2 * y1);
    linePts[1] := Point(2 * x2, 2 * y2);
    ScratchBmp.Canvas.Polyline(linePts);
    ScratchBmp.Canvas.Pixels[2 * x2, 2 * y2] := ScratchBmp.Canvas.Pen.Color;
  end
  else
  begin
    ScratchBmp.Canvas.Pen.Width := Max(1, DrawWidth);
    linePts[0] := Point(x1, y1);
    linePts[1] := Point(x2, y2);
    ScratchBmp.Canvas.Polyline(linePts);
    ScratchBmp.Canvas.Pixels[x2, y2] := ScratchBmp.Canvas.Pen.Color;
  end;

  if (dist > arrowLen) and ((arrow mod 2) = 1) then
  begin
    tri[0] := arrPts[0];
    tri[1] := arrPts[1];
    tri[2] := arrPts[2];
    ScratchBmp.Canvas.Polygon(tri);
  end;
  if (dist > arrowLen) and ((arrow div 2) = 1) then
  begin
    tri[0] := arrPts[3];
    tri[1] := arrPts[4];
    tri[2] := arrPts[5];
    ScratchBmp.Canvas.Polygon(tri);
  end;

  CopyScratch(bm, minX - pad, minY - pad, maxX + pad, maxY + pad);

  Result := Rect(
    Max(0, minX - DrawWidth - 2 - pad),
    Max(0, minY - DrawWidth - 2 - pad),
    Min(bm.Width, maxX + DrawWidth + 2 + pad),
    Min(bm.Height, maxY + DrawWidth + 2 + pad)
  );
end;

function DrawShapeInternal(kind: Integer; bm: TBitmap32; x1, y1, x2, y2: Integer; fill: Boolean): TRect;
var
  l, t, r, b: Integer;
begin
  Result := Rect(0, 0, 0, 0);
  if (bm = nil) or bm.IsEmpty then
    Exit;

  l := Min(x1, x2);
  r := Max(x1, x2) + 1;
  t := Min(y1, y2);
  b := Max(y1, y2) + 1;

  EnsureScratchSize(bm.Width, bm.Height);
  ClearScratchArea(l, t, r, b);

  if fill then
  begin
    ScratchBmp.Canvas.Brush.Style := bsSolid;
    ScratchBmp.Canvas.Brush.Color := clLime;
  end
  else
  begin
    ScratchBmp.Canvas.Brush.Style := bsClear;
  end;

  if DrawWidth > 0 then
  begin
    ScratchBmp.Canvas.Pen.Style := psSolid;
    ScratchBmp.Canvas.Pen.Color := clRed;
  end
  else
  begin
    ScratchBmp.Canvas.Pen.Style := psClear;
  end;

  if DrawAntiAlias then
  begin
    ScratchBmp.Canvas.Pen.Width := 2 * DrawWidth;
    case kind of
      0: ScratchBmp.Canvas.Ellipse(2 * l, 2 * t, 2 * r, 2 * b);
      1: ScratchBmp.Canvas.Rectangle(2 * l, 2 * t, 2 * r, 2 * b);
      2: ScratchBmp.Canvas.RoundRect(2 * l, 2 * t, 2 * r, 2 * b, 32, 32);
    end;
  end
  else
  begin
    ScratchBmp.Canvas.Pen.Width := DrawWidth;
    case kind of
      0: ScratchBmp.Canvas.Ellipse(l, t, r, b);
      1: ScratchBmp.Canvas.Rectangle(l, t, r, b);
      2: ScratchBmp.Canvas.RoundRect(l, t, r, b, 16, 16);
    end;
  end;

  CopyScratch(bm, l, t, r, b);

  Result := Rect(
    Max(0, l - DrawWidth - 2),
    Max(0, t - DrawWidth - 2),
    Min(bm.Width, r + DrawWidth + 2),
    Min(bm.Height, b + DrawWidth + 2)
  );
end;

function BM32_DrawEllipse(bm: TBitmap32; x1, y1, x2, y2: Integer; fill: Boolean): TRect;
begin
  Result := DrawShapeInternal(0, bm, x1, y1, x2, y2, fill);
end;

function BM32_DrawRect(bm: TBitmap32; x1, y1, x2, y2: Integer; fill: Boolean): TRect;
begin
  Result := DrawShapeInternal(1, bm, x1, y1, x2, y2, fill);
end;

function BM32_DrawRectangle(bm: TBitmap32; x1, y1, x2, y2: Integer; fill: Boolean): TRect;
begin
  Result := DrawShapeInternal(1, bm, x1, y1, x2, y2, fill);
end;

function BM32_DrawRoundRect(bm: TBitmap32; x1, y1, x2, y2: Integer; fill: Boolean): TRect;
begin
  Result := DrawShapeInternal(2, bm, x1, y1, x2, y2, fill);
end;

function BM32_DrawPolygon(bm: TBitmap32; const pts: array of TPoint; count: Integer;
  open, fill: Boolean): TRect;
var
  arr: array of TPoint;
  i, minX, minY, maxX, maxY: Integer;
begin
  Result := Rect(0, 0, 0, 0);
  if (bm = nil) or bm.IsEmpty or (count <= 0) then
    Exit;
  if count > Length(pts) then
    count := Length(pts);

  SetLength(arr, count);
  minX := pts[0].x;
  maxX := pts[0].x;
  minY := pts[0].y;
  maxY := pts[0].y;

  for i := 0 to count - 1 do
  begin
    arr[i] := pts[i];
    if arr[i].x < minX then minX := arr[i].x;
    if arr[i].x > maxX then maxX := arr[i].x;
    if arr[i].y < minY then minY := arr[i].y;
    if arr[i].y > maxY then maxY := arr[i].y;
  end;

  EnsureScratchSize(bm.Width, bm.Height);
  ClearScratchArea(minX, minY, maxX, maxY);

  if fill and (not open) then
  begin
    ScratchBmp.Canvas.Brush.Style := bsSolid;
    ScratchBmp.Canvas.Brush.Color := clLime;
  end
  else
    ScratchBmp.Canvas.Brush.Style := bsClear;

  if DrawWidth > 0 then
  begin
    ScratchBmp.Canvas.Pen.Style := psSolid;
    ScratchBmp.Canvas.Pen.Color := clRed;
  end
  else
    ScratchBmp.Canvas.Pen.Style := psClear;

  if DrawAntiAlias then
  begin
    for i := 0 to count - 1 do
    begin
      arr[i].x := arr[i].x * 2;
      arr[i].y := arr[i].y * 2;
    end;
    ScratchBmp.Canvas.Pen.Width := 2 * DrawWidth;
  end
  else
    ScratchBmp.Canvas.Pen.Width := DrawWidth;

  if open then
    ScratchBmp.Canvas.Polyline(arr)
  else
    ScratchBmp.Canvas.Polygon(arr);

  CopyScratch(bm, minX, minY, maxX, maxY);

  Result := Rect(
    Max(0, minX - DrawWidth - 2),
    Max(0, minY - DrawWidth - 2),
    Min(bm.Width, maxX + DrawWidth + 2),
    Min(bm.Height, maxY + DrawWidth + 2)
  );
end;

function BM32_DrawText(bm: TBitmap32; x, y: Integer; const text: string; font: TFont): TRect;
var
  tw, th, l, t, r, b: Integer;
  xx, yy, rowBase: Integer;
  scan: PColor32Array;
  spx, col: TColor32;
  oldAA: Boolean;
begin
  Result := Rect(0, 0, 0, 0);
  if (bm = nil) or bm.IsEmpty or (text = '') then
    Exit;

  oldAA := DrawAntiAlias;
  DrawAntiAlias := False;
  try
    EnsureScratchSize(bm.Width, bm.Height);
  finally
    DrawAntiAlias := oldAA;
  end;

  if font <> nil then
    ScratchBmp.Canvas.Font.Assign(font);

  tw := ScratchBmp.Canvas.TextWidth(text);
  th := ScratchBmp.Canvas.TextHeight(text);

  l := Max(0, x - 2);
  t := Max(0, y - 2);
  r := Min(bm.Width, x + tw + Abs(ScratchBmp.Canvas.Font.Size) + 2);
  b := Min(bm.Height, y + th + Abs(ScratchBmp.Canvas.Font.Size) + 2);

  ScratchBmp.Canvas.Brush.Style := bsSolid;
  ScratchBmp.Canvas.Brush.Color := clBlack;
  ScratchBmp.Canvas.FillRect(Rect(l, t, r, b));

  ScratchBmp.Canvas.Font.Color := clRed;
  ScratchBmp.Canvas.TextOut(x, y, text);

  col := DrawColor1;
  ScratchBmp.BeginUpdate(False);
  try
    for yy := t to b - 1 do
    begin
      rowBase := yy * bm.Width;
      scan := PColor32Array(ScratchBmp.ScanLine[yy]);
      for xx := l to r - 1 do
      begin
        spx := scan[xx];
        if spx.r <> 0 then
        begin
          col.a := Byte((Integer(spx.r) * Integer(DrawColor1.a)) div 255);
          bm.Data[rowBase + xx] := BlendColor32(bm.Data[rowBase + xx], col, DrawBlendMode);
        end;
      end;
    end;
  finally
    ScratchBmp.EndUpdate(False);
  end;

  Result := Rect(l, t, r, b);
end;

function BM32_FloodFill(bm: TBitmap32; x, y, tolerance: Integer; colorOnly: Boolean): TRect;
var
  startCol: TColor32;
  visited: array of Byte;
  stackX, stackY: array of Integer;
  stackTop, cap: Integer;
  minX, maxX, minY, maxY: Integer;
  cx, cy, w, h: Integer;

  procedure TryPixel(px, py: Integer);
  var
    c: TColor32;
    diff, dr, dg, db, da: Integer;
    idx: Integer;
  begin
    idx := py * w + px;
    visited[idx] := 1;
    c := bm.Data[idx];
    if colorOnly then
    begin
      diff := (Abs(Integer(c.r) - Integer(startCol.r)) +
               Abs(Integer(c.g) - Integer(startCol.g)) +
               Abs(Integer(c.b) - Integer(startCol.b))) div 3;
    end
    else
    begin
      dr := Abs(Integer(c.a) * Integer(c.r) - Integer(startCol.a) * Integer(startCol.r)) div 256;
      dg := Abs(Integer(c.a) * Integer(c.g) - Integer(startCol.a) * Integer(startCol.g)) div 256;
      db := Abs(Integer(c.a) * Integer(c.b) - Integer(startCol.a) * Integer(startCol.b)) div 256;
      da := Abs(Integer(c.a) - Integer(startCol.a));
      diff := (dr + dg + db + da) div 4;
    end;

    if diff <= tolerance then
    begin
      bm.Data[idx] := BlendColor32(bm.Data[idx], DrawColor1, DrawBlendMode);
      if stackTop >= cap then
      begin
        cap := cap + 10000;
        SetLength(stackX, cap);
        SetLength(stackY, cap);
      end;
      stackX[stackTop] := px;
      stackY[stackTop] := py;
      Inc(stackTop);

      if px < minX then minX := px;
      if px > maxX then maxX := px;
      if py < minY then minY := py;
      if py > maxY then maxY := py;
    end;
  end;

begin
  Result := Rect(0, 0, 0, 0);
  if (bm = nil) or bm.IsEmpty then
    Exit;
  w := bm.Width;
  h := bm.Height;
  if (x < 0) or (x >= w) or (y < 0) or (y >= h) then
    Exit;

  startCol := bm.GetPixel(x, y);
  SetLength(visited, w * h);
  FillChar(visited[0], w * h, 0);

  cap := 10000;
  SetLength(stackX, cap);
  SetLength(stackY, cap);
  stackTop := 0;

  minX := x;
  maxX := x;
  minY := y;
  maxY := y;

  TryPixel(x, y);

  while stackTop > 0 do
  begin
    Dec(stackTop);
    cx := stackX[stackTop];
    cy := stackY[stackTop];
    if (cx > 0) and (visited[cy * w + cx - 1] = 0) then
      TryPixel(cx - 1, cy);
    if (cx < w - 1) and (visited[cy * w + cx + 1] = 0) then
      TryPixel(cx + 1, cy);
    if (cy > 0) and (visited[(cy - 1) * w + cx] = 0) then
      TryPixel(cx, cy - 1);
    if (cy < h - 1) and (visited[(cy + 1) * w + cx] = 0) then
      TryPixel(cx, cy + 1);
  end;

  Result := Rect(minX, minY, maxX + 1, maxY + 1);
end;

procedure BM32_DrawPixel(bm: TBitmap32; x, y: Integer; col: TColor32; blendmode: Integer);
begin
  if bm <> nil then
    bm.DrawPixel(x, y, col, blendmode);
end;

procedure BM32_ChangeColorAt(bm: TBitmap32; x, y, tolerance: Integer; newCol: TColor32;
  checkAlpha, changeAlpha: Boolean);
var
  oldCol: TColor32;
  i, n: Integer;
begin
  if (bm = nil) or bm.IsEmpty then
    Exit;
  if (x < 0) or (x >= bm.Width) or (y < 0) or (y >= bm.Height) then
    Exit;
  oldCol := bm.GetPixel(x, y);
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

function BM32_DrawSpray(bm: TBitmap32; x, y, radius, density: Integer; col: TColor32;
  blendmode: Integer): TRect;
var
  i, dx, dy, r2: Integer;
begin
  Result := Rect(0, 0, 0, 0);
  if (bm = nil) or bm.IsEmpty or (radius <= 0) or (density <= 0) then
    Exit;
  r2 := radius * radius;
  for i := 1 to density do
  begin
    dx := Random(2 * radius + 1) - radius;
    dy := Random(2 * radius + 1) - radius;
    if dx * dx + dy * dy <= r2 then
      bm.DrawPixel(x + dx, y + dy, col, blendmode);
  end;
  Result := Rect(
    Max(0, x - radius),
    Max(0, y - radius),
    Min(bm.Width, x + radius + 1),
    Min(bm.Height, y + radius + 1)
  );
end;

function BM32_DrawBrush(bm, brush: TBitmap32; x, y: Integer; col: TColor32;
  blendmode: Integer): TRect;
var
  hw, hh, dx, dy: Integer;
begin
  Result := Rect(0, 0, 0, 0);
  if (bm = nil) or bm.IsEmpty or (brush = nil) or brush.IsEmpty then
    Exit;
  hw := brush.Width div 2;
  hh := brush.Height div 2;
  dx := x - hw;
  dy := y - hh;
  if blendmode = bmReplace then
    bm.ColorMasked(dx, dy, brush, col)
  else
    bm.Draw(dx, dy, brush, blendmode);
  Result := Rect(
    Max(0, dx),
    Max(0, dy),
    Min(bm.Width, dx + brush.Width),
    Min(bm.Height, dy + brush.Height)
  );
end;

function BM32_GradientFill(bm: TBitmap32; const r: TRect; col1, col2: TColor32;
  kind: Integer; blendmode: Integer): TRect;
var
  w, h, i, n: Integer;
  grad: TBitmap32;
  alphaVal: Byte;
begin
  Result := Rect(0, 0, 0, 0);
  if (bm = nil) or bm.IsEmpty then
    Exit;
  w := r.Right - r.Left;
  h := r.Bottom - r.Top;
  if (w <= 0) or (h <= 0) then
    Exit;

  grad := BM32_CreateGradient(w, h, Color32ToColor(col1), Color32ToColor(col2), kind);
  try
    alphaVal := Byte((Integer(col1.a) + Integer(col2.a)) div 2);
    if alphaVal <> 255 then
    begin
      n := grad.Width * grad.Height;
      for i := 0 to n - 1 do
        grad.Data[i].a := alphaVal;
    end;
    bm.Draw(r.Left, r.Top, grad, blendmode);
  finally
    grad.Free;
  end;

  Result := Rect(
    Max(0, r.Left),
    Max(0, r.Top),
    Min(bm.Width, r.Right),
    Min(bm.Height, r.Bottom)
  );
end;

function BM32_DrawBitmap(dst, src: TBitmap32; x, y: Integer; blendmode: Integer): TRect;
begin
  Result := Rect(0, 0, 0, 0);
  if (dst = nil) or dst.IsEmpty or (src = nil) or src.IsEmpty then
    Exit;
  dst.Draw(x, y, src, blendmode);
  Result := Rect(
    Max(0, x),
    Max(0, y),
    Min(dst.Width, x + src.Width),
    Min(dst.Height, y + src.Height)
  );
end;

{ Short-name convenience aliases }

procedure DrawPixel(bm: TBitmap32; x, y: Integer; col: TColor32; blendmode: Integer);
begin
  BM32_DrawPixel(bm, x, y, col, blendmode);
end;

function DrawLine(bm: TBitmap32; x1, y1, x2, y2: Integer; arrow: Integer): TRect;
begin
  Result := BM32_DrawLine(bm, x1, y1, x2, y2, arrow);
end;

function DrawRect(bm: TBitmap32; x1, y1, x2, y2: Integer; fill: Boolean): TRect;
begin
  Result := BM32_DrawRect(bm, x1, y1, x2, y2, fill);
end;

function DrawRoundRect(bm: TBitmap32; x1, y1, x2, y2: Integer; fill: Boolean): TRect;
begin
  Result := BM32_DrawRoundRect(bm, x1, y1, x2, y2, fill);
end;

function DrawEllipse(bm: TBitmap32; x1, y1, x2, y2: Integer; fill: Boolean): TRect;
begin
  Result := BM32_DrawEllipse(bm, x1, y1, x2, y2, fill);
end;

function DrawPolygon(bm: TBitmap32; const pts: array of TPoint; count: Integer;
  open, fill: Boolean): TRect;
begin
  Result := BM32_DrawPolygon(bm, pts, count, open, fill);
end;

function FloodFill(bm: TBitmap32; x, y, tolerance: Integer; colorOnly: Boolean): TRect;
begin
  Result := BM32_FloodFill(bm, x, y, tolerance, colorOnly);
end;

procedure ChangeColor(bm: TBitmap32; x, y, tolerance: Integer; newCol: TColor32;
  checkAlpha, changeAlpha: Boolean);
begin
  BM32_ChangeColorAt(bm, x, y, tolerance, newCol, checkAlpha, changeAlpha);
end;

function DrawSpray(bm: TBitmap32; x, y, radius, density: Integer; col: TColor32;
  blendmode: Integer): TRect;
begin
  Result := BM32_DrawSpray(bm, x, y, radius, density, col, blendmode);
end;

function DrawBrush(bm, brush: TBitmap32; x, y: Integer; col: TColor32;
  blendmode: Integer): TRect;
begin
  Result := BM32_DrawBrush(bm, brush, x, y, col, blendmode);
end;

function DrawText(bm: TBitmap32; x, y: Integer; const text: string; font: TFont): TRect;
begin
  Result := BM32_DrawText(bm, x, y, text, font);
end;

function GradientFill(bm: TBitmap32; const r: TRect; col1, col2: TColor32;
  kind: Integer; blendmode: Integer): TRect;
begin
  Result := BM32_GradientFill(bm, r, col1, col2, kind, blendmode);
end;

function DrawBitmap(dst, src: TBitmap32; x, y: Integer; blendmode: Integer): TRect;
begin
  Result := BM32_DrawBitmap(dst, src, x, y, blendmode);
end;

initialization
  DrawColor1 := c32Black;
  DrawColor2 := c32White;
  DrawWidth := 1;
  DrawBlendMode := bmBlend;
  DrawAntiAlias := False;

finalization
  FreeAndNil(ScratchBmp);

end.
