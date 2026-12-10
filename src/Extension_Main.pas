unit Extension_Main;

{$mode delphi}{$H+}

interface

uses
  Classes, Support_Stream;

var
  extension_changed: Boolean;
  Extension_Directory: string;

procedure Extension_Read;
procedure Extension_Init;
function Extension_Load(str: CStream): Boolean;
function Extension_Merge(str: CStream): Boolean;
function Extension_Save(str: CStream; forexe: Boolean): Boolean;
procedure Extension_Add(ind: Integer);
procedure Extension_Delete(ind: Integer);
function Extension_Used(ind: Integer): Boolean;
function Extension_Hidden(ind: Integer): Boolean;
function Extension_Number: Integer;
function Extension_Name(ind: Integer): string;
function Extension_Find(nm: string): Integer;
function Extension_Function_Exists(nm: string): Boolean;
function Extension_Constant_Exists(nm: string): Boolean;
function Extension_Function_GetId(nm: string): Integer;
function Extension_Function_GetArguments(fid: Integer): Integer;
procedure Extension_Function_Names(var list: TStringList);
procedure Extension_Constant_Names(var list: TStringList);
procedure Extension_HelpLines(str: string; var lst: TStringList);
function Extension_HelpFiles(var list: array of Integer): Integer;
function Extension_HelpFile(ind: Integer): string;
function Extension_Description(ind: Integer): string;
function Extension_Author(ind: Integer): string;
function Extension_Version(ind: Integer): string;
function Extension_Date(ind: Integer): string;
function Extension_License(ind: Integer): string;
procedure Extension_LibFiles(var list: TStringList);
procedure Extension_EditProperties;
procedure Extension_Install_Package(fn: string);
procedure Extension_Uninstall_Package(ind: Integer);

implementation

uses
  SysUtils, Forms, Dialogs, Controls,
  Extension_Class, Extension_Form, Maker_Pro;

var
  items: array of CExtensionPackage = nil;
  number: Integer = 0;
  used: array of Boolean;
  usedname: array[0..10000] of string;
  usedcount: Integer;

procedure Extension_Read;
var
  i, fid: Integer;
  dir: string;
  sr: TSearchRec;
  list: TStringList;
begin
  if number > 0 then
    for i := 0 to number - 1 do
      items[i].Free;
  SetLength(items, 0);
  SetLength(used, 0);
  number := 0;
  fid := 0;

  list := TStringList.Create;
  {$IFDEF DARWIN}
  dir := ExtractFilePath(Application.ExeName) + '../Resources/extensions/';
  {$ELSE}
  dir := ExtractFilePath(Application.ExeName) + 'extensions' + DirectorySeparator;
  {$ENDIF}
  if DirectoryExists(dir) then
  begin
    if FindFirst(dir + '*.ged', 0, sr) = 0 then
    begin
      repeat
        list.Add(dir + sr.Name);
      until FindNext(sr) <> 0;
      FindClose(sr);
    end;
  end;

  if (Extension_Directory <> '') and (not SameText(dir, Extension_Directory)) then
  begin
    dir := Extension_Directory;
    if FindFirst(dir + '*.ged', 0, sr) = 0 then
    begin
      repeat
        list.Add(dir + sr.Name);
      until FindNext(sr) <> 0;
      FindClose(sr);
    end;
  end;

  list.Sort;
  number := list.Count;
  SetLength(items, number);
  SetLength(used, number);
  for i := 0 to number - 1 do
  begin
    items[i] := CExtensionPackage.Create;
    if not items[i].LoadFromFile(list[i], fid) then
      ShowMessage('Error loading extension package: ' + list[i]);
    used[i] := False;
  end;
  list.Free;
end;

procedure Extension_Init;
var
  i: Integer;
begin
  for i := 0 to number - 1 do
    used[i] := False;
  extension_changed := False;
end;

function Extension_Load(str: CStream): Boolean;
var
  i, n, ind: Integer;
  nm: string;
begin
  Result := False;
  for i := 0 to number - 1 do
    used[i] := False;
  if str.ReadInteger <> 700 then Exit;
  n := str.ReadInteger;
  for i := 0 to n - 1 do
  begin
    nm := str.ReadString;
    ind := Extension_Find(nm);
    if ind < 0 then
      ShowMessage('Cannot find extension package: ' + nm)
    else
      used[ind] := True;
  end;
  extension_changed := False;
  Result := True;
end;

function Extension_Merge(str: CStream): Boolean;
var
  i, n, ind: Integer;
  nm: string;
begin
  Result := False;
  if str.ReadInteger <> 700 then Exit;
  n := str.ReadInteger;
  for i := 0 to n - 1 do
  begin
    nm := str.ReadString;
    ind := Extension_Find(nm);
    if ind < 0 then
      ShowMessage('Cannot find extension package: ' + nm)
    else
      used[ind] := True;
  end;
  Result := True;
end;

function Extension_Save(str: CStream; forexe: Boolean): Boolean;
var
  i, j, n, ind: Integer;
  changed: Boolean;
  lused: array of Boolean;
  nm: string;
begin
  Result := False;
  if not forexe then
  begin
    str.WriteInteger(700);
    n := 0;
    for i := 0 to number - 1 do
      if used[i] then Inc(n);
    str.WriteInteger(n);
    for i := 0 to number - 1 do
      if used[i] then
        str.WriteString(items[i].name);
    Result := True;
  end
  else
  begin
    SetLength(lused, number);
    for i := 0 to number - 1 do
      lused[i] := used[i];
    changed := True;
    while changed do
    begin
      changed := False;
      for i := 0 to number - 1 do
        if lused[i] then
          for j := 0 to items[i].cuses - 1 do
          begin
            nm := items[i].used[j];
            ind := Extension_Find(nm);
            if ind >= 0 then
            begin
              if not lused[ind] then changed := True;
              lused[ind] := True;
            end
            else
              ShowMessage('Cannot find used extension package: ' + nm);
          end;
    end;
    str.WriteInteger(700);
    n := 0;
    for i := 0 to number - 1 do
      if lused[i] then Inc(n);
    str.WriteInteger(n);
    for i := 0 to number - 1 do
      if lused[i] then
        if not items[i].SaveToExeStream(str) then Exit;
    Result := True;
  end;
end;

procedure Extension_Add(ind: Integer);
begin
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
    used[ind] := True;
end;

procedure Extension_Delete(ind: Integer);
begin
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
    used[ind] := False;
end;

function Extension_Used(ind: Integer): Boolean;
begin
  Result := False;
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
    Result := used[ind];
end;

function Extension_Hidden(ind: Integer): Boolean;
begin
  Result := True;
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
    Result := items[ind].hidden;
end;

function Extension_Number: Integer;
begin
  Result := number;
end;

function Extension_Name(ind: Integer): string;
begin
  Result := '';
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
    Result := items[ind].name;
end;

function Extension_Find(nm: string): Integer;
var
  i: Integer;
begin
  Result := -1;
  for i := 0 to number - 1 do
    if (items[i] <> nil) and (items[i].name = nm) then
    begin
      Result := i;
      Exit;
    end;
end;

function Extension_Function_Exists(nm: string): Boolean;
var
  i: Integer;
begin
  Result := False;
  for i := 0 to number - 1 do
    if used[i] then
    begin
      Result := items[i].FunctionFindName(nm, False) <> nil;
      if Result then Exit;
    end;
end;

function Extension_Constant_Exists(nm: string): Boolean;
var
  i: Integer;
begin
  Result := False;
  for i := 0 to number - 1 do
    if used[i] then
    begin
      Result := items[i].ConstantFindName(nm, False) <> nil;
      if Result then Exit;
    end;
end;

function Extension_Function_GetId(nm: string): Integer;
var
  i: Integer;
  f: CExtensionFunction;
begin
  Result := -1;
  for i := 0 to number - 1 do
    if used[i] then
    begin
      f := items[i].FunctionFindName(nm, False);
      if f <> nil then
        Result := f.id;
      if Result >= 0 then Exit;
    end;
end;

function Extension_Function_GetArguments(fid: Integer): Integer;
var
  i: Integer;
  f: CExtensionFunction;
begin
  Result := -100;
  for i := 0 to number - 1 do
    if used[i] then
    begin
      f := items[i].FunctionFindId(fid, False);
      if f <> nil then
        Result := f.argnumb;
      if Result >= 0 then Exit;
    end;
end;

procedure Extension_Function_Names(var list: TStringList);
var
  i: Integer;
begin
  for i := 0 to number - 1 do
    if used[i] then
      items[i].FunctionNames(False, list);
end;

procedure Extension_Constant_Names(var list: TStringList);
var
  i: Integer;
begin
  for i := 0 to number - 1 do
    if used[i] then
      items[i].ConstantNames(False, list);
end;

procedure Extension_HelpLines(str: string; var lst: TStringList);
var
  i: Integer;
begin
  for i := 0 to number - 1 do
    if used[i] then
      items[i].HelpLines(str, False, lst);
end;

function Extension_HelpFiles(var list: array of Integer): Integer;
var
  i: Integer;
begin
  Result := 0;
  for i := 0 to number - 1 do
    if items[i].helpfile <> '' then
    begin
      list[Result] := i;
      Inc(Result);
    end;
end;

function Extension_HelpFile(ind: Integer): string;
begin
  Result := '';
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
    Result := items[ind].helpfile;
end;

function Extension_Description(ind: Integer): string;
begin
  Result := '';
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
    Result := items[ind].description;
end;

function Extension_Author(ind: Integer): string;
begin
  Result := '';
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
    Result := items[ind].author;
end;

function Extension_Version(ind: Integer): string;
begin
  Result := '';
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
    Result := items[ind].version;
end;

function Extension_Date(ind: Integer): string;
begin
  Result := '';
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
    Result := items[ind].date;
end;

function Extension_License(ind: Integer): string;
begin
  Result := '';
  if (ind >= 0) and (ind < number) and (items[ind] <> nil) then
    Result := items[ind].license;
end;

procedure Extension_LibFiles(var list: TStringList);
var
  i: Integer;
begin
  for i := 0 to number - 1 do
    if used[i] then
      items[i].LibFiles(list);
end;

procedure Extension_EditProperties;
begin
  if Pro_Check then
    Extension_ShowForm
  else
    ShowMessage('Extension packages can only be used in the Pro Edition.');
end;

procedure SaveUsed;
var
  i: Integer;
begin
  usedcount := 0;
  for i := 0 to Extension_Number - 1 do
    if Extension_Used(i) then
    begin
      usedname[usedcount] := Extension_Name(i);
      Inc(usedcount);
    end;
end;

procedure RestoreUsed;
var
  i: Integer;
begin
  for i := 0 to Extension_Number - 1 do
    Extension_Delete(i);
  for i := 0 to usedcount - 1 do
    Extension_Add(Extension_Find(usedname[i]));
end;

procedure Extension_Install_Package(fn: string);
var
  ver, res, i, key, p, fid: Integer;
  dir: string;
  str, dstr: CStream;
  helpstr: TMemoryStream;
  filestrs: array of TMemoryStream;
  ext: CExtensionPackage;
begin
  SaveUsed;
  str := CStream.Create;
  try
    str.LoadFromFile(fn);
  except
    str.Free;
    Exit;
  end;

  fid := 0;
  ext := nil;
  helpstr := nil;
  try
    if str.ReadInteger <> 1234321 then
    begin
      ShowMessage('Not a valid extension package.');
      str.Free;
      Exit;
    end;
    ver := str.ReadInteger;
    if ver <> 701 then
    begin
      ShowMessage('Extension package is not for this version of Game Maker.');
      str.Free;
      Exit;
    end;
    key := str.ReadInteger;
    str.Decrypt(key, str.Position + 1, 0);
    ext := CExtensionPackage.Create;
    if not ext.LoadFromStream(str, fid) then
    begin
      ShowMessage('An error occurred reading the extension package.');
      ext.Free;
      str.Free;
      Exit;
    end;
    if Extension_Find(ext.name) >= 0 then
    begin
      res := MessageDlg('Extension package ' + ext.name +
        ' does already exist. Do you want to overwrite it?',
        mtConfirmation, [mbYes, mbNo], 0);
      if res = mrNo then
      begin
        ext.Free;
        str.Free;
        Exit;
      end;
      Extension_Uninstall_Package(Extension_Find(ext.name));
    end;
    helpstr := nil;
    if ext.helpfile <> '' then
      helpstr := str.ReadStreamC;
    SetLength(filestrs, ext.cincludes);
    for i := 0 to ext.cincludes - 1 do
      filestrs[i] := str.ReadStreamC;
  except
    ShowMessage('An error occurred reading the extension package.');
    ext.Free;
    str.Free;
    Exit;
  end;
  str.Free;

  dir := Extension_Directory;
  try
    if (ext.helpfile <> '') and (helpstr <> nil) then
    begin
      ext.helpfile := ext.name + ExtractFileExt(ext.helpfile);
      helpstr.SaveToFile(dir + ext.helpfile);
    end;
    for i := 0 to ext.cincludes - 1 do
      if ext.includes[i].kind = 3 then
      begin
        ext.includes[i].filename := ext.name + IntToStr(i) + '.lib';
        filestrs[i].SaveToFile(dir + ext.includes[i].filename);
      end;
    dstr := CStream.Create;
    key := (Random(100) + 13) * 256 + Random(256);
    dstr.WriteInteger(key);
    p := dstr.Position;
    for i := 0 to ext.cincludes - 1 do
      if ext.includes[i].kind <> 3 then
        dstr.WriteStreamC(filestrs[i]);
    dstr.Encrypt(key, p + 1, 0);
    dstr.SaveToFile(dir + ext.name + '.dat');
    dstr.Free;
    if not ext.SaveToFile(dir + ext.name + '.ged') then
    begin
      ShowMessage('An error occurred installing the extension package.');
      if helpstr <> nil then helpstr.Free;
      for i := 0 to ext.cincludes - 1 do
        filestrs[i].Free;
      ext.Free;
      Exit;
    end;
  except
    ShowMessage('An error occurred installing the extension package.');
    if helpstr <> nil then helpstr.Free;
    for i := 0 to ext.cincludes - 1 do
      filestrs[i].Free;
    ext.Free;
    Exit;
  end;

  if helpstr <> nil then helpstr.Free;
  for i := 0 to ext.cincludes - 1 do
    filestrs[i].Free;
  ext.Free;

  Extension_Read;
  RestoreUsed;
end;

procedure Extension_Uninstall_Package(ind: Integer);
var
  i: Integer;
  list: TStringList;
  dir: string;
begin
  if (ind < 0) or (ind >= number) or (items[ind] = nil) then Exit;
  SaveUsed;
  list := TStringList.Create;
  items[ind].LibFiles(list);
  dir := Extension_Directory;
  if not FileExists(dir + items[ind].name + '.ged') then
  begin
    {$IFDEF DARWIN}
    dir := ExtractFilePath(Application.ExeName) + '../Resources/extensions/';
    {$ELSE}
    dir := ExtractFilePath(Application.ExeName) + 'extensions' + DirectorySeparator;
    {$ENDIF}
  end;
  for i := 0 to list.Count - 1 do
    DeleteFile(dir + list[i]);
  list.Free;
  if items[ind].helpfile <> '' then
    DeleteFile(dir + items[ind].helpfile);
  DeleteFile(dir + items[ind].name + '.dat');
  DeleteFile(dir + items[ind].name + '.ged');
  Extension_Read;
  RestoreUsed;
end;

end.
