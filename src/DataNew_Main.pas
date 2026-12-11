unit DataNew_Main;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils,
  Support_Stream, DataNew_Class;

var
  DataFile_Changed: Boolean = False;

procedure DataFile_Init;
function DataFile_Load(str: CStream): Boolean;
function DataFile_Merge(str: CStream): Boolean;
function DataFile_Save(str: CStream; exe: Boolean): Boolean;
function DataFile_Add: Integer;
function DataFile_Delete(ind: Integer): Boolean;
function DataFile_Number: Integer;
function DataFile_Exists(ind: Integer): Boolean;
function DataFile_Name(ind: Integer): string;
function DataFile_Find(nm: string): Integer;
function DataFile_LastChanged(ind: Integer): TDateTime;
procedure DataFile_SetChanged(ind: Integer);
procedure DataFile_SetLastChanged(ind: Integer; dt: TDateTime);
function DataFile_Data(ind: Integer): CDataFile;
procedure DataFile_EditProperties(ind: Integer); overload;
procedure DataFile_EditProperties; overload;
procedure DataFile_ShowMainForm;
procedure DataFile_Properties_Closed;

implementation

uses
  Dialogs, Maker_Registration, DataNew_Form, DataNew_MainForm;

var
  items: array of CDataFile = nil;
  lastchanged: array of TDateTime = nil;
  number: Integer = 0;
  form: TDataForm = nil;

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

procedure DataFile_Init;
var
  i: Integer;
begin
  if items <> nil then
  begin
    for i := 0 to number - 1 do
      items[i].Free;
    items := nil;
    lastchanged := nil;
    number := 0;
  end;
  DataFile_Changed := False;
end;

function DataFile_Load(str: CStream): Boolean;
var
  ver, i: Integer;
  cstr: CStream;
begin
  Result := False;
  DataFile_Init;
  ver := str.ReadInteger;
  if (ver <> 620) and (ver <> 800) then
    Exit;
  number := str.ReadInteger;
  SetLength(items, number);
  SetLength(lastchanged, number);
  for i := 0 to number - 1 do
  begin
    if ver >= 800 then
      cstr := ReadCompressedCStream(str)
    else
      cstr := str;
    try
      lastchanged[i] := Now;
      if ver >= 800 then
        lastchanged[i] := cstr.ReadReal;
      items[i] := CDataFile.Create;
      if not items[i].LoadFromStream(cstr) then
        Exit;
    finally
      if ver >= 800 then
        cstr.Free;
    end;
  end;
  DataFile_Changed := False;
  Result := True;
end;

function DataFile_Merge(str: CStream): Boolean;
var
  ver, i, num: Integer;
  cstr: CStream;
begin
  Result := False;
  ver := str.ReadInteger;
  if (ver <> 620) and (ver <> 800) then
    Exit;
  num := str.ReadInteger;
  SetLength(items, number + num);
  SetLength(lastchanged, number + num);
  for i := number to number + num - 1 do
  begin
    if ver >= 800 then
      cstr := ReadCompressedCStream(str)
    else
      cstr := str;
    try
      lastchanged[i] := Now;
      if ver >= 800 then
        lastchanged[i] := cstr.ReadReal;
      items[i] := CDataFile.Create;
      if not items[i].LoadFromStream(cstr) then
        Exit;
    finally
      if ver >= 800 then
        cstr.Free;
    end;
  end;
  number := number + num;
  if num > 0 then
    DataFile_Changed := True;
  Result := True;
end;

function DataFile_Save(str: CStream; exe: Boolean): Boolean;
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
      if not exe then
        cstr.WriteReal(lastchanged[i]);
      if not items[i].SaveToStream(cstr, exe) then
        Exit;
      str.WriteStreamC(cstr);
    finally
      cstr.Free;
    end;
  end;
  Result := True;
end;

function DataFile_Add: Integer;
begin
  if Length(items) = number then
  begin
    SetLength(items, number + 5);
    SetLength(lastchanged, number + 5);
  end;
  Inc(number);
  lastchanged[number - 1] := Now;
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
    begin
      lastchanged[i] := lastchanged[i + 1];
      items[i] := items[i + 1];
    end;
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

function DataFile_Exists(ind: Integer): Boolean;
begin
  Result := (ind >= 0) and (ind < number) and (items[ind] <> nil);
end;

function DataFile_Name(ind: Integer): string;
begin
  Result := '<undefined>';
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
    Result := items[ind].fname;
end;

function DataFile_Find(nm: string): Integer;
var
  i: Integer;
begin
  Result := -1;
  for i := 0 to number - 1 do
    if (items[i] <> nil) and (items[i].fname = nm) then
    begin
      Result := i;
      Exit;
    end;
end;

function DataFile_LastChanged(ind: Integer): TDateTime;
begin
  Result := Now;
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
    Result := lastchanged[ind];
end;

procedure DataFile_SetChanged(ind: Integer);
begin
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
  begin
    lastchanged[ind] := Now;
    DataFile_Changed := True;
  end;
end;

procedure DataFile_SetLastChanged(ind: Integer; dt: TDateTime);
begin
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
    lastchanged[ind] := dt;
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
      DataFile_SetChanged(ind);
  end;
end;

procedure DataFile_ShowMainForm;
begin
  if not Pro_Check then
  begin
    ShowMessage('Included files are only available in the Standard Edition.');
    Exit;
  end;
  if form = nil then
    form := DataFile_ShowForm;
  form.BringToFront;
end;

procedure DataFile_EditProperties;
begin
  DataFile_ShowMainForm;
end;

procedure DataFile_Properties_Closed;
begin
  form := nil;
end;

finalization
  DataFile_Init;

end.
