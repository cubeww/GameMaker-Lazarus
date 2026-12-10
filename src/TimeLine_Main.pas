unit TimeLine_Main;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Support_Stream, TimeLine_Class;

var
  TimeLine_Changed: Boolean;

procedure TimeLine_Init;
function TimeLine_Load(str: CStream): Boolean;
function TimeLine_Merge(str: CStream; var delta: Integer): Boolean;
procedure TimeLine_Adjust(dsnd, dspr, dbgr, dpth, dscr, dobj, drm, dfnt, dtl: Integer);
function TimeLine_Save(str: CStream; exe: Boolean): Boolean;
function TimeLine_Add: Integer;
function TimeLine_Duplicate(ind: Integer): Integer;
function TimeLine_Delete(ind: Integer): Boolean;
function TimeLine_Number: Integer;
function TimeLine_Exists(ind: Integer): Boolean;
function TimeLine_Name(ind: Integer): string;
procedure TimeLine_SetName(ind: Integer; name: string);
function TimeLine_Find(name: string): Integer;
function TimeLine_Data(ind: Integer): CTimeLine;
function TimeLine_ImageIndex(ind: Integer): Integer;
procedure TimeLine_EditProperties(ind: Integer);
procedure TimeLine_Properties_Closed(ind: Integer);
procedure TimeLine_Adapt_Action_Panel;

implementation

uses
  TimeLine_Form, Resource_Tree;

var
  items: array of CTimeLine = nil;
  forms: array of TTimeLineForm = nil;
  names: array of string = nil;
  number: Integer = 0;

procedure TimeLine_Init;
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
  TimeLine_Changed := False;
end;

function TimeLine_Load(str: CStream): Boolean;
var
  i: Integer;
  exists: Boolean;
begin
  Result := False;
  TimeLine_Init;
  if str.ReadInteger <> 500 then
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
      items[i] := CTimeLine.Create;
      if not items[i].LoadFromStream(str) then
        Exit;
    end;
  end;
  TimeLine_Changed := False;
  Result := True;
end;

function TimeLine_Merge(str: CStream; var delta: Integer): Boolean;
var
  n, i: Integer;
  exists: Boolean;
begin
  Result := False;
  delta := number;
  if str.ReadInteger <> 500 then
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
      items[i] := CTimeLine.Create;
      if not items[i].LoadFromStream(str) then
        Exit;
    end;
  end;
  number := number + n;
  if n > 0 then
    TimeLine_Changed := True;
  Result := True;
end;

procedure TimeLine_Adjust(dsnd, dspr, dbgr, dpth, dscr, dobj, drm, dfnt, dtl: Integer);
var
  i: Integer;
begin
  for i := dtl to number - 1 do
    if TimeLine_Exists(i) then
      items[i].Adjust(dsnd, dspr, dbgr, dpth, dscr, dobj, drm, dfnt, dtl);
end;

function TimeLine_Save(str: CStream; exe: Boolean): Boolean;
var
  i: Integer;
begin
  Result := False;
  str.WriteInteger(500);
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

function TimeLine_Add: Integer;
begin
  if Length(items) = number then
  begin
    SetLength(items, number + 5);
    SetLength(forms, number + 5);
    SetLength(names, number + 5);
  end;
  Inc(number);
  items[number - 1] := CTimeLine.Create;
  names[number - 1] := 'timeline' + IntToStr(number - 1);
  forms[number - 1] := nil;
  Result := number - 1;
  TimeLine_Changed := True;
end;

function TimeLine_Duplicate(ind: Integer): Integer;
begin
  Result := TimeLine_Add;
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
    items[Result].Assign(items[ind]);
end;

function TimeLine_Delete(ind: Integer): Boolean;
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
    TimeLine_Changed := True;
    Result := True;
  end;
end;

function TimeLine_Number: Integer;
begin
  Result := number;
end;

function TimeLine_Exists(ind: Integer): Boolean;
begin
  Result := (ind >= 0) and (ind < number) and (items[ind] <> nil);
end;

function TimeLine_Name(ind: Integer): string;
begin
  Result := '<undefined>';
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
    Result := names[ind];
end;

procedure TimeLine_SetName(ind: Integer; name: string);
begin
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
  begin
    names[ind] := name;
    if forms[ind] <> nil then
      forms[ind].NameEdit.Text := name;
    TimeLine_Changed := True;
  end;
end;

function TimeLine_Find(name: string): Integer;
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

function TimeLine_Data(ind: Integer): CTimeLine;
begin
  Result := nil;
  if (ind >= 0) and (ind < number) then
    Result := items[ind];
end;

function TimeLine_ImageIndex(ind: Integer): Integer;
begin
  Result := 0;
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
    Result := 19;
end;

procedure TimeLine_EditProperties(ind: Integer);
begin
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
  begin
    if forms[ind] <> nil then
      forms[ind].BringToFront
    else
      forms[ind] := TimeLine_ShowForm(ind);
  end;
end;

procedure TimeLine_Properties_Closed(ind: Integer);
begin
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
  begin
    forms[ind] := nil;
    ResourceTree_Repaint;
  end;
end;

procedure TimeLine_Adapt_Action_Panel;
var
  i: Integer;
begin
  if forms <> nil then
    for i := 0 to number - 1 do
      if forms[i] <> nil then
        forms[i].RecreateActionPanel;
end;

end.
