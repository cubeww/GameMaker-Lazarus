unit Font_Main;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Support_Stream, Font_Class;

var
  Font_Changed: Boolean;

procedure Font_Init;
function Font_Load(str: CStream): Boolean;
function Font_Merge(str: CStream; var delta: Integer): Boolean;
function Font_Save(str: CStream; exe: Boolean): Boolean;
function Font_Add: Integer;
function Font_Duplicate(ind: Integer): Integer;
function Font_Delete(ind: Integer): Boolean;
function Font_Number: Integer;
function Font_Exists(ind: Integer): Boolean;
function Font_Name(ind: Integer): string;
procedure Font_SetName(ind: Integer; name: string);
function Font_Find(name: string): Integer;
function Font_Data(ind: Integer): CFont;
function Font_ImageIndex(ind: Integer): Integer;
procedure Font_EditProperties(ind: Integer);
procedure Font_Properties_Closed(ind: Integer);

implementation

uses
  Font_Form, Resource_Tree;

var
  items: array of CFont = nil;
  forms: array of TFontForm = nil;
  names: array of string = nil;
  number: Integer = 0;

procedure Font_Init;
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
  Font_Changed := False;
end;

function Font_Load(str: CStream): Boolean;
var
  i: Integer;
  exists: Boolean;
begin
  Result := False;
  Font_Init;
  if str.ReadInteger <> 540 then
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
      items[i] := CFont.Create;
      if not items[i].LoadFromStream(str) then
        Exit;
    end;
  end;
  Font_Changed := False;
  Result := True;
end;

function Font_Merge(str: CStream; var delta: Integer): Boolean;
var
  n, i: Integer;
  exists: Boolean;
begin
  Result := False;
  delta := number;
  if str.ReadInteger <> 540 then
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
      items[i] := CFont.Create;
      if not items[i].LoadFromStream(str) then
        Exit;
    end;
  end;
  number := number + n;
  if n > 0 then
    Font_Changed := True;
  Result := True;
end;

function Font_Save(str: CStream; exe: Boolean): Boolean;
var
  i: Integer;
begin
  Result := False;
  str.WriteInteger(540);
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

function Font_Add: Integer;
begin
  if Length(items) = number then
  begin
    SetLength(items, number + 5);
    SetLength(forms, number + 5);
    SetLength(names, number + 5);
  end;
  Inc(number);
  items[number - 1] := CFont.Create;
  names[number - 1] := 'font' + IntToStr(number - 1);
  forms[number - 1] := nil;
  Result := number - 1;
  Font_Changed := True;
end;

function Font_Duplicate(ind: Integer): Integer;
begin
  Result := Font_Add;
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
    items[Result].Assign(items[ind]);
end;

function Font_Delete(ind: Integer): Boolean;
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
    Font_Changed := True;
    Result := True;
  end;
end;

function Font_Number: Integer;
begin
  Result := number;
end;

function Font_Exists(ind: Integer): Boolean;
begin
  Result := (ind >= 0) and (ind < number) and (items[ind] <> nil);
end;

function Font_Name(ind: Integer): string;
begin
  Result := '<undefined>';
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
    Result := names[ind];
end;

procedure Font_SetName(ind: Integer; name: string);
begin
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
  begin
    names[ind] := name;
    if forms[ind] <> nil then
      forms[ind].NameEdit.Text := name;
    Font_Changed := True;
  end;
end;

function Font_Find(name: string): Integer;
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

function Font_Data(ind: Integer): CFont;
begin
  Result := nil;
  if (ind >= 0) and (ind < number) then
    Result := items[ind];
end;

function Font_ImageIndex(ind: Integer): Integer;
begin
  Result := 0;
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
    Result := 9;
end;

procedure Font_EditProperties(ind: Integer);
begin
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
  begin
    if forms[ind] <> nil then
      forms[ind].BringToFront
    else
      forms[ind] := Font_ShowForm(ind);
  end;
end;

procedure Font_Properties_Closed(ind: Integer);
begin
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
  begin
    forms[ind] := nil;
    ResourceTree_Repaint;
  end;
end;

end.
