unit Object_Main;

{$mode delphi}{$H+}

interface

uses
  Support_Stream, Object_Class;

var
  object_changed: Boolean;

procedure Object_Init;
function Object_Load(str: CStream): Boolean;
function Object_Merge(str: CStream; var delta: Integer): Boolean;
procedure Object_Adjust(dsnd, dspr, dbgr, dpth, dscr, dobj, drm, dfnt, dtl: Integer);
function Object_Save(str: CStream; forexe: Boolean): Boolean;
function Object_Add: Integer;
function Object_Duplicate(ind: Integer): Integer;
function Object_Delete(ind: Integer): Boolean;
function Object_Number: Integer;
function Object_Exists(ind: Integer): Boolean;
function Object_Name(ind: Integer): string;
procedure Object_SetName(ind: Integer; nm: string);
function Object_Find(nm: string): Integer;
function Object_Data(ind: Integer): CObject;
function Object_ImageIndex(ind: Integer): Integer;
procedure Object_EditProperties(ind: Integer);
procedure Object_Properties_Closed(ind: Integer);
procedure Object_Adapt_Action_Panel;

implementation

uses
  SysUtils, Object_Form, Sprite_Main, Resource_Tree;

var
  items: array of CObject = nil;
  forms: array of TObjectForm = nil;
  names: array of string = nil;
  number: Integer = 0;

procedure Object_Init;
var
  i: Integer;
begin
  if items <> nil then
  begin
    for i := 0 to number - 1 do
    begin
      if items[i] <> nil then
        items[i].Free;
      if forms[i] <> nil then
        forms[i].Free;
    end;
    items := nil;
    forms := nil;
    names := nil;
    number := 0;
  end;
  object_changed := False;
end;

function Object_Load(str: CStream): Boolean;
var
  i: Integer;
  ex: Boolean;
begin
  Result := False;
  Object_Init;
  if str.ReadInteger <> 400 then
    Exit;
  number := str.ReadInteger;
  SetLength(items, number);
  for i := 0 to number - 1 do
    items[i] := nil;
  SetLength(forms, number);
  for i := 0 to number - 1 do
    forms[i] := nil;
  SetLength(names, number);
  for i := 0 to number - 1 do
  begin
    ex := str.ReadBoolean;
    items[i] := nil;
    forms[i] := nil;
    names[i] := '';
    if ex then
    begin
      names[i] := str.ReadString;
      items[i] := CObject.Create;
      if not items[i].LoadFromStream(str) then
        Exit;
    end;
  end;
  object_changed := False;
  Result := True;
end;

function Object_Merge(str: CStream; var delta: Integer): Boolean;
var
  n, i: Integer;
  ex: Boolean;
begin
  Result := False;
  delta := number;
  if str.ReadInteger <> 400 then
    Exit;
  n := str.ReadInteger;
  SetLength(items, number + n);
  SetLength(forms, number + n);
  SetLength(names, number + n);
  for i := number to number + n - 1 do
  begin
    ex := str.ReadBoolean;
    items[i] := nil;
    forms[i] := nil;
    names[i] := '';
    if ex then
    begin
      names[i] := str.ReadString;
      items[i] := CObject.Create;
      if not items[i].LoadFromStream(str) then
        Exit;
    end;
  end;
  number := number + n;
  if n > 0 then
    object_changed := True;
  Result := True;
end;

procedure Object_Adjust(dsnd, dspr, dbgr, dpth, dscr, dobj, drm, dfnt, dtl: Integer);
var
  i: Integer;
begin
  for i := dobj to number - 1 do
    if Object_Exists(i) then
      items[i].Adjust(dsnd, dspr, dbgr, dpth, dscr, dobj, drm, dfnt, dtl);
end;

function Object_Save(str: CStream; forexe: Boolean): Boolean;
var
  i: Integer;
begin
  Result := False;
  str.WriteInteger(400);
  str.WriteInteger(number);
  for i := 0 to number - 1 do
  begin
    str.WriteBoolean(items[i] <> nil);
    if items[i] <> nil then
    begin
      str.WriteString(names[i]);
      if not items[i].SaveToStream(str) then
        Exit;
    end;
  end;
  Result := True;
end;

function Object_Add: Integer;
begin
  if Length(items) = number then
  begin
    SetLength(items, number + 5);
    SetLength(forms, number + 5);
    SetLength(names, number + 5);
  end;
  Inc(number);
  items[number - 1] := CObject.Create;
  names[number - 1] := 'object' + IntToStr(number - 1);
  forms[number - 1] := nil;
  Result := number - 1;
  object_changed := True;
end;

function Object_Duplicate(ind: Integer): Integer;
begin
  Result := Object_Add;
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
    items[Result].Assign(items[ind]);
end;

function Object_Delete(ind: Integer): Boolean;
var
  i: Integer;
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
    object_changed := True;
    for i := 0 to number - 1 do
      if items[i] <> nil then
        items[i].CleanUp;
    Result := True;
  end;
end;

function Object_Number: Integer;
begin
  Result := number;
end;

function Object_Exists(ind: Integer): Boolean;
begin
  Result := (ind >= 0) and (ind < number) and (items[ind] <> nil);
end;

function Object_Name(ind: Integer): string;
begin
  Result := '<undefined>';
  case ind of
    -1: Result := 'self';
    -2: Result := 'other';
    -100: Result := '<undefined>';
    else
      if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
        Result := names[ind];
  end;
end;

procedure Object_SetName(ind: Integer; nm: string);
begin
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
  begin
    names[ind] := nm;
    if forms[ind] <> nil then
      forms[ind].NameEdit.Text := nm;
    object_changed := True;
  end;
end;

function Object_Find(nm: string): Integer;
var
  i: Integer;
begin
  Result := -100;
  if nm = 'self' then
    Result := -1
  else if nm = 'other' then
    Result := -2
  else
  begin
    for i := 0 to number - 1 do
      if (items[i] <> nil) and (names[i] = nm) then
      begin
        Result := i;
        Exit;
      end;
  end;
end;

function Object_Data(ind: Integer): CObject;
begin
  Result := nil;
  if (ind >= 0) and (ind < number) then
    Result := items[ind];
end;

function Object_ImageIndex(ind: Integer): Integer;
begin
  Result := 0;
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
    Result := Sprite_ImageIndex(items[ind].sprite_index);
end;

procedure Object_EditProperties(ind: Integer);
begin
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
  begin
    if forms[ind] <> nil then
      forms[ind].BringToFront
    else
      forms[ind] := Object_ShowForm(ind);
  end;
end;

procedure Object_Properties_Closed(ind: Integer);
begin
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
  begin
    forms[ind] := nil;
    ResourceTree_Repaint;
  end;
end;

procedure Object_Adapt_Action_Panel;
var
  i: Integer;
begin
  if forms <> nil then
    for i := 0 to number - 1 do
      if forms[i] <> nil then
        forms[i].RecreateActionPanel;
end;

end.
