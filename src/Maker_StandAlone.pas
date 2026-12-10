unit Maker_StandAlone;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs;

type
  TExecKind = (ekWin, ekMac);

  TStandAloneForm = class(TForm)
    StandAloneDialog: TSaveDialog;
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  StandAloneForm: TStandAloneForm;
  GameExecutableKey: Integer;

procedure StandAlone_Create_Normal(fn: string);
function StandAlone_Create_Test(fn: string; debug: Boolean): string;

implementation

uses
  {$IFDEF DARWIN}
  Unix, FileUtil,
  {$ENDIF}
  Support_Stream, Support_Progress, Support_File,
  Resource_Main, Resource_Tree, Option_Main, Extension_Main,
  Sound_Main, Sprite_Main, Background_Main, Path_Main, Script_Main,
  Font_Main, TimeLine_Main, Object_Main, Room_Main, DataNew_Main,
  Help_Main, Library_Main, Maker_Pro;

{$R *.lfm}

function FindStrPos(str: TMemoryStream; s: string; startpos: Integer): Integer;
var
  len, i, j, maxpos: Integer;
  pat: array[0..129] of Byte;
  buf: PByte;
begin
  Result := -1;
  len := 2 * Length(s);
  if len > 128 then
    len := 128;
  for i := 0 to (len div 2) - 1 do
  begin
    pat[2 * i] := Ord(s[i + 1]);
    pat[2 * i + 1] := 0;
  end;
  pat[len] := 0;
  pat[len + 1] := 0;

  buf := PByte(str.Memory);
  maxpos := str.Size - 32;
  if startpos < 0 then
    startpos := 0;
  for i := startpos to maxpos do
  begin
    if i + len > str.Size then
      Break;
    for j := 0 to len - 1 do
    begin
      if buf[i + j] <> pat[j] then
        Break;
      if j = len - 1 then
      begin
        Result := i;
        Exit;
      end;
    end;
  end;
end;

procedure ReplaceStrPos(str: TMemoryStream; pos: Integer; s: string; maxlen: Integer);
var
  i: Integer;
  buf: PByte;
begin
  buf := PByte(str.Memory);
  if (pos >= 0) and (pos + 2 * maxlen < str.Size) then
  begin
    for i := 0 to maxlen - 1 do
    begin
      if i < Length(s) then
        buf[pos + 2 * i] := Ord(s[i + 1])
      else
        buf[pos + 2 * i] := 0;
      buf[pos + 2 * i + 1] := 0;
    end;
  end;
end;

procedure ChangeVersionData(str: TMemoryStream);
var
  p, p2: Integer;
  buf: PByte;
  verstr: string;
begin
  p := FindStrPos(str, 'VS_VERSION_INFO', 1900000);
  if p < 0 then
    Exit;

  buf := PByte(str.Memory);
  buf[p + 42] := Byte(option_version_minor);
  buf[p + 44] := Byte(option_version_major);
  buf[p + 46] := Byte(option_version_build);
  buf[p + 48] := Byte(option_version_release);
  buf[p + 50] := Byte(option_version_minor);
  buf[p + 52] := Byte(option_version_major);
  buf[p + 54] := Byte(option_version_build);
  buf[p + 56] := Byte(option_version_release);

  verstr := IntToStr(option_version_major mod 100) + '.' +
            IntToStr(option_version_minor mod 100) + '.' +
            IntToStr(option_version_release mod 100) + '.' +
            IntToStr(option_version_build mod 100);

  p2 := FindStrPos(str, 'XXXXXXXXXXCOMPANYXXXXXXXXXXXXXX', p);
  if p2 > 0 then
    ReplaceStrPos(str, p2, option_version_company, 64);

  p2 := FindStrPos(str, 'XXXXXXXXXXDESCRIPXXXXXXXXXXXXXX', p);
  if p2 > 0 then
    ReplaceStrPos(str, p2, option_version_description, 64);

  p2 := FindStrPos(str, 'XXXXXXXXXXCOPYRIGXXXXXXXXXXXXXX', p);
  if p2 > 0 then
    ReplaceStrPos(str, p2, option_version_copyright, 64);

  p2 := FindStrPos(str, 'XXXXXXXXXXPRODUCTXXXXXXXXXXXXXX', p);
  if p2 > 0 then
    ReplaceStrPos(str, p2, option_version_product, 64);

  p2 := FindStrPos(str, '99.99.99.99', p);
  if p2 > 0 then
    ReplaceStrPos(str, p2, verstr, 11);

  p2 := FindStrPos(str, '99.99.99.99', p2 + 10);
  if p2 > 0 then
    ReplaceStrPos(str, p2, verstr, 11);
end;

function ChangeIcon(str: TMemoryStream; pos: Integer): Boolean;
var
  buf: array[0..4999] of Byte;
  i, len: Integer;
  m: TMemoryStream;
begin
  Result := True;
  str.Seek(pos, soFromBeginning);
  str.ReadBuffer(buf, 4224);
  for i := 0 to 4223 do
    if buf[i] <> 255 then
    begin
      Result := False;
      Exit;
    end;
  if Result then
  begin
    m := TMemoryStream.Create;
    option_icon.SaveToStream(m);
    m.Seek(22, soFromBeginning);
    len := m.Size - 22;
    if len > SizeOf(buf) then
      len := SizeOf(buf);
    m.ReadBuffer(buf, len);
    m.Free;
    str.Seek(pos - 40, soFromBeginning);
    str.WriteBuffer(buf, len);
  end;
end;

function SaveIt(str: CStream): Boolean;
begin
  Result := False;
  str.WriteInteger(Game_ID);
  str.WriteBuffer(Game_GUID, 16);
  Progress_SetPercentage(1);
  if not Extension_Save(str, True) then Exit;
  Progress_SetPercentage(5);
  if not Sound_Save(str, True) then Exit;
  Progress_SetPercentage(20);
  if not Sprite_Save(str, True) then Exit;
  Progress_SetPercentage(50);
  if not Background_Save(str, True) then Exit;
  Progress_SetPercentage(60);
  if not Path_Save(str, True) then Exit;
  Progress_SetPercentage(65);
  if not Script_Save(str, True) then Exit;
  Progress_SetPercentage(70);
  if not Font_Save(str, True) then Exit;
  Progress_SetPercentage(75);
  if not TimeLine_Save(str, True) then Exit;
  Progress_SetPercentage(80);
  if not Object_Save(str, True) then Exit;
  Progress_SetPercentage(85);
  if not Room_Save(str, True) then Exit;
  Progress_SetPercentage(95);
  if not DataFile_Save(str, True) then Exit;
  if not Help_Save(str, True) then Exit;
  Progress_SetPercentage(100);
  if not Library_Save_InitCode(str, True) then Exit;
  if not ResourceTree_Save(str, True) then Exit;
  Result := True;
end;

function PackFile(str: CStream; fn: string; comp: Boolean; name: string): Boolean;
var
  m: TMemoryStream;
begin
  Result := False;
  if not FileExists(fn) then
  begin
    ShowMessage('File Not Found : ' + fn);
    Exit;
  end;
  m := TMemoryStream.Create;
  try
    m.LoadFromFile(fn);
  except
    m.Free;
    Exit;
  end;
  str.WriteString(name);
  if comp then
    str.CopyFrom(m, 0)
  else
    str.WriteStreamC(m);
  m.Free;
  Result := True;
end;

function PackGame(str: CStream): Boolean;
var
  m: CStream;
  n1, n2, n3, key, pos, i: Integer;
begin
  Result := False;
  m := CStream.Create;
  n1 := Random(3000) + 123;
  n2 := Random(3000) + 231;
  m.WriteInteger(n1);
  m.WriteInteger(n2);
  for i := 0 to n1 - 1 do
    m.WriteInteger(Random(3000));
  key := (Random(100) + 13) * 256 + Random(256);
  GameExecutableKey := key;
  m.WriteInteger(key);
  for i := 0 to n2 - 1 do
    m.WriteInteger(Random(3000));
  pos := m.Position;
  if Pro_Check_Force then
    m.WriteInteger(2 * key - 1)
  else
    m.WriteInteger(Random(5000));
  if SaveIt(m) then
  begin
    n3 := Random(3000);
    for i := 0 to n3 do
      m.WriteInteger(Random(1000000));
    m.Encrypt2(key, pos + 1, 0);
    str.WriteStreamC(m);
    m.Free;
    Result := True;
  end
  else
    m.Free;
end;

function SaveStandAloneMac(fn, dir: string; debug: Boolean): Integer;
var
  shortfn, runnerdir, icns: string;
  str: CStream;
  sl: TStringList;
  fsIn, fsOut: TFileStream;
  {$IFDEF DARWIN}
  cmd: string;
  err: Integer;
  {$ENDIF}
begin
  Result := 0;
  shortfn := ExtractFileName(fn);
  str := CStream.Create;
  runnerdir := ExtractFilePath(Application.ExeName) + '../../../';
  if runnerdir = '' then
    runnerdir := ExtractFilePath(fn);

  {$IFDEF DARWIN}
  if DirectoryExists(fn) then
    err := fpSystem(FindDefaultExecutablePath('rm') + ' -rf "' + fn + '"');
  err := fpSystem(FindDefaultExecutablePath('mkdir') + ' -p "' + fn + '"');
  if err > 0 then
  begin
    ShowMessage(Format('Failed to create output directory %s for YoYo70. Error : %d.', [fn, err]));
    Result := 1;
    str.Free;
    Exit;
  end;
  cmd := FindDefaultExecutablePath('tar') + ' xzvf "' + runnerdir + 'YoYo70.tar.gz" -C "' + fn + '"';
  WriteLn('command : ' + cmd);
  err := fpSystem(cmd);
  if err > 0 then
  begin
    ShowMessage(Format('Failed to copy YoYo70 from %s. Error : %d.', [runnerdir, err]));
    Result := 1;
    str.Free;
    Exit;
  end;
  {$ELSE}
  if not ForceDirectories(fn + DirectorySeparator + 'Contents' + DirectorySeparator + 'Resources') then
  begin
    ShowMessage(Format('Failed to create output directory %s for YoYo70. Error : %d.', [fn, 1]));
    Result := 1;
    str.Free;
    Exit;
  end;
  {$ENDIF}

  str.WriteInteger(1234321);
  str.WriteInteger(700);
  str.WriteBoolean(debug);
  if Option_Save(str, True) then
  begin
    if not PackFile(str, ExtractFilePath(Application.ExeName) + 'dxdata', True, 'D3DX8.dll') then
    begin
      Result := 2;
      str.Free;
      Exit;
    end;
    if not PackGame(str) then
    begin
      Result := 3;
      str.Free;
      Exit;
    end;
    try
      str.SaveToFile(fn + '/Contents/Resources/' + ChangeFileExt(shortfn, '.g70'));
      sl := TStringList.Create;
      try
        if FileExists(fn + '/Contents/Info.plist') then
        begin
          sl.LoadFromFile(fn + '/Contents/Info.plist');
          sl.Text := StringReplace(sl.Text, 'YoYo70 Game Player',
            ChangeFileExt(shortfn, ''), [rfReplaceAll]);
          sl.Text := StringReplace(sl.Text, '<string>0.1</string>',
            '<string>' + IntToStr(option_version_major) + '.' +
            IntToStr(option_version_minor) + '.' +
            IntToStr(option_version_release) + '.' +
            IntToStr(option_version_build) + '</string>', [rfReplaceAll]);
          sl.Text := StringReplace(sl.Text, '<string>1</string>',
            '<string>' + IntToStr(option_version_major) +
            IntToStr(option_version_minor) +
            IntToStr(option_version_release) +
            IntToStr(option_version_build) + '</string>', [rfReplaceAll]);
          sl.SaveToFile(fn + '/Contents/Info.plist');
        end;
      finally
        sl.Free;
      end;

      icns := fn + '/Contents/Resources/YoYo70.icns';
      if FileExists(option_icon_path) then
      begin
        fsIn := TFileStream.Create(option_icon_path, fmOpenRead);
        try
          DeleteFile(icns);
          fsOut := TFileStream.Create(icns, fmCreate);
          try
            fsOut.CopyFrom(fsIn, 0);
          finally
            fsOut.Free;
          end;
        finally
          fsIn.Free;
        end;
      end;
    except
      on E: Exception do
      begin
        ShowMessage('Error : ' + E.Message);
        Result := 5;
        str.Free;
        Exit;
      end;
    end;
    str.Free;
  end
  else
    str.Free;
end;

function SaveStandAloneWin(fn, dir: string; debug: Boolean): Integer;
var
  shortfn, runfn, outpath: string;
  str: CStream;
  m: TMemoryStream;
  i: Integer;
  b: Byte;
begin
  Result := 0;
  shortfn := ExtractFileName(fn);
  str := CStream.Create;
  runfn := ExtractFilePath(Application.ExeName) + 'rundata';
  if not FileExists(runfn) then
  begin
    Result := 1;
    str.Free;
    Exit;
  end;
  try
    str.LoadFromFile(runfn);
  except
    Result := 1;
    str.Free;
    Exit;
  end;

  m := str.ReadStreamC;
  str.Clear;
  str.CopyFrom(m, 0);
  m.Free;

  if not ChangeIcon(str, 1743280) then
    ShowMessage('Warning Creating Stand-Alone: Cannot change icon.');
  ChangeVersionData(str);

  outpath := ExtractFilePath(fn);
  if (outpath <> '') and (not ForceDirectories(outpath)) then
  begin
    Result := 4;
    str.Free;
    Exit;
  end;

  str.Seek(0, soFromEnd);
  for i := Integer(str.Position) + 1 to 2100000 do
  begin
    b := Random(255);
    str.WriteBuffer(b, 1);
  end;

  str.WriteInteger(1234321);
  str.WriteInteger(700);
  str.WriteBoolean(debug);
  if Option_Save(str, True) then
  begin
    if not PackFile(str, ExtractFilePath(Application.ExeName) + 'dxdata', True, 'D3DX8.dll') then
    begin
      Result := 2;
      str.Free;
      Exit;
    end;
    if not PackGame(str) then
    begin
      Result := 3;
      str.Free;
      Exit;
    end;
    try
      str.SaveToFile(fn);
    except
      on E: Exception do
      begin
        ShowMessage('Error : ' + E.Message);
        Result := 5;
        str.Free;
        Exit;
      end;
    end;
    str.Free;
  end
  else
    str.Free;
end;

function SaveStandAlone(fn, dir: string; debug: Boolean; kind: TExecKind): Integer;
begin
  case kind of
    ekWin: Result := SaveStandAloneWin(fn, dir, debug);
    ekMac: Result := SaveStandAloneMac(fn, dir, debug);
    else   Result := -1;
  end;
end;

function StandAloneSaveFile(fn, dir: string; debug: Boolean): Boolean;
var
  err: Integer;
begin
  Result := True;
  Progress_Show('Saving Executable...');
  {$IFDEF DARWIN}
  err := SaveStandAlone(fn, dir, debug, ekMac);
  {$ELSE}
  err := SaveStandAlone(fn, dir, debug, ekWin);
  {$ENDIF}
  Progress_Hide;
  if err <> 0 then
  begin
    Result := False;
    case err of
      1: ShowMessage('Error Creating Stand-Alone: Cannot find valid runner data.');
      2: ShowMessage('Error Creating Stand-Alone: Cannot find the required dlls.');
      3: ShowMessage('Error Creating Stand-Alone: Cannot save the game data.');
      4: ShowMessage('Error Creating Stand-Alone: Cannot create the required directory.');
      5: ShowMessage('Error Creating Stand-Alone: Cannot save the game file.');
    end;
  end;
end;

procedure StandAlone_Create_Normal(fn: string);
var
  ext: string;
begin
  {$IFDEF DARWIN}
  ext := '.app';
  {$ELSE}
  ext := '.exe';
  StandAloneForm.StandAloneDialog.DefaultExt := '.exe';
  StandAloneForm.StandAloneDialog.Filter := 'Executables|*.exe';
  {$ENDIF}
  if fn <> '' then
    StandAloneForm.StandAloneDialog.FileName := ChangeFileExt(fn, ext);
  if StandAloneForm.StandAloneDialog.Execute then
  begin
    if FileExists(StandAloneForm.StandAloneDialog.FileName) then
    begin
      if MessageDlg('Overwrite File ' + StandAloneForm.StandAloneDialog.FileName + '?',
        mtConfirmation, [mbYes, mbNo], 0) = mrNo then
        Exit;
    end;
    Screen.Cursor := crHourGlass;
    StandAloneSaveFile(StandAloneForm.StandAloneDialog.FileName, '', False);
    Screen.Cursor := crDefault;
  end;
end;

function StandAlone_Create_Test(fn: string; debug: Boolean): string;
var
  ext: string;
begin
  {$IFDEF DARWIN}
  ext := '.app';
  {$ELSE}
  ext := '.exe';
  {$ENDIF}
  Result := ExtractFileName(fn);
  if Result = '' then
    Result := 'game';
  Screen.Cursor := crHourGlass;
  Result := File_TempFileWithBase(Result, ext);
  if not StandAloneSaveFile(Result, ExtractFilePath(fn), debug) then
    Result := '';
  Screen.Cursor := crDefault;
end;

end.
