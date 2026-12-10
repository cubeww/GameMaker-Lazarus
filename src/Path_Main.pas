unit Path_Main;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Support_Stream, Path_Class;

var
  Path_Changed: Boolean;

procedure Path_Init;
function Path_Load(str: CStream): Boolean;
function Path_Merge(str: CStream; var delta: Integer): Boolean;
function Path_Save(str: CStream; exe: Boolean): Boolean;
function Path_Add: Integer;
function Path_Duplicate(ind: Integer): Integer;
function Path_Delete(ind: Integer): Boolean;
function Path_Number: Integer;
function Path_Exists(ind: Integer): Boolean;
function Path_Name(ind: Integer): string;
procedure Path_SetName(ind: Integer; name: string);
function Path_Find(name: string): Integer;
function Path_Data(ind: Integer): CPath;
function Path_ImageIndex(ind: Integer): Integer;
procedure Path_EditProperties(ind: Integer);
procedure Path_Properties_Closed(ind: Integer);

implementation

uses
  Path_Form, Resource_Tree;

var
  items: array of CPath = nil;
  forms: array of TPathForm = nil;
  names: array of string = nil;
  number: Integer = 0;

procedure Path_Init;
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
  Path_Changed := False;
end;

function Path_Load(str: CStream): Boolean;
var
  i: Integer;
  exists: Boolean;
begin
  Result := False;
  Path_Init;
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
      items[i] := CPath.Create;
      if not items[i].LoadFromStream(str) then
        Exit;
    end;
  end;
  Path_Changed := False;
  Result := True;
end;

function Path_Merge(str: CStream; var delta: Integer): Boolean;
var
  n, i: Integer;
  exists: Boolean;
begin
  Result := False;
  delta := number;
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
      items[i] := CPath.Create;
      if not items[i].LoadFromStream(str) then
        Exit;
    end;
  end;
  number := number + n;
  if n > 0 then
    Path_Changed := True;
  Result := True;
end;

function Path_Save(str: CStream; exe: Boolean): Boolean;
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
  Result := True;
end;

function Path_Add: Integer;
begin
  if Length(items) = number then
  begin
    SetLength(items, number + 5);
    SetLength(forms, number + 5);
    SetLength(names, number + 5);
  end;
  Inc(number);
  items[number - 1] := CPath.Create;
  names[number - 1] := 'path' + IntToStr(number - 1);
  forms[number - 1] := nil;
  Result := number - 1;
  Path_Changed := True;
end;

function Path_Duplicate(ind: Integer): Integer;
begin
  Result := Path_Add;
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
    items[Result].Assign(items[ind]);
end;

function Path_Delete(ind: Integer): Boolean;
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
    Path_Changed := True;
    Result := True;
  end;
end;

function Path_Number: Integer;
begin
  Result := number;
end;

function Path_Exists(ind: Integer): Boolean;
begin
  Result := (ind >= 0) and (ind < number) and (items[ind] <> nil);
end;

function Path_Name(ind: Integer): string;
begin
  Result := '<undefined>';
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
    Result := names[ind];
end;

procedure Path_SetName(ind: Integer; name: string);
begin
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
  begin
    names[ind] := name;
    if forms[ind] <> nil then
      forms[ind].NameEdit.Text := name;
    Path_Changed := True;
  end;
end;

function Path_Find(name: string): Integer;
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

function Path_Data(ind: Integer): CPath;
begin
  Result := nil;
  if (ind >= 0) and (ind < number) then
    Result := items[ind];
end;

function Path_ImageIndex(ind: Integer): Integer;
begin
  Result := 0;
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
    Result := 18;
end;

procedure Path_EditProperties(ind: Integer);
begin
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
  begin
    if forms[ind] <> nil then
      forms[ind].BringToFront
    else
      forms[ind] := Path_ShowForm(ind);
  end;
end;

procedure Path_Properties_Closed(ind: Integer);
begin
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
  begin
    forms[ind] := nil;
    ResourceTree_Repaint;
  end;
end;

end.
