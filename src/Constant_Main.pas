unit Constant_Main;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Support_Stream;

var
  const_numb: Integer = 0;
  const_name: array of string = nil;
  const_val: array of string = nil;
  Constant_Changed: Boolean = False;

procedure Constant_Init;
function Constant_Load(str: CStream): Boolean;
function Constant_LoadOld(str: CStream): Boolean;
function Constant_Merge(str: CStream): Boolean;
function Constant_Save(str: CStream; exe: Boolean): Boolean;
function Constant_LastChanged: TDateTime;
procedure Constant_SetChanged;
function Constant_Number: Integer;
function Constant_Name(ind: Integer): string;
function Constant_Value(ind: Integer): string;
function Constant_Find(nm: string): Integer;
function Constant_Add(nm, val: string): Integer;
function Constant_Delete(ind: Integer): Boolean;
procedure Constant_Clear;
procedure Constant_EditProperties;
procedure Constant_Properties_Closed;
procedure Constant_StoreBackup;
procedure Constant_RestoreBackup;

implementation

uses
  Dialogs, Maker_Registration, Constant_Form;

var
  constantform: TConstantForm = nil;
  lastchanged: TDateTime = 0;
  backup_numb: Integer = 0;
  backup_name: array of string = nil;
  backup_val: array of string = nil;
  backup_lastchanged: TDateTime = 0;

procedure Constant_Init;
begin
  SetLength(const_name, 0);
  SetLength(const_val, 0);
  const_numb := 0;
  Constant_Changed := False;
  constantform := nil;
  lastchanged := Now;
end;

function Constant_Load(str: CStream): Boolean;
var
  i: Integer;
begin
  Result := False;
  Constant_Init;
  if str.ReadInteger <> 800 then
    Exit;
  const_numb := str.ReadInteger;
  SetLength(const_name, const_numb);
  SetLength(const_val, const_numb);
  for i := 0 to const_numb - 1 do
  begin
    const_name[i] := str.ReadString;
    const_val[i] := str.ReadString;
  end;
  lastchanged := str.ReadReal;
  Constant_Changed := False;
  Result := True;
end;

function Constant_LoadOld(str: CStream): Boolean;
var
  i: Integer;
begin
  Constant_Init;
  const_numb := str.ReadInteger;
  SetLength(const_name, const_numb);
  SetLength(const_val, const_numb);
  for i := 0 to const_numb - 1 do
  begin
    const_name[i] := str.ReadString;
    const_val[i] := str.ReadString;
  end;
  lastchanged := Now;
  Constant_Changed := False;
  Result := True;
end;

function Constant_Merge(str: CStream): Boolean;
var
  i, n: Integer;
  nm, val: string;
  added: Boolean;
begin
  Result := False;
  if str.ReadInteger <> 800 then
    Exit;
  n := str.ReadInteger;
  added := False;
  for i := 0 to n - 1 do
  begin
    nm := str.ReadString;
    val := str.ReadString;
    if (nm <> '') and (Constant_Find(nm) < 0) then
    begin
      Inc(const_numb);
      SetLength(const_name, const_numb);
      SetLength(const_val, const_numb);
      const_name[const_numb - 1] := nm;
      const_val[const_numb - 1] := val;
      added := True;
    end;
  end;
  str.ReadReal;
  if added then
    Constant_SetChanged;
  Result := True;
end;

function Constant_Save(str: CStream; exe: Boolean): Boolean;
var
  i: Integer;
begin
  str.WriteInteger(800);
  str.WriteInteger(const_numb);
  for i := 0 to const_numb - 1 do
  begin
    str.WriteString(const_name[i]);
    str.WriteString(const_val[i]);
  end;
  if not exe then
    str.WriteReal(lastchanged);
  Result := True;
end;

function Constant_LastChanged: TDateTime;
begin
  Result := lastchanged;
end;

procedure Constant_SetChanged;
begin
  lastchanged := Now;
  Constant_Changed := True;
end;

function Constant_Number: Integer;
begin
  Result := const_numb;
end;

function Constant_Name(ind: Integer): string;
begin
  Result := '';
  if (ind >= 0) and (ind < const_numb) then
    Result := const_name[ind];
end;

function Constant_Value(ind: Integer): string;
begin
  Result := '';
  if (ind >= 0) and (ind < const_numb) then
    Result := const_val[ind];
end;

function Constant_Find(nm: string): Integer;
var
  i: Integer;
begin
  Result := -1;
  if nm = '' then
    Exit;
  for i := 0 to const_numb - 1 do
    if const_name[i] = nm then
    begin
      Result := i;
      Exit;
    end;
end;

function Constant_Add(nm, val: string): Integer;
begin
  Inc(const_numb);
  SetLength(const_name, const_numb);
  SetLength(const_val, const_numb);
  const_name[const_numb - 1] := nm;
  const_val[const_numb - 1] := val;
  Constant_SetChanged;
  Result := const_numb - 1;
end;

function Constant_Delete(ind: Integer): Boolean;
var
  i: Integer;
begin
  Result := False;
  if (ind >= 0) and (ind < const_numb) then
  begin
    for i := ind to const_numb - 2 do
    begin
      const_name[i] := const_name[i + 1];
      const_val[i] := const_val[i + 1];
    end;
    Dec(const_numb);
    SetLength(const_name, const_numb);
    SetLength(const_val, const_numb);
    Constant_SetChanged;
    Result := True;
  end;
end;

procedure Constant_Clear;
begin
  SetLength(const_name, 0);
  SetLength(const_val, 0);
  const_numb := 0;
  Constant_SetChanged;
end;

procedure Constant_EditProperties;
begin
  if not Pro_Check then
  begin
    ShowMessage('Constants are only available in the Standard Edition.');
    Exit;
  end;
  if constantform = nil then
    constantform := Constant_ShowForm;
  constantform.BringToFront;
end;

procedure Constant_Properties_Closed;
begin
  constantform := nil;
end;

procedure Constant_StoreBackup;
var
  i: Integer;
begin
  backup_numb := const_numb;
  SetLength(backup_name, backup_numb);
  SetLength(backup_val, backup_numb);
  for i := 0 to backup_numb - 1 do
  begin
    backup_name[i] := const_name[i];
    backup_val[i] := const_val[i];
  end;
  backup_lastchanged := lastchanged;
end;

procedure Constant_RestoreBackup;
var
  i: Integer;
begin
  const_numb := backup_numb;
  SetLength(const_name, const_numb);
  SetLength(const_val, const_numb);
  for i := 0 to const_numb - 1 do
  begin
    const_name[i] := backup_name[i];
    const_val[i] := backup_val[i];
  end;
  lastchanged := backup_lastchanged;
end;

finalization
  SetLength(const_name, 0);
  SetLength(const_val, 0);
  SetLength(backup_name, 0);
  SetLength(backup_val, 0);

end.
