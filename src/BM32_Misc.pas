unit BM32_Misc;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Types, Math, Graphics, Clipbrd, LCLType, LCLIntf,
  BM32_Color, BM32_Bitmap, BM32_PNG;

// Authentic GM 8.1 BM32_Misc functions (0x005B41B0 .. 0x005B4788)
function BM32_CreateColorPicker1(w, h: Integer): TBitmap32;
function BM32_CreateColorPicker2(w, h: Integer): TBitmap32;
function BM32_CreateCheckerboard(w, h, blocksize: Integer; col1, col2: TColor32): TBitmap32;
function MergeColor(col1, col2: TColor; val: Double): TColor;
function BM32_CreateGradient(w, h: Integer; col1, col2: TColor; kind: Integer): TBitmap32;

// Clipboard & file loading helpers for TBitmap32
function BM32_ClipboardHasImage: Boolean;
function BM32_CopyToClipboard(bm: TBitmap32): Boolean;
function BM32_PasteFromClipboard: TBitmap32;
function BM32_LoadFromFile(const fname: string): TBitmap32;

implementation

var
  CF_PNG: TClipboardFormat = 0;

function ClampByte(v: Integer): Byte; inline;
begin
  if v < 0 then Result := 0
  else if v > 255 then Result := 255
  else Result := Byte(v);
end;

function GetPNGClipboardFormat: TClipboardFormat;
begin
  if CF_PNG = 0 then
    CF_PNG := RegisterClipboardFormat('PNG');
  Result := CF_PNG;
end;

function BM32_CreateColorPicker1(w, h: Integer): TBitmap32;
var
  x, y: Integer;
  hue, sat, val: Byte;
begin
  Result := TBitmap32.Create(w, h);
  if (w <= 0) or (h <= 0) then
    Exit;

  for y := 0 to h - 1 do
  begin
    hue := ClampByte(Round((256.0 * y) / h));
    for x := 0 to w - 1 do
    begin
      sat := 255;
      val := 255;
      if x >= (w / 2.0) then
        sat := ClampByte(Round(511.0 - (512.0 * x) / w))
      else
        val := ClampByte(Round((512.0 * x) / w));
      Result.Data[y * w + x] := HSVToColor32(hue, sat, val, 255);
    end;
  end;
end;

function BM32_CreateColorPicker2(w, h: Integer): TBitmap32;
var
  colW, rowH: Double;

  procedure DrawBox(row, col: Integer; r, g, b: Byte);
  begin
    Result.FillRect(
      Round(col * colW),
      Round(row * rowH),
      Round(colW) + 1,
      Round(rowH) + 1,
      MakeColor32(r, g, b, 255),
      bmReplace
    );
  end;

  procedure DrawRow(row: Integer; highVal, lowVal: Byte);
  begin
    DrawBox(row, 0, highVal, lowVal, lowVal);
    DrawBox(row, 1, highVal, highVal, lowVal);
    DrawBox(row, 2, lowVal, highVal, lowVal);
    DrawBox(row, 3, lowVal, highVal, highVal);
    DrawBox(row, 4, lowVal, lowVal, highVal);
    DrawBox(row, 5, highVal, lowVal, highVal);
  end;

var
  i: Integer;
begin
  Result := TBitmap32.Create(w, h);
  if (w <= 0) or (h <= 0) then
    Exit;

  colW := w / 6.0;
  rowH := h / 9.0;

  DrawRow(0, 255, 0);
  DrawRow(1, 64,  0);
  DrawRow(2, 128, 0);
  DrawRow(3, 192, 0);
  DrawRow(4, 255, 64);
  DrawRow(5, 255, 128);
  DrawRow(6, 255, 192);

  DrawBox(7, 0, 0,   0,   0);
  DrawBox(7, 1, 32,  32,  32);
  DrawBox(7, 2, 64,  64,  64);
  DrawBox(7, 3, 128, 128, 128);
  DrawBox(7, 4, 192, 192, 192);
  DrawBox(7, 5, 255, 255, 255);

  for i := 0 to 255 do
  begin
    Result.FillRect(
      (i * w) div 255,
      Round(8.0 * rowH),
      (w div 255) + 1,
      Round(rowH) + 1,
      MakeColor32(Byte(i), Byte(i), Byte(i), 255),
      bmReplace
    );
  end;
end;

function BM32_CreateCheckerboard(w, h, blocksize: Integer; col1, col2: TColor32): TBitmap32;
var
  bx, by: Integer;
begin
  Result := TBitmap32.Create(w, h);
  if (w <= 0) or (h <= 0) then
    Exit;
  if blocksize < 1 then
    blocksize := 1;

  for bx := 0 to (w div blocksize) do
  begin
    for by := 0 to (h div blocksize) do
    begin
      if ((bx + by) and 1) <> 0 then
        Result.FillRect(bx * blocksize, by * blocksize, blocksize, blocksize, col1, bmReplace)
      else
        Result.FillRect(bx * blocksize, by * blocksize, blocksize, blocksize, col2, bmReplace);
    end;
  end;
end;

function MergeColor(col1, col2: TColor; val: Double): TColor;
var
  c1, c2: LongInt;
  r1, g1, b1, r2, g2, b2: Integer;
  rr, gg, bb: Integer;
  inv: Double;
begin
  c1 := ColorToRGB(col1);
  c2 := ColorToRGB(col2);
  r1 := c1 and $FF;
  g1 := (c1 shr 8) and $FF;
  b1 := (c1 shr 16) and $FF;
  r2 := c2 and $FF;
  g2 := (c2 shr 8) and $FF;
  b2 := (c2 shr 16) and $FF;

  inv := 1.0 - val;
  rr := ClampByte(Round(inv * r1 + val * r2));
  gg := ClampByte(Round(inv * g1 + val * g2));
  bb := ClampByte(Round(inv * b1 + val * b2));
  Result := TColor(rr + (gg shl 8) + (bb shl 16));
end;

function BM32_CreateGradient(w, h: Integer; col1, col2: TColor; kind: Integer): TBitmap32;
var
  bmp: TBitmap;
  i, m: Integer;
  c: TColor;
  bw, bh: Integer;
begin
  bw := Max(1, w);
  bh := Max(1, h);

  bmp := TBitmap.Create;
  try
    bmp.PixelFormat := pf32bit;
    bmp.SetSize(bw, bh);
    bmp.Canvas.Pen.Width := 1;
    bmp.Canvas.Pen.Style := psSolid;
    bmp.Canvas.Brush.Style := bsSolid;
    bmp.Canvas.Brush.Color := col2;
    bmp.Canvas.FillRect(Rect(0, 0, bw, bh));

    case kind of
      0: // Horizontal left-to-right
        for i := 0 to bw - 1 do
        begin
          bmp.Canvas.Pen.Color := MergeColor(col1, col2, i / bw);
          bmp.Canvas.MoveTo(i, 0);
          bmp.Canvas.LineTo(i, bh);
        end;

      1: // Vertical top-to-bottom
        for i := 0 to bh - 1 do
        begin
          bmp.Canvas.Pen.Color := MergeColor(col1, col2, i / bh);
          bmp.Canvas.MoveTo(0, i);
          bmp.Canvas.LineTo(bw, i);
        end;

      2: // Centered rectangle
        begin
          m := Min(bw, bh) div 2;
          if m > 0 then
            for i := 0 to m do
            begin
              c := MergeColor(col1, col2, i / m);
              bmp.Canvas.Brush.Color := c;
              bmp.Canvas.Pen.Color := c;
              bmp.Canvas.Rectangle(i, i, bw - i, bh - i);
            end;
        end;

      3: // Centered ellipse
        begin
          m := Min(bw, bh) div 2;
          if m > 0 then
            for i := 0 to m do
            begin
              c := MergeColor(col1, col2, i / m);
              bmp.Canvas.Brush.Color := c;
              bmp.Canvas.Pen.Color := c;
              bmp.Canvas.Ellipse(i, i, bw - i, bh - i);
            end;
        end;

      4: // Double horizontal (mirrored)
        begin
          m := bw div 2;
          if m > 0 then
            for i := 0 to m do
            begin
              bmp.Canvas.Pen.Color := MergeColor(col1, col2, i / m);
              bmp.Canvas.MoveTo(i, 0);
              bmp.Canvas.LineTo(i, bh);
              bmp.Canvas.MoveTo(bw - i, 0);
              bmp.Canvas.LineTo(bw - i, bh);
            end;
        end;

      5: // Double vertical (mirrored)
        begin
          m := bh div 2;
          if m > 0 then
            for i := 0 to m do
            begin
              bmp.Canvas.Pen.Color := MergeColor(col1, col2, i / m);
              bmp.Canvas.MoveTo(0, i);
              bmp.Canvas.LineTo(bw, i);
              bmp.Canvas.MoveTo(0, bh - i);
              bmp.Canvas.LineTo(bw, bh - i);
            end;
        end;

      6: // Diagonal \
        for i := 0 to bh do
        begin
          bmp.Canvas.Pen.Color := MergeColor(col1, col2, i / bh);
          bmp.Canvas.MoveTo(0, i);
          bmp.Canvas.LineTo(bw, i + bh);
          bmp.Canvas.MoveTo(0, -i);
          bmp.Canvas.LineTo(bw, bh - i);
        end;

      7: // Diagonal /
        for i := 0 to bh do
        begin
          bmp.Canvas.Pen.Color := MergeColor(col1, col2, i / bh);
          bmp.Canvas.MoveTo(0, i + bh);
          bmp.Canvas.LineTo(bw, i);
          bmp.Canvas.MoveTo(0, bh - i);
          bmp.Canvas.LineTo(bw, -i);
        end;

      8: // Radial top-left
        begin
          m := Min(bw, bh);
          for i := m downto 1 do
          begin
            c := MergeColor(col2, col1, i / m);
            bmp.Canvas.Brush.Color := c;
            bmp.Canvas.Pen.Color := c;
            bmp.Canvas.Ellipse(-i, -i, i, i);
          end;
        end;

      9: // Radial top-right
        begin
          m := Min(bw, bh);
          for i := m downto 1 do
          begin
            c := MergeColor(col2, col1, i / m);
            bmp.Canvas.Brush.Color := c;
            bmp.Canvas.Pen.Color := c;
            bmp.Canvas.Ellipse(bw - i, -i, bw + i, i);
          end;
        end;

      10: // Radial bottom-left
        begin
          m := Min(bw, bh);
          for i := m downto 1 do
          begin
            c := MergeColor(col2, col1, i / m);
            bmp.Canvas.Brush.Color := c;
            bmp.Canvas.Pen.Color := c;
            bmp.Canvas.Ellipse(-i, bh - i, i, bh + i);
          end;
        end;

      11: // Radial bottom-right
        begin
          m := Min(bw, bh);
          for i := m downto 1 do
          begin
            c := MergeColor(col2, col1, i / m);
            bmp.Canvas.Brush.Color := c;
            bmp.Canvas.Pen.Color := c;
            bmp.Canvas.Ellipse(bw - i, bh - i, bw + i, bh + i);
          end;
        end;
    end;

    Result := TBitmap32.Create(bmp);
  finally
    bmp.Free;
  end;
end;

function BM32_ClipboardHasImage: Boolean;
begin
  Result := Clipboard.HasFormat(GetPNGClipboardFormat) or Clipboard.HasPictureFormat;
end;

function BM32_CopyToClipboard(bm: TBitmap32): Boolean;
var
  bmp: TBitmap;
  ms: TMemoryStream;
begin
  Result := False;
  if (bm = nil) or bm.IsEmpty then
    Exit;

  Clipboard.Open;
  try
    Clipboard.Clear;
    bmp := bm.CreateBitmap;
    try
      Clipboard.Assign(bmp);
    finally
      bmp.Free;
    end;

    // Also attach PNG stream to preserve 32-bit RGBA alpha channel on paste
    ms := TMemoryStream.Create;
    try
      if SaveBitmap32ToPNGStream(bm, ms) then
      begin
        ms.Position := 0;
        Clipboard.AddFormat(GetPNGClipboardFormat, ms);
      end;
    finally
      ms.Free;
    end;
    Result := True;
  finally
    Clipboard.Close;
  end;
end;

function BM32_PasteFromClipboard: TBitmap32;
var
  ms: TMemoryStream;
  pic: TPicture;
  bmp: TBitmap;
begin
  Result := nil;
  if not BM32_ClipboardHasImage then
    Exit;

  // Prefer PNG format to preserve full 32-bit alpha channel
  if Clipboard.HasFormat(GetPNGClipboardFormat) then
  begin
    ms := TMemoryStream.Create;
    try
      if Clipboard.GetFormat(GetPNGClipboardFormat, ms) and (ms.Size > 0) then
      begin
        ms.Position := 0;
        Result := TBitmap32.Create;
        if LoadBitmap32FromPNGStream(Result, ms) and (not Result.IsEmpty) then
          Exit;
        FreeAndNil(Result);
      end;
    finally
      ms.Free;
    end;
  end;

  // Fallback to standard bitmap / picture clipboard format
  if Clipboard.HasPictureFormat then
  begin
    pic := TPicture.Create;
    try
      try
        pic.Assign(Clipboard);
        if (pic.Width > 0) and (pic.Height > 0) then
        begin
          if pic.Graphic is TBitmap then
            Result := TBitmap32.Create(TBitmap(pic.Graphic))
          else
            Result := TBitmap32.Create(pic.Graphic);
          Exit;
        end;
      except
        FreeAndNil(Result);
      end;
    finally
      pic.Free;
    end;

    bmp := TBitmap.Create;
    try
      try
        bmp.Assign(Clipboard);
        if (bmp.Width > 0) and (bmp.Height > 0) then
          Result := TBitmap32.Create(bmp);
      except
        FreeAndNil(Result);
      end;
    finally
      bmp.Free;
    end;
  end;
end;

function BM32_LoadFromFile(const fname: string): TBitmap32;
begin
  Result := TBitmap32.Create;
  if not Result.LoadFromImageFile(fname) then
    FreeAndNil(Result);
end;

end.
