unit Sound_Main;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils,
  Support_Stream, Sound_Class;

var
  Sound_Changed: Boolean = False;

procedure Sound_Init;
function Sound_Load(str: CStream): Boolean;
function Sound_Merge(str: CStream; var delta: Integer): Boolean;
function Sound_Save(str: CStream; exe: Boolean): Boolean;
function Sound_Add: Integer;
function Sound_Duplicate(numb: Integer): Integer;
function Sound_Delete(numb: Integer): Boolean;
function Sound_Number: Integer;
function Sound_Exists(numb: Integer): Boolean;
function Sound_Name(numb: Integer): string;
procedure Sound_SetName(numb: Integer; name: string);
function Sound_Find(name: string): Integer;
function Sound_LastChanged(numb: Integer): TDateTime;
procedure Sound_SetChanged(numb: Integer);
procedure Sound_SetLastChanged(numb: Integer; dt: TDateTime);
function Sound_Data(numb: Integer): CSound;
function Sound_ImageIndex(numb: Integer): Integer;
procedure Sound_EditProperties(numb: Integer);
procedure Sound_Properties_Closed(numb: Integer);

implementation

uses
  Sound_Form, Resource_Tree;

var
  items: array of CSound = nil;
  forms: array of TSoundForm = nil;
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

procedure Sound_Init;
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
  Sound_Changed := False;
end;

function Sound_Load(str: CStream): Boolean;
var
  ver, i: Integer;
  cstr: CStream;
  exists: Boolean;
begin
  Result := False;
  Sound_Init;
  ver := str.ReadInteger;
  if (ver <> 400) and (ver <> 800) then
    Exit;
  number := str.ReadInteger;
  SetLength(items, number);
  SetLength(forms, number);
  SetLength(names, number);
  SetLength(lastchanged, number);
  for i := 0 to number - 1 do
  begin
    if ver < 800 then
      cstr := str
    else
      cstr := ReadCompressedCStream(str);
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
        items[i] := CSound.Create;
        if not items[i].LoadFromStream(cstr) then
          Exit;
      end;
    finally
      if ver >= 800 then
        cstr.Free;
    end;
  end;
  Sound_Changed := False;
  Result := True;
end;

function Sound_Merge(str: CStream; var delta: Integer): Boolean;
var
  ver, n, i: Integer;
  cstr: CStream;
  exists: Boolean;
begin
  Result := False;
  delta := number;
  ver := str.ReadInteger;
  if (ver <> 400) and (ver <> 800) then
    Exit;
  n := str.ReadInteger;
  SetLength(items, number + n);
  SetLength(forms, number + n);
  SetLength(names, number + n);
  SetLength(lastchanged, number + n);
  for i := number to number + n - 1 do
  begin
    if ver < 800 then
      cstr := str
    else
      cstr := ReadCompressedCStream(str);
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
        items[i] := CSound.Create;
        if not items[i].LoadFromStream(cstr) then
          Exit;
      end;
    finally
      if ver >= 800 then
        cstr.Free;
    end;
  end;
  number := number + n;
  if n > 0 then
    Sound_Changed := True;
  Result := True;
end;

function Sound_Save(str: CStream; exe: Boolean): Boolean;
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
        if not items[i].SaveToStream(cstr) then
          Exit;
      end;
      str.WriteStreamC(cstr);
    finally
      cstr.Free;
    end;
  end;
  Result := True;
end;

function Sound_Add: Integer;
begin
  if Length(items) = number then
  begin
    SetLength(items, number + 5);
    SetLength(forms, number + 5);
    SetLength(names, number + 5);
    SetLength(lastchanged, number + 5);
  end;
  Inc(number);
  items[number - 1] := CSound.Create;
  names[number - 1] := 'sound' + IntToStr(number - 1);
  lastchanged[number - 1] := Now;
  forms[number - 1] := nil;
  Result := number - 1;
  Sound_Changed := True;
end;

function Sound_Duplicate(numb: Integer): Integer;
begin
  Result := Sound_Add;
  if (numb >= 0) and (numb < number) and (items[numb] <> nil) then
    items[Result].Assign(items[numb]);
end;

function Sound_Delete(numb: Integer): Boolean;
begin
  Result := False;
  if (numb >= 0) and (numb < number) and (items[numb] <> nil) then
  begin
    if forms[numb] <> nil then
    begin
      forms[numb].Free;
      forms[numb] := nil;
    end;
    items[numb].Free;
    items[numb] := nil;
    names[numb] := '';
    Sound_Changed := True;
    Result := True;
  end;
end;

function Sound_Number: Integer;
begin
  Result := number;
end;

function Sound_Exists(numb: Integer): Boolean;
begin
  Result := (numb >= 0) and (numb < number) and (items[numb] <> nil);
end;

function Sound_Name(numb: Integer): string;
begin
  Result := '<undefined>';
  if (numb >= 0) and (numb < number) and (items[numb] <> nil) then
    Result := names[numb];
end;

procedure Sound_SetName(numb: Integer; name: string);
begin
  if (numb >= 0) and (numb < number) and (items[numb] <> nil) then
  begin
    names[numb] := name;
    if forms[numb] <> nil then
      forms[numb].NameEdit.Text := name;
    Sound_Changed := True;
  end;
end;

function Sound_Find(name: string): Integer;
var
  i: Integer;
begin
  Result := -1;
  for i := 0 to number - 1 do
  begin
    if (items[i] <> nil) and (names[i] = name) then
    begin
      Result := i;
      Exit;
    end;
  end;
end;

function Sound_LastChanged(numb: Integer): TDateTime;
begin
  Result := Now;
  if (numb >= 0) and (numb < number) and (items[numb] <> nil) then
    Result := lastchanged[numb];
end;

procedure Sound_SetChanged(numb: Integer);
begin
  if (numb >= 0) and (numb < number) and (items[numb] <> nil) then
  begin
    lastchanged[numb] := Now;
    Sound_Changed := True;
  end;
end;

procedure Sound_SetLastChanged(numb: Integer; dt: TDateTime);
begin
  if (numb >= 0) and (numb < number) and (items[numb] <> nil) then
    lastchanged[numb] := dt;
end;

function Sound_Data(numb: Integer): CSound;
begin
  Result := nil;
  if (numb >= 0) and (numb < number) then
    Result := items[numb];
end;

function Sound_ImageIndex(numb: Integer): Integer;
begin
  Result := 0;
  if (numb >= 0) and (numb < number) and (items[numb] <> nil) then
  begin
    case items[numb].kind of
      0: Result := 14;
      1: Result := 15;
      2: Result := 16;
      3: Result := 17;
      else Result := 4;
    end;
  end;
end;

procedure Sound_EditProperties(numb: Integer);
begin
  if (numb >= 0) and (numb < number) and (items[numb] <> nil) then
  begin
    if forms[numb] <> nil then
      forms[numb].BringToFront
    else
      forms[numb] := Sound_ShowForm(numb);
  end;
end;

procedure Sound_Properties_Closed(numb: Integer);
begin
  if (numb >= 0) and (numb < number) and (items[numb] <> nil) then
  begin
    forms[numb] := nil;
    ResourceTree_Repaint;
  end;
end;

end.
