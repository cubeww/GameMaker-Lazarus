unit Sprite_Mask;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Types, Math, Support_Stream, BM32_Color, BM32_Bitmap;

type
  TMask = class(TObject)
  public
    width: Integer;
    height: Integer;
    mask: array of array of Boolean;
    bbox: TRect;

    constructor Create; overload;
    constructor Create(m: TMask); overload;
    constructor Create(bm: TBitmap32; bbmode: Integer; abbox: TRect;
      shape: Integer; alphatolerance: Integer); overload;
    destructor Destroy; override;

    procedure Clear;
    procedure Assign(m: TMask);
    procedure CreateFromBitmap(bm: TBitmap32; bbmode: Integer; abbox: TRect;
      shape: Integer; alphatolerance: Integer);
    procedure Merge(bm: TBitmap32; bbmode: Integer; abbox: TRect;
      shape: Integer; alphatolerance: Integer);
    procedure ComputeBoundingBox;
    function LoadFromStream(str: CStream): Boolean;
    function WriteToStream(str: CStream): Boolean;
    function SaveToStream(str: CStream): Boolean;
    function GetBitmap: TBitmap32;
    procedure Draw(bm: TBitmap32; x, y: Integer);
  end;

implementation

{ TMask }

constructor TMask.Create;
begin
  inherited Create;
  width := 0;
  height := 0;
  mask := nil;
  bbox := Rect(0, 0, 0, 0);
end;

constructor TMask.Create(m: TMask);
begin
  inherited Create;
  width := 0;
  height := 0;
  mask := nil;
  bbox := Rect(0, 0, 0, 0);
  Assign(m);
end;

constructor TMask.Create(bm: TBitmap32; bbmode: Integer; abbox: TRect;
  shape: Integer; alphatolerance: Integer);
begin
  inherited Create;
  width := 0;
  height := 0;
  mask := nil;
  bbox := Rect(0, 0, 0, 0);
  CreateFromBitmap(bm, bbmode, abbox, shape, alphatolerance);
end;

destructor TMask.Destroy;
begin
  Clear;
  inherited Destroy;
end;

procedure TMask.Clear;
var
  i: Integer;
begin
  for i := 0 to Length(mask) - 1 do
    SetLength(mask[i], 0);
  SetLength(mask, 0);
  width := 0;
  height := 0;
  bbox := Rect(0, 0, 0, 0);
end;

procedure TMask.Assign(m: TMask);
var
  x, y: Integer;
begin
  Clear;
  if m = nil then
    Exit;
  width := m.width;
  height := m.height;
  bbox := m.bbox;
  SetLength(mask, width);
  for x := 0 to width - 1 do
    SetLength(mask[x], height);
  for y := 0 to height - 1 do
    for x := 0 to width - 1 do
      mask[x][y] := m.mask[x][y];
end;

procedure TMask.CreateFromBitmap(bm: TBitmap32; bbmode: Integer; abbox: TRect;
  shape: Integer; alphatolerance: Integer);
var
  x, y, bl, bt, br, bb: Integer;
  mx, my, rx, ry: Double;
begin
  Clear;
  if (bm = nil) or (bm.Width <= 0) or (bm.Height <= 0) then
    Exit;

  width := bm.Width;
  height := bm.Height;

  if bbmode = 0 then
    bbox := bm.BoundingBox(alphatolerance)
  else if bbmode = 1 then
    bbox := Rect(0, 0, width - 1, height - 1)
  else
  begin
    bl := Max(0, abbox.Left);
    bt := Max(0, abbox.Top);
    br := Min(width - 1, abbox.Right);
    bb := Min(height - 1, abbox.Bottom);
    bbox := Rect(bl, bt, br, bb);
  end;

  SetLength(mask, width);
  for x := 0 to width - 1 do
    SetLength(mask[x], height);

  for y := 0 to height - 1 do
    for x := 0 to width - 1 do
      mask[x][y] := False;

  bl := Max(0, bbox.Left);
  bt := Max(0, bbox.Top);
  br := Min(width - 1, bbox.Right);
  bb := Min(height - 1, bbox.Bottom);

  case shape of
    0: // Precise
      begin
        for y := bt to bb do
          for x := bl to br do
            mask[x][y] := bm.Data[y * width + x].a > alphatolerance;
      end;

    1: // Rectangle
      begin
        for y := bt to bb do
          for x := bl to br do
            mask[x][y] := True;
      end;

    2: // Disk (ellipse)
      begin
        mx := (bbox.Left + bbox.Right) / 2.0;
        rx := mx - bbox.Left + 0.5;
        my := (bbox.Top + bbox.Bottom) / 2.0;
        ry := my - bbox.Top + 0.5;
        if (rx > 0.0) and (ry > 0.0) then
          for y := bt to bb do
            for x := bl to br do
              mask[x][y] := Sqr((x - mx) / rx) + Sqr((y - my) / ry) <= 1.0;
      end;

    3: // Diamond
      begin
        mx := (bbox.Left + bbox.Right) / 2.0;
        rx := mx - bbox.Left + 0.5;
        my := (bbox.Top + bbox.Bottom) / 2.0;
        ry := my - bbox.Top + 0.5;
        if (rx > 0.0) and (ry > 0.0) then
          for y := bt to bb do
            for x := bl to br do
              mask[x][y] := Abs((x - mx) / rx) + Abs((y - my) / ry) <= 1.0;
      end;
  end;
end;

procedure TMask.Merge(bm: TBitmap32; bbmode: Integer; abbox: TRect;
  shape: Integer; alphatolerance: Integer);
var
  m: TMask;
  x, y, maxW, maxH, bl, bt, br, bb: Integer;
  mx, my, rx, ry: Double;
begin
  m := TMask.Create(bm, bbmode, abbox, shape, alphatolerance);
  try
    if m.bbox.Left < bbox.Left then bbox.Left := m.bbox.Left;
    if m.bbox.Right > bbox.Right then bbox.Right := m.bbox.Right;
    if m.bbox.Top < bbox.Top then bbox.Top := m.bbox.Top;
    if m.bbox.Bottom > bbox.Bottom then bbox.Bottom := m.bbox.Bottom;

    if shape = 0 then
    begin
      maxH := Min(height, m.height);
      maxW := Min(width, m.width);
      for y := 0 to maxH - 1 do
        for x := 0 to maxW - 1 do
          mask[x][y] := mask[x][y] or m.mask[x][y];
    end
    else
    begin
      bl := Max(0, bbox.Left);
      bt := Max(0, bbox.Top);
      br := Min(width - 1, bbox.Right);
      bb := Min(height - 1, bbox.Bottom);

      if shape = 2 then
      begin
        mx := (bbox.Left + bbox.Right) / 2.0;
        rx := mx - bbox.Left + 0.5;
        my := (bbox.Top + bbox.Bottom) / 2.0;
        ry := my - bbox.Top + 0.5;
        if (rx > 0.0) and (ry > 0.0) then
          for y := bt to bb do
            for x := bl to br do
              mask[x][y] := Sqr((x - mx) / rx) + Sqr((y - my) / ry) < 1.0;
      end
      else if shape = 3 then
      begin
        mx := (bbox.Left + bbox.Right) / 2.0;
        rx := mx - bbox.Left + 0.5;
        my := (bbox.Top + bbox.Bottom) / 2.0;
        ry := my - bbox.Top + 0.5;
        if (rx > 0.0) and (ry > 0.0) then
          for y := bt to bb do
            for x := bl to br do
              mask[x][y] := Abs((x - mx) / rx) + Abs((y - my) / ry) < 1.0;
      end
      else
      begin
        for y := bt to bb do
          for x := bl to br do
            mask[x][y] := True;
      end;
    end;
  finally
    m.Free;
  end;
end;

procedure TMask.ComputeBoundingBox;
var
  x, y: Integer;
  found: Boolean;
begin
  if (width <= 0) or (height <= 0) then
  begin
    bbox := Rect(0, 0, 0, 0);
    Exit;
  end;
  bbox := Rect(width - 1, height - 1, 0, 0);
  found := False;
  for y := 0 to height - 1 do
  begin
    for x := 0 to width - 1 do
    begin
      if mask[x][y] then
      begin
        found := True;
        if x < bbox.Left then bbox.Left := x;
        if x > bbox.Right then bbox.Right := x;
        if y < bbox.Top then bbox.Top := y;
        if y > bbox.Bottom then bbox.Bottom := y;
      end;
    end;
  end;
  if not found then
    bbox := Rect(0, 0, 0, 0);
end;

function TMask.LoadFromStream(str: CStream): Boolean;
var
  ver, x, y: Integer;
begin
  Result := False;
  if str = nil then
    Exit;
  ver := str.ReadInteger;
  if ver <> 800 then
    Exit;
  Clear;
  width := str.ReadInteger;
  height := str.ReadInteger;
  bbox.Left := str.ReadInteger;
  bbox.Right := str.ReadInteger;
  bbox.Bottom := str.ReadInteger;
  bbox.Top := str.ReadInteger;
  SetLength(mask, width);
  for x := 0 to width - 1 do
    SetLength(mask[x], height);
  for y := 0 to height - 1 do
    for x := 0 to width - 1 do
      mask[x][y] := str.ReadBoolean;
  Result := True;
end;

function TMask.WriteToStream(str: CStream): Boolean;
var
  x, y: Integer;
begin
  Result := False;
  if str = nil then
    Exit;
  str.WriteInteger(800);
  str.WriteInteger(width);
  str.WriteInteger(height);
  str.WriteInteger(bbox.Left);
  str.WriteInteger(bbox.Right);
  str.WriteInteger(bbox.Bottom);
  str.WriteInteger(bbox.Top);
  for y := 0 to height - 1 do
    for x := 0 to width - 1 do
      str.WriteBoolean(mask[x][y]);
  Result := True;
end;

function TMask.SaveToStream(str: CStream): Boolean;
begin
  Result := WriteToStream(str);
end;

function TMask.GetBitmap: TBitmap32;
var
  x, y: Integer;
  cBack, cMask: TColor32;
begin
  cBack := MakeColor32(255, 255, 255, 128);
  cMask := MakeColor32(0, 0, 0, 128);
  Result := TBitmap32.Create(width, height, cBack);
  for y := 0 to height - 1 do
    for x := 0 to width - 1 do
      if mask[x][y] then
        Result.Data[y * width + x] := cMask;
end;

procedure TMask.Draw(bm: TBitmap32; x, y: Integer);
var
  mbm: TBitmap32;
begin
  if (bm = nil) or (width <= 0) or (height <= 0) then
    Exit;
  mbm := GetBitmap;
  try
    bm.Draw(x, y, mbm, bmBlend);
  finally
    mbm.Free;
  end;
end;

end.
