unit Room_Main;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils,
  Support_Stream, Action_Class, Room_Class;

var
  Room_Changed: Boolean = False;

procedure Room_Init;
function Room_Load(str: CStream): Boolean;
function Room_Merge(str: CStream; var start: Integer): Boolean;
procedure Room_Adjust(dbgr, dobj, drm: Integer); overload;
procedure Room_Adjust(start: Integer; mapBgr, mapObj: TActionMapFunc); overload;
function Room_Save(str: CStream; exe: Boolean): Boolean;
function Room_Add: Integer;
function Room_Duplicate(ind: Integer): Integer;
function Room_Delete(ind: Integer): Boolean;
function Room_Number: Integer;
function Room_Exists(ind: Integer): Boolean;
function Room_Name(ind: Integer): string;
procedure Room_SetName(ind: Integer; name: string);
function Room_Find(name: string): Integer;
function Room_LastChanged(ind: Integer): TDateTime;
procedure Room_SetChanged(ind: Integer);
procedure Room_SetLastChanged(ind: Integer; dt: TDateTime);
function Room_Data(ind: Integer): CRoom;
function Room_ImageIndex(ind: Integer): Integer;
procedure Room_EditProperties(ind: Integer);
procedure Room_Properties_Closed(ind: Integer);

implementation

uses
  Room_Form, Resource_Tree;

var
  items: array of CRoom = nil;
  forms: array of TRoomForm = nil;
  names: array of string = nil;
  lastchanged: array of TDateTime = nil;
  number: Integer = 0;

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

procedure Room_Init;
var
  i: Integer;
begin
  if items <> nil then
  begin
    for i := 0 to number - 1 do
    begin
      items[i].Free;
      forms[i].Free;
    end;
    items := nil;
    forms := nil;
    names := nil;
    lastchanged := nil;
    number := 0;
  end;
  Room_MaxId := 100000;
  Room_MaxTileId := 10000000;
  Room_Changed := False;
end;

function Room_Load(str: CStream): Boolean;
var
  ver, i: Integer;
  cstr: CStream;
  exists: Boolean;
begin
  Result := False;
  Room_Init;
  ver := str.ReadInteger;
  if (ver <> 420) and (ver <> 800) then
    Exit;
  number := str.ReadInteger;
  SetLength(items, number);
  SetLength(forms, number);
  SetLength(names, number);
  SetLength(lastchanged, number);
  for i := 0 to number - 1 do
  begin
    if ver >= 800 then
      cstr := ReadCompressedCStream(str)
    else
      cstr := str;
    try
      exists := cstr.ReadBoolean;
      items[i] := nil;
      forms[i] := nil;
      names[i] := '';
      lastchanged[i] := Now;
      if exists then
      begin
        names[i] := cstr.ReadString;
        if ver >= 800 then
          lastchanged[i] := cstr.ReadReal;
        items[i] := CRoom.Create;
        if not items[i].LoadFromStream(cstr) then
          Exit;
      end;
    finally
      if ver >= 800 then
        cstr.Free;
    end;
  end;
  Room_MaxId := str.ReadInteger;
  Room_MaxTileId := str.ReadInteger;
  Room_Changed := False;
  Result := True;
end;

function Room_Merge(str: CStream; var start: Integer): Boolean;
var
  ver, n, i: Integer;
  cstr: CStream;
  exists: Boolean;
begin
  Result := False;
  start := number;
  ver := str.ReadInteger;
  if (ver <> 420) and (ver <> 800) then
    Exit;
  n := str.ReadInteger;
  SetLength(items, number + n);
  SetLength(forms, number + n);
  SetLength(names, number + n);
  SetLength(lastchanged, number + n);
  for i := number to number + n - 1 do
  begin
    if ver >= 800 then
      cstr := ReadCompressedCStream(str)
    else
      cstr := str;
    try
      exists := cstr.ReadBoolean;
      items[i] := nil;
      forms[i] := nil;
      names[i] := '';
      lastchanged[i] := Now;
      if exists then
      begin
        names[i] := cstr.ReadString;
        if ver >= 800 then
          lastchanged[i] := cstr.ReadReal;
        items[i] := CRoom.Create;
        if not items[i].LoadFromStream(cstr) then
          Exit;
      end;
    finally
      if ver >= 800 then
        cstr.Free;
    end;
  end;
  number := number + n;
  str.ReadInteger;
  str.ReadInteger;
  if n > 0 then
    Room_Changed := True;
  Result := True;
end;

procedure Room_Adjust(dbgr, dobj, drm: Integer);
var
  i: Integer;
begin
  for i := drm to number - 1 do
    if Room_Exists(i) then
      items[i].Adjust(dbgr, dobj, drm);
end;

procedure Room_Adjust(start: Integer; mapBgr, mapObj: TActionMapFunc);
var
  i: Integer;
begin
  for i := start to number - 1 do
    if Room_Exists(i) then
      items[i].Adjust(mapBgr, mapObj);
end;

function Room_Save(str: CStream; exe: Boolean): Boolean;
var
  i: Integer;
  cstr: CStream;
begin
  Result := False;
  str.WriteInteger(800);
  str.WriteInteger(number);
  for i := 0 to number - 1 do
  begin
    cstr := CStream.Create;
    try
      cstr.WriteBoolean(items[i] <> nil);
      if items[i] <> nil then
      begin
        cstr.WriteString(names[i]);
        if not exe then
          cstr.WriteReal(lastchanged[i]);
        if not items[i].SaveToStream(cstr, exe) then
          Exit;
      end;
      str.WriteStreamC(cstr);
    finally
      cstr.Free;
    end;
  end;
  str.WriteInteger(Room_MaxId);
  str.WriteInteger(Room_MaxTileId);
  Result := True;
end;

function Room_Add: Integer;
begin
  if Length(items) = number then
  begin
    SetLength(items, number + 5);
    SetLength(forms, number + 5);
    SetLength(names, number + 5);
    SetLength(lastchanged, number + 5);
  end;
  Inc(number);
  items[number - 1] := CRoom.Create;
  names[number - 1] := 'room' + IntToStr(number - 1);
  lastchanged[number - 1] := Now;
  forms[number - 1] := nil;
  Result := number - 1;
  Room_Changed := True;
end;

function Room_Duplicate(ind: Integer): Integer;
begin
  Result := Room_Add;
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
    items[Result].Assign(items[ind]);
end;

function Room_Delete(ind: Integer): Boolean;
begin
  Result := False;
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
  begin
    if forms[ind] <> nil then
    begin
      forms[ind].Free;
      forms[ind] := nil;
    end;
    items[ind].Free;
    items[ind] := nil;
    names[ind] := '';
    Room_Changed := True;
    Result := True;
  end;
end;

function Room_Number: Integer;
begin
  Result := number;
end;

function Room_Exists(ind: Integer): Boolean;
begin
  Result := (ind >= 0) and (ind < number) and (items[ind] <> nil);
end;

function Room_Name(ind: Integer): string;
begin
  Result := '<undefined>';
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
    Result := names[ind];
end;

procedure Room_SetName(ind: Integer; name: string);
begin
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
  begin
    names[ind] := name;
    if forms[ind] <> nil then
      forms[ind].NameEdit.Text := name;
    Room_Changed := True;
  end;
end;

function Room_Find(name: string): Integer;
var
  i: Integer;
begin
  Result := -1;
  for i := 0 to number - 1 do
    if (items[i] <> nil) and (names[i] = name) then
    begin
      Result := i;
      Exit;
    end;
end;

function Room_LastChanged(ind: Integer): TDateTime;
begin
  Result := Now;
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
    Result := lastchanged[ind];
end;

procedure Room_SetChanged(ind: Integer);
begin
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
  begin
    lastchanged[ind] := Now;
    Room_Changed := True;
  end;
end;

procedure Room_SetLastChanged(ind: Integer; dt: TDateTime);
begin
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
    lastchanged[ind] := dt;
end;

function Room_Data(ind: Integer): CRoom;
begin
  Result := nil;
  if (ind >= 0) and (ind < number) then
    Result := items[ind];
end;

function Room_ImageIndex(ind: Integer): Integer;
begin
  Result := 0;
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
    Result := 8;
end;

procedure Room_EditProperties(ind: Integer);
begin
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
  begin
    if forms[ind] <> nil then
      forms[ind].BringToFront
    else
      forms[ind] := Room_ShowForm(ind);
  end;
end;

procedure Room_Properties_Closed(ind: Integer);
begin
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
  begin
    forms[ind] := nil;
    ResourceTree_Repaint;
  end;
end;

end.
