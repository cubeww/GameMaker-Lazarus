unit Background_Main;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Graphics,
  Support_Stream, Background_Class;

var
  Background_Changed: Boolean = False;

procedure Background_Init;
function Background_Load(str: CStream): Boolean;
function Background_Merge(str: CStream; var delta: Integer): Boolean;
function Background_Save(str: CStream; exe: Boolean): Boolean;
function Background_Add: Integer;
function Background_Duplicate(numb: Integer): Integer;
function Background_Delete(numb: Integer): Boolean;
function Background_Number: Integer;
function Background_Exists(numb: Integer): Boolean;
function Background_Name(numb: Integer): string;
procedure Background_SetName(numb: Integer; name: string);
function Background_Find(name: string): Integer;
function Background_LastChanged(numb: Integer): TDateTime;
procedure Background_SetChanged(numb: Integer);
procedure Background_SetLastChanged(numb: Integer; dt: TDateTime);
function Background_Data(numb: Integer): CBackground;
function Background_ImageIndex(numb: Integer): Integer;
procedure Background_EditProperties(numb: Integer);
procedure Background_Icon_Changed(numb: Integer);
procedure Background_Properties_Closed(numb: Integer);

implementation

uses
  Background_Form, Resource_Icon, Resource_Tree;

var
  items: array of CBackground = nil;
  forms: array of TBackgroundForm = nil;
  names: array of string = nil;
  lastchanged: array of TDateTime = nil;
  images: array of Integer = nil;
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

procedure Background_Init;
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
    images := nil;
    number := 0;
  end;
  Background_Changed := False;
end;

function Background_Load(str: CStream): Boolean;
var
  ver, i: Integer;
  cstr: CStream;
  exists: Boolean;
  bmp: TBitmap;
begin
  Result := False;
  Background_Init;
  ver := str.ReadInteger;
  if (ver <> 400) and (ver <> 800) then
    Exit;
  number := str.ReadInteger;
  SetLength(items, number);
  SetLength(forms, number);
  SetLength(names, number);
  SetLength(lastchanged, number);
  SetLength(images, number);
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
      images[i] := -1;
      if exists then
      begin
        names[i] := cstr.ReadString;
        if ver >= 800 then
          lastchanged[i] := cstr.ReadReal;
        items[i] := CBackground.Create;
        if not items[i].LoadFromStream(cstr) then
          Exit;
        bmp := items[i].GetIcon;
        images[i] := Resource_Icon_Add(bmp);
        bmp.Free;
      end;
    finally
      if ver >= 800 then
        cstr.Free;
    end;
  end;
  Background_Changed := False;
  Result := True;
end;

function Background_Merge(str: CStream; var delta: Integer): Boolean;
var
  ver, n, i: Integer;
  cstr: CStream;
  exists: Boolean;
  bmp: TBitmap;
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
  SetLength(images, number + n);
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
      images[i] := -1;
      if exists then
      begin
        names[i] := cstr.ReadString;
        if ver >= 800 then
          lastchanged[i] := cstr.ReadReal;
        items[i] := CBackground.Create;
        if not items[i].LoadFromStream(cstr) then
          Exit;
        bmp := items[i].GetIcon;
        images[i] := Resource_Icon_Add(bmp);
        bmp.Free;
      end;
    finally
      if ver >= 800 then
        cstr.Free;
    end;
  end;
  number := number + n;
  if n > 0 then
    Background_Changed := True;
  Result := True;
end;

function Background_Save(str: CStream; exe: Boolean): Boolean;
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
  Result := True;
end;

function Background_Add: Integer;
var
  bmp: TBitmap;
begin
  if Length(items) = number then
  begin
    SetLength(items, number + 5);
    SetLength(forms, number + 5);
    SetLength(names, number + 5);
    SetLength(lastchanged, number + 5);
    SetLength(images, number + 5);
  end;
  Inc(number);
  items[number - 1] := CBackground.Create;
  names[number - 1] := 'background' + IntToStr(number - 1);
  lastchanged[number - 1] := Now;
  forms[number - 1] := nil;
  bmp := items[number - 1].GetIcon;
  images[number - 1] := Resource_Icon_Add(bmp);
  bmp.Free;
  Result := number - 1;
  Background_Changed := True;
end;

function Background_Duplicate(numb: Integer): Integer;
var
  bmp: TBitmap;
begin
  Result := Background_Add;
  if (numb >= 0) and (numb < number) and (items[numb] <> nil) then
  begin
    items[Result].Assign(items[numb]);
    bmp := items[Result].GetIcon;
    Resource_Icon_Replace(images[Result], bmp);
    bmp.Free;
  end;
end;

function Background_Delete(numb: Integer): Boolean;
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
    Background_Changed := True;
    Result := True;
  end;
end;

function Background_Number: Integer;
begin
  Result := number;
end;

function Background_Exists(numb: Integer): Boolean;
begin
  Result := (numb >= 0) and (numb < number) and (items[numb] <> nil);
end;

function Background_Name(numb: Integer): string;
begin
  Result := '<undefined>';
  if (numb >= 0) and (numb < number) and (items[numb] <> nil) then
    Result := names[numb];
end;

procedure Background_SetName(numb: Integer; name: string);
begin
  if (numb >= 0) and (numb < number) and (items[numb] <> nil) then
  begin
    names[numb] := name;
    if forms[numb] <> nil then
      forms[numb].NameEdit.Text := name;
    Background_Changed := True;
  end;
end;

function Background_Find(name: string): Integer;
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

function Background_LastChanged(numb: Integer): TDateTime;
begin
  Result := Now;
  if (numb >= 0) and (numb < number) and (items[numb] <> nil) then
    Result := lastchanged[numb];
end;

procedure Background_SetChanged(numb: Integer);
begin
  if (numb >= 0) and (numb < number) and (items[numb] <> nil) then
  begin
    lastchanged[numb] := Now;
    Background_Changed := True;
  end;
end;

procedure Background_SetLastChanged(numb: Integer; dt: TDateTime);
begin
  if (numb >= 0) and (numb < number) and (items[numb] <> nil) then
    lastchanged[numb] := dt;
end;

function Background_Data(numb: Integer): CBackground;
begin
  Result := nil;
  if (numb >= 0) and (numb < number) then
    Result := items[numb];
end;

function Background_ImageIndex(numb: Integer): Integer;
begin
  Result := 0;
  if (numb >= 0) and (numb < number) and (items[numb] <> nil) then
    Result := images[numb];
end;

procedure Background_EditProperties(numb: Integer);
begin
  if (numb >= 0) and (numb < number) and (items[numb] <> nil) then
  begin
    if forms[numb] <> nil then
      forms[numb].BringToFront
    else
      forms[numb] := Background_ShowForm(numb);
  end;
end;

procedure Background_Icon_Changed(numb: Integer);
var
  bmp: TBitmap;
begin
  if (numb >= 0) and (numb < number) and (items[numb] <> nil) then
  begin
    bmp := items[numb].GetIcon;
    Resource_Icon_Replace(images[numb], bmp);
    bmp.Free;
  end;
end;

procedure Background_Properties_Closed(numb: Integer);
begin
  if (numb >= 0) and (numb < number) and (items[numb] <> nil) then
  begin
    forms[numb] := nil;
    Background_Icon_Changed(numb);
    ResourceTree_Repaint;
  end;
end;

end.
