unit DataNew_Main;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils,
  Support_Stream, DataNew_Class, DataNew_Form;

var
  DataFile_Changed: Boolean;

procedure DataFile_Init;
function DataFile_Load(str: CStream): Boolean;
function DataFile_Merge(str: CStream): Boolean;
function DataFile_Save(str: CStream; exe: Boolean): Boolean;
function DataFile_Add: Integer;
function DataFile_Delete(ind: Integer): Boolean;
function DataFile_Number: Integer;
function DataFile_Name(ind: Integer): string;
function DataFile_Data(ind: Integer): CDataFile;
procedure DataFile_EditProperties(ind: Integer);

implementation

var
  items: array of CDataFile = nil;
  number: Integer = 0;

procedure DataFile_Init;
var
  i: Integer;
begin
  if items <> nil then
  begin
    for i := 0 to number - 1 do
      items[i].Free;
    items := nil;
    number := 0;
  end;
  DataFile_Changed := False;
end;

function DataFile_Load(str: CStream): Boolean;
var
  i: Integer;
begin
  Result := False;
  DataFile_Init;
  if str.ReadInteger <> 620 then
    Exit;
  number := str.ReadInteger;
  SetLength(items, number);
  for i := 0 to number - 1 do
  begin
    items[i] := CDataFile.Create;
    if not items[i].LoadFromStream(str) then
      Exit;
  end;
  DataFile_Changed := False;
  Result := True;
end;

function DataFile_Merge(str: CStream): Boolean;
var
  i, num: Integer;
begin
  Result := False;
  if str.ReadInteger <> 620 then
    Exit;
  num := str.ReadInteger;
  SetLength(items, number + num);
  for i := number to number + num - 1 do
  begin
    items[i] := CDataFile.Create;
    if not items[i].LoadFromStream(str) then
      Exit;
  end;
  number := number + num;
  if num > 0 then
    DataFile_Changed := True;
  Result := True;
end;

function DataFile_Save(str: CStream; exe: Boolean): Boolean;
var
  i: Integer;
begin
  Result := False;
  str.WriteInteger(620);
  str.WriteInteger(number);
  for i := 0 to number - 1 do
    if not items[i].SaveToStream(str, exe) then
      Exit;
  Result := True;
end;

function DataFile_Add: Integer;
begin
  if Length(items) = number then
    SetLength(items, number + 5);
  Inc(number);
  items[number - 1] := CDataFile.Create;
  DataFile_Changed := True;
  Result := number - 1;
end;

function DataFile_Delete(ind: Integer): Boolean;
var
  i: Integer;
begin
  Result := False;
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
  begin
    items[ind].Free;
    for i := ind to number - 2 do
      items[i] := items[i + 1];
    Dec(number);
    items[number] := nil;
    DataFile_Changed := True;
    Result := True;
  end;
end;

function DataFile_Number: Integer;
begin
  Result := number;
end;

function DataFile_Name(ind: Integer): string;
begin
  Result := '<undefined>';
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
    Result := items[ind].fname;
end;

function DataFile_Data(ind: Integer): CDataFile;
begin
  Result := nil;
  if (ind >= 0) and (ind < number) then
    Result := items[ind];
end;

procedure DataFile_EditProperties(ind: Integer);
begin
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
  begin
    if DataNew_ShowForm(items[ind]) then
      DataFile_Changed := True;
  end;
end;

end.
