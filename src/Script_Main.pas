unit Script_Main;

{$mode delphi}{$H+}

interface

uses
  ComCtrls, Support_Stream, Script_Class;

var
  Script_Changed: Boolean;

procedure Script_Init;
procedure Script_Import(fname: string);
procedure Script_Export_Group(fname: string; node: TTreeNode);
procedure Script_Export(fname: string);
function Script_Load(str: CStream): Boolean;
function Script_Merge(str: CStream; var delta: Integer): Boolean;
function Script_Save(str: CStream; exe: Boolean): Boolean;
function Script_Add: Integer;
function Script_Duplicate(ind: Integer): Integer;
function Script_Delete(ind: Integer): Boolean;
function Script_Number: Integer;
function Script_Exists(ind: Integer): Boolean;
function Script_Name(ind: Integer): string;
procedure Script_SetName(ind: Integer; nm: string);
function Script_Find(nm: string): Integer;
function Script_Data(ind: Integer): CScript;
function Script_ImageIndex(ind: Integer): Integer;
procedure Script_EditProperties(ind: Integer);
procedure Script_Properties_Closed(ind: Integer);

implementation

uses
  SysUtils, Dialogs, Support_File, Maker_Form, Maker_Preferences,
  Resource_Tree, Script_Form;

var
  items: array of CScript = nil;
  forms: array of TScriptForm = nil;
  names: array of string = nil;
  number: Integer = 0;

procedure Script_Init;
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
    SetLength(items, 0);
    SetLength(forms, 0);
    SetLength(names, 0);
    number := 0;
  end;
  Script_Changed := False;
end;

procedure Script_Import(fname: string);
var
  f: TextFile;
  line, nm, scr: string;
  cnt, ind: Integer;
  group, node: TTreeNode;
begin
  AssignFile(f, fname);
  cnt := 0;
  Reset(f);
  repeat
    ReadLn(f, line);
    if Pos('#define', line) = 1 then
      Inc(cnt);
  until Eof(f);
  if cnt = 0 then
  begin
    ShowMessage('File contains no scripts.');
    CloseFile(f);
    Exit;
  end;
  if cnt = 1 then
    group := ScriptRoot
  else
    group := ResourceTree_AddGroup(ScriptRoot, ChangeFileExt(ExtractFileName(fname), ''));
  Reset(f);
  repeat
    ReadLn(f, line);
  until Eof(f) or (Pos('#define', line) = 1);
  while not Eof(f) do
  begin
    line := Copy(line, 8, 100000);
    nm := Trim(line);
    node := ResourceTree_Add(group, 3, 7);
    ResourceTree_ChangeName(node, nm);
    ind := ResourceTree_Index(node);
    scr := '';
    while not Eof(f) do
    begin
      ReadLn(f, line);
      if Pos('#define', line) = 1 then
        Break;
      if scr <> '' then
        scr := scr + #10;
      scr := scr + line;
    end;
    items[ind].script := scr;
  end;
  CloseFile(f);
end;

procedure DoExportGroup(var f: TextFile; node: TTreeNode);
var
  ind, i: Integer;
begin
  if ResourceTree_Type(node) = 3 then
  begin
    ind := ResourceTree_Index(node);
    if items[ind] <> nil then
    begin
      WriteLn(f, '#define ' + names[ind]);
      WriteLn(f, items[ind].script);
    end;
  end
  else
  begin
    for i := 0 to node.Count - 1 do
      DoExportGroup(f, node.Items[i]);
  end;
end;

procedure Script_Export_Group(fname: string; node: TTreeNode);
var
  f: TextFile;
begin
  AssignFile(f, fname);
  Rewrite(f);
  DoExportGroup(f, node);
  CloseFile(f);
end;

procedure Script_Export(fname: string);
begin
  Script_Export_Group(fname, ScriptRoot);
end;

function Script_Load(str: CStream): Boolean;
var
  i: Integer;
  ex: Boolean;
begin
  Result := False;
  Script_Init;
  if str.ReadInteger <> 400 then
    Exit;
  number := str.ReadInteger;
  SetLength(items, number);
  SetLength(forms, number);
  SetLength(names, number);
  for i := 0 to number - 1 do
  begin
    ex := str.ReadBoolean;
    items[i] := nil;
    forms[i] := nil;
    names[i] := '';
    if ex then
    begin
      names[i] := str.ReadString;
      items[i] := CScript.Create;
      if not items[i].LoadFromStream(str) then
        Exit;
    end;
  end;
  Script_Changed := False;
  Result := True;
end;

function Script_Merge(str: CStream; var delta: Integer): Boolean;
var
  i, n: Integer;
  ex: Boolean;
begin
  Result := False;
  delta := number;
  if str.ReadInteger <> 400 then
    Exit;
  n := str.ReadInteger;
  SetLength(items, number + n);
  SetLength(forms, number + n);
  SetLength(names, number + n);
  for i := number to number + n - 1 do
  begin
    ex := str.ReadBoolean;
    items[i] := nil;
    forms[i] := nil;
    names[i] := '';
    if ex then
    begin
      names[i] := str.ReadString;
      items[i] := CScript.Create;
      if not items[i].LoadFromStream(str) then
        Exit;
    end;
  end;
  number := number + n;
  if n > 0 then
    Script_Changed := True;
  Result := True;
end;

function Script_Save(str: CStream; exe: Boolean): Boolean;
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

function Script_Add: Integer;
begin
  if Length(items) = number then
  begin
    SetLength(items, number + 5);
    SetLength(forms, number + 5);
    SetLength(names, number + 5);
  end;
  Inc(number);
  items[number - 1] := CScript.Create;
  names[number - 1] := 'script' + IntToStr(number - 1);
  forms[number - 1] := nil;
  Result := number - 1;
  Script_Changed := True;
end;

function Script_Duplicate(ind: Integer): Integer;
begin
  Result := Script_Add;
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
    items[Result].Assign(items[ind]);
end;

function Script_Delete(ind: Integer): Boolean;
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
    Script_Changed := True;
    Result := True;
  end;
end;

function Script_Number: Integer;
begin
  Result := number;
end;

function Script_Exists(ind: Integer): Boolean;
begin
  Result := (ind >= 0) and (ind < number) and (items[ind] <> nil);
end;

function Script_Name(ind: Integer): string;
begin
  Result := '<undefined>';
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
    Result := names[ind];
end;

procedure Script_SetName(ind: Integer; nm: string);
begin
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
  begin
    names[ind] := nm;
    if forms[ind] <> nil then
      forms[ind].NameEdit.Text := nm;
    Script_Changed := True;
  end;
end;

function Script_Find(nm: string): Integer;
var
  i: Integer;
begin
  Result := -1;
  for i := 0 to number - 1 do
    if (items[i] <> nil) and (names[i] = nm) then
    begin
      Result := i;
      Exit;
    end;
end;

function Script_Data(ind: Integer): CScript;
begin
  Result := nil;
  if (ind >= 0) and (ind < number) then
    Result := items[ind];
end;

function Script_ImageIndex(ind: Integer): Integer;
begin
  Result := 0;
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
    Result := 11;
end;

procedure Script_EditProperties(ind: Integer);
var
  s: string;
begin
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
  begin
    if (not pref_codeeditorinternal) and (pref_codeeditor <> '') and
       FileExists(pref_codeeditor) then
    begin
      MainForm.Hide;
      s := File_EditExternal(items[ind].script, pref_codeeditor);
      MainForm.Show;
      if s <> items[ind].script then
      begin
        items[ind].script := s;
        Script_Changed := True;
      end;
    end
    else if forms[ind] <> nil then
      forms[ind].BringToFront
    else
      forms[ind] := Script_ShowForm(ind);
  end;
end;

procedure Script_Properties_Closed(ind: Integer);
begin
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
  begin
    forms[ind] := nil;
    ResourceTree_Repaint;
  end;
end;

end.
