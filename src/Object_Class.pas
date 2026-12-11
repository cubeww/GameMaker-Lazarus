unit Object_Class;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Support_Stream, Event_Class, Action_Class;

const
  EV_CREATE     = 0;
  EV_DESTROY    = 1;
  EV_ALARM      = 2;
  EV_STEP       = 3;
  EV_COLLISION  = 4;
  EV_KEYBOARD   = 5;
  EV_MOUSE      = 6;
  EV_OTHER      = 7;
  EV_DRAW       = 8;
  EV_KEYPRESS   = 9;
  EV_KEYRELEASE = 10;
  EV_TRIGGER    = 11;
  EV_NUMBER     = 12;

type
  CObject = class(TObject)
  public
    sprite_index: Integer;
    solid: Boolean;
    visible: Boolean;
    depth: Integer;
    persistent: Boolean;
    parent: Integer;
    mask: Integer;
    events: array[0..EV_NUMBER - 1] of array of CEvent;
    constructor Create;
    destructor Destroy; override;
    procedure Clear;
    procedure Assign(obj: CObject);
    procedure CleanUp;
    function LoadFromStream(str: CStream): Boolean;
    function SaveToStream(str: CStream): Boolean;
    function EventExistsDirect(evtype, evnumb: Integer): Boolean;
    function GetEventDirect(evtype, evnumb: Integer): CEvent;
    function HasEventDirect(evtype: Integer): Boolean;
    function GetEventRecursive(evtype, evnumb: Integer): CEvent;
    function HasEventRecursive(evtype: Integer): Boolean;
    function CheckParentLoop: Boolean;
    procedure Adjust(dsnd, dspr, dbgr, dpth, dscr, dobj, drm, dfnt, dtl: Integer;
      dtrg: Integer = 0); overload;
    procedure Adjust(mapSnd, mapSpr, mapBgr, mapPth, mapScr, mapObj, mapRm, mapFnt, mapTl: TActionMapFunc;
      mapTrg: TActionMapFunc = nil); overload;
  end;

implementation

uses
  Sprite_Main, Object_Main, Trigger_Main;

constructor CObject.Create;
var
  i: Integer;
begin
  inherited Create;
  for i := 0 to EV_NUMBER - 1 do
    events[i] := nil;
  Clear;
end;

procedure CObject.Clear;
var
  i, j: Integer;
begin
  sprite_index := -1;
  solid := False;
  visible := True;
  depth := 0;
  persistent := False;
  parent := -100;
  mask := -1;
  for i := 0 to EV_NUMBER - 1 do
  begin
    for j := 0 to Length(events[i]) - 1 do
      events[i][j].Free;
    events[i] := nil;
  end;
end;

procedure CObject.Assign(obj: CObject);
var
  i, j: Integer;
begin
  Clear;
  if obj = nil then
    Exit;
  sprite_index := obj.sprite_index;
  solid := obj.solid;
  visible := obj.visible;
  depth := obj.depth;
  persistent := obj.persistent;
  parent := obj.parent;
  mask := obj.mask;
  for i := 0 to EV_NUMBER - 1 do
  begin
    SetLength(events[i], Length(obj.events[i]));
    for j := 0 to Length(events[i]) - 1 do
    begin
      events[i][j] := CEvent.Create;
      events[i][j].Assign(obj.events[i][j]);
    end;
  end;
end;

procedure CObject.CleanUp;
var
  i: Integer;
begin
  if not Sprite_Exists(sprite_index) then
    sprite_index := -1;
  if not Sprite_Exists(mask) then
    mask := -1;
  if not Object_Exists(parent) then
    parent := -100;
  for i := Length(events[EV_COLLISION]) - 1 downto 0 do
    if not Object_Exists(i) then
      events[EV_COLLISION][i].Clear;
  for i := Length(events[EV_TRIGGER]) - 1 downto 0 do
    if not Trigger_Exists(i) then
      events[EV_TRIGGER][i].Clear;
end;

function CObject.LoadFromStream(str: CStream): Boolean;
var
  ver, maxev, i, num: Integer;
  ev: CEvent;
begin
  Result := False;
  Clear;
  ver := str.ReadInteger;
  if ver <> 430 then
    Exit;
  sprite_index := str.ReadInteger;
  solid := str.ReadBoolean;
  visible := str.ReadBoolean;
  depth := str.ReadInteger;
  persistent := str.ReadBoolean;
  parent := str.ReadInteger;
  mask := str.ReadInteger;
  maxev := str.ReadInteger;
  for i := 0 to maxev do
  begin
    repeat
      num := str.ReadInteger;
      if num >= 0 then
      begin
        ev := GetEventDirect(i, num);
        if ev <> nil then
          ev.LoadFromStream(str);
      end;
    until num < 0;
  end;
  Result := True;
end;

function CObject.SaveToStream(str: CStream): Boolean;
var
  i, j: Integer;
begin
  CleanUp;
  str.WriteInteger(430);
  str.WriteInteger(sprite_index);
  str.WriteBoolean(solid);
  str.WriteBoolean(visible);
  str.WriteInteger(depth);
  str.WriteBoolean(persistent);
  str.WriteInteger(parent);
  str.WriteInteger(mask);
  str.WriteInteger(EV_NUMBER - 1);
  for i := 0 to EV_NUMBER - 1 do
  begin
    for j := Length(events[i]) - 1 downto 0 do
    begin
      if events[i][j].numb > 0 then
      begin
        str.WriteInteger(j);
        events[i][j].SaveToStream(str);
      end;
    end;
    str.WriteInteger(-1);
  end;
  Result := True;
end;

function CObject.EventExistsDirect(evtype, evnumb: Integer): Boolean;
begin
  Result := False;
  if (evtype < 0) or (evtype >= EV_NUMBER) then
    Exit;
  if (evnumb < 0) or (evnumb >= Length(events[evtype])) then
    Exit;
  Result := events[evtype][evnumb].numb > 0;
end;

function CObject.GetEventDirect(evtype, evnumb: Integer): CEvent;
var
  oldlen, i: Integer;
begin
  Result := nil;
  if (evtype < 0) or (evtype >= EV_NUMBER) or (evnumb < 0) then
    Exit;
  if evnumb >= Length(events[evtype]) then
  begin
    oldlen := Length(events[evtype]);
    SetLength(events[evtype], evnumb + 1);
    for i := oldlen to evnumb do
      events[evtype][i] := CEvent.Create;
  end;
  Result := events[evtype][evnumb];
end;

function CObject.HasEventDirect(evtype: Integer): Boolean;
var
  i: Integer;
begin
  Result := False;
  if (evtype < 0) or (evtype >= EV_NUMBER) then
    Exit;
  for i := 0 to Length(events[evtype]) - 1 do
    if events[evtype][i].numb > 0 then
    begin
      Result := True;
      Exit;
    end;
end;

function CObject.GetEventRecursive(evtype, evnumb: Integer): CEvent;
begin
  Result := GetEventDirect(evtype, evnumb);
  if (Result <> nil) and (Result.numb <= 0) and (parent >= 0) and Object_Exists(parent) then
    Result := Object_Data(parent).GetEventRecursive(evtype, evnumb);
end;

function CObject.HasEventRecursive(evtype: Integer): Boolean;
begin
  Result := HasEventDirect(evtype);
  if (not Result) and (parent >= 0) and Object_Exists(parent) then
    Result := Object_Data(parent).HasEventRecursive(evtype);
end;

function CObject.CheckParentLoop: Boolean;
var
  p, maxcount, i: Integer;
begin
  Result := False;
  p := parent;
  maxcount := Object_Number + 1;
  for i := 1 to maxcount do
  begin
    if (p < 0) or (not Object_Exists(p)) then
      Exit;
    p := Object_Data(p).parent;
  end;
  Result := True;
end;

procedure CObject.Adjust(dsnd, dspr, dbgr, dpth, dscr, dobj, drm, dfnt, dtl: Integer;
  dtrg: Integer);
var
  i, j: Integer;
begin
  if sprite_index >= 0 then
    sprite_index := sprite_index + dspr;
  if mask >= 0 then
    mask := mask + dspr;
  if parent <> -100 then
    parent := parent + dobj;
  if (dobj > 0) and (Object_Number > 0) then
  begin
    GetEventDirect(EV_COLLISION, Object_Number - 1);
    for i := Object_Number - 1 downto dobj do
    begin
      events[EV_COLLISION][i].Free;
      events[EV_COLLISION][i] := events[EV_COLLISION][i - dobj];
      events[EV_COLLISION][i - dobj] := CEvent.Create;
    end;
  end;
  if (dtrg > 0) and (Trigger_Number > 0) then
  begin
    GetEventDirect(EV_TRIGGER, Trigger_Number - 1);
    for i := Trigger_Number - 1 downto dtrg do
    begin
      events[EV_TRIGGER][i].Free;
      events[EV_TRIGGER][i] := events[EV_TRIGGER][i - dtrg];
      events[EV_TRIGGER][i - dtrg] := CEvent.Create;
    end;
  end;
  for i := 0 to EV_NUMBER - 1 do
    for j := 0 to Length(events[i]) - 1 do
      if events[i][j].numb > 0 then
        events[i][j].Adjust(dsnd, dspr, dbgr, dpth, dscr, dobj, drm, dfnt, dtl);
end;

procedure CObject.Adjust(mapSnd, mapSpr, mapBgr, mapPth, mapScr, mapObj, mapRm, mapFnt, mapTl: TActionMapFunc;
  mapTrg: TActionMapFunc);
var
  temp: array of CEvent;
  i, j, k, newid: Integer;
  ev: CEvent;
begin
  if (sprite_index >= 0) and Assigned(mapSpr) then
    sprite_index := mapSpr(sprite_index);
  if (mask >= 0) and Assigned(mapSpr) then
    mask := mapSpr(mask);
  if (parent <> -100) and Assigned(mapObj) then
    parent := mapObj(parent);

  temp := nil;
  try
    // Remap collision events by object index mapping
    if Assigned(mapObj) then
    begin
      SetLength(temp, Length(events[EV_COLLISION]));
      for i := 0 to Length(events[EV_COLLISION]) - 1 do
      begin
        temp[i] := events[EV_COLLISION][i];
        events[EV_COLLISION][i] := nil;
      end;
      SetLength(events[EV_COLLISION], 0);
      if Object_Number > 0 then
        GetEventDirect(EV_COLLISION, Object_Number - 1);
      for i := 0 to Length(temp) - 1 do
      begin
        newid := mapObj(i);
        if (newid >= 0) and (newid < Object_Number) then
        begin
          events[EV_COLLISION][newid].Free;
          events[EV_COLLISION][newid] := temp[i];
          temp[i] := nil;
        end;
      end;
      for i := 0 to Length(temp) - 1 do
        temp[i].Free;
      temp := nil;
    end;

    // Remap trigger events by trigger index mapping
    if Assigned(mapTrg) then
    begin
      SetLength(temp, Length(events[EV_TRIGGER]));
      for i := 0 to Length(events[EV_TRIGGER]) - 1 do
      begin
        temp[i] := events[EV_TRIGGER][i];
        events[EV_TRIGGER][i] := nil;
      end;
      SetLength(events[EV_TRIGGER], 0);
      if Trigger_Number > 0 then
        GetEventDirect(EV_TRIGGER, Trigger_Number - 1);
      for i := 0 to Length(temp) - 1 do
      begin
        newid := mapTrg(i);
        if (newid >= 0) and (newid < Trigger_Number) then
        begin
          events[EV_TRIGGER][newid].Free;
          events[EV_TRIGGER][newid] := temp[i];
          temp[i] := nil;
        end;
      end;
      for i := 0 to Length(temp) - 1 do
        temp[i].Free;
      temp := nil;
    end;

    // Adjust all actions across all 12 event types
    for i := 0 to EV_NUMBER - 1 do
      for j := 0 to Length(events[i]) - 1 do
      begin
        ev := events[i][j];
        if (ev <> nil) and (ev.numb > 0) then
          for k := 0 to ev.numb - 1 do
            ev.actions[k].Adjust(mapSnd, mapSpr, mapBgr, mapPth, mapScr, mapObj, mapRm, mapFnt, mapTl);
      end;
  finally
    for i := 0 to Length(temp) - 1 do
      temp[i].Free;
    temp := nil;
  end;
end;

destructor CObject.Destroy;
begin
  Clear;
  inherited Destroy;
end;

end.
