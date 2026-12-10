{$mode delphi}{$H+}

unit Support_File;

interface

uses
  Classes, SysUtils, Dialogs, Controls, DateUtils, Process, LCLIntf,
  Support_Menu;

var
  tempmain: string;
  tempdir: string;

function File_ShellExecute(prog, args, dir: string; wait: boolean): boolean;
function File_EditExternal(str, prog: string): string;
function CreateTempDir(dir: string): boolean;
procedure MakeTempDir;
procedure DestroyDir(base, dir: string);
procedure DestroyTempDir;
function File_TempFile(ext: string): string;
function File_TempFileWithBase(base, ext: string): string;
procedure File_RemoveTempDirs;
function File_HomeDir: string;

implementation

function File_ShellExecute(prog, args, dir: string; wait: boolean): boolean;
var
  Proc: TProcess;
  {$IFNDEF DARWIN}
  s: string;
  {$ENDIF}
begin
  Result := false;
  {$IFDEF DARWIN}
  if AnsiPos('http', prog) = 1 then
  begin
    args := prog + ' ' + args;
    prog := 'open';
  end;
  Proc := TProcess.Create(nil);
  try
    {$PUSH}{$WARN SYMBOL_DEPRECATED OFF}
    Proc.CommandLine := '"' + prog + '" ' + args;
    {$POP}
    Proc.CurrentDirectory := dir;
    if wait then
      Proc.Options := Proc.Options + [poWaitOnExit];
    Proc.Execute;
  finally
    Proc.Free;
  end;
  Result := true;
  {$ELSE}
  if (AnsiPos('http', LowerCase(prog)) = 1) or
     (AnsiPos('mailto:', LowerCase(prog)) = 1) then
  begin
    Result := OpenURL(prog);
    Exit;
  end;
  if SameText(prog, 'open') then
  begin
    s := Trim(args);
    if (AnsiPos('http', LowerCase(s)) = 1) or
       (AnsiPos('mailto:', LowerCase(s)) = 1) then
    begin
      Result := OpenURL(s);
      Exit;
    end;
    if (Length(s) >= 2) and (s[1] = '"') and (s[Length(s)] = '"') then
      s := Copy(s, 2, Length(s) - 2);
    Result := OpenDocument(s);
    Exit;
  end;
  Proc := TProcess.Create(nil);
  try
    try
      {$PUSH}{$WARN SYMBOL_DEPRECATED OFF}
      Proc.CommandLine := '"' + prog + '" ' + args;
      {$POP}
      if dir <> '' then
        Proc.CurrentDirectory := dir;
      if wait then
        Proc.Options := Proc.Options + [poWaitOnExit];
      Proc.Execute;
      Result := true;
    except
      Result := false;
    end;
  finally
    Proc.Free;
  end;
  {$ENDIF}
end;

function File_EditExternal(str, prog: string): string;
var
  fn, s: string;
  f: TextFile;
begin
  Result := str;
  if (prog <> '') and FileExists(prog) then
  begin
    fn := File_TempFile('.txt');
    AssignFile(f, fn);
    Rewrite(f);
    Write(f, str);
    CloseFile(f);
    {$IFDEF DARWIN}
    File_ShellExecute('open', '-W -n -a "' + prog + '" "' + fn + '"', ExtractFilePath(prog), true);
    {$ELSE}
    File_ShellExecute(prog, '"' + fn + '"', ExtractFilePath(prog), true);
    {$ENDIF}
    if FileExists(fn) then
    begin
      Result := '';
      AssignFile(f, fn);
      Reset(f);
      while not Eof(f) do
      begin
        ReadLn(f, s);
        Result := Result + s + #13#10;
      end;
      CloseFile(f);
      DeleteFile(fn);
    end
    else
      ShowMessage('Failed to read back the code file.');
  end;
end;

function CreateTempDir(dir: string): boolean;
begin
  tempmain := ExcludeTrailingPathDelimiter(dir);
  repeat
    tempdir := tempmain + DirectorySeparator + 'gm_ttt_' + IntToStr(Random(100000));
  until not DirectoryExists(tempdir);
  Result := ForceDirectories(tempdir);
end;

procedure MakeTempDir;
var
  s: string;
begin
  Randomize;
  {$IFDEF DARWIN}
  s := GetEnvironmentVariable('temp');
  if s = '' then
    s := '/tmp';
  if not CreateTempDir(s) then
    if not CreateTempDir('/tmp') then
      if not CreateTempDir(GetCurrentDir) then
        ShowMessage('Failed to create temp dir. This can cause serious problems with sounds, etc.');
  {$ELSE}
  s := GetEnvironmentVariable('TEMP');
  if s = '' then
    s := GetEnvironmentVariable('TMP');
  if s = '' then
    s := GetTempDir(false);
  if not CreateTempDir(s) then
    if not CreateTempDir(GetTempDir(false)) then
      if not CreateTempDir(GetCurrentDir) then
        ShowMessage('Failed to create temp dir. This can cause serious problems with sounds, etc.');
  {$ENDIF}
end;

procedure DestroyDir(base, dir: string);
var
  sr: TSearchRec;
  p: string;
begin
  if DirectoryExists(dir) then
  begin
    p := IncludeTrailingPathDelimiter(dir);
    if FindFirst(p + '*', faDirectory, sr) = 0 then
    begin
      repeat
        if DirectoryExists(dir + DirectorySeparator + sr.Name) then
        begin
          if (sr.Name <> '.') and (sr.Name <> '..') then
            DestroyDir(base, p + sr.Name);
        end
        else if Pos(base, dir) = 1 then
          DeleteFile(p + sr.Name);
      until FindNext(sr) <> 0;
      FindClose(sr);
    end;
    RemoveDir(dir);
  end;
end;

procedure DestroyTempDir;
begin
  DestroyDir(tempdir, tempdir);
end;

function File_TempFile(ext: string): string;
begin
  repeat
    Result := tempdir + DirectorySeparator + 'a' + IntToStr(Random(100000)) + ext;
  until not FileExists(Result);
end;

function File_TempFileWithBase(base, ext: string): string;
begin
  repeat
    Result := tempdir + DirectorySeparator + base + IntToStr(Random(100000)) + ext;
  until not FileExists(Result);
end;

procedure File_RemoveTempDirs;
var
  sr: TSearchRec;
  list: TStringList;
  i: integer;
begin
  if DirectoryExists(tempmain) then
  begin
    list := TStringList.Create;
    if FindFirst(tempmain + DirectorySeparator + 'gm_ttt_*', faDirectory, sr) = 0 then
    begin
      repeat
        if Today - 8 > FileDateToDateTime(sr.Time) then
          list.Add(tempmain + DirectorySeparator + sr.Name);
      until FindNext(sr) <> 0;
      FindClose(sr);
    end;
    if list.Count >= 16 then
    begin
      if MessageDlg(
        'Game Maker detected ' + IntToStr(list.Count) +
        ' old temp folders left over from earlier runs of Game Maker' +
        ' or games created with it. Do you want me to remove these?' +
        ' (you can switch off this test in the preferences)',
        mtConfirmation, [mbYes, mbNo], 0) = mrYes then
      begin
        for i := 0 to list.Count - 1 do
          DestroyDir(list[i], list[i]);
      end;
    end;
    list.Free;
  end;
end;

function File_HomeDir: string;
var
  s: string;
begin
  {$IFDEF DARWIN}
  s := GetEnvironmentVariable('HOME');
  if not FileExists(s) then
    Exception.Create('Directory "' + s + '" does NOT Exist!');
  Result := s;
  {$ELSE}
  s := GetEnvironmentVariable('USERPROFILE');
  if s = '' then
    s := ExcludeTrailingPathDelimiter(GetUserDir);
  if not DirectoryExists(s) then
    Exception.Create('Directory "' + s + '" does NOT Exist!');
  Result := ExcludeTrailingPathDelimiter(s);
  {$ENDIF}
end;

initialization
  MakeTempDir;

finalization
  DestroyTempDir;

end.
