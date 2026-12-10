unit TimeLine_Class;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Support_Stream, Event_Class;

type
  CTimeLine = class(TObject)
  private
    fevents: array of CEvent;
    fsteps: array of Integer;
    fnumb: Integer;
    function GetEvent(n: Integer): CEvent;
    function GetStep(n: Integer): Integer;
    procedure Sort;
  public
    property numb: Integer read fnumb;
    property events[n: Integer]: CEvent read GetEvent;
    property steps[n: Integer]: Integer read GetStep;
    constructor Create;
    destructor Destroy; override;
    procedure Clear;
    procedure CleanUp;
    procedure Assign(tl: CTimeLine);
    function LoadFromStream(str: CStream): Boolean;
    function SaveToStream(str: CStream): Boolean;
    procedure Adjust(dsnd, dspr, dbgr, dpth, dscr, dobj, drm, dfnt, dtl: Integer);
    function Find(step: Integer): Integer;
    function Add(step: Integer): Integer;
    function Delete(step: Integer): Boolean;
    function Duplicate(oldstep, newstep: Integer): Integer;
    function Change(oldstep, newstep: Integer): Integer;
    procedure Shift(first, span, amount: Integer);
    procedure Merge(first, span: Integer);
  end;

implementation

function CTimeLine.GetEvent(n: Integer): CEvent;
begin
  Result := nil;
  if (n >= 0) and (n < fnumb) then
    Result := fevents[n];
end;

function CTimeLine.GetStep(n: Integer): Integer;
begin
  Result := 0;
  if (n >= 0) and (n < fnumb) then
    Result := fsteps[n];
end;

procedure CTimeLine.Sort;
var
  i, j, st: Integer;
  ev: CEvent;
begin
  for i := 0 to fnumb - 1 do
    for j := i + 1 to fnumb - 1 do
      if fsteps[i] > fsteps[j] then
      begin
        ev := fevents[i];
        st := fsteps[i];
        fevents[i] := fevents[j];
        fsteps[i] := fsteps[j];
        fevents[j] := ev;
        fsteps[j] := st;
      end;
end;

constructor CTimeLine.Create;
begin
  fnumb := 0;
  Clear;
end;

procedure CTimeLine.Clear;
var
  i: Integer;
begin
  for i := 0 to fnumb - 1 do
    fevents[i].Free;
  fevents := nil;
  fsteps := nil;
  fnumb := 0;
end;

procedure CTimeLine.CleanUp;
var
  i, j: Integer;
begin
  j := 0;
  for i := 0 to fnumb - 1 do
  begin
    if fevents[i].numb > 0 then
    begin
      fevents[j] := fevents[i];
      fsteps[j] := fsteps[i];
      Inc(j);
    end
    else
      fevents[i].Free;
  end;
  fnumb := j;
end;

procedure CTimeLine.Assign(tl: CTimeLine);
var
  i: Integer;
begin
  Clear;
  if tl = nil then
    Exit;
  fnumb := tl.fnumb;
  SetLength(fevents, fnumb);
  SetLength(fsteps, fnumb);
  for i := 0 to fnumb - 1 do
  begin
    fsteps[i] := tl.fsteps[i];
    fevents[i] := CEvent.Create;
    fevents[i].Assign(tl.fevents[i]);
  end;
end;

function CTimeLine.LoadFromStream(str: CStream): Boolean;
var
  ver, i: Integer;
begin
  Result := False;
  Clear;
  ver := str.ReadInteger;
  if ver <> 500 then
    Exit;
  fnumb := str.ReadInteger;
  SetLength(fevents, fnumb);
  SetLength(fsteps, fnumb);
  for i := 0 to fnumb - 1 do
  begin
    fsteps[i] := str.ReadInteger;
    fevents[i] := CEvent.Create;
    fevents[i].LoadFromStream(str);
  end;
  Result := True;
end;

function CTimeLine.SaveToStream(str: CStream): Boolean;
var
  i: Integer;
begin
  str.WriteInteger(500);
  str.WriteInteger(fnumb);
  for i := 0 to fnumb - 1 do
  begin
    str.WriteInteger(fsteps[i]);
    fevents[i].SaveToStream(str);
  end;
  Result := True;
end;

procedure CTimeLine.Adjust(dsnd, dspr, dbgr, dpth, dscr, dobj, drm, dfnt, dtl: Integer);
var
  i: Integer;
begin
  for i := 0 to fnumb - 1 do
    if fevents[i].numb > 0 then
      fevents[i].Adjust(dsnd, dspr, dbgr, dpth, dscr, dobj, drm, dfnt, dtl);
end;

function CTimeLine.Find(step: Integer): Integer;
var
  i: Integer;
begin
  Result := -1;
  for i := 0 to fnumb - 1 do
    if fsteps[i] = step then
    begin
      Result := i;
      Exit;
    end;
end;

function CTimeLine.Add(step: Integer): Integer;
var
  i, pos: Integer;
begin
  pos := -1;
  for i := 0 to fnumb - 1 do
    if fsteps[i] < step then
      pos := i;
  Inc(pos);
  if (pos < fnumb) and (fsteps[pos] = step) then
  begin
    Result := pos;
    Exit;
  end;
  Inc(fnumb);
  SetLength(fevents, fnumb);
  SetLength(fsteps, fnumb);
  for i := fnumb - 2 downto pos do
  begin
    fevents[i + 1] := fevents[i];
    fsteps[i + 1] := fsteps[i];
  end;
  fevents[pos] := CEvent.Create;
  fsteps[pos] := step;
  Result := pos;
end;

function CTimeLine.Delete(step: Integer): Boolean;
var
  i, pos: Integer;
begin
  Result := False;
  pos := -1;
  for i := 0 to fnumb - 1 do
    if fsteps[i] = step then
      pos := i;
  if pos < 0 then
    Exit;
  Dec(fnumb);
  fevents[pos].Free;
  for i := pos to fnumb - 1 do
  begin
    fevents[i] := fevents[i + 1];
    fsteps[i] := fsteps[i + 1];
  end;
  Result := True;
end;

function CTimeLine.Duplicate(oldstep, newstep: Integer): Integer;
var
  i, pos, pos2, n: Integer;
begin
  Result := -1;
  pos := -1;
  for i := 0 to fnumb - 1 do
    if fsteps[i] = oldstep then
      pos := i;
  if pos < 0 then
    Exit;
  pos2 := -1;
  for i := 0 to fnumb - 1 do
    if fsteps[i] = newstep then
      pos2 := i;
  if pos2 >= 0 then
    Exit;
  n := Add(newstep);
  if n <= pos then
    Inc(pos);
  fevents[n].Assign(fevents[pos]);
  Result := n;
end;

function CTimeLine.Change(oldstep, newstep: Integer): Integer;
var
  i, pos, pos2, n: Integer;
  ev: CEvent;
begin
  Result := -1;
  pos := -1;
  for i := 0 to fnumb - 1 do
    if fsteps[i] = oldstep then
      pos := i;
  if pos < 0 then
    Exit;
  pos2 := -1;
  for i := 0 to fnumb - 1 do
    if fsteps[i] = newstep then
      pos2 := i;
  if pos2 >= 0 then
    Exit;
  ev := CEvent.Create;
  ev.Assign(fevents[pos]);
  Delete(oldstep);
  n := Add(newstep);
  fevents[n].Assign(ev);
  ev.Free;
  Result := n;
end;

procedure CTimeLine.Shift(first, span, amount: Integer);
var
  i: Integer;
begin
  for i := 0 to fnumb - 1 do
    if (fsteps[i] >= first) and (fsteps[i] <= first + span) then
      fsteps[i] := fsteps[i] + amount;
  Sort;
end;

procedure CTimeLine.Merge(first, span: Integer);
var
  i: Integer;
begin
  i := Add(first);
  while (i + 1 < fnumb) and (fsteps[i + 1] <= first + span) do
  begin
    fevents[i].Merge(fevents[i + 1]);
    Delete(fsteps[i + 1]);
  end;
end;

destructor CTimeLine.Destroy;
begin
  Clear;
  inherited Destroy;
end;

end.
