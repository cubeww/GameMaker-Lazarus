unit BM32_PNG;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, BM32_Color, BM32_Bitmap;

function SaveBitmap32ToPNGStream(bm: TBitmap32; str: TStream): Boolean;
function SaveBitmap32ToPNG(bm: TBitmap32; const fname: string): Boolean;
function LoadBitmap32FromPNGStream(bm: TBitmap32; str: TStream): Boolean;
function LoadBitmap32FromPNG(bm: TBitmap32; const fname: string): Boolean;

implementation

uses
  FPImage, FPReadPNG, FPWritePNG;

function SaveBitmap32ToPNGStream(bm: TBitmap32; str: TStream): Boolean;
var
  fpImg: TFPMemoryImage;
  writer: TFPWriterPNG;
  x, y, idx: Integer;
  c: TFPColor;
  px: TColor32;
begin
  Result := False;
  if (bm = nil) or (str = nil) or (bm.Width <= 0) or (bm.Height <= 0) or (bm.Data = nil) then
    Exit;

  fpImg := TFPMemoryImage.Create(bm.Width, bm.Height);
  writer := TFPWriterPNG.Create;
  try
    try
      writer.UseAlpha := True;
      writer.Indexed := False;
      writer.GrayScale := False;
      writer.WordSized := False;

      for y := 0 to bm.Height - 1 do
      begin
        for x := 0 to bm.Width - 1 do
        begin
          idx := y * bm.Width + x;
          px := bm.Data[idx];
          c.red := Word(px.r) * $0101;
          c.green := Word(px.g) * $0101;
          c.blue := Word(px.b) * $0101;
          c.alpha := Word(px.a) * $0101;
          fpImg.Colors[x, y] := c;
        end;
      end;

      fpImg.SaveToStream(str, writer);
      Result := True;
    except
      Result := False;
    end;
  finally
    writer.Free;
    fpImg.Free;
  end;
end;

function SaveBitmap32ToPNG(bm: TBitmap32; const fname: string): Boolean;
var
  fs: TFileStream;
begin
  Result := False;
  if (bm = nil) or (fname = '') then
    Exit;
  try
    fs := TFileStream.Create(fname, fmCreate);
    try
      Result := SaveBitmap32ToPNGStream(bm, fs);
    finally
      fs.Free;
    end;
  except
    Result := False;
  end;
end;

function LoadBitmap32FromPNGStream(bm: TBitmap32; str: TStream): Boolean;
var
  fpImg: TFPMemoryImage;
  reader: TFPReaderPNG;
  x, y, idx: Integer;
  c: TFPColor;
begin
  Result := False;
  if (bm = nil) or (str = nil) then
    Exit;

  fpImg := TFPMemoryImage.Create(0, 0);
  reader := TFPReaderPNG.Create;
  try
    try
      fpImg.LoadFromStream(str, reader);
      if (fpImg.Width > 0) and (fpImg.Height > 0) then
      begin
        bm.Resize(fpImg.Width, fpImg.Height);
        for y := 0 to fpImg.Height - 1 do
        begin
          for x := 0 to fpImg.Width - 1 do
          begin
            c := fpImg.Colors[x, y];
            idx := y * bm.Width + x;
            bm.Data[idx].r := Byte(c.red shr 8);
            bm.Data[idx].g := Byte(c.green shr 8);
            bm.Data[idx].b := Byte(c.blue shr 8);
            bm.Data[idx].a := Byte(c.alpha shr 8);
          end;
        end;
        Result := True;
      end;
    except
      Result := False;
    end;
  finally
    reader.Free;
    fpImg.Free;
  end;
end;

function LoadBitmap32FromPNG(bm: TBitmap32; const fname: string): Boolean;
var
  fs: TFileStream;
begin
  Result := False;
  if (bm = nil) or (not FileExists(fname)) then
    Exit;
  try
    fs := TFileStream.Create(fname, fmOpenRead or fmShareDenyNone);
    try
      Result := LoadBitmap32FromPNGStream(bm, fs);
    finally
      fs.Free;
    end;
  except
    Result := False;
  end;
end;

end.
