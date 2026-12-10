unit Background_Class;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Graphics, Types,
  Support_Stream, Support_Color, Support_Bitmap24, Graphics_Bitmap32;

type
  CBackground = class(TObject)
  private
    procedure ComputeTransparentColor;
  public
    width: Integer;
    height: Integer;
    image: TMemoryStream;
    drawbmp: TBitmap;
    transparent: Boolean;
    smooth: Boolean;
    preload: Boolean;
    transcol: TColor;
    tileset: Boolean;
    tilewidth: Integer;
    tileheight: Integer;
    tilehoff: Integer;
    tilevoff: Integer;
    tilehsep: Integer;
    tilevsep: Integer;
    constructor Create;
    destructor Destroy; override;
    procedure Clear;
    procedure ClearImages;
    procedure Assign(bg: CBackground);
    function GetBitmapDI: TBitmap;
    function GetBitmapDD: TBitmap;
    procedure AssignBitmap(bmp: TBitmap);
    procedure Draw(canv: TCanvas; x, y: Integer);
    procedure StretchDraw(canv: TCanvas; x, y, w, h: Integer);
    procedure DrawPart(canv: TCanvas; x, y: Integer; r: TRect);
    procedure DrawTiled(canv: TCanvas; x, y: Integer; htiled, vtiled: Boolean; xscale, yscale: Real);
    function LoadFromStream(str: CStream): Boolean;
    function SaveToStream(str: CStream; exe: Boolean): Boolean;
    function LoadFromFile(fname: string): Boolean;
    function GetIcon: TBitmap;
  end;

implementation

procedure CBackground.ComputeTransparentColor;
var
  bmp: TBitmap;
begin
  if image <> nil then
  begin
    bmp := GetBitmapDI;
    transcol := Color_DD(bmp.Canvas.Pixels[0, height - 1]);
    bmp.Free;
  end
  else
    transcol := 0;
end;

constructor CBackground.Create;
begin
  image := nil;
  drawbmp := nil;
  Clear;
end;

procedure CBackground.Clear;
begin
  ClearImages;
  transparent := False;
  smooth := False;
  preload := False;
  transcol := clWhite;
  tileset := False;
  tilewidth := 16;
  tileheight := 16;
  tilehoff := 0;
  tilevoff := 0;
  tilehsep := 0;
  tilevsep := 0;
end;

procedure CBackground.ClearImages;
begin
  if image <> nil then
    image.Free;
  image := nil;
  if drawbmp <> nil then
    drawbmp.Free;
  drawbmp := nil;
  width := 0;
  height := 0;
end;

procedure CBackground.Assign(bg: CBackground);
var
  bmp: TBitmap;
begin
  Clear;
  if bg <> nil then
  begin
    width := bg.width;
    height := bg.height;
    transparent := bg.transparent;
    smooth := bg.smooth;
    preload := bg.preload;
    transcol := bg.transcol;
    tileset := bg.tileset;
    tilewidth := bg.tilewidth;
    tileheight := bg.tileheight;
    tilehoff := bg.tilehoff;
    tilevoff := bg.tilevoff;
    tilehsep := bg.tilehsep;
    tilevsep := bg.tilevsep;
    if bg.image <> nil then
    begin
      image := TMemoryStream.Create;
      bmp := bg.GetBitmapDI;
      bmp.SaveToStream(image);
      bmp.Free;
    end;
  end;
end;

function CBackground.GetBitmapDI: TBitmap;
begin
  Result := nil;
  if image <> nil then
  begin
    Result := TBitmap.Create;
    Result.PixelFormat := pf24bit;
    image.Position := 0;
    Result.LoadFromStream(image);
  end;
end;

function CBackground.GetBitmapDD: TBitmap;
var
  bmp: TBitmap;
begin
  Result := nil;
  if image <> nil then
  begin
    Result := TBitmap.Create;
    Result.Width := width;
    Result.Height := height;
    Result.Canvas.Brush.Color := transcol;
    Result.Canvas.FillRect(Result.Canvas.ClipRect);
    bmp := GetBitmapDI;
    bmp.Transparent := transparent;
    Result.Canvas.Draw(0, 0, bmp);
    bmp.Free;
  end;
end;

procedure CBackground.AssignBitmap(bmp: TBitmap);
begin
  if image <> nil then
    image.Free;
  image := nil;
  if bmp <> nil then
  begin
    if bmp.PixelFormat = pf24bit then
    begin
      width := bmp.Width;
      height := bmp.Height;
      image := TMemoryStream.Create;
      bmp.SaveToStream(image);
      ComputeTransparentColor;
      drawbmp.Free;
      drawbmp := nil;
    end;
  end;
end;

procedure CBackground.Draw(canv: TCanvas; x, y: Integer);
begin
  if image <> nil then
  begin
    if drawbmp = nil then
      drawbmp := GetBitmapDD;
    drawbmp.Transparent := transparent;
    canv.Draw(x, y, drawbmp);
  end;
end;

procedure CBackground.StretchDraw(canv: TCanvas; x, y, w, h: Integer);
begin
  if image <> nil then
  begin
    if drawbmp = nil then
      drawbmp := GetBitmapDD;
    drawbmp.Transparent := transparent;
    canv.StretchDraw(Rect(x, y, x + w, y + h), drawbmp);
  end;
end;

procedure CBackground.DrawPart(canv: TCanvas; x, y: Integer; r: TRect);
var
  bmp: TBitmap;
begin
  if image <> nil then
  begin
    if drawbmp = nil then
      drawbmp := GetBitmapDD;
    drawbmp.Transparent := transparent;
    if transparent then
    begin
      bmp := TBitmap.Create;
      bmp.Width := r.Right - r.Left;
      bmp.Height := r.Bottom - r.Top + 1;
      bmp.Canvas.Pen.Color := drawbmp.Canvas.Pixels[0, drawbmp.Height - 1];
      bmp.Canvas.MoveTo(0, bmp.Height - 1);
      bmp.Canvas.LineTo(bmp.Width, bmp.Height - 1);
      bmp.Canvas.CopyRect(Rect(0, 0, r.Right - r.Left, r.Bottom - r.Top), drawbmp.Canvas, r);
      bmp.Transparent := True;
      canv.Draw(x, y, bmp);
      bmp.Free;
    end
    else
    begin
      canv.CopyRect(Rect(x, y, x + r.Right - r.Left, y + r.Bottom - r.Top), drawbmp.Canvas, r);
    end;
  end;
end;

procedure CBackground.DrawTiled(canv: TCanvas; x, y: Integer; htiled, vtiled: Boolean; xscale, yscale: Real);
var
  w, h, xx, yy: Integer;
  r: TRect;
begin
  if (image = nil) or (width = 0) or (height = 0) or (xscale <= 0) or (yscale <= 0) then
    Exit;
  w := Round(width * xscale);
  h := Round(height * yscale);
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
        Draw(canv, xx, yy)
      else
        StretchDraw(canv, xx, yy, w, h);
      if not vtiled then
        Break;
      yy := yy + h;
    end;
    if not htiled then
      Break;
    xx := xx + w;
  end;
end;

function CBackground.LoadFromStream(str: CStream): Boolean;
var
  ver: Integer;
  bmp: TBitmap;
begin
  Result := False;
  Clear;
  ver := str.ReadInteger;
  if (ver < 400) or (ver > 543) then
    Exit;
  width := str.ReadInteger;
  height := str.ReadInteger;
  transparent := str.ReadBoolean;
  if ver >= 542 then
  begin
    smooth := str.ReadBoolean;
    preload := str.ReadBoolean;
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
  image := nil;
  if str.ReadBoolean then
  begin
    bmp := Bitmap24_LoadFromStream(str);
    image := TMemoryStream.Create;
    bmp.SaveToStream(image);
    bmp.Free;
  end;
  ComputeTransparentColor;
  Result := True;
end;

function CBackground.SaveToStream(str: CStream; exe: Boolean): Boolean;
var
  bmp: TBitmap;
  bmp32: CBitmap32;
begin
  str.WriteInteger(543);
  str.WriteInteger(width);
  str.WriteInteger(height);
  str.WriteBoolean(transparent);
  str.WriteBoolean(smooth);
  str.WriteBoolean(preload);
  if not exe then
  begin
    str.WriteBoolean(tileset);
    str.WriteInteger(tilewidth);
    str.WriteInteger(tileheight);
    str.WriteInteger(tilehoff);
    str.WriteInteger(tilevoff);
    str.WriteInteger(tilehsep);
    str.WriteInteger(tilevsep);
  end;
  str.WriteBoolean(image <> nil);
  if image <> nil then
  begin
    bmp := GetBitmapDI;
    if exe then
    begin
      bmp32 := CBitmap32.CreateFromBitmap24(bmp, transparent, smooth);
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

function CBackground.LoadFromFile(fname: string): Boolean;
var
  pict: TPicture;
  bmp: TBitmap;
begin
  Result := False;
  if not FileExists(fname) then
    Exit;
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
  bmp := Bitmap24_Convert(pict.Graphic, True);
  pict.Free;
  image := TMemoryStream.Create;
  bmp.SaveToStream(image);
  bmp.Free;
  ComputeTransparentColor;
  Result := True;
end;

function CBackground.GetIcon: TBitmap;
var
  bmp: TBitmap;
  w, h: Integer;
begin
  Result := TBitmap.Create;
  Result.Width := 16;
  Result.Height := 16;
  Result.Canvas.Brush.Color := Color_DD(16448);
  Result.Canvas.FillRect(Result.Canvas.ClipRect);
  bmp := GetBitmapDD;
  if bmp <> nil then
  begin
    bmp.Transparent := transparent;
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
    if transparent then
    begin
      Result.TransparentColor := Bitmap24_TransparentColor(Result) and $FFFFFF;
      Result.Mask(Result.TransparentColor);
    end;
    Result.Masked := transparent;
    bmp.Free;
  end;
end;

destructor CBackground.Destroy;
begin
  Clear;
  inherited Destroy;
end;

end.
