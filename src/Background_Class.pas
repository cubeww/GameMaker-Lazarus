unit Background_Class;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Types, Math, Graphics,
  Support_Stream, BM32_Color, BM32_Bitmap;

type
  CBackground = class(TObject)
  private
    function GetWidth: Integer;
    function GetHeight: Integer;
    function LoadFromStreamOld(str: CStream; ver: Integer): Boolean;
  public
    image: TBitmap32;
    tileset: Boolean;
    tilewidth: Integer;
    tileheight: Integer;
    tilehoff: Integer;
    tilevoff: Integer;
    tilehsep: Integer;
    tilevsep: Integer;
    property width: Integer read GetWidth;
    property height: Integer read GetHeight;
    constructor Create;
    destructor Destroy; override;
    procedure Clear;
    procedure Assign(bg: CBackground);
    procedure AssignBitmap(bm: TBitmap32);
    procedure Draw(bmp: TBitmap; x, y: Integer); overload;
    procedure Draw(canv: TCanvas; x, y: Integer); overload;
    procedure StretchDraw(bmp: TBitmap; x, y, w, h: Integer); overload;
    procedure StretchDraw(canv: TCanvas; x, y, w, h: Integer); overload;
    procedure DrawPart(bmp: TBitmap; x, y: Integer; r: TRect;
      zoom: Single = 1.0; xo: Double = 0.0; yo: Double = 0.0); overload;
    procedure DrawPart(canv: TCanvas; x, y: Integer; r: TRect); overload;
    procedure DrawTiled(bmp: TBitmap; x, y, w, h, xo, yo: Integer;
      htiled, vtiled: Boolean; xscale, yscale: Double; zoom: Single = 1.0); overload;
    procedure DrawTiled(canv: TCanvas; x, y: Integer;
      htiled, vtiled: Boolean; xscale, yscale: Double); overload;
    function LoadFromStream(str: CStream): Boolean;
    function SaveToStream(str: CStream; exe: Boolean): Boolean;
    function LoadFromFile(fname: string): Boolean;
    function LoadFromBackgroundFile(fname: string): Boolean;
    function SaveToBackgroundFile(fname: string): Boolean;
    function GetIcon: TBitmap;
  end;

implementation

uses
  BM32_Effect;

function ReadCompressedCStream(str: CStream): CStream;
var
  mem: TMemoryStream;
begin
  mem := str.ReadStreamC;
  try
    Result := CStream.Create;
    if mem.Size > 0 then
    begin
      mem.Position := 0;
      Result.CopyFrom(mem, mem.Size);
      Result.Position := 0;
    end;
  finally
    mem.Free;
  end;
end;

{ CBackground }

constructor CBackground.Create;
begin
  inherited Create;
  image := TBitmap32.Create;
  Clear;
end;

destructor CBackground.Destroy;
begin
  Clear;
  image.Free;
  image := nil;
  inherited Destroy;
end;

function CBackground.GetWidth: Integer;
begin
  Result := image.Width;
end;

function CBackground.GetHeight: Integer;
begin
  Result := image.Height;
end;

procedure CBackground.Clear;
begin
  image.Clear;
  tileset := False;
  tilewidth := 16;
  tileheight := 16;
  tilehoff := 0;
  tilevoff := 0;
  tilehsep := 0;
  tilevsep := 0;
end;

procedure CBackground.Assign(bg: CBackground);
begin
  Clear;
  if bg <> nil then
  begin
    image.Assign(bg.image);
    tileset := bg.tileset;
    tilewidth := bg.tilewidth;
    tileheight := bg.tileheight;
    tilehoff := bg.tilehoff;
    tilevoff := bg.tilevoff;
    tilehsep := bg.tilehsep;
    tilevsep := bg.tilevsep;
  end;
end;

procedure CBackground.AssignBitmap(bm: TBitmap32);
begin
  if bm <> nil then
    image.Assign(bm);
end;

procedure CBackground.Draw(bmp: TBitmap; x, y: Integer);
begin
  if (bmp <> nil) and (bmp.PixelFormat = pf32bit) then
    image.StretchPaint(bmp, x, y, image.Width, image.Height, True);
end;

procedure CBackground.Draw(canv: TCanvas; x, y: Integer);
begin
  if canv <> nil then
    image.Draw(canv, x, y);
end;

procedure CBackground.StretchDraw(bmp: TBitmap; x, y, w, h: Integer);
begin
  if bmp <> nil then
    image.StretchPaint(bmp, x, y, w, h, False);
end;

procedure CBackground.StretchDraw(canv: TCanvas; x, y, w, h: Integer);
begin
  if canv <> nil then
    image.StretchDraw(canv, x, y, w, h);
end;

procedure CBackground.DrawPart(bmp: TBitmap; x, y: Integer; r: TRect;
  zoom: Single; xo: Double; yo: Double);
var
  l, t, rr, b: Integer;
  dx, dy, dw, dh: Integer;
  fx, fy, fw, fh: Double;
begin
  if bmp = nil then
    Exit;
  l := r.Left;
  t := r.Top;
  rr := r.Right;
  b := r.Bottom;
  if l < 0 then
    l := 0;
  if t < 0 then
    t := 0;
  if rr > width then
    rr := width;
  if b > height then
    b := height;
  if (rr <= l) or (b <= t) then
    Exit;

  fx := Floor(x * zoom + xo);
  fy := Floor(y * zoom + yo);
  fw := Floor(x * zoom + xo + (rr - l) * zoom - fx);
  fh := Floor(y * zoom + yo + (b - t) * zoom - fy);

  dx := Floor(fx);
  dy := Floor(fy);
  dw := Round(fw);
  dh := Round(fh);
  if dw < 1 then
    dw := 1;
  if dh < 1 then
    dh := 1;

  image.StretchPaintPart(bmp, dx, dy, dw, dh, l, t, rr - l, b - t, True);
end;

procedure CBackground.DrawPart(canv: TCanvas; x, y: Integer; r: TRect);
var
  l, t, rr, b: Integer;
  part: TBitmap32;
begin
  if canv = nil then
    Exit;
  l := Max(0, r.Left);
  t := Max(0, r.Top);
  rr := Min(width, r.Right);
  b := Min(height, r.Bottom);
  if (rr <= l) or (b <= t) then
    Exit;

  part := TBitmap32.Create(rr - l, b - t);
  try
    part.DrawPart(0, 0, image, l, t, rr - l, b - t, bmReplace);
    part.Draw(canv, x, y);
  finally
    part.Free;
  end;
end;

procedure CBackground.DrawTiled(bmp: TBitmap; x, y, w, h, xo, yo: Integer;
  htiled, vtiled: Boolean; xscale, yscale: Double; zoom: Single);
var
  sw, sh, xx, yy, aw, ah: Integer;
begin
  if (bmp = nil) or (image.Width = 0) or (image.Height = 0) or
     (w = 0) or (h = 0) or (xscale <= 0.0) or (yscale <= 0.0) then
    Exit;

  sw := Floor(image.Width * xscale);
  sh := Floor(image.Height * yscale);
  if (sw = 0) or (sh = 0) then
    Exit;

  xx := x;
  yy := y;
  if htiled and (x < 0) and (zoom > 0.0) then
    xx := Floor((Floor(x / zoom) mod width) * zoom);
  if vtiled and (y < 0) and (zoom > 0.0) then
    yy := Floor((Floor(y / zoom) mod height) * zoom);

  aw := w + x;
  ah := h + y;
  if aw >= bmp.Width then
    aw := bmp.Width;
  if ah >= bmp.Height then
    ah := bmp.Height;

  if (aw > 0) and (ah > 0) then
    image.StretchPaintTile(bmp, xx, yy, image.Width * xscale, image.Height * yscale,
      xo, yo, image.Width, image.Height, True, htiled, vtiled, aw, ah);
end;

procedure CBackground.DrawTiled(canv: TCanvas; x, y: Integer;
  htiled, vtiled: Boolean; xscale, yscale: Double);
var
  w, h, xx, yy: Integer;
  r: TRect;
begin
  if (canv = nil) or (image.Width = 0) or (image.Height = 0) or
     (xscale <= 0.0) or (yscale <= 0.0) then
    Exit;
  w := Round(image.Width * xscale);
  h := Round(image.Height * yscale);
  if (w <= 0) or (h <= 0) then
    Exit;
  r := canv.ClipRect;
  xx := x;
  if htiled then
  begin
    xx := x mod w;
    if xx > 0 then
      xx := xx - w;
  end;
  while xx < r.Right do
  begin
    yy := y;
    if vtiled then
    begin
      yy := y mod h;
      if yy > 0 then
        yy := yy - h;
    end;
    while yy < r.Bottom do
    begin
      if (xscale = 1.0) and (yscale = 1.0) then
        image.Draw(canv, xx, yy)
      else
        image.StretchDraw(canv, xx, yy, w, h);
      if not vtiled then
        Break;
      yy := yy + h;
    end;
    if not htiled then
      Break;
    xx := xx + w;
  end;
end;

function CBackground.LoadFromStreamOld(str: CStream; ver: Integer): Boolean;
var
  trans, smooth: Boolean;
  mem: TMemoryStream;
  bmp: TBitmap;
begin
  Result := False;
  Clear;
  if (ver < 400) or (ver > 543) then
    Exit;

  str.ReadInteger; // old width
  str.ReadInteger; // old height
  trans := str.ReadBoolean;
  smooth := False;
  if ver >= 542 then
  begin
    smooth := str.ReadBoolean;
    str.ReadBoolean; // preload
  end;
  if ver = 400 then
    str.ReadBoolean;
  if ver < 541 then
    str.ReadBoolean;
  if ver >= 543 then
  begin
    tileset := str.ReadBoolean;
    tilewidth := str.ReadInteger;
    tileheight := str.ReadInteger;
    tilehoff := str.ReadInteger;
    tilevoff := str.ReadInteger;
    tilehsep := str.ReadInteger;
    tilevsep := str.ReadInteger;
  end;
  if str.ReadBoolean then
  begin
    str.ReadInteger; // legacy bitmap version
    mem := str.ReadStreamC;
    bmp := TBitmap.Create;
    try
      try
        bmp.LoadFromStream(mem);
        bmp.PixelFormat := pf32bit;
        image.Assign(bmp);
      except
        image.Clear;
      end;
    finally
      bmp.Free;
      mem.Free;
    end;
  end;
  if trans then
    BM32_RemoveBackground(image, 0);
  if smooth then
    BM32_SmoothEdges(image);
  Result := True;
end;

function CBackground.LoadFromStream(str: CStream): Boolean;
var
  ver: Integer;
begin
  Result := False;
  Clear;
  ver := str.ReadInteger;
  if ver <> 710 then
  begin
    Result := LoadFromStreamOld(str, ver);
    Exit;
  end;
  tileset := str.ReadBoolean;
  tilewidth := str.ReadInteger;
  tileheight := str.ReadInteger;
  tilehoff := str.ReadInteger;
  tilevoff := str.ReadInteger;
  tilehsep := str.ReadInteger;
  tilevsep := str.ReadInteger;
  image.LoadFromStream(str);
  Result := True;
end;

function CBackground.SaveToStream(str: CStream; exe: Boolean): Boolean;
var
  tmp: TBitmap32;
begin
  str.WriteInteger(710);
  if exe then
  begin
    tmp := TBitmap32.Create(image);
    try
      BM32_FixTransparentColors(tmp);
      tmp.SaveToStream(str);
    finally
      tmp.Free;
    end;
  end
  else
  begin
    str.WriteBoolean(tileset);
    str.WriteInteger(tilewidth);
    str.WriteInteger(tileheight);
    str.WriteInteger(tilehoff);
    str.WriteInteger(tilevoff);
    str.WriteInteger(tilehsep);
    str.WriteInteger(tilevsep);
    image.SaveToStream(str);
  end;
  Result := True;
end;

function CBackground.LoadFromFile(fname: string): Boolean;
begin
  if CompareText(ExtractFileExt(fname), '.gmbck') = 0 then
    Result := LoadFromBackgroundFile(fname)
  else
    Result := image.LoadFromImageFile(fname);
end;

function CBackground.LoadFromBackgroundFile(fname: string): Boolean;
var
  str, cstr: CStream;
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
    if str.ReadInteger = 1234321 then
    begin
      cstr := ReadCompressedCStream(str);
      try
        Result := LoadFromStream(cstr);
      finally
        cstr.Free;
      end;
    end;
  finally
    str.Free;
  end;
end;

function CBackground.SaveToBackgroundFile(fname: string): Boolean;
var
  cstr, outstr: CStream;
begin
  Result := False;
  cstr := CStream.Create;
  try
    if not SaveToStream(cstr, False) then
      Exit;
    outstr := CStream.Create;
    try
      outstr.WriteInteger(1234321);
      outstr.WriteStreamC(cstr);
      try
        outstr.SaveToFile(fname);
        Result := True;
      except
        Result := False;
      end;
    finally
      outstr.Free;
    end;
  finally
    cstr.Free;
  end;
end;

function CBackground.GetIcon: TBitmap;
var
  w, h: Integer;
  tmp: TBitmap32;
begin
  Result := TBitmap.Create;
  Result.PixelFormat := pf32bit;
  Result.SetSize(16, 16);
  Result.Canvas.Brush.Style := bsSolid;
  Result.Canvas.Brush.Color := clWhite;
  Result.Canvas.FillRect(Rect(0, 0, 16, 16));
  if (image.Width > 0) and (image.Height > 0) then
  begin
    if image.Height >= image.Width then
    begin
      h := 16;
      w := Max(1, Round(16.0 * image.Width / image.Height));
    end
    else
    begin
      w := 16;
      h := Max(1, Round(16.0 * image.Height / image.Width));
    end;
    tmp := TBitmap32.Create(image);
    try
      tmp.Stretch(w, h, 2);
      tmp.Paint(Result, 8 - w div 2, 8 - h div 2, True);
    finally
      tmp.Free;
    end;
    Result.Canvas.Pixels[0, 15] := clWhite;
  end;
end;

end.
