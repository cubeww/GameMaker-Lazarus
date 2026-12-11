unit TimeLine_Class;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Support_Stream, Action_Class, Event_Class;

type
  CTimeLine = class(TObject)
  private
    fevents: array of CEvent;
    fsteps: array of Integer;
    fnumb: Integer;
    function GetEvent(n: Integer): CEvent;
    function GetStep(n: Integer): Integer;
    procedure Sort;
    procedure MergeSame;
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
    procedure Adjust(dsnd, dspr, dbgr, dpth, dscr, dobj, drm, dfnt, dtl: Integer); overload;
    procedure Adjust(mapSnd, mapSpr, mapBgr, mapPth, mapScr, mapObj, mapRm, mapFnt, mapTl: TActionMapFunc); overload;
    function Find(step: Integer): Integer;
    function Add(step: Integer): Integer;
    function Delete(first, last: Integer): Boolean;
    procedure Duplicate(first, last, tostep: Integer);
    function Change(oldstep, newstep: Integer): Integer;
    procedure Shift(first, last, tostep: Integer);
    procedure Spread(first, last, perc: Integer);
    procedure Merge(first, last: Integer);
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

procedure CTimeLine.MergeSame;
var
  i, j: Integer;
begin
  for i := fnumb - 2 downto 0 do
  begin
    if fsteps[i + 1] = fsteps[i] then
    begin
      fevents[i].Merge(fevents[i + 1]);
      fevents[i + 1].Free;
      for j := i + 1 to fnumb - 2 do
      begin
        fevents[j] := fevents[j + 1];
        fsteps[j] := fsteps[j + 1];
      end;
      Dec(fnumb);
    end;
  end;
end;

constructor CTimeLine.Create;
begin
  inherited Create;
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

procedure CTimeLine.Adjust(mapSnd, mapSpr, mapBgr, mapPth, mapScr, mapObj, mapRm, mapFnt, mapTl: TActionMapFunc);
var
  i, j: Integer;
begin
  for i := 0 to fnumb - 1 do
    if fevents[i].numb > 0 then
      for j := 0 to fevents[i].numb - 1 do
        fevents[i].actions[j].Adjust(mapSnd, mapSpr, mapBgr, mapPth, mapScr, mapObj, mapRm, mapFnt, mapTl);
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

function CTimeLine.Delete(first, last: Integer): Boolean;
var
  i, i1, i2, cnt: Integer;
begin
  Result := False;
  i1 := -1;
  i2 := -1;
  for i := 0 to fnumb - 1 do
    if fsteps[i] >= first then
    begin
      i1 := i;
      Break;
    end;
  for i := fnumb - 1 downto 0 do
    if fsteps[i] <= last then
    begin
      i2 := i;
      Break;
    end;
  if (i1 >= 0) and (i1 <= i2) then
  begin
    cnt := i2 - i1 + 1;
    for i := i1 to i2 do
      fevents[i].Free;
    for i := i2 + 1 to fnumb - 1 do
    begin
      fevents[i - cnt] := fevents[i];
      fsteps[i - cnt] := fsteps[i];
    end;
    Dec(fnumb, cnt);
    Result := True;
  end;
end;

procedure CTimeLine.Duplicate(first, last, tostep: Integer);
var
  i, i1, i2, cnt: Integer;
begin
  i1 := -1;
  i2 := -1;
  for i := 0 to fnumb - 1 do
    if fsteps[i] >= first then
    begin
      i1 := i;
      Break;
    end;
  for i := fnumb - 1 downto 0 do
    if fsteps[i] <= last then
    begin
      i2 := i;
      Break;
    end;
  if (i1 >= 0) and (i2 >= 0) and (i1 <= i2) then
  begin
    cnt := i2 - i1 + 1;
    SetLength(fevents, fnumb + cnt);
    SetLength(fsteps, fnumb + cnt);
    for i := i1 to i2 do
    begin
      fevents[fnumb + i - i1] := CEvent.Create;
      fevents[fnumb + i - i1].Assign(fevents[i]);
      fsteps[fnumb + i - i1] := tostep + fsteps[i] - first;
    end;
    Inc(fnumb, cnt);
    Sort;
    MergeSame;
  end;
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
  try
    ev.Assign(fevents[pos]);
    Delete(oldstep, oldstep);
    n := Add(newstep);
    fevents[n].Assign(ev);
    Result := n;
  finally
    ev.Free;
  end;
end;

procedure CTimeLine.Shift(first, last, tostep: Integer);
var
  i: Integer;
begin
  for i := 0 to fnumb - 1 do
    if (fsteps[i] >= first) and (fsteps[i] <= last) then
      fsteps[i] := tostep + fsteps[i] - first;
  Sort;
  MergeSame;
end;

procedure CTimeLine.Spread(first, last, perc: Integer);
var
  i: Integer;
begin
  for i := 0 to fnumb - 1 do
    if (fsteps[i] >= first) and (fsteps[i] <= last) then
      fsteps[i] := first + Round((perc * (fsteps[i] - first)) / 100.0);
  Sort;
  MergeSame;
end;

procedure CTimeLine.Merge(first, last: Integer);
var
  i: Integer;
begin
  i := Add(first);
  while (i + 1 < fnumb) and (fsteps[i + 1] <= last) do
  begin
    fevents[i].Merge(fevents[i + 1]);
    Delete(fsteps[i + 1], fsteps[i + 1]);
  end;
end;

destructor CTimeLine.Destroy;
begin
  Clear;
  inherited Destroy;
end;

end.
