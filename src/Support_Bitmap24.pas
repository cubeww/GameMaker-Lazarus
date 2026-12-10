unit Support_Bitmap24;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Graphics, IntfGraphics, GraphType,
  Support_Color, Support_Stream;

type
  TScanLines24 = class(TObject)
  public
    ScanLine: array of PRGBArray;
    Height: Integer;
    constructor Create(AHeight: Integer);
  end;

  TLCLScanLines24 = class(TScanLines24)
  private
    FBitmap: TBitmap;
    FIntfImage: TLazIntfImage;
    FData: array of array of TRGB;
    FNeedsCopy: Boolean;
  public
    constructor Create(ABitmap: TBitmap);
    destructor Destroy; override;
  end;

function CopyBitmapToByteArray(bmp: TBitmap): TScanLines24;
function Bitmap24_TransparentColor(bmp: TBitmap): TColor;
function Bitmap24_Create(w, h: Integer): TBitmap;
function Bitmap24_CreateColor(w, h: Integer; col: TColor): TBitmap;
function Bitmap24_CreateCopy(bmp: TBitmap): TBitmap;
function Bitmap24_CreateColorSelector(w, h: Integer): TBitmap;
function Bitmap24_CreateColorSelector2(w, h: Integer): TBitmap;
function Bitmap24_Convert(gr: TGraphic; trans: Boolean): TBitmap;
function Bitmap24_Resize(bmp: TBitmap; w, h, pos: Integer): TBitmap;
function Bitmap24_Stretch(bmp: TBitmap; w, h, qual: Integer; trans: Boolean): TBitmap;
function Bitmap24_Shift(bmp: TBitmap; dx, dy: Integer): TBitmap;
function Bitmap24_Mirror(bmp: TBitmap): TBitmap;
function Bitmap24_Flip(bmp: TBitmap): TBitmap;
function Bitmap24_Rotate180(bmp: TBitmap): TBitmap;
function Bitmap24_Rotate90(bmp: TBitmap; cw, resize: Boolean): TBitmap;
function Bitmap24_Rotate(bmp: TBitmap; angle: Real; qual: Integer; trans: Boolean): TBitmap;
function Bitmap24_Scale(bmp: TBitmap; xscale, yscale: Real; qual, corner: Integer; resize, trans: Boolean): TBitmap;
function Bitmap24_ScaleSize(bmp: TBitmap; w, h, qual, corner: Integer; resize, trans: Boolean): TBitmap;
function Bitmap24_BW(bmp: TBitmap; trans: Boolean): TBitmap;
function Bitmap24_Invert(bmp: TBitmap): TBitmap;
function Bitmap24_SetHue(bmp: TBitmap; hue: Integer; trans: Boolean): TBitmap;
function Bitmap24_SetHuePartial(bmp: TBitmap; hue1, hue2, newhue: Integer; trans: Boolean): TBitmap;
function Bitmap24_ShiftHue(bmp: TBitmap; shift: Integer; trans: Boolean): TBitmap;
function Bitmap24_ChangeValue(bmp: TBitmap; val: Integer; trans: Boolean): TBitmap;
function Bitmap24_ChangeSaturation(bmp: TBitmap; val: Integer; trans: Boolean): TBitmap;
function Bitmap24_Fade(bmp: TBitmap; col: TColor; val: Integer; trans: Boolean): TBitmap;
function Bitmap24_Transparency(bmp: TBitmap; val: Integer): TBitmap;
function Bitmap24_ChangeColor(bmp: TBitmap; oldcol, newcol: TColor): TBitmap;
function Bitmap24_Filter(bmp: TBitmap; fw, fh: Integer; filter: array of Real; trans: Boolean): TBitmap;
function Bitmap24_Blur(bmp: TBitmap; rad: Integer; trans: Boolean): TBitmap;
function Bitmap24_Overlay(bmp1, bmp2: TBitmap; val: Integer): TBitmap;
function Bitmap24_Morph(bmp1, bmp2: TBitmap; val: Integer; trans: Boolean): TBitmap;
function Bitmap24_Outline(bmp: TBitmap; col: TColor; inside, remove: Boolean): TBitmap;
function Bitmap24_BoundingBox(bmp: TBitmap): TRect;
procedure Bitmap24_SaveToStream(bmp: TBitmap; strm: CStream);
function Bitmap24_LoadFromStream(strm: CStream): TBitmap;

implementation

uses
  Dialogs, Math;

type
  TRawPixelAccess = record
    Data: PByte;
    Width: Integer;
    Height: Integer;
    BytesPerLine: PtrUInt;
    BytesPerPixel: Integer;
    ROff: Integer;
    GOff: Integer;
    BOff: Integer;
    AOff: Integer;
    BottomUp: Boolean;
  end;

function InitRawAccess(const Raw: TRawImage; W, H: Integer): TRawPixelAccess;
begin
  Result.Data := Raw.Data;
  Result.Width := W;
  Result.Height := H;
  Result.BytesPerLine := Raw.Description.BytesPerLine;
  Result.BytesPerPixel := Raw.Description.BitsPerPixel div 8;
  Result.BottomUp := Raw.Description.LineOrder = riloBottomToTop;
  if Result.BytesPerPixel > 0 then
  begin
    if Raw.Description.ByteOrder = riboMSBFirst then
    begin
      Result.ROff := (Result.BytesPerPixel - 1) - (Raw.Description.RedShift div 8);
      Result.GOff := (Result.BytesPerPixel - 1) - (Raw.Description.GreenShift div 8);
      Result.BOff := (Result.BytesPerPixel - 1) - (Raw.Description.BlueShift div 8);
      Result.AOff := (Result.BytesPerPixel - 1) - (Raw.Description.AlphaShift div 8);
    end
    else
    begin
      Result.ROff := Raw.Description.RedShift div 8;
      Result.GOff := Raw.Description.GreenShift div 8;
      Result.BOff := Raw.Description.BlueShift div 8;
      Result.AOff := Raw.Description.AlphaShift div 8;
    end;
  end
  else
  begin
    Result.ROff := 0;
    Result.GOff := 0;
    Result.BOff := 0;
    Result.AOff := 0;
  end;
end;

function RawRowPtr(const Acc: TRawPixelAccess; y: Integer): PByte; inline;
begin
  if Acc.BottomUp then
    Result := Acc.Data + PtrUInt(Acc.Height - 1 - y) * Acc.BytesPerLine
  else
    Result := Acc.Data + PtrUInt(y) * Acc.BytesPerLine;
end;

function ReadRawARGB(const Acc: TRawPixelAccess; p: PByte): TARGB; inline;
begin
  Result.r := p[Acc.ROff];
  Result.g := p[Acc.GOff];
  Result.b := p[Acc.BOff];
  if Acc.BytesPerPixel >= 4 then
    Result.a := p[Acc.AOff]
  else
    Result.a := 255;
end;

procedure WriteRawARGB(const Acc: TRawPixelAccess; p: PByte; const c: TARGB); inline;
begin
  p[Acc.ROff] := c.r;
  p[Acc.GOff] := c.g;
  p[Acc.BOff] := c.b;
  if Acc.BytesPerPixel >= 4 then
    p[Acc.AOff] := c.a;
end;

function ReadRawRGB(const Acc: TRawPixelAccess; p: PByte): TRGB; inline;
begin
  Result.r := p[Acc.ROff];
  Result.g := p[Acc.GOff];
  Result.b := p[Acc.BOff];
end;

procedure WriteRawRGB(const Acc: TRawPixelAccess; p: PByte; const c: TRGB); inline;
begin
  p[Acc.ROff] := c.r;
  p[Acc.GOff] := c.g;
  p[Acc.BOff] := c.b;
  if Acc.BytesPerPixel >= 4 then
    p[Acc.AOff] := 0;
end;

procedure ComputeCornerOffset(pos, dstW, dstH, srcW, srcH: Integer; out dx, dy: Integer);
begin
  dx := 0;
  dy := 0;
  case pos of
    1: begin dx := 0; dy := dstH - srcH; end;
    2: begin dx := (dstW - srcW) div 2; dy := dstH - srcH; end;
    3: begin dx := dstW - srcW; dy := dstH - srcH; end;
    4: begin dx := 0; dy := (dstH - srcH) div 2; end;
    5: begin dx := (dstW - srcW) div 2; dy := (dstH - srcH) div 2; end;
    6: begin dx := dstW - srcW; dy := (dstH - srcH) div 2; end;
    7: begin dx := 0; dy := 0; end;
    8: begin dx := (dstW - srcW) div 2; dy := 0; end;
    9: begin dx := dstW - srcW; dy := 0; end;
  end;
end;

{ TScanLines24 }

constructor TScanLines24.Create(AHeight: Integer);
begin
  inherited Create;
  Height := AHeight;
  SetLength(ScanLine, Height);
end;

{ TLCLScanLines24 }

constructor TLCLScanLines24.Create(ABitmap: TBitmap);
var
  raw: TRawImage;
  acc: TRawPixelAccess;
  row: PByte;
  i, j: Integer;
begin
  inherited Create(ABitmap.Height);
  FBitmap := ABitmap;
  FBitmap.BeginUpdate(False);
  raw := FBitmap.RawImage;
  FIntfImage := TLazIntfImage.Create(raw, False);
  acc := InitRawAccess(raw, ABitmap.Width, ABitmap.Height);
  FNeedsCopy := (raw.Description.BitsPerPixel <> 24) or
                acc.BottomUp or
                (acc.ROff <> 0) or (acc.GOff <> 1) or (acc.BOff <> 2);
  if FNeedsCopy then
  begin
    SetLength(FData, ABitmap.Height);
    for i := 0 to ABitmap.Height - 1 do
    begin
      SetLength(FData[i], ABitmap.Width);
      if (acc.Data <> nil) and (acc.BytesPerPixel >= 3) and (ABitmap.Width > 0) then
      begin
        row := RawRowPtr(acc, i);
        for j := 0 to ABitmap.Width - 1 do
          FData[i][j] := ReadRawRGB(acc, row + j * acc.BytesPerPixel);
        ScanLine[i] := PRGBArray(@FData[i][0]);
      end
      else
        ScanLine[i] := nil;
    end;
  end
  else
  begin
    for i := 0 to ABitmap.Height - 1 do
      ScanLine[i] := PRGBArray(FIntfImage.GetDataLineStart(i));
  end;
end;

destructor TLCLScanLines24.Destroy;
var
  raw: TRawImage;
  acc: TRawPixelAccess;
  row: PByte;
  i, j: Integer;
begin
  if FNeedsCopy then
  begin
    raw := FBitmap.RawImage;
    acc := InitRawAccess(raw, FBitmap.Width, FBitmap.Height);
    if (acc.Data <> nil) and (acc.BytesPerPixel >= 3) then
    begin
      for i := 0 to FBitmap.Height - 1 do
      begin
        row := RawRowPtr(acc, i);
        for j := 0 to FBitmap.Width - 1 do
          WriteRawRGB(acc, row + j * acc.BytesPerPixel, FData[i][j]);
      end;
    end;
  end;
  FIntfImage.Free;
  FBitmap.EndUpdate(False);
  inherited Destroy;
end;

function CopyBitmapToByteArray(bmp: TBitmap): TScanLines24;
begin
  Result := TLCLScanLines24.Create(bmp);
end;

function IsValidBitmap(bmp: TBitmap; str: string): Boolean;
var
  mess: string;
begin
  Result := True;
  if (bmp = nil) or ((bmp.PixelFormat <> pf24bit) and (bmp.PixelFormat <> pf32bit)) then
  begin
    mess := 'Internal error in ' + str + '.' + #13#10;
    if bmp <> nil then
      mess := mess + 'This bitmap is not 24 bit!'
    else
      mess := mess + 'The Bitmap is nil!';
    ShowMessage(mess);
    Result := False;
  end;
end;

function Bitmap24_TransparentColor(bmp: TBitmap): TColor;
var
  raw: TRawImage;
  acc: TRawPixelAccess;
  p: PByte;
begin
  Result := 0;
  if not IsValidBitmap(bmp, 'Bitmap24_TransparentColor') then Exit;
  if (bmp.Width <= 0) or (bmp.Height <= 0) then Exit;
  bmp.BeginUpdate(False);
  raw := bmp.RawImage;
  acc := InitRawAccess(raw, bmp.Width, bmp.Height);
  if (acc.Data <> nil) and (acc.BytesPerPixel >= 3) then
  begin
    p := RawRowPtr(acc, bmp.Height - 1);
    if acc.BytesPerPixel = 3 then
      Result := Color_RGBToColor(ReadRawRGB(acc, p))
    else if acc.BytesPerPixel = 4 then
      Result := Color_ARGBToColor(ReadRawARGB(acc, p));
  end;
  bmp.EndUpdate(False);
end;

function Bitmap24_Create(w, h: Integer): TBitmap;
begin
  Result := TBitmap.Create;
  Result.PixelFormat := pf24bit;
  Result.Width := w;
  Result.Height := h;
end;

function Bitmap24_CreateColor(w, h: Integer; col: TColor): TBitmap;
var
  raw: TRawImage;
  acc: TRawPixelAccess;
  argb: TARGB;
  row, p: PByte;
  x, y: Integer;
begin
  Result := Bitmap24_Create(w, h);
  Result.BeginUpdate(False);
  raw := Result.RawImage;
  acc := InitRawAccess(raw, Result.Width, Result.Height);
  argb.r := Byte(col);
  argb.g := Byte(col shr 8);
  argb.b := Byte(col shr 16);
  argb.a := Byte(col shr 24);
  if (acc.Data <> nil) and (acc.BytesPerPixel >= 3) then
  begin
    for y := 0 to Result.Height - 1 do
    begin
      row := RawRowPtr(acc, y);
      p := row;
      for x := 0 to Result.Width - 1 do
      begin
        WriteRawARGB(acc, p, argb);
        Inc(p, acc.BytesPerPixel);
      end;
    end;
  end;
  Result.EndUpdate(False);
end;

function Bitmap24_CreateCopy(bmp: TBitmap): TBitmap;
begin
  Result := nil;
  if not IsValidBitmap(bmp, 'Bitmap24_CreateCopy') then Exit;
  Result := TBitmap.Create;
  Result.PixelFormat := pf24bit;
  Result.Assign(bmp);
end;

function Bitmap24_CreateColorSelector(w, h: Integer): TBitmap;
var
  sl: TScanLines24;
  p: PRGBArray;
  x, y, hue: Integer;
  hsv: THSV;
begin
  Result := Bitmap24_Create(w, h);
  sl := CopyBitmapToByteArray(Result);
  for y := 0 to Result.Height - 1 do
  begin
    p := sl.ScanLine[y];
    hue := Round((256 * y) / Result.Height);
    for x := 0 to Result.Width - 1 do
    begin
      if x < (Result.Width / 2) then
        hsv := Color_HSV(hue, 255, Round((512 * x) / Result.Width))
      else
        hsv := Color_HSV(hue, Round(255 - (512 * x) / Result.Width), 255);
      p^[x] := Color_HSVToRGB(hsv);
    end;
  end;
  sl.Free;
end;

function Bitmap24_CreateColorSelector2(w, h: Integer): TBitmap;
var
  cw, ch, i: Integer;

  procedure DrawCell(bmp: TBitmap; row, col, r, g, b: Integer);
  begin
    bmp.Canvas.Brush.Color := r + (g shl 8) + (b shl 16);
    bmp.Canvas.FillRect(Rect(col * cw, row * ch, (col + 1) * cw, (row + 1) * ch));
  end;

  procedure DrawRow(bmp: TBitmap; row, c1, c2: Integer);
  begin
    DrawCell(bmp, row, 0, c1, c2, c2);
    DrawCell(bmp, row, 1, c1, c1, c2);
    DrawCell(bmp, row, 2, c2, c1, c2);
    DrawCell(bmp, row, 3, c2, c1, c1);
    DrawCell(bmp, row, 4, c2, c2, c1);
    DrawCell(bmp, row, 5, c1, c2, c1);
  end;

begin
  Result := Bitmap24_Create(w, h);
  cw := Result.Width div 6;
  ch := Result.Height div 9;
  DrawRow(Result, 0, 255, 0);
  DrawRow(Result, 1, 64, 0);
  DrawRow(Result, 2, 128, 0);
  DrawRow(Result, 3, 192, 0);
  DrawRow(Result, 4, 255, 64);
  DrawRow(Result, 5, 255, 128);
  DrawRow(Result, 6, 255, 192);
  DrawCell(Result, 7, 0, 0, 0, 0);
  DrawCell(Result, 7, 1, 32, 32, 32);
  DrawCell(Result, 7, 2, 64, 64, 64);
  DrawCell(Result, 7, 3, 128, 128, 128);
  DrawCell(Result, 7, 4, 192, 192, 192);
  DrawCell(Result, 7, 5, 255, 255, 255);
  for i := 0 to 255 do
  begin
    Result.Canvas.Brush.Color := i + (i shl 8) + (i shl 16);
    Result.Canvas.FillRect(Rect((i * Result.Width) div 255, 8 * ch, ((i + 1) * Result.Width) div 255, 9 * ch));
  end;
end;

function Bitmap24_Convert(gr: TGraphic; trans: Boolean): TBitmap;
begin
  if trans then
    Result := Bitmap24_CreateColor(gr.Width, gr.Height, 32832)
  else
    Result := Bitmap24_Create(gr.Width, gr.Height);
  Result.Canvas.Draw(0, 0, gr);
end;

function Bitmap24_Resize(bmp: TBitmap; w, h, pos: Integer): TBitmap;
var
  tcol: TColor;
  dx, dy: Integer;
begin
  Result := nil;
  if not IsValidBitmap(bmp, 'Bitmap24_Resize') then Exit;
  tcol := Bitmap24_TransparentColor(bmp);
  Result := Bitmap24_CreateColor(w, h, tcol);
  ComputeCornerOffset(pos, w, h, bmp.Width, bmp.Height, dx, dy);
  Result.Canvas.Draw(dx, dy, bmp);
end;

function Bitmap24_Stretch(bmp: TBitmap; w, h, qual: Integer; trans: Boolean): TBitmap;
var
  tcol: TColor;
  sl1, sl2: TScanLines24;
  xf, yf, rr, gg, bb: Double;
  x, y, xx, yy, sx, sy, cnt, tcnt: Integer;
  rgb: TRGB;
begin
  Result := nil;
  if not IsValidBitmap(bmp, 'Bitmap24_Stretch') then Exit;
  tcol := Bitmap24_TransparentColor(bmp);
  if w <= 0 then w := 1;
  if h <= 0 then h := 1;
  Result := Bitmap24_CreateColor(w, h, tcol);
  if qual <= 1 then
  begin
    Result.Canvas.StretchDraw(Rect(0, 0, Result.Width, Result.Height), bmp);
  end
  else
  begin
    sl1 := CopyBitmapToByteArray(bmp);
    sl2 := CopyBitmapToByteArray(Result);
    xf := w / bmp.Width;
    yf := h / bmp.Height;
    for y := 0 to Result.Height - 1 do
    begin
      for x := 0 to Result.Width - 1 do
      begin
        cnt := 0;
        tcnt := 0;
        rr := 0;
        gg := 0;
        bb := 0;
        for yy := 0 to qual - 1 do
        begin
          for xx := 0 to qual - 1 do
          begin
            sx := Round((xx / qual + x) / xf);
            sy := Round((yy / qual + y) / yf);
            if (sx >= 0) and (sx < bmp.Width) and (sy >= 0) and (sy < bmp.Height) then
            begin
              rgb := sl1.ScanLine[sy]^[sx];
              if trans and (Color_RGBToColor(rgb) = (tcol and $FFFFFF)) then
                Inc(tcnt)
              else
              begin
                Inc(cnt);
                rr := rr + rgb.r;
                gg := gg + rgb.g;
                bb := bb + rgb.b;
              end;
            end;
          end;
        end;
        if (cnt > 0) and (cnt >= tcnt) then
        begin
          sl2.ScanLine[y]^[x].r := Round(rr / cnt);
          sl2.ScanLine[y]^[x].g := Round(gg / cnt);
          sl2.ScanLine[y]^[x].b := Round(bb / cnt);
        end;
      end;
    end;
    sl1.Free;
    sl2.Free;
  end;
end;

function Bitmap24_Shift(bmp: TBitmap; dx, dy: Integer): TBitmap;
var
  tcol: TColor;
begin
  Result := nil;
  if not IsValidBitmap(bmp, 'Bitmap24_Shift') then Exit;
  tcol := Bitmap24_TransparentColor(bmp);
  Result := Bitmap24_CreateColor(bmp.Width, bmp.Height, tcol);
  Result.Canvas.Draw(dx, dy, bmp);
end;

function Bitmap24_Mirror(bmp: TBitmap): TBitmap;
var
  rawSrc, rawDst: TRawImage;
  accSrc, accDst: TRawPixelAccess;
  pSrc, pDst: PByte;
  x, y: Integer;
begin
  Result := nil;
  if not IsValidBitmap(bmp, 'Bitmap24_Mirror') then Exit;
  Result := Bitmap24_Create(bmp.Width, bmp.Height);
  bmp.BeginUpdate(False);
  Result.BeginUpdate(False);
  rawSrc := bmp.RawImage;
  rawDst := Result.RawImage;
  accSrc := InitRawAccess(rawSrc, bmp.Width, bmp.Height);
  accDst := InitRawAccess(rawDst, Result.Width, Result.Height);
  if (accSrc.Data <> nil) and (accDst.Data <> nil) and (accSrc.BytesPerPixel >= 3) and (accDst.BytesPerPixel >= 3) then
  begin
    for y := 0 to bmp.Height - 1 do
    begin
      pDst := RawRowPtr(accDst, y);
      pSrc := RawRowPtr(accSrc, y) + (bmp.Width - 1) * accSrc.BytesPerPixel;
      for x := 0 to bmp.Width - 1 do
      begin
        WriteRawARGB(accDst, pDst, ReadRawARGB(accSrc, pSrc));
        Inc(pDst, accDst.BytesPerPixel);
        Dec(pSrc, accSrc.BytesPerPixel);
      end;
    end;
  end;
  Result.EndUpdate(False);
  bmp.EndUpdate(False);
end;

function Bitmap24_Flip(bmp: TBitmap): TBitmap;
var
  rawSrc, rawDst: TRawImage;
  accSrc, accDst: TRawPixelAccess;
  pSrc, pDst: PByte;
  x, y: Integer;
begin
  Result := nil;
  if not IsValidBitmap(bmp, 'Bitmap24_Flip') then Exit;
  Result := Bitmap24_Create(bmp.Width, bmp.Height);
  bmp.BeginUpdate(False);
  Result.BeginUpdate(False);
  rawSrc := bmp.RawImage;
  rawDst := Result.RawImage;
  accSrc := InitRawAccess(rawSrc, bmp.Width, bmp.Height);
  accDst := InitRawAccess(rawDst, Result.Width, Result.Height);
  if (accSrc.Data <> nil) and (accDst.Data <> nil) and (accSrc.BytesPerPixel >= 3) and (accDst.BytesPerPixel >= 3) then
  begin
    for y := 0 to bmp.Height - 1 do
    begin
      pDst := RawRowPtr(accDst, y);
      pSrc := RawRowPtr(accSrc, bmp.Height - 1 - y);
      for x := 0 to bmp.Width - 1 do
      begin
        WriteRawARGB(accDst, pDst, ReadRawARGB(accSrc, pSrc));
        Inc(pDst, accDst.BytesPerPixel);
        Inc(pSrc, accSrc.BytesPerPixel);
      end;
    end;
  end;
  Result.EndUpdate(False);
  bmp.EndUpdate(False);
end;

function Bitmap24_Rotate180(bmp: TBitmap): TBitmap;
var
  tcol: TColor;
  rawSrc, rawDst: TRawImage;
  accSrc, accDst: TRawPixelAccess;
  pSrc, pDst: PByte;
  x, y: Integer;
begin
  Result := nil;
  if not IsValidBitmap(bmp, 'Bitmap24_Rotate180') then Exit;
  tcol := Bitmap24_TransparentColor(bmp);
  Result := Bitmap24_CreateColor(bmp.Width, bmp.Height, tcol);
  bmp.BeginUpdate(False);
  Result.BeginUpdate(False);
  rawSrc := bmp.RawImage;
  rawDst := Result.RawImage;
  accSrc := InitRawAccess(rawSrc, bmp.Width, bmp.Height);
  accDst := InitRawAccess(rawDst, Result.Width, Result.Height);
  if (accSrc.Data <> nil) and (accDst.Data <> nil) and (accSrc.BytesPerPixel >= 3) and (accDst.BytesPerPixel >= 3) then
  begin
    for y := 0 to bmp.Height - 1 do
    begin
      pSrc := RawRowPtr(accSrc, y);
      pDst := RawRowPtr(accDst, bmp.Height - 1 - y) + (bmp.Width - 1) * accDst.BytesPerPixel;
      for x := 0 to bmp.Width - 1 do
      begin
        WriteRawARGB(accDst, pDst, ReadRawARGB(accSrc, pSrc));
        Inc(pSrc, accSrc.BytesPerPixel);
        Dec(pDst, accDst.BytesPerPixel);
      end;
    end;
  end;
  Result.EndUpdate(False);
  bmp.EndUpdate(False);
end;

function Bitmap24_Rotate90(bmp: TBitmap; cw, resize: Boolean): TBitmap;
var
  tcol: TColor;
  rawSrc, rawDst: TRawImage;
  accSrc, accDst: TRawPixelAccess;
  pSrc: PByte;
  x, y, dx, dy: Integer;
begin
  Result := nil;
  if not IsValidBitmap(bmp, 'Bitmap24_Rotate90') then Exit;
  tcol := Bitmap24_TransparentColor(bmp);
  if resize then
    Result := Bitmap24_CreateColor(bmp.Height, bmp.Width, tcol)
  else
    Result := Bitmap24_CreateColor(bmp.Width, bmp.Height, tcol);
  bmp.BeginUpdate(False);
  Result.BeginUpdate(False);
  rawSrc := bmp.RawImage;
  rawDst := Result.RawImage;
  accSrc := InitRawAccess(rawSrc, bmp.Width, bmp.Height);
  accDst := InitRawAccess(rawDst, Result.Width, Result.Height);
  if (accSrc.Data <> nil) and (accDst.Data <> nil) and (accSrc.BytesPerPixel >= 3) and (accDst.BytesPerPixel >= 3) then
  begin
    for y := 0 to bmp.Height - 1 do
    begin
      pSrc := RawRowPtr(accSrc, y);
      for x := 0 to bmp.Width - 1 do
      begin
        if cw then
        begin
          dx := Result.Width - 1 - y;
          dy := x;
        end
        else
        begin
          dx := y;
          dy := Result.Height - 1 - x;
        end;
        if (dx >= 0) and (dx < Result.Width) and (dy >= 0) and (dy < Result.Height) then
          WriteRawARGB(accDst, RawRowPtr(accDst, dy) + dx * accDst.BytesPerPixel, ReadRawARGB(accSrc, pSrc));
        Inc(pSrc, accSrc.BytesPerPixel);
      end;
    end;
  end;
  Result.EndUpdate(False);
  bmp.EndUpdate(False);
end;

function Bitmap24_Rotate(bmp: TBitmap; angle: Real; qual: Integer; trans: Boolean): TBitmap;
var
  tcol: TColor;
  tcolMask, col: Integer;
  rawSrc, rawDst: TRawImage;
  accSrc, accDst: TRawPixelAccess;
  pSrc: PByte;
  pix: TARGB;
  cx, cy, ca, sa, ox, oy, ox2: Double;
  sx0, sy0, dx, dy, rx, ry: Double;
  x, y, ix, iy: Integer;
begin
  Result := nil;
  if not IsValidBitmap(bmp, 'Bitmap24_Rotate') then Exit;
  while angle < 0 do
    angle := angle + 360;
  while angle >= 360 do
    angle := angle - 360;
  tcol := Bitmap24_TransparentColor(bmp);
  Result := Bitmap24_CreateColor(bmp.Width, bmp.Height, tcol);
  bmp.BeginUpdate(False);
  Result.BeginUpdate(False);
  rawSrc := bmp.RawImage;
  rawDst := Result.RawImage;
  accSrc := InitRawAccess(rawSrc, bmp.Width, bmp.Height);
  accDst := InitRawAccess(rawDst, Result.Width, Result.Height);
  if (accSrc.Data <> nil) and (accDst.Data <> nil) and (accSrc.BytesPerPixel >= 3) and (accDst.BytesPerPixel >= 3) then
  begin
    cx := bmp.Width / 2;
    cy := bmp.Height / 2;
    ca := Cos(Pi * angle / 180);
    sa := Sin(Pi * angle / 180);
    ox := 0.5 - cx;
    oy := 0.5 - cy;
    ox2 := 1.5 - cx;
    sx0 := ca * ox - sa * oy + cx;
    sy0 := sa * ox + ca * oy + cy;
    dx := (ca * ox2 - sa * oy + cx) - sx0;
    dy := (sa * ox2 + ca * oy + cy) - sy0;
    tcolMask := tcol and $FFFFFF;
    for y := 0 to bmp.Height - 1 do
    begin
      rx := sx0;
      ry := sy0;
      pSrc := RawRowPtr(accSrc, y);
      for x := 0 to bmp.Width - 1 do
      begin
        pix := ReadRawARGB(accSrc, pSrc);
        col := Color_ARGBToColor(pix) and $FFFFFF;
        if col <> tcolMask then
        begin
          ix := Floor(rx);
          iy := Floor(ry);
          if (ix >= 0) and (ix < bmp.Width) and (iy >= 0) and (iy < bmp.Height) then
            WriteRawARGB(accDst, RawRowPtr(accDst, iy) + ix * accDst.BytesPerPixel, pix);
          ix := Floor(rx + dx / 2);
          iy := Floor(ry + dy / 2);
          if (ix >= 0) and (ix < bmp.Width) and (iy >= 0) and (iy < bmp.Height) then
            WriteRawARGB(accDst, RawRowPtr(accDst, iy) + ix * accDst.BytesPerPixel, pix);
        end;
        Inc(pSrc, accSrc.BytesPerPixel);
        rx := rx + dx;
        ry := ry + dy;
      end;

      rx := sx0;
      ry := sy0 + dx / 2;
      pSrc := RawRowPtr(accSrc, y);
      for x := 0 to bmp.Width - 1 do
      begin
        pix := ReadRawARGB(accSrc, pSrc);
        col := Color_ARGBToColor(pix) and $FFFFFF;
        if col <> tcolMask then
        begin
          ix := Floor(rx);
          iy := Floor(ry);
          if (ix >= 0) and (ix < bmp.Width) and (iy >= 0) and (iy < bmp.Height) then
            WriteRawARGB(accDst, RawRowPtr(accDst, iy) + ix * accDst.BytesPerPixel, pix);
          ix := Floor(rx + dx / 2);
          iy := Floor(ry + dy / 2);
          if (ix >= 0) and (ix < bmp.Width) and (iy >= 0) and (iy < bmp.Height) then
            WriteRawARGB(accDst, RawRowPtr(accDst, iy) + ix * accDst.BytesPerPixel, pix);
        end;
        Inc(pSrc, accSrc.BytesPerPixel);
        rx := rx + dx;
        ry := ry + dy;
      end;

      sx0 := sx0 - dy;
      sy0 := sy0 + dx;
    end;
  end;
  Result.EndUpdate(False);
  bmp.EndUpdate(False);
end;

function Bitmap24_Scale(bmp: TBitmap; xscale, yscale: Real; qual, corner: Integer; resize, trans: Boolean): TBitmap;
var
  temp: TBitmap;
  tcol: TColor;
  w, h, dx, dy: Integer;
begin
  Result := nil;
  if not IsValidBitmap(bmp, 'Bitmap24_Scale') then Exit;
  temp := Bitmap24_Stretch(bmp, Round(bmp.Width * xscale), Round(bmp.Height * yscale), qual, trans);
  if resize then
  begin
    Result := temp;
    Exit;
  end;
  w := bmp.Width;
  h := bmp.Height;
  tcol := Bitmap24_TransparentColor(bmp);
  Result := Bitmap24_CreateColor(w, h, tcol);
  ComputeCornerOffset(corner, w, h, temp.Width, temp.Height, dx, dy);
  Result.Canvas.Draw(dx, dy, temp);
  temp.Free;
end;

function Bitmap24_ScaleSize(bmp: TBitmap; w, h, qual, corner: Integer; resize, trans: Boolean): TBitmap;
var
  temp: TBitmap;
  tcol: TColor;
  bw, bh, dx, dy: Integer;
begin
  Result := nil;
  if not IsValidBitmap(bmp, 'Bitmap24_ScaleSize') then Exit;
  temp := Bitmap24_Stretch(bmp, w, h, qual, trans);
  if resize then
  begin
    Result := temp;
    Exit;
  end;
  bw := bmp.Width;
  bh := bmp.Height;
  tcol := Bitmap24_TransparentColor(bmp);
  Result := Bitmap24_CreateColor(bw, bh, tcol);
  ComputeCornerOffset(corner, bw, bh, temp.Width, temp.Height, dx, dy);
  Result.Canvas.Draw(dx, dy, temp);
  temp.Free;
end;

function Bitmap24_BW(bmp: TBitmap; trans: Boolean): TBitmap;
var
  tcol: TColor;
  tcolMask, col: Integer;
  rawSrc, rawDst: TRawImage;
  accSrc, accDst: TRawPixelAccess;
  pSrc, pDst: PByte;
  pix, dstPix: TARGB;
  gray: Byte;
  x, y: Integer;
begin
  Result := nil;
  if not IsValidBitmap(bmp, 'Bitmap24_BW') then Exit;
  tcol := Bitmap24_TransparentColor(bmp);
  Result := Bitmap24_CreateColor(bmp.Width, bmp.Height, tcol);
  bmp.BeginUpdate(False);
  Result.BeginUpdate(False);
  rawSrc := bmp.RawImage;
  rawDst := Result.RawImage;
  accSrc := InitRawAccess(rawSrc, bmp.Width, bmp.Height);
  accDst := InitRawAccess(rawDst, Result.Width, Result.Height);
  tcolMask := tcol and $FFFFFF;
  if (accSrc.Data <> nil) and (accDst.Data <> nil) and (accSrc.BytesPerPixel >= 3) and (accDst.BytesPerPixel >= 3) then
  begin
    for y := 0 to bmp.Height - 1 do
    begin
      pSrc := RawRowPtr(accSrc, y);
      pDst := RawRowPtr(accDst, y);
      for x := 0 to bmp.Width - 1 do
      begin
        pix := ReadRawARGB(accSrc, pSrc);
        col := Color_ARGBToColor(pix) and $FFFFFF;
        if (not trans) or (col <> tcolMask) then
        begin
          gray := (Integer(pix.r) + Integer(pix.g) + Integer(pix.b)) div 3;
          dstPix.a := pix.a;
          dstPix.r := gray;
          dstPix.g := gray;
          dstPix.b := gray;
          WriteRawARGB(accDst, pDst, dstPix);
        end;
        Inc(pSrc, accSrc.BytesPerPixel);
        Inc(pDst, accDst.BytesPerPixel);
      end;
    end;
  end;
  Result.EndUpdate(False);
  bmp.EndUpdate(False);
end;

function Bitmap24_Invert(bmp: TBitmap): TBitmap;
var
  rawSrc, rawDst: TRawImage;
  accSrc, accDst: TRawPixelAccess;
  pSrc, pDst: PByte;
  pix, dstPix: TARGB;
  x, y: Integer;
begin
  Result := nil;
  if not IsValidBitmap(bmp, 'Bitmap24_Invert') then Exit;
  Result := Bitmap24_Create(bmp.Width, bmp.Height);
  bmp.BeginUpdate(False);
  Result.BeginUpdate(False);
  rawSrc := bmp.RawImage;
  rawDst := Result.RawImage;
  accSrc := InitRawAccess(rawSrc, bmp.Width, bmp.Height);
  accDst := InitRawAccess(rawDst, Result.Width, Result.Height);
  if (accSrc.Data <> nil) and (accDst.Data <> nil) and (accSrc.BytesPerPixel >= 3) and (accDst.BytesPerPixel >= 3) then
  begin
    for y := 0 to bmp.Height - 1 do
    begin
      pSrc := RawRowPtr(accSrc, y);
      pDst := RawRowPtr(accDst, y);
      for x := 0 to bmp.Width - 1 do
      begin
        pix := ReadRawARGB(accSrc, pSrc);
        dstPix.a := pix.a;
        dstPix.r := 255 - pix.r;
        dstPix.g := 255 - pix.g;
        dstPix.b := 255 - pix.b;
        WriteRawARGB(accDst, pDst, dstPix);
        Inc(pSrc, accSrc.BytesPerPixel);
        Inc(pDst, accDst.BytesPerPixel);
      end;
    end;
  end;
  Result.EndUpdate(False);
  bmp.EndUpdate(False);
end;

function Bitmap24_SetHue(bmp: TBitmap; hue: Integer; trans: Boolean): TBitmap;
var
  tcol: TColor;
  tcolMask, col: Integer;
  rawSrc, rawDst: TRawImage;
  accSrc, accDst: TRawPixelAccess;
  pSrc, pDst: PByte;
  pix: TARGB;
  hsv: THSV;
  x, y: Integer;
begin
  Result := nil;
  if not IsValidBitmap(bmp, 'Bitmap24_SetHue') then Exit;
  tcol := Bitmap24_TransparentColor(bmp);
  Result := Bitmap24_CreateColor(bmp.Width, bmp.Height, tcol);
  bmp.BeginUpdate(False);
  Result.BeginUpdate(False);
  rawSrc := bmp.RawImage;
  rawDst := Result.RawImage;
  accSrc := InitRawAccess(rawSrc, bmp.Width, bmp.Height);
  accDst := InitRawAccess(rawDst, Result.Width, Result.Height);
  tcolMask := tcol and $FFFFFF;
  if (accSrc.Data <> nil) and (accDst.Data <> nil) and (accSrc.BytesPerPixel >= 3) and (accDst.BytesPerPixel >= 3) then
  begin
    for y := 0 to bmp.Height - 1 do
    begin
      pSrc := RawRowPtr(accSrc, y);
      pDst := RawRowPtr(accDst, y);
      for x := 0 to bmp.Width - 1 do
      begin
        pix := ReadRawARGB(accSrc, pSrc);
        col := Color_ARGBToColor(pix) and $FFFFFF;
        if (not trans) or (col <> tcolMask) then
        begin
          hsv := Color_ARGBToHSV(pix);
          hsv.h := Byte(hue);
          WriteRawARGB(accDst, pDst, Color_HSVToARGB(hsv));
        end;
        Inc(pSrc, accSrc.BytesPerPixel);
        Inc(pDst, accDst.BytesPerPixel);
      end;
    end;
  end;
  Result.EndUpdate(False);
  bmp.EndUpdate(False);
end;

function Bitmap24_SetHuePartial(bmp: TBitmap; hue1, hue2, newhue: Integer; trans: Boolean): TBitmap;
var
  tcol: TColor;
  tcolMask, col: Integer;
  rawSrc, rawDst: TRawImage;
  accSrc, accDst: TRawPixelAccess;
  pSrc, pDst: PByte;
  pix: TARGB;
  hsv: THSV;
  x, y: Integer;
begin
  Result := nil;
  if not IsValidBitmap(bmp, 'Bitmap24_SetHuePartial') then Exit;
  if hue1 < 0 then hue1 := hue1 + 255;
  if hue2 > 255 then hue2 := hue2 - 255;
  tcol := Bitmap24_TransparentColor(bmp);
  Result := Bitmap24_CreateColor(bmp.Width, bmp.Height, tcol);
  bmp.BeginUpdate(False);
  Result.BeginUpdate(False);
  rawSrc := bmp.RawImage;
  rawDst := Result.RawImage;
  accSrc := InitRawAccess(rawSrc, bmp.Width, bmp.Height);
  accDst := InitRawAccess(rawDst, Result.Width, Result.Height);
  tcolMask := tcol and $FFFFFF;
  if (accSrc.Data <> nil) and (accDst.Data <> nil) and (accSrc.BytesPerPixel >= 3) and (accDst.BytesPerPixel >= 3) then
  begin
    for y := 0 to bmp.Height - 1 do
    begin
      pSrc := RawRowPtr(accSrc, y);
      pDst := RawRowPtr(accDst, y);
      for x := 0 to bmp.Width - 1 do
      begin
        pix := ReadRawARGB(accSrc, pSrc);
        col := Color_ARGBToColor(pix) and $FFFFFF;
        if (not trans) or (col <> tcolMask) then
        begin
          hsv := Color_ARGBToHSV(pix);
          if hue2 < hue1 then
          begin
            if (hsv.h <= hue2) or (hsv.h >= hue1) then
              hsv.h := Byte(newhue);
          end
          else
          begin
            if (hsv.h >= hue1) and (hsv.h <= hue2) then
              hsv.h := Byte(newhue);
          end;
          WriteRawARGB(accDst, pDst, Color_HSVToARGB(hsv));
        end;
        Inc(pSrc, accSrc.BytesPerPixel);
        Inc(pDst, accDst.BytesPerPixel);
      end;
    end;
  end;
  Result.EndUpdate(False);
  bmp.EndUpdate(False);
end;

function Bitmap24_ShiftHue(bmp: TBitmap; shift: Integer; trans: Boolean): TBitmap;
var
  tcol: TColor;
  tcolMask, col: Integer;
  rawSrc, rawDst: TRawImage;
  accSrc, accDst: TRawPixelAccess;
  pSrc, pDst: PByte;
  pix: TARGB;
  hsv: THSV;
  x, y: Integer;
begin
  Result := nil;
  if not IsValidBitmap(bmp, 'Bitmap24_ShiftHue') then Exit;
  tcol := Bitmap24_TransparentColor(bmp);
  Result := Bitmap24_CreateColor(bmp.Width, bmp.Height, tcol);
  bmp.BeginUpdate(False);
  Result.BeginUpdate(False);
  rawSrc := bmp.RawImage;
  rawDst := Result.RawImage;
  accSrc := InitRawAccess(rawSrc, bmp.Width, bmp.Height);
  accDst := InitRawAccess(rawDst, Result.Width, Result.Height);
  tcolMask := tcol and $FFFFFF;
  if (accSrc.Data <> nil) and (accDst.Data <> nil) and (accSrc.BytesPerPixel >= 3) and (accDst.BytesPerPixel >= 3) then
  begin
    for y := 0 to bmp.Height - 1 do
    begin
      pSrc := RawRowPtr(accSrc, y);
      pDst := RawRowPtr(accDst, y);
      for x := 0 to bmp.Width - 1 do
      begin
        pix := ReadRawARGB(accSrc, pSrc);
        col := Color_ARGBToColor(pix) and $FFFFFF;
        if (not trans) or (col <> tcolMask) then
        begin
          hsv := Color_ARGBToHSV(pix);
          hsv.h := Byte((Integer(hsv.h) + shift) mod 256);
          WriteRawARGB(accDst, pDst, Color_HSVToARGB(hsv));
        end;
        Inc(pSrc, accSrc.BytesPerPixel);
        Inc(pDst, accDst.BytesPerPixel);
      end;
    end;
  end;
  Result.EndUpdate(False);
  bmp.EndUpdate(False);
end;

function Bitmap24_ChangeValue(bmp: TBitmap; val: Integer; trans: Boolean): TBitmap;
var
  tcol: TColor;
  tcolMask, col: Integer;
  rawSrc, rawDst: TRawImage;
  accSrc, accDst: TRawPixelAccess;
  pSrc, pDst: PByte;
  pix: TARGB;
  hsv: THSV;
  x, y: Integer;
begin
  Result := nil;
  if not IsValidBitmap(bmp, 'Bitmap24_ChangeValue') then Exit;
  val := 2 * (val - 128) + 1;
  tcol := Bitmap24_TransparentColor(bmp);
  Result := Bitmap24_CreateColor(bmp.Width, bmp.Height, tcol);
  bmp.BeginUpdate(False);
  Result.BeginUpdate(False);
  rawSrc := bmp.RawImage;
  rawDst := Result.RawImage;
  accSrc := InitRawAccess(rawSrc, bmp.Width, bmp.Height);
  accDst := InitRawAccess(rawDst, Result.Width, Result.Height);
  tcolMask := tcol and $FFFFFF;
  if (accSrc.Data <> nil) and (accDst.Data <> nil) and (accSrc.BytesPerPixel >= 3) and (accDst.BytesPerPixel >= 3) then
  begin
    for y := 0 to bmp.Height - 1 do
    begin
      pSrc := RawRowPtr(accSrc, y);
      pDst := RawRowPtr(accDst, y);
      for x := 0 to bmp.Width - 1 do
      begin
        pix := ReadRawARGB(accSrc, pSrc);
        col := Color_ARGBToColor(pix) and $FFFFFF;
        if (not trans) or (col <> tcolMask) then
        begin
          hsv := Color_ARGBToHSV(pix);
          if val > 0 then
            hsv.v := hsv.v + (val * (255 - hsv.v)) div 255
          else
            hsv.v := (hsv.v * (val + 255)) div 255;
          WriteRawARGB(accDst, pDst, Color_HSVToARGB(hsv));
        end;
        Inc(pSrc, accSrc.BytesPerPixel);
        Inc(pDst, accDst.BytesPerPixel);
      end;
    end;
  end;
  Result.EndUpdate(False);
  bmp.EndUpdate(False);
end;

function Bitmap24_ChangeSaturation(bmp: TBitmap; val: Integer; trans: Boolean): TBitmap;
var
  tcol: TColor;
  tcolMask, col: Integer;
  rawSrc, rawDst: TRawImage;
  accSrc, accDst: TRawPixelAccess;
  pSrc, pDst: PByte;
  pix: TARGB;
  hsv: THSV;
  x, y: Integer;
begin
  Result := nil;
  if not IsValidBitmap(bmp, 'Bitmap24_ChangeSaturation') then Exit;
  val := 2 * (val - 128) + 1;
  tcol := Bitmap24_TransparentColor(bmp);
  Result := Bitmap24_CreateColor(bmp.Width, bmp.Height, tcol);
  bmp.BeginUpdate(False);
  Result.BeginUpdate(False);
  rawSrc := bmp.RawImage;
  rawDst := Result.RawImage;
  accSrc := InitRawAccess(rawSrc, bmp.Width, bmp.Height);
  accDst := InitRawAccess(rawDst, Result.Width, Result.Height);
  tcolMask := tcol and $FFFFFF;
  if (accSrc.Data <> nil) and (accDst.Data <> nil) and (accSrc.BytesPerPixel >= 3) and (accDst.BytesPerPixel >= 3) then
  begin
    for y := 0 to bmp.Height - 1 do
    begin
      pSrc := RawRowPtr(accSrc, y);
      pDst := RawRowPtr(accDst, y);
      for x := 0 to bmp.Width - 1 do
      begin
        pix := ReadRawARGB(accSrc, pSrc);
        col := Color_ARGBToColor(pix) and $FFFFFF;
        if (not trans) or (col <> tcolMask) then
        begin
          hsv := Color_ARGBToHSV(pix);
          if val > 0 then
            hsv.s := hsv.s + (val * (255 - hsv.s)) div 255
          else
            hsv.s := (hsv.s * (val + 255)) div 255;
          WriteRawARGB(accDst, pDst, Color_HSVToARGB(hsv));
        end;
        Inc(pSrc, accSrc.BytesPerPixel);
        Inc(pDst, accDst.BytesPerPixel);
      end;
    end;
  end;
  Result.EndUpdate(False);
  bmp.EndUpdate(False);
end;

function Bitmap24_Fade(bmp: TBitmap; col: TColor; val: Integer; trans: Boolean): TBitmap;
var
  tcol: TColor;
  tcolMask, pcol: Integer;
  temp: TBitmap;
  raw: TRawImage;
  acc: TRawPixelAccess;
  p: PByte;
  argbCol: TARGB;
  x, y: Integer;
begin
  Result := nil;
  if not IsValidBitmap(bmp, 'Bitmap24_Fade') then Exit;
  tcol := Bitmap24_TransparentColor(bmp);
  temp := Bitmap24_CreateCopy(bmp);
  argbCol := Color_ColorToARGB(col);
  temp.BeginUpdate(False);
  raw := temp.RawImage;
  acc := InitRawAccess(raw, temp.Width, temp.Height);
  tcolMask := tcol and $FFFFFF;
  if (acc.Data <> nil) and (acc.BytesPerPixel >= 3) then
  begin
    for y := 0 to temp.Height - 1 do
    begin
      p := RawRowPtr(acc, y);
      for x := 0 to temp.Width - 1 do
      begin
        pcol := Color_ARGBToColor(ReadRawARGB(acc, p)) and $FFFFFF;
        if (not trans) or (pcol <> tcolMask) then
          WriteRawARGB(acc, p, argbCol);
        Inc(p, acc.BytesPerPixel);
      end;
    end;
  end;
  temp.EndUpdate(False);
  Result := Bitmap24_Morph(bmp, temp, val, trans);
  temp.Free;
end;

procedure FillMask(bmp: TBitmap; col: TColor; x, y, size, val: Integer);
var
  v1, v2, v3, size2: Integer;
begin
  if val = 0 then Exit;
  if size = 1 then
  begin
    bmp.Canvas.Pixels[x, y] := col;
    Exit;
  end;
  v1 := val div 4;
  if (val mod 4) > 0 then Inc(v1);
  v2 := val div 4;
  if (val mod 4) > 1 then Inc(v2);
  v3 := val div 4;
  if (val mod 4) > 2 then Inc(v3);
  size2 := size div 2;
  FillMask(bmp, col, x, y, size2, v1);
  FillMask(bmp, col, x + size2, y + size2, size2, v2);
  FillMask(bmp, col, x + size2, y, size2, v3);
  FillMask(bmp, col, x, y + size2, size2, val div 4);
end;

function CreateMask(col1, col2: TColor; val: Integer): TBitmap;
begin
  Result := TBitmap.Create;
  Result.PixelFormat := pf24bit;
  Result.Width := 16;
  Result.Height := 16;
  Result.Canvas.Brush.Color := col1;
  Result.Canvas.FillRect(Rect(0, 0, 16, 16));
  FillMask(Result, col2, 0, 0, 16, val);
  Result.TransparentColor := col1;
  Result.Transparent := True;
end;

function Bitmap24_Transparency(bmp: TBitmap; val: Integer): TBitmap;
var
  tcol, col1: TColor;
  mask: TBitmap;
  i, j: Integer;
begin
  Result := nil;
  if not IsValidBitmap(bmp, 'Bitmap24_Transparency') then Exit;
  Result := Bitmap24_CreateCopy(bmp);
  if val > 0 then
  begin
    tcol := Bitmap24_TransparentColor(bmp) and $FFFFFF;
    if tcol = $FFFFFF then
      col1 := 0
    else
      col1 := $FFFFFF;
    mask := CreateMask(col1, tcol, val);
    for i := 0 to Result.Width div 16 do
      for j := 0 to Result.Height div 16 do
        Result.Canvas.Draw(16 * i, 16 * j, mask);
    mask.Free;
  end;
end;

function Bitmap24_ChangeColor(bmp: TBitmap; oldcol, newcol: TColor): TBitmap;
var
  raw: TRawImage;
  acc: TRawPixelAccess;
  p: PByte;
  argbNew: TARGB;
  oldMask: Integer;
  x, y: Integer;
begin
  Result := nil;
  if not IsValidBitmap(bmp, 'Bitmap24_Fade') then Exit;
  Result := Bitmap24_CreateCopy(bmp);
  argbNew := Color_ColorToARGB(newcol);
  Result.BeginUpdate(False);
  raw := Result.RawImage;
  acc := InitRawAccess(raw, Result.Width, Result.Height);
  oldMask := oldcol and $FFFFFF;
  if (acc.Data <> nil) and (acc.BytesPerPixel >= 3) then
  begin
    for y := 0 to Result.Height - 1 do
    begin
      p := RawRowPtr(acc, y);
      for x := 0 to Result.Width - 1 do
      begin
        if (Color_ARGBToColor(ReadRawARGB(acc, p)) and $FFFFFF) = oldMask then
          WriteRawARGB(acc, p, argbNew);
        Inc(p, acc.BytesPerPixel);
      end;
    end;
  end;
  Result.EndUpdate(False);
end;

function Bitmap24_Filter(bmp: TBitmap; fw, fh: Integer; filter: array of Real; trans: Boolean): TBitmap;
var
  tcol: TColor;
  sl1, sl2: TScanLines24;
  x, y, fx, fy, sx, sy: Integer;
  wsum, cnt, tcnt, rr, gg, bb, w: Double;
  rgb: TRGB;
begin
  Result := nil;
  if not IsValidBitmap(bmp, 'Bitmap24_Filter') then Exit;
  tcol := Bitmap24_TransparentColor(bmp);
  Result := Bitmap24_CreateColor(bmp.Width, bmp.Height, tcol);
  sl1 := CopyBitmapToByteArray(bmp);
  sl2 := CopyBitmapToByteArray(Result);
  for y := 0 to Result.Height - 1 do
  begin
    for x := 0 to Result.Width - 1 do
    begin
      wsum := 0;
      cnt := 0;
      tcnt := 0;
      rr := 0;
      gg := 0;
      bb := 0;
      for fy := 0 to fh - 1 do
      begin
        for fx := 0 to fw - 1 do
        begin
          sx := x + fx - (fw div 2);
          sy := y + fy - (fh div 2);
          if (sy >= 0) and (sy < bmp.Height) and (sx >= 0) and (sx < bmp.Width) then
          begin
            rgb := sl1.ScanLine[sy]^[sx];
            if trans and (Color_RGBToColor(rgb) = (tcol and $FFFFFF)) then
              tcnt := tcnt + 1.0
            else
            begin
              cnt := cnt + 1.0;
              w := filter[fx + fw * fy];
              wsum := wsum + w;
              rr := rr + rgb.r * w;
              gg := gg + rgb.g * w;
              bb := bb + rgb.b * w;
            end;
          end;
        end;
      end;
      if (wsum > 0) and (cnt >= tcnt) then
      begin
        sl2.ScanLine[y]^[x].r := Round(rr / wsum);
        sl2.ScanLine[y]^[x].g := Round(gg / wsum);
        sl2.ScanLine[y]^[x].b := Round(bb / wsum);
      end;
    end;
  end;
  sl2.Free;
  sl1.Free;
end;

function Bitmap24_Blur(bmp: TBitmap; rad: Integer; trans: Boolean): TBitmap;
var
  filter: array of Real;
  i, n: Integer;
begin
  n := (2 * rad + 1) * (2 * rad + 1);
  SetLength(filter, n);
  for i := 0 to n - 1 do
    filter[i] := 1.0;
  Result := Bitmap24_Filter(bmp, 2 * rad + 1, 2 * rad + 1, filter, trans);
end;

function Bitmap24_Overlay(bmp1, bmp2: TBitmap; val: Integer): TBitmap;
var
  temp: TBitmap;
begin
  Result := nil;
  if not IsValidBitmap(bmp1, 'Bitmap24_Overlay1') then Exit;
  if not IsValidBitmap(bmp2, 'Bitmap24_Overlay2') then Exit;
  Result := Bitmap24_CreateCopy(bmp1);
  temp := Bitmap24_Transparency(bmp2, val);
  temp.Transparent := True;
  Result.Canvas.Draw(0, 0, temp);
  temp.Free;
end;

function Bitmap24_Morph(bmp1, bmp2: TBitmap; val: Integer; trans: Boolean): TBitmap;
var
  tcol1, tcol2: TColor;
  tcol1Mask, tcol2Mask, c1, c2, col: Integer;
  raw1, raw2, rawDst: TRawImage;
  acc1, acc2, accDst: TRawPixelAccess;
  p1, p2, pDst: PByte;
  x, y: Integer;
begin
  Result := nil;
  if not IsValidBitmap(bmp1, 'Bitmap24_Morph1') then Exit;
  if not IsValidBitmap(bmp2, 'Bitmap24_Morph2') then Exit;
  tcol1 := Bitmap24_TransparentColor(bmp1);
  tcol2 := Bitmap24_TransparentColor(bmp2);
  Result := Bitmap24_CreateColor(bmp1.Width, bmp1.Height, tcol1);
  bmp1.BeginUpdate(False);
  bmp2.BeginUpdate(False);
  Result.BeginUpdate(False);
  raw1 := bmp1.RawImage;
  raw2 := bmp2.RawImage;
  rawDst := Result.RawImage;
  acc1 := InitRawAccess(raw1, bmp1.Width, bmp1.Height);
  acc2 := InitRawAccess(raw2, bmp2.Width, bmp2.Height);
  accDst := InitRawAccess(rawDst, Result.Width, Result.Height);
  tcol1Mask := tcol1 and $FFFFFF;
  tcol2Mask := tcol2 and $FFFFFF;
  if (acc1.Data <> nil) and (acc2.Data <> nil) and (accDst.Data <> nil) and
     (acc1.BytesPerPixel >= 3) and (acc2.BytesPerPixel >= 3) and (accDst.BytesPerPixel >= 3) then
  begin
    for y := 0 to bmp1.Height - 1 do
    begin
      p1 := RawRowPtr(acc1, y);
      if y < bmp2.Height then
        p2 := RawRowPtr(acc2, y)
      else
        p2 := nil;
      pDst := RawRowPtr(accDst, y);
      for x := 0 to bmp1.Width - 1 do
      begin
        c1 := Color_ARGBToColor(ReadRawARGB(acc1, p1)) and $FFFFFF;
        if (p2 <> nil) and (x < bmp2.Width) then
          c2 := Color_ARGBToColor(ReadRawARGB(acc2, p2)) and $FFFFFF
        else
          c2 := tcol2Mask;
        if ((not trans) or (c1 <> tcol1Mask) or (val >= 128)) and
           ((not trans) or (c2 <> tcol2Mask) or (val <= 128)) and
           ((not trans) or (c1 <> tcol1Mask) or (c2 <> tcol2Mask)) then
        begin
          if trans and (c1 = tcol1Mask) then
            col := c2
          else if trans and (c2 = tcol2Mask) then
            col := c1
          else
            col := Color_Merge(c1, c2, val / 256);
          WriteRawARGB(accDst, pDst, Color_ColorToARGB(col));
        end;
        Inc(p1, acc1.BytesPerPixel);
        if p2 <> nil then
          Inc(p2, acc2.BytesPerPixel);
        Inc(pDst, accDst.BytesPerPixel);
      end;
    end;
  end;
  Result.EndUpdate(False);
  bmp1.EndUpdate(False);
  bmp2.EndUpdate(False);
end;

function Bitmap24_Outline(bmp: TBitmap; col: TColor; inside, remove: Boolean): TBitmap;
var
  tcol: TColor;
  tcolMask, curCol: Integer;
  argbCol: TARGB;
  rawSrc, rawDst: TRawImage;
  accSrc, accDst: TRawPixelAccess;
  x, y, xx, yy, cntTrans, cntOpaque: Integer;
  y0, y1, x0, x1: Integer;
begin
  Result := nil;
  if not IsValidBitmap(bmp, 'Bitmap24_Outline') then Exit;
  argbCol := Color_ColorToARGB(col);
  tcol := Bitmap24_TransparentColor(bmp);
  tcolMask := tcol and $FFFFFF;
  if remove then
    Result := Bitmap24_CreateColor(bmp.Width, bmp.Height, tcol)
  else
    Result := Bitmap24_CreateCopy(bmp);
  bmp.BeginUpdate(False);
  Result.BeginUpdate(False);
  rawSrc := bmp.RawImage;
  rawDst := Result.RawImage;
  accSrc := InitRawAccess(rawSrc, bmp.Width, bmp.Height);
  accDst := InitRawAccess(rawDst, Result.Width, Result.Height);
  if (accSrc.Data <> nil) and (accDst.Data <> nil) and (accSrc.BytesPerPixel >= 3) and (accDst.BytesPerPixel >= 3) then
  begin
    for y := 0 to bmp.Height - 1 do
    begin
      y0 := y - 1;
      if y0 < 0 then y0 := 0;
      y1 := y + 1;
      if y1 > bmp.Height - 1 then y1 := bmp.Height - 1;
      for x := 0 to bmp.Width - 1 do
      begin
        cntTrans := 0;
        cntOpaque := 0;
        x0 := x - 1;
        if x0 < 0 then x0 := 0;
        x1 := x + 1;
        if x1 > bmp.Width - 1 then x1 := bmp.Width - 1;
        for yy := y0 to y1 do
        begin
          for xx := x0 to x1 do
          begin
            if (Color_ARGBToColor(ReadRawARGB(accSrc, RawRowPtr(accSrc, yy) + xx * accSrc.BytesPerPixel)) and $FFFFFF) = tcolMask then
              Inc(cntTrans)
            else
              Inc(cntOpaque);
          end;
        end;
        curCol := Color_ARGBToColor(ReadRawARGB(accSrc, RawRowPtr(accSrc, y) + x * accSrc.BytesPerPixel)) and $FFFFFF;
        if inside and (curCol <> tcolMask) and (cntTrans > 0) then
          WriteRawARGB(accDst, RawRowPtr(accDst, y) + x * accDst.BytesPerPixel, argbCol);
        if (not inside) and (curCol = tcolMask) and (cntOpaque > 0) then
          WriteRawARGB(accDst, RawRowPtr(accDst, y) + x * accDst.BytesPerPixel, argbCol);
      end;
    end;
  end;
  Result.EndUpdate(False);
  bmp.EndUpdate(False);
end;

function Bitmap24_BoundingBox(bmp: TBitmap): TRect;
var
  raw: TRawImage;
  acc: TRawPixelAccess;
  tcol, col: Integer;
  row, p: PByte;
  x, y: Integer;
begin
  Result := Rect(0, 0, 0, 0);
  if not IsValidBitmap(bmp, 'Bitmap24_BoundingBox') then Exit;
  tcol := Bitmap24_TransparentColor(bmp) and $FFFFFF;
  Result := Rect(bmp.Width - 1, bmp.Height - 1, 0, 0);
  bmp.BeginUpdate(False);
  raw := bmp.RawImage;
  acc := InitRawAccess(raw, bmp.Width, bmp.Height);
  if (acc.Data <> nil) and (acc.BytesPerPixel >= 3) then
  begin
    for y := 0 to bmp.Height - 1 do
    begin
      row := RawRowPtr(acc, y);
      p := row;
      for x := 0 to bmp.Width - 1 do
      begin
        if acc.BytesPerPixel = 3 then
          col := Color_RGBToColor(ReadRawRGB(acc, p)) and $FFFFFF
        else
          col := Color_ARGBToColor(ReadRawARGB(acc, p)) and $FFFFFF;
        if col <> tcol then
        begin
          if x < Result.Left then Result.Left := x;
          if x > Result.Right then Result.Right := x;
          if y < Result.Top then Result.Top := y;
          if y > Result.Bottom then Result.Bottom := y;
        end;
        Inc(p, acc.BytesPerPixel);
      end;
    end;
  end;
  bmp.EndUpdate(False);
end;

function Encode_Compressed(bmp: TBitmap; strm: CStream): Boolean;
var
  mem: TMemoryStream;
begin
  Result := True;
  mem := TMemoryStream.Create;
  try
    bmp.SaveToStream(mem);
    strm.WriteStreamC(mem);
  except
    Result := False;
  end;
  mem.Free;
end;

function Decode_Compressed(strm: CStream): TBitmap;
var
  mem: TMemoryStream;
begin
  Result := TBitmap.Create;
  mem := strm.ReadStreamC;
  try
    Result.LoadFromStream(mem);
  except
    Result.Free;
    Result := nil;
  end;
  mem.Free;
end;

procedure Bitmap24_SaveToStream(bmp: TBitmap; strm: CStream);
var
  val: Integer;
begin
  if bmp = nil then
  begin
    val := -1;
    strm.WriteBuffer(val, 4);
  end
  else
  begin
    if not IsValidBitmap(bmp, 'Bitmap24_SaveToStream') then Exit;
    val := 10;
    strm.WriteBuffer(val, 4);
    Encode_Compressed(bmp, strm);
  end;
end;

function Bitmap24_LoadFromStream(strm: CStream): TBitmap;
var
  val: Integer;
begin
  Result := nil;
  strm.ReadBuffer(val, 4);
  if val = -1 then Exit;
  Result := Decode_Compressed(strm);
end;

end.
