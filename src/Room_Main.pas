unit Room_Main;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils,
  Support_Stream, Room_Class;

var
  Room_Changed: Boolean;

procedure Room_Init;
function Room_Load(str: CStream): Boolean;
function Room_Merge(str: CStream; var start: Integer): Boolean;
procedure Room_Adjust(dbgr, dobj, drm: Integer);
function Room_Save(str: CStream; exe: Boolean): Boolean;
function Room_Add: Integer;
function Room_Duplicate(ind: Integer): Integer;
function Room_Delete(ind: Integer): Boolean;
function Room_Number: Integer;
function Room_Exists(ind: Integer): Boolean;
function Room_Name(ind: Integer): string;
procedure Room_SetName(ind: Integer; name: string);
function Room_Find(name: string): Integer;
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
  number: Integer = 0;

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
    number := 0;
  end;
  Room_MaxId := 100000;
  Room_MaxTileId := 10000000;
  Room_Changed := False;
end;

function Room_Load(str: CStream): Boolean;
var
  i: Integer;
  exists: Boolean;
begin
  Result := False;
  Room_Init;
  if str.ReadInteger <> 420 then
    Exit;
  number := str.ReadInteger;
  SetLength(items, number);
  SetLength(forms, number);
  SetLength(names, number);
  for i := 0 to number - 1 do
  begin
    exists := str.ReadBoolean;
    items[i] := nil;
    forms[i] := nil;
    names[i] := '';
    if exists then
    begin
      names[i] := str.ReadString;
      items[i] := CRoom.Create;
      if not items[i].LoadFromStream(str) then
        Exit;
    end;
  end;
  Room_MaxId := str.ReadInteger;
  Room_MaxTileId := str.ReadInteger;
  Room_Changed := False;
  Result := True;
end;

function Room_Merge(str: CStream; var start: Integer): Boolean;
var
  n, i: Integer;
  exists: Boolean;
begin
  Result := False;
  start := number;
  if str.ReadInteger <> 420 then
    Exit;
  n := str.ReadInteger;
  SetLength(items, number + n);
  SetLength(forms, number + n);
  SetLength(names, number + n);
  for i := number to number + n - 1 do
  begin
    exists := str.ReadBoolean;
    items[i] := nil;
    forms[i] := nil;
    names[i] := '';
    if exists then
    begin
      names[i] := str.ReadString;
      items[i] := CRoom.Create;
      if not items[i].LoadFromStream(str) then
        Exit;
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

function Room_Save(str: CStream; exe: Boolean): Boolean;
var
  i: Integer;
begin
  Result := False;
  str.WriteInteger(420);
  str.WriteInteger(number);
  for i := 0 to number - 1 do
  begin
    str.WriteBoolean(items[i] <> nil);
    if items[i] <> nil then
    begin
      str.WriteString(names[i]);
      if not items[i].SaveToStream(str, exe) then
        Exit;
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
  end;
  Inc(number);
  items[number - 1] := CRoom.Create;
  names[number - 1] := 'room' + IntToStr(number - 1);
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
