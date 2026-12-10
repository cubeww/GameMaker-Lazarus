unit Sprite_Main;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Graphics,
  Support_Stream, Sprite_Class;

var
  Sprite_Changed: Boolean;

procedure Sprite_Init;
function Sprite_Load(str: CStream): Boolean;
function Sprite_Merge(str: CStream; var delta: Integer): Boolean;
function Sprite_Save(str: CStream; exe: Boolean): Boolean;
function Sprite_Add: Integer;
function Sprite_Duplicate(numb: Integer): Integer;
function Sprite_Delete(numb: Integer): Boolean;
function Sprite_Number: Integer;
function Sprite_Exists(numb: Integer): Boolean;
function Sprite_Name(numb: Integer): string;
procedure Sprite_SetName(numb: Integer; name: string);
function Sprite_Find(name: string): Integer;
function Sprite_Data(numb: Integer): CSprite;
function Sprite_ImageIndex(numb: Integer): Integer;
procedure Sprite_EditProperties(numb: Integer);
procedure Sprite_Icon_Changed(numb: Integer);
procedure Sprite_Properties_Closed(numb: Integer);

implementation

uses
  Sprite_Form, Resource_Icon, Resource_Tree;

var
  items: array of CSprite = nil;
  forms: array of TSpriteForm = nil;
  names: array of string = nil;
  images: array of Integer = nil;
  number: Integer = 0;

procedure Sprite_Init;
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
    images := nil;
    number := 0;
  end;
  Sprite_Changed := False;
end;

function Sprite_Load(str: CStream): Boolean;
var
  i: Integer;
  exists: Boolean;
  bmp: TBitmap;
begin
  Result := False;
  Sprite_Init;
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
  SetLength(images, number);
  for i := 0 to number - 1 do
  begin
    exists := str.ReadBoolean;
    items[i] := nil;
    forms[i] := nil;
    names[i] := '';
    images[i] := -1;
    if exists then
    begin
      names[i] := str.ReadString;
      items[i] := CSprite.Create;
      if not items[i].LoadFromStream(str) then
        Exit;
      bmp := items[i].GetIcon;
      images[i] := Resource_Icon_Add(bmp);
      FreeAndNil(bmp);
    end;
  end;
  Sprite_Changed := False;
  Result := True;
end;

function Sprite_Merge(str: CStream; var delta: Integer): Boolean;
var
  n, i: Integer;
  exists: Boolean;
  bmp: TBitmap;
begin
  Result := False;
  delta := number;
  if str.ReadInteger <> 400 then
    Exit;
  n := str.ReadInteger;
  SetLength(items, number + n);
  SetLength(forms, number + n);
  SetLength(names, number + n);
  SetLength(images, number + n);
  for i := number to number + n - 1 do
  begin
    exists := str.ReadBoolean;
    items[i] := nil;
    forms[i] := nil;
    names[i] := '';
    images[i] := -1;
    if exists then
    begin
      names[i] := str.ReadString;
      items[i] := CSprite.Create;
      if not items[i].LoadFromStream(str) then
        Exit;
      bmp := items[i].GetIcon;
      images[i] := Resource_Icon_Add(bmp);
      bmp.Free;
    end;
  end;
  number := number + n;
  if n > 0 then
    Sprite_Changed := True;
  Result := True;
end;

function Sprite_Save(str: CStream; exe: Boolean): Boolean;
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
      if not items[i].SaveToStream(str, exe) then
        Exit;
    end;
  end;
  Result := True;
end;

function Sprite_Add: Integer;
var
  bmp: TBitmap;
begin
  if Length(items) = number then
  begin
    SetLength(items, number + 5);
    SetLength(forms, number + 5);
    SetLength(names, number + 5);
    SetLength(images, number + 5);
  end;
  Inc(number);
  items[number - 1] := CSprite.Create;
  names[number - 1] := 'sprite' + IntToStr(number - 1);
  forms[number - 1] := nil;
  bmp := items[number - 1].GetIcon;
  images[number - 1] := Resource_Icon_Add(bmp);
  bmp.Free;
  Result := number - 1;
  Sprite_Changed := True;
end;

function Sprite_Duplicate(numb: Integer): Integer;
var
  bmp: TBitmap;
begin
  Result := Sprite_Add;
  if (numb >= 0) and (numb < number) and (items[numb] <> nil) then
  begin
    items[Result].Assign(items[numb]);
    bmp := items[Result].GetIcon;
    Resource_Icon_Replace(images[Result], bmp);
    bmp.Free;
  end;
end;

function Sprite_Delete(numb: Integer): Boolean;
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
    Sprite_Changed := True;
    Result := True;
  end;
end;

function Sprite_Number: Integer;
begin
  Result := number;
end;

function Sprite_Exists(numb: Integer): Boolean;
begin
  Result := (numb >= 0) and (numb < number) and (items[numb] <> nil);
end;

function Sprite_Name(numb: Integer): string;
begin
  Result := '<undefined>';
  if (numb >= 0) and (numb < number) and (items[numb] <> nil) then
    Result := names[numb];
end;

procedure Sprite_SetName(numb: Integer; name: string);
begin
  if (numb >= 0) and (numb < number) and (items[numb] <> nil) then
  begin
    names[numb] := name;
    if forms[numb] <> nil then
      forms[numb].NameEdit.Text := name;
    Sprite_Changed := True;
  end;
end;

function Sprite_Find(name: string): Integer;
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

function Sprite_Data(numb: Integer): CSprite;
begin
  Result := nil;
  if (numb >= 0) and (numb < number) then
    Result := items[numb];
end;

function Sprite_ImageIndex(numb: Integer): Integer;
begin
  Result := 0;
  if (numb >= 0) and (numb < number) and (items[numb] <> nil) then
    Result := images[numb];
end;

procedure Sprite_EditProperties(numb: Integer);
begin
  if (numb >= 0) and (numb < number) and (items[numb] <> nil) then
  begin
    if forms[numb] <> nil then
      forms[numb].BringToFront
    else
      forms[numb] := Sprite_ShowForm(numb);
  end;
end;

procedure Sprite_Icon_Changed(numb: Integer);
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

procedure Sprite_Properties_Closed(numb: Integer);
begin
  if (numb >= 0) and (numb < number) and (items[numb] <> nil) then
  begin
    forms[numb] := nil;
    Sprite_Icon_Changed(numb);
    ResourceTree_Repaint;
  end;
end;

end.
