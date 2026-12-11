unit Font_Class;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Types, Graphics, Support_Stream;

type
  CFont = class(TObject)
  private
    ffirst: Integer;
    flast: Integer;
    dx: array[0..255] of Integer;
    dy: array[0..255] of Integer;
    dw: array[0..255] of Integer;
    dh: array[0..255] of Integer;
    ds: array[0..255] of Integer;
    doff: array[0..255] of Integer;
    duni: array[0..255] of Integer;
    mapw: Integer;
    maph: Integer;
    map: array of Byte;
    procedure ComputeMapSize(const order: array of Integer; count, padX, padY: Integer);
    procedure CreateFont;
    procedure SetFirst(val: Integer);
    procedure SetLast(val: Integer);
  public
    name: string;
    size: Integer;
    bold: Boolean;
    italic: Boolean;
    charset: Integer;
    aa: Integer;
    property first: Integer read ffirst write SetFirst;
    property last: Integer read flast write SetLast;
    constructor Create;
    destructor Destroy; override;
    procedure Clear;
    procedure Assign(fnt: CFont);
    function GetFont: TFont;
    function LoadFromStream(str: CStream): Boolean;
    function SaveToStream(str: CStream; exe: Boolean): Boolean;
  end;

function Font_CharsetToCodePage(cs: Integer): Cardinal;
function Font_ConvertToCharset(const s: string; fnt: CFont): string;

implementation

uses
  {$IFDEF WINDOWS}
  Windows,
  {$ENDIF}
  IntfGraphics, FPImage;

function Font_CharsetToCodePage(cs: Integer): Cardinal;
begin
  case cs of
    0:   Result := 1252;
    128: Result := 932;
    129: Result := 949;
    130: Result := 1361;
    134: Result := 936;
    136: Result := 950;
    161: Result := 1253;
    162: Result := 1254;
    163: Result := 1258;
    177: Result := 1255;
    178: Result := 1256;
    186: Result := 1257;
    204: Result := 1251;
    222: Result := 874;
    238: Result := 1250;
  else
    {$IFDEF WINDOWS}
    Result := GetACP;
    {$ELSE}
    Result := 1252;
    {$ENDIF}
  end;
end;

function Font_ConvertToCharset(const s: string; fnt: CFont): string;
{$IFDEF WINDOWS}
var
  cp: UINT;
  ws, wout: UnicodeString;
  mbLen, wLen: Integer;
  mb: AnsiString;
begin
  Result := s;
  if (fnt = nil) or (s = '') then
    Exit;
  cp := Font_CharsetToCodePage(fnt.charset);
  ws := UTF8Decode(s);
  mbLen := WideCharToMultiByte(cp, 0, PWideChar(ws), Length(ws), nil, 0, nil, nil);
  if mbLen <= 0 then
    Exit;
  SetLength(mb, mbLen);
  WideCharToMultiByte(cp, 0, PWideChar(ws), Length(ws), PAnsiChar(mb), mbLen, nil, nil);
  wLen := MultiByteToWideChar(cp, 0, PAnsiChar(mb), mbLen, nil, 0);
  if wLen <= 0 then
    Exit;
  SetLength(wout, wLen);
  MultiByteToWideChar(cp, 0, PAnsiChar(mb), mbLen, PWideChar(wout), wLen);
  Result := UTF8Encode(wout);
end;
{$ELSE}
begin
  Result := s;
end;
{$ENDIF}

{ CFont }

procedure CFont.ComputeMapSize(const order: array of Integer; count, padX, padY: Integer);
var
  tw, th, bestW, bestH: Integer;
  x, y, rowH, i, ch: Integer;
  shrinkWidth: Boolean;
begin
  tw := 2048;
  th := 2048;
  bestW := 2048;
  bestH := 2048;
  shrinkWidth := False;

  while (tw >= 16) and (th >= 16) do
  begin
    x := 0;
    y := 0;
    rowH := 0;
    for i := 0 to count - 1 do
    begin
      ch := order[i];
      if x + dw[ch] >= tw then
      begin
        x := 0;
        y := y + rowH + padY;
        rowH := 0;
      end;
      if dh[ch] > rowH then
        rowH := dh[ch];
      x := x + dw[ch] + padX;
    end;
    if y + rowH > th then
      Break;
    bestW := tw;
    bestH := th;
    if shrinkWidth then
    begin
      tw := tw shr 1;
      shrinkWidth := False;
    end
    else
    begin
      th := th shr 1;
      shrinkWidth := True;
    end;
  end;

  mapw := bestW;
  maph := bestH;
end;

procedure CFont.CreateFont;
{$IFDEF WINDOWS}
var
  bmp: Graphics.TBitmap;
  f: Graphics.TFont;
  dc: HDC;
  tm: TTextMetricW;
  mat2: TMat2;
  gm: TGlyphMetrics;
  fuFormat, cp: UINT;
  cjBuffer, reqSize: DWORD;
  spaceIncX: Integer;
  ch, i, j, tmp: Integer;
  mbCh: AnsiChar;
  wCh: WideChar;
  order: array of Integer;
  orderCount: Integer;
  buf: PByte;
  curX, curY, rowH: Integer;
  scale, gx, gy, rowStride, bitsLeft: Integer;
  srcByte, dstVal: Integer;
  srcRow, srcPtr: PByte;
  dstY, dstIdx: Integer;
begin
  FillChar(dx, SizeOf(dx), 0);
  FillChar(dy, SizeOf(dy), 0);
  FillChar(dw, SizeOf(dw), 0);
  FillChar(dh, SizeOf(dh), 0);
  FillChar(ds, SizeOf(ds), 0);
  FillChar(doff, SizeOf(doff), 0);
  FillChar(duni, SizeOf(duni), 0);

  bmp := Graphics.TBitmap.Create;
  try
    bmp.PixelFormat := pf24bit;
    f := GetFont;
    try
      bmp.Canvas.Font.Assign(f);
    finally
      f.Free;
    end;

    dc := bmp.Canvas.Handle;
    FillChar(tm, SizeOf(tm), 0);
    if not GetTextMetricsW(dc, @tm) then
    begin
      mapw := 16;
      maph := 16;
      SetLength(map, mapw * maph);
      FillChar(map[0], mapw * maph, 0);
      Exit;
    end;

    FillChar(mat2, SizeOf(mat2), 0);
    mat2.eM11.value := 1;
    mat2.eM22.value := 1;

    case aa of
      0: fuFormat := GGO_BITMAP;
      1: fuFormat := GGO_GRAY2_BITMAP;
      2: fuFormat := GGO_GRAY4_BITMAP;
      3: fuFormat := GGO_GRAY8_BITMAP;
    else
      fuFormat := GGO_BITMAP;
    end;

    cjBuffer := $100000;
    spaceIncX := 0;
    cp := Font_CharsetToCodePage(charset);

    for ch := ffirst to flast do
    begin
      if ch <> 0 then
      begin
        mbCh := AnsiChar(Byte(ch));
        wCh := #0;
        MultiByteToWideChar(cp, 0, @mbCh, 1, @wCh, 1);
        duni[ch] := Ord(wCh);
      end
      else
        duni[ch] := 0;

      FillChar(gm, SizeOf(gm), 0);
      reqSize := GetGlyphOutlineW(dc, UINT(duni[ch]), fuFormat, gm, 0, nil, mat2);
      if (reqSize <> GDI_ERROR) and (reqSize > cjBuffer) then
        cjBuffer := reqSize;

      if ch = 32 then
      begin
        if gm.gmCellIncX <> 0 then
          spaceIncX := gm.gmCellIncX
        else if tm.tmMaxCharWidth <= tm.tmAveCharWidth then
          spaceIncX := tm.tmMaxCharWidth
        else
          spaceIncX := tm.tmAveCharWidth;
      end;

      dw[ch] := Integer(gm.gmBlackBoxX);
      dh[ch] := Integer(gm.gmBlackBoxY) + tm.tmAscent - gm.gmptGlyphOrigin.y;
      if gm.gmptGlyphOrigin.x < 0 then
        ds[ch] := gm.gmCellIncX - gm.gmptGlyphOrigin.x
      else
        ds[ch] := gm.gmCellIncX;
      doff[ch] := gm.gmptGlyphOrigin.x;
      dx[ch] := 0;
      dy[ch] := 0;

      if (reqSize = 0) or (reqSize = GDI_ERROR) then
      begin
        ds[ch] := 0;
        doff[ch] := 0;
        dw[ch] := 0;
        dh[ch] := 0;
      end;
    end;

    if dh[32] = 0 then
      dh[32] := tm.tmHeight;
    if dw[32] = 0 then
    begin
      if spaceIncX = 0 then
      begin
        FillChar(gm, SizeOf(gm), 0);
        GetGlyphOutlineW(dc, $20, fuFormat, gm, 0, nil, mat2);
        if gm.gmCellIncX <> 0 then
          spaceIncX := gm.gmCellIncX
        else if tm.tmMaxCharWidth <= tm.tmAveCharWidth then
          spaceIncX := tm.tmMaxCharWidth
        else
          spaceIncX := tm.tmAveCharWidth;
      end;
      dw[32] := spaceIncX;
      ds[32] := spaceIncX;
    end;

    // Collect characters in range and sort descending by bounding box area
    orderCount := 0;
    SetLength(order, flast - ffirst + 1);
    for ch := ffirst to flast do
    begin
      if (dw[ch] * dh[ch]) > 0 then
      begin
        order[orderCount] := ch;
        Inc(orderCount);
      end;
    end;

    for i := 0 to orderCount - 2 do
      for j := i + 1 to orderCount - 1 do
        if (dw[order[j]] * dh[order[j]]) > (dw[order[i]] * dh[order[i]]) then
        begin
          tmp := order[i];
          order[i] := order[j];
          order[j] := tmp;
        end;

    mapw := 2048;
    maph := 2048;
    ComputeMapSize(order, orderCount, 2, 2);

    SetLength(map, mapw * maph);
    if Length(map) > 0 then
      FillChar(map[0], Length(map), 0);

    case fuFormat of
      GGO_GRAY2_BITMAP: scale := 64;
      GGO_GRAY4_BITMAP: scale := 16;
      GGO_GRAY8_BITMAP: scale := 4;
    else
      scale := 0;
    end;

    GetMem(buf, cjBuffer);
    try
      curX := 0;
      curY := 0;
      rowH := 0;
      for i := 0 to orderCount - 1 do
      begin
        ch := order[i];
        if curX + dw[ch] >= mapw then
        begin
          curX := 0;
          curY := curY + rowH + 2;
          rowH := 0;
        end;

        FillChar(buf^, cjBuffer, 0);
        FillChar(gm, SizeOf(gm), 0);
        reqSize := GetGlyphOutlineW(dc, UINT(duni[ch]), fuFormat, gm, cjBuffer, buf, mat2);

        if dh[ch] > rowH then
          rowH := dh[ch];
        dx[ch] := curX;
        dy[ch] := curY;

        if (ch <> 32) and (reqSize > 0) and (reqSize <> GDI_ERROR) then
        begin
          if fuFormat = GGO_BITMAP then
          begin
            rowStride := ((dw[ch] + 31) and (not 31)) shr 3;
            srcRow := buf;
            for gy := 0 to Integer(gm.gmBlackBoxY) - 1 do
            begin
              dstY := tm.tmAscent - gm.gmptGlyphOrigin.y + curY + gy;
              if (dstY >= 0) and (dstY < maph) then
              begin
                srcPtr := srcRow;
                bitsLeft := 0;
                srcByte := 0;
                for gx := 0 to Integer(gm.gmBlackBoxX) - 1 do
                begin
                  if bitsLeft = 0 then
                  begin
                    srcByte := srcPtr^;
                    Inc(srcPtr);
                    bitsLeft := 8;
                  end;
                  if (curX + gx >= 0) and (curX + gx < mapw) then
                  begin
                    dstIdx := dstY * mapw + curX + gx;
                    if (srcByte and $80) <> 0 then
                      map[dstIdx] := 255
                    else
                      map[dstIdx] := 0;
                  end;
                  srcByte := srcByte shl 1;
                  Dec(bitsLeft);
                end;
              end;
              Inc(srcRow, rowStride);
            end;
          end
          else
          begin
            rowStride := (dw[ch] + 3) and (not 3);
            srcRow := buf;
            for gy := 0 to Integer(gm.gmBlackBoxY) - 1 do
            begin
              dstY := tm.tmAscent - gm.gmptGlyphOrigin.y + curY + gy;
              if (dstY >= 0) and (dstY < maph) then
              begin
                srcPtr := srcRow;
                for gx := 0 to Integer(gm.gmBlackBoxX) - 1 do
                begin
                  dstVal := scale * srcPtr^;
                  if dstVal > 255 then
                    dstVal := 255;
                  if (curX + gx >= 0) and (curX + gx < mapw) then
                    map[dstY * mapw + curX + gx] := Byte(dstVal);
                  Inc(srcPtr);
                end;
              end;
              Inc(srcRow, rowStride);
            end;
          end;
        end;

        curX := curX + dw[ch] + 2;
      end;
    finally
      FreeMem(buf);
    end;
  finally
    bmp.Free;
  end;
end;
{$ELSE}
var
  bmp: Graphics.TBitmap;
  f: Graphics.TFont;
  img: TLazIntfImage;
  x, y, h, i: Integer;
  c: TFPColor;
begin
  FillChar(dx, SizeOf(dx), 0);
  FillChar(dy, SizeOf(dy), 0);
  FillChar(dw, SizeOf(dw), 0);
  FillChar(dh, SizeOf(dh), 0);
  FillChar(ds, SizeOf(ds), 0);
  FillChar(doff, SizeOf(doff), 0);

  bmp := Graphics.TBitmap.Create;
  try
    bmp.PixelFormat := pf24bit;
    f := GetFont;
    try
      bmp.Canvas.Font.Assign(f);
    finally
      f.Free;
    end;

    mapw := 64;
    repeat
      mapw := mapw * 2;
      x := 0;
      y := 0;
      h := bmp.Canvas.TextHeight('Ag');
      for i := ffirst to flast do
      begin
        dw[i] := bmp.Canvas.TextWidth(Chr(i));
        if italic then
          dw[i] := dw[i] + (h div 2) + 1;
        ds[i] := dw[i];
        doff[i] := 0;
        dh[i] := h;
        if (x > 0) and (x + dw[i] >= mapw) then
        begin
          x := 0;
          y := y + h + 4;
        end;
        dx[i] := x;
        dy[i] := y;
        x := x + dw[i] + 8;
      end;
      maph := y + h;
    until maph <= mapw;

    SetLength(map, mapw * maph);
    bmp.Width := mapw;
    bmp.Height := maph;
    bmp.Canvas.Brush.Color := clBlack;
    bmp.Canvas.Brush.Style := bsSolid;
    bmp.Canvas.FillRect(Rect(0, 0, mapw, maph));
    bmp.Canvas.Font.Color := clWhite;
    bmp.Canvas.Brush.Style := bsClear;
    for i := ffirst to flast do
      bmp.Canvas.TextOut(dx[i], dy[i], Chr(i));

    img := bmp.CreateIntfImage;
    try
      for y := 0 to maph - 1 do
        for x := 0 to mapw - 1 do
        begin
          c := img.Colors[x, y];
          map[x + y * mapw] := Byte((Integer(c.red shr 8) + Integer(c.green shr 8) + Integer(c.blue shr 8)) div 3);
        end;
    finally
      img.Free;
    end;
  finally
    bmp.Free;
  end;
end;
{$ENDIF}

function CFont.GetFont: TFont;
begin
  Result := Graphics.TFont.Create;
  Result.Name := name;
  Result.Size := size;
  Result.CharSet := TFontCharSet(charset);
  Result.Style := [];
  if bold then
    Result.Style := Result.Style + [fsBold];
  if italic then
    Result.Style := Result.Style + [fsItalic];
end;

procedure CFont.SetFirst(val: Integer);
begin
  if val <= 0 then
    ffirst := 0
  else
    ffirst := val;
end;

procedure CFont.SetLast(val: Integer);
begin
  if val >= 255 then
    flast := 255
  else
    flast := val;
end;

constructor CFont.Create;
begin
  inherited Create;
  Clear;
end;

destructor CFont.Destroy;
begin
  SetLength(map, 0);
  inherited Destroy;
end;

procedure CFont.Clear;
begin
  name := 'Arial';
  size := 12;
  bold := False;
  italic := False;
  ffirst := 32;
  flast := 127;
  charset := 1;
  aa := 3;
end;

procedure CFont.Assign(fnt: CFont);
begin
  Clear;
  if fnt = nil then
    Exit;
  name := fnt.name;
  size := fnt.size;
  bold := fnt.bold;
  italic := fnt.italic;
  ffirst := fnt.ffirst;
  flast := fnt.flast;
  charset := fnt.charset;
  aa := fnt.aa;
end;

function CFont.LoadFromStream(str: CStream): Boolean;
var
  ver, val: Integer;
begin
  Result := False;
  Clear;
  ver := str.ReadInteger;
  if (ver <> 540) and (ver <> 800) then
    Exit;
  name := str.ReadString;
  size := str.ReadInteger;
  bold := str.ReadBoolean;
  italic := str.ReadBoolean;
  val := str.ReadInteger;
  charset := 1;
  aa := 3;
  if ((val shr 16) and $FF) <> 0 then
    charset := (val shr 16) and $FF;
  if ((val shr 24) and $FF) <> 0 then
    aa := ((val shr 24) and $FF) - 1;
  ffirst := val and $FFFF;
  flast := str.ReadInteger;
  Result := True;
end;

function CFont.SaveToStream(str: CStream; exe: Boolean): Boolean;
var
  cs, packedVal, i: Integer;
  mem: TMemoryStream;
begin
  str.WriteInteger(800);
  str.WriteString(name);
  str.WriteInteger(size);
  str.WriteBoolean(bold);
  str.WriteBoolean(italic);
  cs := charset;
  if cs = 1 then
    cs := 0;
  packedVal := ((aa + 1) shl 24) or (cs shl 16) or (ffirst and $FFFF);
  str.WriteInteger(packedVal);
  str.WriteInteger(flast and $FFFF);
  if exe then
  begin
    CreateFont;
    for i := 0 to 255 do
    begin
      str.WriteInteger(dx[i]);
      str.WriteInteger(dy[i]);
      str.WriteInteger(dw[i]);
      str.WriteInteger(dh[i]);
      str.WriteInteger(ds[i]);
      str.WriteInteger(doff[i]);
    end;
    str.WriteInteger(mapw);
    str.WriteInteger(maph);
    mem := TMemoryStream.Create;
    try
      if (mapw > 0) and (maph > 0) and (Length(map) >= mapw * maph) then
        mem.WriteBuffer(map[0], mapw * maph);
      str.WriteStream(mem);
    finally
      mem.Free;
    end;
    SetLength(map, 0);
  end;
  Result := True;
end;

end.
