unit Event_Class;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Support_Stream, Action_Class;

type
  CEvent = class(TObject)
  private
    factions: array of CAction;
    fnumb: Integer;
    function GetAction(n: Integer): CAction;
  public
    property numb: Integer read fnumb;
    property actions[n: Integer]: CAction read GetAction;
    constructor Create;
    destructor Destroy; override;
    procedure Clear;
    procedure Assign(ev: CEvent);
    procedure Merge(ev: CEvent);
    function LoadFromStream(str: CStream): Boolean;
    function SaveToStream(str: CStream): Boolean;
    function Add(lid, aid: Integer): CAction;
    function Insert(pos, lid, aid: Integer): CAction;
    procedure Delete(pos: Integer);
    procedure Move(pos, newpos: Integer);
    procedure Adjust(dsnd, dspr, dbgr, dpth, dscr, dobj, drm, dfnt, dtl: Integer);
  end;

implementation

function CEvent.GetAction(n: Integer): CAction;
begin
  Result := nil;
  if (factions <> nil) and (n >= 0) and (n < fnumb) then
    Result := factions[n];
end;

constructor CEvent.Create;
begin
  inherited Create;
  factions := nil;
  fnumb := 0;
  Clear;
end;

procedure CEvent.Clear;
var
  i: Integer;
begin
  for i := 0 to fnumb - 1 do
    factions[i].Free;
  factions := nil;
  fnumb := 0;
end;

procedure CEvent.Assign(ev: CEvent);
var
  i: Integer;
  act: CAction;
begin
  Clear;
  if ev = nil then Exit;
  for i := 0 to ev.fnumb - 1 do
  begin
    act := Add(0, 0);
    act.Assign(ev.factions[i]);
  end;
end;

procedure CEvent.Merge(ev: CEvent);
var
  i: Integer;
  act: CAction;
begin
  if ev = nil then Exit;
  for i := 0 to ev.fnumb - 1 do
  begin
    act := Add(0, 0);
    act.Assign(ev.factions[i]);
  end;
end;

function CEvent.LoadFromStream(str: CStream): Boolean;
var
  ver, i, n: Integer;
  act: CAction;
begin
  Result := False;
  Clear;
  ver := str.ReadInteger;
  if ver <> 400 then
    Exit;
  n := str.ReadInteger;
  for i := 0 to n - 1 do
  begin
    act := Add(0, 0);
    act.LoadFromStream(str);
  end;
  Result := True;
end;

function CEvent.SaveToStream(str: CStream): Boolean;
var
  i: Integer;
begin
  str.WriteInteger(400);
  str.WriteInteger(fnumb);
  for i := 0 to fnumb - 1 do
    factions[i].SaveToStream(str);
  Result := True;
end;

function CEvent.Add(lid, aid: Integer): CAction;
begin
  if Length(factions) <= fnumb then
    SetLength(factions, fnumb + 5);
  Inc(fnumb);
  if lid <> 0 then
    factions[fnumb - 1] := CAction.Create(lid, aid)
  else
    factions[fnumb - 1] := CAction.Create;
  Result := factions[fnumb - 1];
end;

function CEvent.Insert(pos, lid, aid: Integer): CAction;
var
  i: Integer;
begin
  Result := Add(lid, aid);
  for i := fnumb - 1 downto pos + 1 do
    factions[i] := factions[i - 1];
  factions[pos] := Result;
end;

procedure CEvent.Delete(pos: Integer);
var
  i: Integer;
begin
  if (pos < 0) or (pos >= fnumb) then Exit;
  factions[pos].Free;
  for i := pos to fnumb - 2 do
    factions[i] := factions[i + 1];
  Dec(fnumb);
  factions[fnumb] := nil;
end;

procedure CEvent.Move(pos, newpos: Integer);
var
  src, dst: CAction;
begin
  if (pos < 0) or (pos >= fnumb) or (newpos < 0) or (newpos > fnumb) then Exit;
  src := factions[pos];
  dst := Insert(newpos, 0, 0);
  dst.Assign(src);
  if newpos < pos then
    Delete(pos + 1)
  else
    Delete(pos);
end;

procedure CEvent.Adjust(dsnd, dspr, dbgr, dpth, dscr, dobj, drm, dfnt, dtl: Integer);
var
  i: Integer;
begin
  for i := 0 to fnumb - 1 do
    factions[i].Adjust(dsnd, dspr, dbgr, dpth, dscr, dobj, drm, dfnt, dtl);
end;

destructor CEvent.Destroy;
begin
  Clear;
  inherited Destroy;
end;

end.
