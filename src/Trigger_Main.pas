unit Trigger_Main;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Support_Stream, Trigger_Class;

var
  Trigger_Changed: Boolean = False;

procedure Trigger_Init;
function Trigger_Load(str: CStream): Boolean;
function Trigger_Merge(str: CStream; var delta: Integer): Boolean; overload;
function Trigger_Merge(str: CStream): Boolean; overload;
function Trigger_Save(str: CStream; exe: Boolean): Boolean;
function Trigger_LastChanged: TDateTime;
procedure Trigger_SetChanged;
function Trigger_Add: Integer;
function Trigger_Delete(ind: Integer): Boolean;
function Trigger_Number: Integer;
function Trigger_Exists(ind: Integer): Boolean;
function Trigger_Data(ind: Integer): CTrigger;
function Trigger_Name(ind: Integer): string;
function Trigger_Find(nm: string): Integer;
function Trigger_Constant(ind: Integer): string;
function Trigger_Find_Constant(nm: string): Integer;
procedure Trigger_EditProperties(ind: Integer = -1);
procedure Trigger_Properties_Closed;
procedure Trigger_StoreBackup;
procedure Trigger_RestoreBackup;

implementation

uses
  Dialogs, Maker_Registration, Trigger_Form;

var
  items: array of CTrigger = nil;
  number: Integer = 0;
  form: TTriggerForm = nil;
  backup_items: array of CTrigger = nil;
  backup_number: Integer = 0;
  lastchanged: TDateTime = 0;
  backup_lastchanged: TDateTime = 0;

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

procedure ClearBackup;
var
  i: Integer;
begin
  if backup_items <> nil then
  begin
    for i := 0 to backup_number - 1 do
      backup_items[i].Free;
    backup_items := nil;
    backup_number := 0;
  end;
end;

procedure Trigger_Init;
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
  Trigger_Changed := False;
  lastchanged := Now;
end;

function Trigger_Load(str: CStream): Boolean;
var
  i: Integer;
  cstr: CStream;
  ex: Boolean;
begin
  Result := False;
  Trigger_Init;
  if str.ReadInteger <> 800 then
    Exit;
  number := str.ReadInteger;
  SetLength(items, number);
  for i := 0 to number - 1 do
  begin
    cstr := ReadCompressedCStream(str);
    try
      ex := cstr.ReadBoolean;
      items[i] := nil;
      if ex then
      begin
        items[i] := CTrigger.Create;
        if not items[i].LoadFromStream(cstr) then
          Exit;
      end;
    finally
      cstr.Free;
    end;
  end;
  lastchanged := str.ReadReal;
  Trigger_Changed := False;
  Result := True;
end;

function Trigger_Merge(str: CStream; var delta: Integer): Boolean;
var
  i, n: Integer;
  cstr: CStream;
  ex: Boolean;
begin
  Result := False;
  delta := number;
  if str.ReadInteger <> 800 then
    Exit;
  n := str.ReadInteger;
  SetLength(items, number + n);
  for i := number to number + n - 1 do
  begin
    cstr := ReadCompressedCStream(str);
    try
      ex := cstr.ReadBoolean;
      items[i] := nil;
      if ex then
      begin
        items[i] := CTrigger.Create;
        if not items[i].LoadFromStream(cstr) then
          Exit;
      end;
    finally
      cstr.Free;
    end;
  end;
  str.ReadReal;
  number := number + n;
  if n > 0 then
    Trigger_SetChanged;
  Result := True;
end;

function Trigger_Merge(str: CStream): Boolean;
var
  delta: Integer;
begin
  delta := 0;
  Result := Trigger_Merge(str, delta);
end;

function Trigger_Save(str: CStream; exe: Boolean): Boolean;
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
        if not items[i].SaveToStream(cstr) then
          Exit;
      str.WriteStreamC(cstr);
    finally
      cstr.Free;
    end;
  end;
  if not exe then
    str.WriteReal(lastchanged);
  Result := True;
end;

function Trigger_LastChanged: TDateTime;
begin
  Result := lastchanged;
end;

procedure Trigger_SetChanged;
begin
  lastchanged := Now;
  Trigger_Changed := True;
end;

function Trigger_Add: Integer;
begin
  if Length(items) = number then
    SetLength(items, number + 5);
  Inc(number);
  items[number - 1] := CTrigger.Create;
  items[number - 1].name := 'Trigger' + IntToStr(number - 1);
  Result := number - 1;
  Trigger_Changed := True;
end;

function Trigger_Delete(ind: Integer): Boolean;
begin
  Result := False;
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
  begin
    items[ind].Free;
    items[ind] := nil;
    Trigger_Changed := True;
    Result := True;
  end;
end;

function Trigger_Number: Integer;
begin
  Result := number;
end;

function Trigger_Exists(ind: Integer): Boolean;
begin
  Result := (ind >= 0) and (ind < number) and (items[ind] <> nil);
end;

function Trigger_Data(ind: Integer): CTrigger;
begin
  Result := nil;
  if (ind >= 0) and (ind < number) then
    Result := items[ind];
end;

function Trigger_Name(ind: Integer): string;
var
  tr: CTrigger;
begin
  tr := Trigger_Data(ind);
  if tr <> nil then
    Result := tr.name
  else
    Result := '<Deleted>';
end;

function Trigger_Find(nm: string): Integer;
var
  i: Integer;
begin
  Result := -1;
  if nm = '' then
    Exit;
  for i := 0 to number - 1 do
    if (items[i] <> nil) and (items[i].name = nm) then
    begin
      Result := i;
      Exit;
    end;
end;

function Trigger_Constant(ind: Integer): string;
var
  tr: CTrigger;
begin
  tr := Trigger_Data(ind);
  if tr <> nil then
    Result := tr.constant
  else
    Result := '';
end;

function Trigger_Find_Constant(nm: string): Integer;
var
  i: Integer;
begin
  Result := -1;
  if nm = '' then
    Exit;
  for i := 0 to number - 1 do
    if (items[i] <> nil) and (items[i].constant = nm) then
    begin
      Result := i;
      Exit;
    end;
end;

procedure Trigger_EditProperties(ind: Integer);
begin
  if not Pro_Check then
  begin
    ShowMessage('Trigger events are only available in the Standard Edition.');
    Exit;
  end;
  if form = nil then
    form := Trigger_ShowForm;
  form.BringToFront;
  form.ShowTriggerId(ind);
end;

procedure Trigger_Properties_Closed;
begin
  ClearBackup;
  form := nil;
end;

procedure Trigger_StoreBackup;
var
  i: Integer;
begin
  ClearBackup;
  SetLength(backup_items, number);
  backup_number := number;
  for i := 0 to number - 1 do
  begin
    backup_items[i] := nil;
    if items[i] <> nil then
    begin
      backup_items[i] := CTrigger.Create;
      backup_items[i].Assign(items[i]);
    end;
  end;
  backup_lastchanged := lastchanged;
end;

procedure Trigger_RestoreBackup;
var
  i: Integer;
begin
  for i := 0 to number - 1 do
    items[i].Free;
  SetLength(items, backup_number);
  number := backup_number;
  for i := 0 to backup_number - 1 do
    items[i] := backup_items[i];
  backup_items := nil;
  backup_number := 0;
  Trigger_Changed := True;
  lastchanged := backup_lastchanged;
end;

finalization
  Trigger_Init;
  ClearBackup;

end.
