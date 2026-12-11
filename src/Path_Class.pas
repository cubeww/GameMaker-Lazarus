unit Path_Class;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Math, Support_Stream;

type
  RWayPoint = record
    x: Real;
    y: Real;
    sp: Real;
  end;

  RInternalPoint = record
    x: Real;
    y: Real;
    sp: Real;
    l: Real;
  end;

  CPath = class(TObject)
  private
    fpoints: array of RWayPoint;
    fnumb: Integer;
    fkind: Integer;
    fclosed: Boolean;
    fprecision: Integer;
    ipoints: array of RInternalPoint;
    inumb: Integer;
    flength: Real;
    procedure SetKind(val: Integer);
    procedure SetClosed(val: Boolean);
    procedure SetPrecision(val: Integer);
    procedure ComputeLength;
    procedure AddInternalPoint(x, y, sp: Real);
    procedure ComputeLinear;
    procedure ComputeCurved;
    procedure ComputeInternal;
  public
    backroom: Integer;
    snapx: Integer;
    snapy: Integer;
    constructor Create;
    destructor Destroy; override;
    function GetPoint(n: Integer): RWayPoint;
    property numb: Integer read fnumb;
    property kind: Integer read fkind write SetKind;
    property closed: Boolean read fclosed write SetClosed;
    property precision: Integer read fprecision write SetPrecision;
    property length: Real read flength;
    property points[n: Integer]: RWayPoint read GetPoint;
    procedure Assign(pth: CPath);
    procedure Clear;
    function LoadFromStream(str: CStream): Boolean;
    function SaveToStream(str: CStream; exe: Boolean): Boolean;
    function AddPoint(x, y, sp: Real): Integer;
    procedure InsertPoint(n: Integer; x, y, sp: Real);
    procedure ChangePoint(n: Integer; x, y, sp: Real);
    procedure DeletePoint(n: Integer);
    procedure GetPosition(pos: Real; var x, y, sp: Real);
    function XPosition(pos: Real): Real;
    function YPosition(pos: Real): Real;
    function Speed(pos: Real): Real;
    procedure Center(var cx, cy: Real);
    procedure Reverse;
    procedure Mirror;
    procedure Flip;
    procedure Rotate(deg: Real);
    procedure Scale(sx, sy: Real);
    procedure Shift(dx, dy: Real);
    procedure Append(pth: CPath);
  end;

implementation

{ CPath }

function CPath.GetPoint(n: Integer): RWayPoint;
begin
  if (n >= 0) and (n < fnumb) then
    Result := fpoints[n]
  else
  begin
    Result.x := 0;
    Result.y := 0;
    Result.sp := 1;
  end;
end;

procedure CPath.SetKind(val: Integer);
begin
  if (val >= 0) and (val < 2) then
    fkind := val
  else
    fkind := 0;
  ComputeInternal;
end;

procedure CPath.SetClosed(val: Boolean);
begin
  fclosed := val;
  ComputeInternal;
end;

procedure CPath.SetPrecision(val: Integer);
begin
  if val < 0 then
    val := 0;
  if val > 8 then
    val := 8;
  fprecision := val;
  ComputeInternal;
end;

procedure CPath.ComputeLength;
var
  i: Integer;
  dx, dy: Real;
begin
  flength := 0;
  if inumb <= 0 then
    Exit;
  ipoints[0].l := 0;
  for i := 1 to inumb - 1 do
  begin
    dx := ipoints[i].x - ipoints[i - 1].x;
    dy := ipoints[i].y - ipoints[i - 1].y;
    flength := flength + Sqrt(dx * dx + dy * dy);
    ipoints[i].l := flength;
  end;
end;

procedure CPath.AddInternalPoint(x, y, sp: Real);
begin
  Inc(inumb);
  if System.Length(ipoints) < inumb then
    SetLength(ipoints, inumb + 10);
  ipoints[inumb - 1].x := x;
  ipoints[inumb - 1].y := y;
  ipoints[inumb - 1].sp := sp;
end;

procedure CPath.ComputeLinear;
var
  i: Integer;
begin
  inumb := 0;
  if fnumb <= 0 then
    Exit;
  for i := 0 to fnumb - 1 do
    AddInternalPoint(fpoints[i].x, fpoints[i].y, fpoints[i].sp);
  if fclosed then
    AddInternalPoint(fpoints[0].x, fpoints[0].y, fpoints[0].sp);
end;

procedure CPath.ComputeCurved;

  procedure HandlePiece(n: Integer; x1, y1, sp1, x2, y2, sp2, x3, y3, sp3: Real);
  var
    mx, my, msp: Real;
  begin
    if n = 0 then
      Exit;
    mx := (x2 + x1 + x2 + x3) / 4;
    my := (y2 + y1 + y2 + y3) / 4;
    msp := (sp2 + sp1 + sp2 + sp3) / 4;
    if (x2 - x1) * (x2 - x1) + (y2 - y1) * (y2 - y1) > 16 then
      HandlePiece(n - 1, x1, y1, sp1, (x1 + x2) / 2, (y1 + y2) / 2, (sp1 + sp2) / 2, mx, my, msp);
    AddInternalPoint(mx, my, msp);
    if (x2 - x3) * (x2 - x3) + (y2 - y3) * (y2 - y3) > 16 then
      HandlePiece(n - 1, mx, my, msp, (x2 + x3) / 2, (y2 + y3) / 2, (sp2 + sp3) / 2, x3, y3, sp3);
  end;

var
  n, i: Integer;
  p0, p1, p2: Integer;
  x1, y1, sp1, x3, y3, sp3: Real;
begin
  inumb := 0;
  if fnumb <= 0 then
    Exit;
  if not fclosed then
    AddInternalPoint(fpoints[0].x, fpoints[0].y, fpoints[0].sp);
  if fclosed then
    n := fnumb - 1
  else
    n := fnumb - 3;
  for i := 0 to n do
  begin
    p0 := i mod fnumb;
    p1 := (i + 1) mod fnumb;
    p2 := (i + 2) mod fnumb;
    x1 := (fpoints[p0].x + fpoints[p1].x) / 2;
    y1 := (fpoints[p0].y + fpoints[p1].y) / 2;
    sp1 := (fpoints[p0].sp + fpoints[p1].sp) / 2;
    x3 := (fpoints[p2].x + fpoints[p1].x) / 2;
    y3 := (fpoints[p2].y + fpoints[p1].y) / 2;
    sp3 := (fpoints[p2].sp + fpoints[p1].sp) / 2;
    HandlePiece(fprecision, x1, y1, sp1,
      fpoints[p1].x, fpoints[p1].y, fpoints[p1].sp,
      x3, y3, sp3);
  end;
  if fclosed then
  begin
    if inumb > 0 then
      AddInternalPoint(ipoints[0].x, ipoints[0].y, ipoints[0].sp);
  end
  else
    AddInternalPoint(fpoints[fnumb - 1].x, fpoints[fnumb - 1].y, fpoints[fnumb - 1].sp);
end;

procedure CPath.ComputeInternal;
begin
  if fkind = 1 then
    ComputeCurved
  else
    ComputeLinear;
  ComputeLength;
end;

constructor CPath.Create;
begin
  inherited Create;
  fnumb := 0;
  fpoints := nil;
  inumb := 0;
  ipoints := nil;
  fkind := 0;
  fclosed := True;
  fprecision := 4;
  backroom := -1;
  snapx := 16;
  snapy := 16;
end;

destructor CPath.Destroy;
begin
  Clear;
  inherited Destroy;
end;

procedure CPath.Assign(pth: CPath);
var
  i: Integer;
begin
  if pth = nil then
  begin
    Clear;
    Exit;
  end;
  fkind := pth.fkind;
  fclosed := pth.fclosed;
  fprecision := pth.fprecision;
  backroom := pth.backroom;
  snapx := pth.snapx;
  snapy := pth.snapy;
  SetLength(fpoints, pth.fnumb);
  fnumb := pth.fnumb;
  for i := 0 to fnumb - 1 do
    fpoints[i] := pth.fpoints[i];
  ComputeInternal;
end;

procedure CPath.Clear;
begin
  fnumb := 0;
  SetLength(fpoints, 0);
  inumb := 0;
  SetLength(ipoints, 0);
  flength := 0;
end;

function CPath.LoadFromStream(str: CStream): Boolean;
var
  ver, i: Integer;
begin
  Result := False;
  ver := str.ReadInteger;
  if (ver <> 420) and (ver <> 530) then
    Exit;
  fkind := str.ReadInteger;
  if ver = 420 then
    fclosed := str.ReadInteger = 2
  else
    fclosed := str.ReadBoolean;
  fprecision := str.ReadInteger;
  if ver = 420 then
  begin
    backroom := -1;
    snapx := 16;
    snapy := 16;
  end
  else
  begin
    backroom := str.ReadInteger;
    snapx := str.ReadInteger;
    snapy := str.ReadInteger;
  end;
  fnumb := str.ReadInteger;
  SetLength(fpoints, fnumb);
  for i := 0 to fnumb - 1 do
  begin
    fpoints[i].x := str.ReadReal;
    fpoints[i].y := str.ReadReal;
    fpoints[i].sp := str.ReadReal;
  end;
  ComputeInternal;
  Result := True;
end;

function CPath.SaveToStream(str: CStream; exe: Boolean): Boolean;
var
  i: Integer;
begin
  str.WriteInteger(530);
  str.WriteInteger(fkind);
  str.WriteBoolean(fclosed);
  str.WriteInteger(fprecision);
  if not exe then
  begin
    str.WriteInteger(backroom);
    str.WriteInteger(snapx);
    str.WriteInteger(snapy);
  end;
  str.WriteInteger(fnumb);
  for i := 0 to fnumb - 1 do
  begin
    str.WriteReal(fpoints[i].x);
    str.WriteReal(fpoints[i].y);
    str.WriteReal(fpoints[i].sp);
  end;
  Result := True;
end;

function CPath.AddPoint(x, y, sp: Real): Integer;
begin
  InsertPoint(fnumb, x, y, sp);
  Result := fnumb - 1;
end;

procedure CPath.InsertPoint(n: Integer; x, y, sp: Real);
var
  i: Integer;
begin
  if (n < 0) or (n > fnumb) then
    Exit;
  Inc(fnumb);
  if System.Length(fpoints) < fnumb then
    SetLength(fpoints, fnumb + 5);
  for i := fnumb - 1 downto n + 1 do
    fpoints[i] := fpoints[i - 1];
  fpoints[n].x := x;
  fpoints[n].y := y;
  fpoints[n].sp := sp;
  ComputeInternal;
end;

procedure CPath.ChangePoint(n: Integer; x, y, sp: Real);
begin
  if (n < 0) or (n >= fnumb) then
    Exit;
  fpoints[n].x := x;
  fpoints[n].y := y;
  fpoints[n].sp := sp;
  ComputeInternal;
end;

procedure CPath.DeletePoint(n: Integer);
var
  i: Integer;
begin
  if (n < 0) or (n >= fnumb) then
    Exit;
  for i := n to fnumb - 2 do
    fpoints[i] := fpoints[i + 1];
  Dec(fnumb);
  ComputeInternal;
end;

procedure CPath.GetPosition(pos: Real; var x, y, sp: Real);
var
  i: Integer;
  l, d: Real;
begin
  x := 0;
  y := 0;
  sp := 100;
  if inumb <= 0 then
    Exit;
  if (inumb = 1) or (flength = 0) then
  begin
    x := ipoints[0].x;
    y := ipoints[0].y;
    sp := ipoints[0].sp;
    Exit;
  end;
  if pos < 0 then
    pos := 0;
  if pos > 1 then
    pos := 1;
  if pos = 0 then
  begin
    x := ipoints[0].x;
    y := ipoints[0].y;
    sp := ipoints[0].sp;
    Exit;
  end;
  if pos = 1 then
  begin
    x := ipoints[inumb - 1].x;
    y := ipoints[inumb - 1].y;
    sp := ipoints[inumb - 1].sp;
    Exit;
  end;
  l := pos * flength;
  i := 0;
  while (i < inumb - 2) and (ipoints[i + 1].l <= l) do
    Inc(i);
  x := ipoints[i].x;
  y := ipoints[i].y;
  sp := ipoints[i].sp;
  l := l - ipoints[i].l;
  d := ipoints[i + 1].l - ipoints[i].l;
  if d <> 0 then
  begin
    x := x + (ipoints[i + 1].x - ipoints[i].x) * l / d;
    y := y + (ipoints[i + 1].y - ipoints[i].y) * l / d;
    sp := sp + (ipoints[i + 1].sp - ipoints[i].sp) * l / d;
  end;
end;

function CPath.XPosition(pos: Real): Real;
var
  x, y, sp: Real;
begin
  GetPosition(pos, x, y, sp);
  Result := x;
end;

function CPath.YPosition(pos: Real): Real;
var
  x, y, sp: Real;
begin
  GetPosition(pos, x, y, sp);
  Result := y;
end;

function CPath.Speed(pos: Real): Real;
var
  x, y, sp: Real;
begin
  GetPosition(pos, x, y, sp);
  Result := sp;
end;

procedure CPath.Center(var cx, cy: Real);
var
  minx, maxx, miny, maxy: Real;
  i: Integer;
begin
  minx := 100000000;
  maxx := -100000000;
  miny := 100000000;
  maxy := -100000000;
  for i := 0 to fnumb - 1 do
  begin
    if fpoints[i].x < minx then
      minx := fpoints[i].x;
    if fpoints[i].x > maxx then
      maxx := fpoints[i].x;
    if fpoints[i].y < miny then
      miny := fpoints[i].y;
    if fpoints[i].y > maxy then
      maxy := fpoints[i].y;
  end;
  cx := (maxx + minx) / 2;
  cy := (maxy + miny) / 2;
end;

procedure CPath.Reverse;
var
  i: Integer;
  p: RWayPoint;
begin
  if fnumb <= 1 then
    Exit;
  for i := 0 to (fnumb - 1) div 2 do
  begin
    p := fpoints[i];
    fpoints[i] := fpoints[fnumb - 1 - i];
    fpoints[fnumb - 1 - i] := p;
  end;
  ComputeInternal;
end;

procedure CPath.Mirror;
var
  cx, cy: Real;
  i: Integer;
begin
  Center(cx, cy);
  Shift(-cx, -cy);
  for i := 0 to fnumb - 1 do
    fpoints[i].x := -fpoints[i].x;
  Shift(cx, cy);
  ComputeInternal;
end;

procedure CPath.Flip;
var
  cx, cy: Real;
  i: Integer;
begin
  Center(cx, cy);
  Shift(-cx, -cy);
  for i := 0 to fnumb - 1 do
    fpoints[i].y := -fpoints[i].y;
  Shift(cx, cy);
  ComputeInternal;
end;

procedure CPath.Rotate(deg: Real);
var
  cx, cy, ang, px, py: Real;
  i: Integer;
begin
  Center(cx, cy);
  Shift(-cx, -cy);
  for i := 0 to fnumb - 1 do
  begin
    px := fpoints[i].x;
    py := fpoints[i].y;
    ang := deg * Pi / 180;
    fpoints[i].x := Cos(ang) * px + Sin(ang) * py;
    fpoints[i].y := Cos(ang) * py - Sin(ang) * px;
  end;
  Shift(cx, cy);
  ComputeInternal;
end;

procedure CPath.Scale(sx, sy: Real);
var
  cx, cy: Real;
  i: Integer;
begin
  Center(cx, cy);
  Shift(-cx, -cy);
  for i := 0 to fnumb - 1 do
  begin
    fpoints[i].x := sx * fpoints[i].x;
    fpoints[i].y := sy * fpoints[i].y;
  end;
  Shift(cx, cy);
  ComputeInternal;
end;

procedure CPath.Shift(dx, dy: Real);
var
  i: Integer;
begin
  for i := 0 to fnumb - 1 do
  begin
    fpoints[i].x := dx + fpoints[i].x;
    fpoints[i].y := dy + fpoints[i].y;
  end;
  ComputeInternal;
end;

procedure CPath.Append(pth: CPath);
var
  i: Integer;
begin
  if (pth = nil) or (pth.fnumb <= 0) then
    Exit;
  if System.Length(fpoints) < fnumb + pth.fnumb then
    SetLength(fpoints, fnumb + pth.fnumb);
  for i := 0 to pth.fnumb - 1 do
    fpoints[fnumb + i] := pth.fpoints[i];
  fnumb := fnumb + pth.fnumb;
  ComputeInternal;
end;

end.
