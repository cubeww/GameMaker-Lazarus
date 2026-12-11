unit Sprite_Class;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Types, Math, Graphics,
  Support_Stream, BM32_Color, BM32_Bitmap, BM32_Effect, Sprite_Mask, GifReader;

type
  CSprite = class(TObject)
  private
    FAlphaTolerance: Integer;
    FBBMode: Integer;
    function GetWidth: Integer;
    function GetHeight: Integer;
    function GetSubImage(ind: Integer): TBitmap32;
    procedure SetAlphaTolerance(val: Integer);
    procedure SetBBMode(val: Integer);
    function LoadGifFromFile(fname: string): Boolean;
    function LoadOldFromStream(str: CStream; ver: Integer): Boolean;
    function LoadFromSpriteFile(fname: string): Boolean;
  public
    number: Integer;
    xorigin: Integer;
    yorigin: Integer;
    shape: Integer;
    sepmasks: Boolean;
    bbox: TRect;
    images: array of TBitmap32;

    property width: Integer read GetWidth;
    property height: Integer read GetHeight;
    property alphatolerance: Integer read FAlphaTolerance write SetAlphaTolerance;
    property bbmode: Integer read FBBMode write SetBBMode;
    property image[ind: Integer]: TBitmap32 read GetSubImage;

    constructor Create;
    destructor Destroy; override;

    procedure Clear;
    procedure ClearImages;
    procedure AddBitmap(bm: TBitmap32);
    procedure Assign(sp: CSprite);
    function GetImage(ind: Integer): TBitmap32;
    function GetBitmap(ind: Integer): TBitmap32;
    function GetMaskBitmap(ind: Integer): TBitmap32;
    procedure Draw(bm: TBitmap; x, y: Integer; xoff: Integer = 0;
      yoff: Integer = 0; scale: Single = 1.0); overload;
    procedure Draw(canv: TCanvas; x, y: Integer); overload;
    function LoadFromStream(str: CStream): Boolean;
    function SaveToStream(str: CStream; exe: Boolean): Boolean;
    function LoadStripFromFile(fname: string; numb: Integer): Boolean;
    function LoadFromFile(fname: string): Boolean;
    function SaveToSpriteFile(fname: string): Boolean;
    function SaveToGMSPR(fname: string): Boolean;
    function GetIcon: TBitmap;
    procedure ComputeBoundingBox;
  end;

implementation

{ CSprite }

function CSprite.GetWidth: Integer;
begin
  if (number > 0) and (images[0] <> nil) then
    Result := images[0].Width
  else
    Result := 32;
end;

function CSprite.GetHeight: Integer;
begin
  if (number > 0) and (images[0] <> nil) then
    Result := images[0].Height
  else
    Result := 32;
end;

function CSprite.GetSubImage(ind: Integer): TBitmap32;
begin
  Result := nil;
  if (ind >= 0) and (ind < number) then
    Result := images[ind];
end;

procedure CSprite.SetAlphaTolerance(val: Integer);
begin
  FAlphaTolerance := val;
  ComputeBoundingBox;
end;

procedure CSprite.SetBBMode(val: Integer);
begin
  FBBMode := val;
  ComputeBoundingBox;
end;

procedure CSprite.ComputeBoundingBox;
var
  i: Integer;
  r: TRect;
begin
  if number = 0 then
  begin
    bbox := Rect(0, 0, 0, 0);
    Exit;
  end;
  if FBBMode = 2 then
    Exit;
  if FBBMode = 1 then
  begin
    bbox := Rect(0, 0, width - 1, height - 1);
    Exit;
  end;

  bbox := Rect(width - 1, height - 1, 0, 0);
  for i := 0 to number - 1 do
  begin
    if images[i] <> nil then
    begin
      r := images[i].BoundingBox(FAlphaTolerance);
      if r.Left < bbox.Left then bbox.Left := r.Left;
      if r.Right > bbox.Right then bbox.Right := r.Right;
      if r.Top < bbox.Top then bbox.Top := r.Top;
      if r.Bottom > bbox.Bottom then bbox.Bottom := r.Bottom;
    end;
  end;
end;

function GifImageToBitmap32(img: TGifImage): TBitmap32;
var
  x, y, w, h: Integer;
  c: TFColorA;
begin
  w := img.Width;
  h := img.Height;
  Result := TBitmap32.Create(w, h);
  for y := 0 to h - 1 do
    for x := 0 to w - 1 do
    begin
      c := img.Lines[y][x];
      Result.Data[y * w + x] := MakeColor32(c.Red, c.Green, c.Blue, c.Alpha);
    end;
end;

function CSprite.LoadGifFromFile(fname: string): Boolean;
var
  gif: TFPReaderGif;
  fs: TFileStream;
  baseImg, nextImg: TGifImage;
  len: Integer;
begin
  Result := False;
  gif := TFPReaderGif.Create;
  try
    try
      fs := TFileStream.Create(fname, fmOpenRead or fmShareDenyNone);
      try
        if not gif.InternalCheck(fs) then
          Exit;
        ClearImages;
        baseImg := nil;
        gif.InternalRead(fs, baseImg);
        if baseImg = nil then
          Exit;
        try
          SetLength(images, 1);
          images[0] := GifImageToBitmap32(baseImg);
          number := 1;
          nextImg := nil;
          gif.ReadNext(fs, baseImg, nextImg);
          while nextImg <> nil do
          begin
            len := number;
            SetLength(images, len + 1);
            images[len] := GifImageToBitmap32(nextImg);
            number := len + 1;
            FreeAndNil(nextImg);
            gif.ReadNext(fs, baseImg, nextImg);
          end;
          Result := True;
        finally
          FreeAndNil(baseImg);
        end;
      finally
        fs.Free;
      end;
    except
      ClearImages;
      Result := False;
    end;
    ComputeBoundingBox;
  finally
    gif.Free;
  end;
end;

constructor CSprite.Create;
begin
  inherited Create;
  images := nil;
  number := 0;
  Clear;
end;

destructor CSprite.Destroy;
begin
  Clear;
  inherited Destroy;
end;

procedure CSprite.Clear;
begin
  ClearImages;
  xorigin := 0;
  yorigin := 0;
  shape := 0;
  FAlphaTolerance := 0;
  sepmasks := False;
  FBBMode := 0;
  bbox := Rect(0, 0, 0, 0);
end;

procedure CSprite.ClearImages;
var
  i: Integer;
begin
  for i := 0 to number - 1 do
    FreeAndNil(images[i]);
  SetLength(images, 0);
  number := 0;
  if FBBMode <> 2 then
    bbox := Rect(0, 0, 0, 0);
end;

procedure CSprite.AddBitmap(bm: TBitmap32);
begin
  Inc(number);
  if Length(images) < number then
    SetLength(images, number);
  images[number - 1] := TBitmap32.Create(bm);
  ComputeBoundingBox;
end;

procedure CSprite.Assign(sp: CSprite);
var
  i: Integer;
begin
  Clear;
  if sp = nil then
    Exit;
  number := sp.number;
  xorigin := sp.xorigin;
  yorigin := sp.yorigin;
  shape := sp.shape;
  FAlphaTolerance := sp.FAlphaTolerance;
  sepmasks := sp.sepmasks;
  FBBMode := sp.FBBMode;
  bbox := sp.bbox;
  SetLength(images, number);
  for i := 0 to number - 1 do
    images[i] := TBitmap32.Create(sp.images[i]);
end;

function CSprite.GetImage(ind: Integer): TBitmap32;
begin
  Result := GetSubImage(ind);
end;

function CSprite.GetBitmap(ind: Integer): TBitmap32;
begin
  Result := nil;
  if (ind >= 0) and (ind < number) and (images[ind] <> nil) then
    Result := TBitmap32.Create(images[ind]);
end;

function CSprite.GetMaskBitmap(ind: Integer): TBitmap32;
var
  m: TMask;
  i: Integer;
begin
  Result := nil;
  if (ind < 0) or (ind >= number) then
    Exit;

  if sepmasks then
    m := TMask.Create(images[ind], FBBMode, bbox, shape, FAlphaTolerance)
  else
  begin
    m := TMask.Create(images[0], FBBMode, bbox, shape, FAlphaTolerance);
    for i := 1 to number - 1 do
      m.Merge(images[i], FBBMode, bbox, shape, FAlphaTolerance);
  end;
  try
    Result := m.GetBitmap;
  finally
    m.Free;
  end;
end;

procedure CSprite.Draw(bm: TBitmap; x, y: Integer; xoff: Integer;
  yoff: Integer; scale: Single);
var
  fx, fy, fw, fh: Double;
begin
  if (number = 0) or (bm = nil) or (images[0] = nil) then
    Exit;
  if bm.PixelFormat <> pf32bit then
    Exit;

  fx := x - xorigin * scale;
  fy := y - yorigin * scale;
  fw := images[0].Width * scale;
  fh := images[0].Height * scale;
  images[0].StretchPaint(bm, xoff + Floor(fx), yoff + Floor(fy),
    Floor(fw + 0.9999), Floor(fh + 0.9999), True);
end;

procedure CSprite.Draw(canv: TCanvas; x, y: Integer);
begin
  if (number = 0) or (canv = nil) or (images[0] = nil) then
    Exit;
  images[0].Draw(canv, x - xorigin, y - yorigin);
end;

function CSprite.LoadOldFromStream(str: CStream; ver: Integer): Boolean;
var
  i: Integer;
  transp, smooth: Boolean;
  mem: TMemoryStream;
  bmp: TBitmap;
begin
  Result := False;
  Clear;
  if (ver < 400) or (ver > 542) then
    Exit;

  str.ReadInteger; // old width
  str.ReadInteger; // old height
  bbox.Left := str.ReadInteger;
  bbox.Right := str.ReadInteger;
  bbox.Bottom := str.ReadInteger;
  bbox.Top := str.ReadInteger;
  transp := str.ReadBoolean;
  smooth := False;
  if ver >= 542 then
  begin
    smooth := str.ReadBoolean;
    str.ReadBoolean; // preload
  end;
  FBBMode := str.ReadInteger;
  if str.ReadBoolean then
    shape := 0
  else
    shape := 1;
  FAlphaTolerance := 0;
  sepmasks := True;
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
    images[i] := nil;
    str.ReadInteger; // old bitmap marker (-1)
    mem := str.ReadStreamC;
    try
      bmp := TBitmap.Create;
      try
        if mem.Size > 0 then
          bmp.LoadFromStream(mem);
        bmp.PixelFormat := pf32bit;
        images[i] := TBitmap32.Create(bmp);
      finally
        bmp.Free;
      end;
    finally
      mem.Free;
    end;
    if transp then
      BM32_RemoveBackground(images[i], 0);
    if smooth then
      BM32_SmoothEdges(images[i]);
  end;
  Result := True;
end;

function CSprite.LoadFromStream(str: CStream): Boolean;
var
  ver, i: Integer;
begin
  Result := False;
  if str = nil then
    Exit;
  Clear;
  ver := str.ReadInteger;
  if (ver <> 800) and (ver <> 810) then
  begin
    Result := LoadOldFromStream(str, ver);
    Exit;
  end;

  xorigin := str.ReadInteger;
  yorigin := str.ReadInteger;
  number := str.ReadInteger;
  SetLength(images, number);
  for i := 0 to number - 1 do
  begin
    images[i] := TBitmap32.Create;
    images[i].LoadFromStream(str);
  end;
  shape := str.ReadInteger;
  FAlphaTolerance := str.ReadInteger;
  sepmasks := str.ReadBoolean;
  FBBMode := str.ReadInteger;
  bbox.Left := str.ReadInteger;
  bbox.Right := str.ReadInteger;
  bbox.Bottom := str.ReadInteger;
  bbox.Top := str.ReadInteger;
  Result := True;
end;

function CSprite.SaveToStream(str: CStream; exe: Boolean): Boolean;
var
  i: Integer;
  tmp: TBitmap32;
  m: TMask;
begin
  Result := False;
  if str = nil then
    Exit;
  str.WriteInteger(800);
  str.WriteInteger(xorigin);
  str.WriteInteger(yorigin);
  str.WriteInteger(number);
  for i := 0 to number - 1 do
  begin
    if exe then
    begin
      tmp := TBitmap32.Create(images[i]);
      try
        BM32_FixTransparentColors(tmp);
        tmp.SaveToStream(str);
      finally
        tmp.Free;
      end;
    end
    else
      images[i].SaveToStream(str);
  end;

  if not exe then
  begin
    str.WriteInteger(shape);
    str.WriteInteger(FAlphaTolerance);
  end;
  str.WriteBoolean(sepmasks);
  if not exe then
  begin
    str.WriteInteger(FBBMode);
    str.WriteInteger(bbox.Left);
    str.WriteInteger(bbox.Right);
    str.WriteInteger(bbox.Bottom);
    str.WriteInteger(bbox.Top);
  end;

  if exe and (number > 0) then
  begin
    if sepmasks then
    begin
      for i := 0 to number - 1 do
      begin
        m := TMask.Create(images[i], FBBMode, bbox, shape, FAlphaTolerance);
        try
          m.WriteToStream(str);
        finally
          m.Free;
        end;
      end;
    end
    else
    begin
      m := TMask.Create(images[0], FBBMode, bbox, shape, FAlphaTolerance);
      try
        for i := 1 to number - 1 do
          m.Merge(images[i], FBBMode, bbox, shape, FAlphaTolerance);
        m.WriteToStream(str);
      finally
        m.Free;
      end;
    end;
  end;

  Result := True;
end;

function CSprite.LoadStripFromFile(fname: string; numb: Integer): Boolean;
var
  bm: TBitmap32;
  sw, sh, i: Integer;
begin
  Clear;
  bm := TBitmap32.Create;
  try
    Result := bm.LoadFromImageFile(fname);
    if Result then
    begin
      if numb <= 0 then
        numb := 1;
      number := numb;
      sw := bm.Width div number;
      sh := bm.Height;
      SetLength(images, number);
      for i := 0 to number - 1 do
      begin
        images[i] := TBitmap32.Create(sw, sh);
        images[i].DrawPart(0, 0, bm, i * sw, 0, sw, sh, bmReplace);
      end;
      ComputeBoundingBox;
    end;
  finally
    bm.Free;
  end;
end;

function CSprite.LoadFromSpriteFile(fname: string): Boolean;
var
  str, inner: CStream;
  mem: TMemoryStream;
begin
  Result := False;
  if not FileExists(fname) then
    Exit;
  str := CStream.Create;
  try
    try
      str.LoadFromFile(fname);
    except
      Exit;
    end;
    str.Position := 0;
    if str.ReadInteger = 1234321 then
    begin
      mem := str.ReadStreamC;
      try
        inner := CStream.Create;
        try
          inner.CopyFrom(mem, 0);
          inner.Position := 0;
          Result := LoadFromStream(inner);
        finally
          inner.Free;
        end;
      finally
        mem.Free;
      end;
    end;
  finally
    str.Free;
  end;
end;

function CSprite.LoadFromFile(fname: string): Boolean;
var
  ext, s: string;
  p, i, n: Integer;
begin
  ext := ExtractFileExt(fname);
  if CompareText(ext, '.gmspr') = 0 then
  begin
    Result := LoadFromSpriteFile(fname);
    Exit;
  end;
  if CompareText(ext, '.gif') = 0 then
  begin
    Result := LoadGifFromFile(fname);
    Exit;
  end;

  s := UpperCase(ChangeFileExt(ExtractFileName(fname), ''));
  p := Pos('_STRIP', s);
  if p > 0 then
  begin
    i := p + 6;
    n := 0;
    while (i <= Length(s)) and (s[i] >= '0') and (s[i] <= '9') do
    begin
      n := n * 10 + (Ord(s[i]) - Ord('0'));
      Inc(i);
    end;
    if n = 0 then
      n := 1;
    Result := LoadStripFromFile(fname, n);
  end
  else
    Result := LoadStripFromFile(fname, 1);
end;

function CSprite.SaveToSpriteFile(fname: string): Boolean;
var
  inner, outer: CStream;
begin
  Result := False;
  inner := CStream.Create;
  try
    if SaveToStream(inner, False) then
    begin
      outer := CStream.Create;
      try
        outer.WriteInteger(1234321);
        outer.WriteStreamC(inner);
        try
          outer.SaveToFile(fname);
          Result := True;
        except
          Result := False;
        end;
      finally
        outer.Free;
      end;
    end;
  finally
    inner.Free;
  end;
end;

function CSprite.SaveToGMSPR(fname: string): Boolean;
begin
  Result := SaveToSpriteFile(fname);
end;

function CSprite.GetIcon: TBitmap;
var
  nw, nh: Integer;
  tmp: TBitmap32;
begin
  Result := TBitmap.Create;
  Result.PixelFormat := pf32bit;
  Result.SetSize(16, 16);
  Result.Canvas.Brush.Style := bsSolid;
  Result.Canvas.Brush.Color := clWhite;
  Result.Canvas.FillRect(Rect(0, 0, 16, 16));

  if (number > 0) and (images[0] <> nil) and
     (images[0].Width > 0) and (images[0].Height > 0) then
  begin
    if images[0].Height >= images[0].Width then
    begin
      nh := 16;
      nw := Max(1, Round(16 * images[0].Width / images[0].Height));
    end
    else
    begin
      nw := 16;
      nh := Max(1, Round(16 * images[0].Height / images[0].Width));
    end;
    tmp := TBitmap32.Create(images[0]);
    try
      tmp.Stretch(nw, nh, 2);
      tmp.Paint(Result, 8 - nw div 2, 8 - nh div 2, True);
    finally
      tmp.Free;
    end;
    Result.Canvas.Pixels[0, 15] := clWhite;
  end;
end;

end.
