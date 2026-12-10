unit Sprite_Class;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Graphics, Dialogs, Types,
  Support_Stream, Support_Color, Support_Bitmap24, Graphics_Bitmap32, GifReader;

type
  CSprite = class(TObject)
  private
    FTransparent: Boolean;
    procedure ComputeTransparentColor;
    function LoadGifFromFile(fname: string): Boolean;
  public
    bbmode: Integer;
    bbox: TRect;
    number: Integer;
    width: Integer;
    height: Integer;
    xorigin: Integer;
    yorigin: Integer;
    precise: Boolean;
    images: array of TMemoryStream;
    drawbmp: TBitmap;
    smooth: Boolean;
    preload: Boolean;
    transcol: TColor;
    procedure SetTransparent(val: Boolean);
    property transparent: Boolean read FTransparent write SetTransparent;
    constructor Create;
    destructor Destroy; override;
    procedure Clear;
    procedure ClearImages;
    procedure AddBitmap(bmp: TBitmap);
    procedure Assign(sp: CSprite);
    function GetBitmapDI(ind: Integer): TBitmap;
    function GetBitmapDD(ind: Integer): TBitmap;
    procedure Draw(canv: TCanvas; x, y: Integer);
    function LoadFromStream(str: CStream): Boolean;
    function SaveToStream(str: CStream; exe: Boolean): Boolean;
    function LoadFromFile(fname: string): Boolean;
    function GetIcon: TBitmap;
    procedure ComputeBoundingBox;
  end;

implementation

procedure CSprite.SetTransparent(val: Boolean);
begin
  FTransparent := val;
  ComputeBoundingBox;
end;

procedure CSprite.ComputeTransparentColor;
var
  bmp: TBitmap;
begin
  if number <> 0 then
  begin
    bmp := GetBitmapDI(0);
    transcol := Color_DD(bmp.Canvas.Pixels[0, height - 1]);
    bmp.Free;
  end
  else
    transcol := 0;
end;

function CSprite.LoadGifFromFile(fname: string): Boolean;
var
  gif: TFPReaderGif;
  fs: TFileStream;
  img, nextImg: TGifImage;
  len: Integer;
begin
  Result := False;
  gif := TFPReaderGif.Create;
  try
    try
      fs := TFileStream.Create(fname, fmOpenRead or fmShareDenyNone);
      try
        Result := gif.InternalCheck(fs);
        if not Result then
          Exit;
        ClearImages;
        gif.InternalRead(fs, img);
        SetLength(images, 1);
        images[0] := TMemoryStream.Create;
        SaveGifToBitmapRK(img, images[0]);
        width := img.Width;
        height := img.Height;
        nextImg := nil;
        gif.ReadNext(fs, img, nextImg);
        while nextImg <> nil do
        begin
          len := Length(images);
          SetLength(images, len + 1);
          images[len] := TMemoryStream.Create;
          SaveGifToBitmapRK(img, images[len]);
          nextImg.Free;
          nextImg := nil;
          gif.ReadNext(fs, img, nextImg);
        end;
        img.Free;
        Result := True;
        number := Length(images);
      finally
        fs.Free;
      end;
    except
      Result := False;
      number := 0;
    end;
    ComputeBoundingBox;
  finally
    gif.Free;
  end;
end;

constructor CSprite.Create;
begin
  images := nil;
  drawbmp := nil;
  number := 0;
  Clear;
end;

procedure CSprite.Clear;
begin
  ClearImages;
  FTransparent := True;
  smooth := False;
  preload := True;
  transcol := clWhite;
  bbmode := 0;
  bbox := Rect(0, 0, 0, 0);
  precise := True;
  xorigin := 0;
  yorigin := 0;
end;

procedure CSprite.ClearImages;
var
  i: Integer;
begin
  for i := 0 to number - 1 do
    images[i].Free;
  images := nil;
  if drawbmp <> nil then
    drawbmp.Free;
  drawbmp := nil;
  number := 0;
  if bbmode <> 2 then
    bbox := Rect(0, 0, 0, 0);
  width := 32;
  height := 32;
end;

procedure CSprite.AddBitmap(bmp: TBitmap);
begin
  if bmp.PixelFormat <> pf24bit then
  begin
    ShowMessage('Internal Error:Adding bitmap that is not 24 bits');
    Exit;
  end;
  if number = 0 then
  begin
    width := bmp.Width;
    height := bmp.Height;
  end;
  Inc(number);
  if Length(images) < number then
    SetLength(images, number);
  images[number - 1] := TMemoryStream.Create;
  bmp.SaveToStream(images[number - 1]);
  ComputeTransparentColor;
  ComputeBoundingBox;
end;

procedure CSprite.Assign(sp: CSprite);
var
  i: Integer;
  bmp: TBitmap;
begin
  Clear;
  if sp = nil then
    Exit;
  number := sp.number;
  bbox := sp.bbox;
  width := sp.width;
  height := sp.height;
  FTransparent := sp.FTransparent;
  smooth := sp.smooth;
  preload := sp.preload;
  transcol := sp.transcol;
  bbmode := sp.bbmode;
  precise := sp.precise;
  xorigin := sp.xorigin;
  yorigin := sp.yorigin;
  SetLength(images, number);
  for i := 0 to number - 1 do
  begin
    bmp := sp.GetBitmapDI(i);
    images[i] := TMemoryStream.Create;
    bmp.SaveToStream(images[i]);
    bmp.Free;
  end;
end;

function CSprite.GetBitmapDI(ind: Integer): TBitmap;
begin
  Result := nil;
  if (ind >= 0) and (ind < number) then
  begin
    Result := TBitmap.Create;
    Result.PixelFormat := pf24bit;
    images[ind].Position := 0;
    Result.LoadFromStream(images[ind]);
  end;
end;

function CSprite.GetBitmapDD(ind: Integer): TBitmap;
var
  bmp: TBitmap;
begin
  Result := nil;
  if (ind >= 0) and (ind < number) then
  begin
    Result := TBitmap.Create;
    Result.Width := width;
    Result.Height := height;
    Result.Canvas.Brush.Color := transcol;
    Result.Canvas.FillRect(Result.Canvas.ClipRect);
    bmp := GetBitmapDI(ind);
    bmp.Transparent := FTransparent;
    Result.Canvas.Draw(0, 0, bmp);
    bmp.Free;
    if FTransparent then
    begin
      Result.TransparentColor := Bitmap24_TransparentColor(Result) and $FFFFFF;
      Result.Mask(Result.TransparentColor);
    end;
    Result.Masked := FTransparent;
  end;
end;

procedure CSprite.Draw(canv: TCanvas; x, y: Integer);
begin
  if number <> 0 then
  begin
    if drawbmp = nil then
      drawbmp := GetBitmapDD(0);
    canv.Draw(x - xorigin, y - yorigin, drawbmp);
  end;
end;

function CSprite.LoadFromStream(str: CStream): Boolean;
var
  ver, i: Integer;
  bmp: TBitmap;
begin
  Result := False;
  Clear;
  ver := str.ReadInteger;
  if (ver < 400) or (ver > 542) then
    Exit;
  width := str.ReadInteger;
  height := str.ReadInteger;
  bbox.Left := str.ReadInteger;
  bbox.Right := str.ReadInteger;
  bbox.Bottom := str.ReadInteger;
  bbox.Top := str.ReadInteger;
  FTransparent := str.ReadBoolean;
  if ver >= 542 then
  begin
    smooth := str.ReadBoolean;
    preload := str.ReadBoolean;
  end;
  bbmode := str.ReadInteger;
  precise := str.ReadBoolean;
  if ver = 400 then
    str.ReadBoolean;
  if ver <= 540 then
    str.ReadBoolean;
  xorigin := str.ReadInteger;
  yorigin := str.ReadInteger;
  number := str.ReadInteger;
  SetLength(images, number);
  for i := 0 to number - 1 do
  begin
    bmp := Bitmap24_LoadFromStream(str);
    images[i] := TMemoryStream.Create;
    bmp.SaveToStream(images[i]);
    bmp.Free;
  end;
  ComputeTransparentColor;
  Result := True;
end;

function CSprite.SaveToStream(str: CStream; exe: Boolean): Boolean;
var
  i: Integer;
  bmp: TBitmap;
  bmp32: CBitmap32;
begin
  str.WriteInteger(542);
  str.WriteInteger(width);
  str.WriteInteger(height);
  str.WriteInteger(bbox.Left);
  str.WriteInteger(bbox.Right);
  str.WriteInteger(bbox.Bottom);
  str.WriteInteger(bbox.Top);
  str.WriteBoolean(FTransparent);
  str.WriteBoolean(smooth);
  str.WriteBoolean(preload);
  str.WriteInteger(bbmode);
  str.WriteBoolean(precise);
  str.WriteInteger(xorigin);
  str.WriteInteger(yorigin);
  str.WriteInteger(number);
  for i := 0 to number - 1 do
  begin
    bmp := GetBitmapDI(i);
    if exe then
    begin
      bmp32 := CBitmap32.CreateFromBitmap(bmp, FTransparent, smooth);
      bmp32.SaveToStream(str);
      bmp32.Free;
    end
    else
    begin
      Bitmap24_SaveToStream(bmp, str);
    end;
    bmp.Free;
  end;
  Result := True;
end;

function CSprite.LoadFromFile(fname: string): Boolean;
var
  pict: TPicture;
  bmp: TBitmap;
begin
  Result := False;
  if not FileExists(fname) then
    Exit;
  if CompareText(ExtractFileExt(fname), '.gif') = 0 then
  begin
    Result := LoadGifFromFile(fname);
    Exit;
  end;
  pict := TPicture.Create;
  try
    pict.LoadFromFile(fname);
  except
    pict.Free;
    Result := False;
    Exit;
  end;
  ClearImages;
  width := pict.Width;
  height := pict.Height;
  number := 1;
  bmp := Bitmap24_Convert(pict.Graphic, True);
  pict.Free;
  SetLength(images, 1);
  images[0] := TMemoryStream.Create;
  bmp.SaveToStream(images[0]);
  bmp.Free;
  ComputeTransparentColor;
  ComputeBoundingBox;
  Result := True;
end;

function CSprite.GetIcon: TBitmap;
var
  bmp: TBitmap;
  w, h: Integer;
begin
  Result := TBitmap.Create;
  Result.Width := 16;
  Result.Height := 16;
  Result.Canvas.Brush.Color := Color_DD(16448);
  Result.Canvas.FillRect(Result.Canvas.ClipRect);
  bmp := GetBitmapDD(0);
  if bmp <> nil then
  begin
    bmp.Transparent := FTransparent;
    if (bmp.Width > 0) and (bmp.Height > 0) then
    begin
      if bmp.Width <= bmp.Height then
      begin
        h := 16;
        w := Round(16 * bmp.Width / bmp.Height);
      end
      else
      begin
        w := 16;
        h := Round(16 * bmp.Height / bmp.Width);
      end;
      Result.Canvas.StretchDraw(Rect(8 - w div 2, 8 - h div 2, 8 + w div 2, 8 + h div 2), bmp);
    end;
    if FTransparent then
    begin
      Result.TransparentColor := Bitmap24_TransparentColor(Result) and $FFFFFF;
      Result.Mask(Result.TransparentColor);
    end;
    Result.Masked := FTransparent;
    bmp.Free;
  end;
end;

procedure CSprite.ComputeBoundingBox;
var
  i: Integer;
  bmp: TBitmap;
  r: TRect;
begin
  if bbmode = 2 then
    Exit;
  if FTransparent and (bbmode <> 1) then
  begin
    if number <> 0 then
    begin
      bbox := Rect(width - 1, height - 1, 0, 0);
      for i := 0 to number - 1 do
      begin
        bmp := GetBitmapDI(i);
        r := Bitmap24_BoundingBox(bmp);
        if r.Left < bbox.Left then
          bbox.Left := r.Left;
        if r.Right > bbox.Right then
          bbox.Right := r.Right;
        if r.Top < bbox.Top then
          bbox.Top := r.Top;
        if r.Bottom > bbox.Bottom then
          bbox.Bottom := r.Bottom;
        bmp.Free;
      end;
    end
    else
      bbox := Rect(0, 0, 0, 0);
  end
  else
    bbox := Rect(0, 0, width - 1, height - 1);
end;

destructor CSprite.Destroy;
begin
  Clear;
  inherited Destroy;
end;

end.
