unit Maker_StandAlone;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs;

type
  TStandAloneForm = class(TForm)
    StandAloneDialog: TSaveDialog;
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  StandAloneForm: TStandAloneForm;
  GameExecutableKey: Integer = 0;

function StandAlone_Create_Normal(fn: string): string;
function StandAlone_Create_Test(fn: string; debug: Boolean): string;

implementation

uses
  Support_Stream, Support_Progress, Support_File, Support_Icon,
  Resource_Main, Resource_Tree, Option_Main, Extension_Main,
  Trigger_Main, Constant_Main,
  Sound_Main, Sprite_Main, Background_Main, Path_Main, Script_Main,
  Font_Main, TimeLine_Main, Object_Main, Room_Main, DataNew_Main,
  Help_Main, Library_Main, Maker_Registration, Maker_Preferences,
  Maker_Compile;

{$R *.lfm}

const
  RUNNER_MIN_SIZE = 3800000;

function FindStrPos(str: TMemoryStream; const s: string; startpos: Integer): Integer;
var
  len, i, j, maxpos: Integer;
  pat: array[0..129] of Byte;
  buf: PByte;
begin
  Result := -1;
  len := 2 * Length(s);
  if len > 128 then
    len := 128;
  if len <= 0 then
    Exit;

  for i := 0 to (len div 2) - 1 do
  begin
    pat[2 * i] := Byte(Ord(s[i + 1]));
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

procedure ReplaceStrPos(str: TMemoryStream; pos: Integer; const s: string; maxlen: Integer);
var
  i: Integer;
  buf: PByte;
begin
  buf := PByte(str.Memory);
  if (pos >= 0) and (maxlen > 0) and (pos + 2 * maxlen < str.Size) then
  begin
    for i := 0 to maxlen - 1 do
    begin
      if i < Length(s) then
        buf[pos + 2 * i] := Byte(Ord(s[i + 1]))
      else
        buf[pos + 2 * i] := 0;
      buf[pos + 2 * i + 1] := 0;
    end;
  end;
end;

procedure ChangeVersionData(str: TMemoryStream);
var
  pos, p, p2: Integer;
  buf: PByte;
  verstr: string;
begin
  buf := PByte(str.Memory);
  pos := 0;
  while pos < str.Size do
  begin
    p := FindStrPos(str, 'VS_VERSION_INFO', pos);
    if p < 0 then
      Break;

    if (p + 56 < str.Size) and
       (buf[p + 42] = 99) and (buf[p + 44] = 99) and
       (buf[p + 46] = 99) and (buf[p + 48] = 99) and
       (buf[p + 50] = 99) and (buf[p + 52] = 99) and
       (buf[p + 54] = 99) and (buf[p + 56] = 99) then
    begin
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

      if p2 > 0 then
      begin
        p2 := FindStrPos(str, '99.99.99.99', p2 + 10);
        if p2 > 0 then
          ReplaceStrPos(str, p2, verstr, 11);
      end;

      pos := str.Size;
    end
    else
      pos := p + 1;
  end;
end;

function SaveIt(str: CStream): Boolean;
begin
  Result := False;
  str.WriteInteger(Game_ID);
  str.WriteBuffer(Game_GUID, 16);
  Progress_SetPercentage(5);
  if not Extension_Save(str, True) then Exit;
  Progress_SetPercentage(10);
  if not Trigger_Save(str, True) then Exit;
  if not Constant_Save(str, True) then Exit;
  Progress_SetPercentage(12);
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

function PackFile(str: CStream; const fn: string; comp: Boolean; const name: string): Boolean;
var
  m: TMemoryStream;
begin
  Result := False;
  if FileExists(fn) then
  begin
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
end;

function PackGame(str: CStream): Boolean;
var
  m: CStream;
  n1, n2, i, flag: Integer;
begin
  Result := False;
  m := CStream.Create;
  Randomize;
  n1 := Random(2000) + 2000;
  m.WriteInteger(n1);
  for i := 0 to n1 - 1 do
    m.WriteInteger(Random($0FFFFFFF));

  flag := 2 * pref_id;
  if Pro_Check_Force then
    Inc(flag);
  m.WriteInteger(flag);

  if SaveIt(m) then
  begin
    Randomize;
    n2 := Random(2000) + 2000;
    for i := 0 to n2 - 1 do
      m.WriteInteger(Random($0FFFFFFF));
    str.WriteStreamE(m);
    m.Free;
    Result := True;
  end
  else
    m.Free;
end;

function SaveStandAlone(const fn, dir: string; debug, istest: Boolean): Integer;
var
  runfn, tempfn, outpath: string;
  str: CStream;
  m: TMemoryStream;
  nowVal: TDateTime;
  dayVal, secVal: Integer;
  padLen, baseSize, i, wadPos: Integer;
  rndVal: Integer;
  crc: LongWord;
  p: PByte;
begin
  Result := 0;
  nowVal := Now;
  dayVal := Round(nowVal);
  secVal := Round(Frac(nowVal) * 86400.0);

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

  m := nil;
  try
    m := str.ReadStreamC;
  except
    FreeAndNil(m);
  end;

  if (m = nil) or (m.Size <= 0) then
  begin
    FreeAndNil(m);
    Result := 1;
    str.Free;
    Exit;
  end;

  tempfn := File_TempFile('');
  try
    m.SaveToFile(tempfn);
  finally
    m.Free;
  end;

  if (option_icon <> nil) and (not ReplaceExeIcon(tempfn, option_icon)) then
    ShowMessage('Failed to replace the icon');

  str.Clear;
  str.LoadFromFile(tempfn);
  SysUtils.DeleteFile(tempfn);

  ChangeVersionData(str);

  outpath := ExtractFilePath(fn);
  if (outpath <> '') and (not ForceDirectories(outpath)) then
  begin
    Result := 4;
    str.Free;
    Exit;
  end;

  padLen := (Random(3) shl 8) + Random(255) + 13;
  GameExecutableKey := padLen;

  baseSize := str.Size;
  if baseSize < RUNNER_MIN_SIZE then
    baseSize := RUNNER_MIN_SIZE;
  baseSize := baseSize + 4;
  str.Size := baseSize;
  str.Position := baseSize;

  for i := 0 to padLen do
  begin
    rndVal := Random(128) + (Random(128) shl 8) +
              (Random(128) shl 16) + (Random(128) shl 24);
    str.WriteInteger(rndVal);
  end;

  // GM 8.1 runner signature header
  str.WriteInteger(Integer((LongWord(padLen) and $00FF00FF) or $F7000000));
  str.WriteInteger(Integer((LongWord(padLen) and $FF00FF00) or $00140067));

  wadPos := str.Position;
  str.WriteInteger(Game_ID);
  str.WriteInteger(0); // CRC32 placeholder
  str.WriteInteger(padLen xor 810); // $32A = 810 (GM 8.1)

  if istest then
  begin
    str.WriteInteger(dayVal);
    str.WriteBoolean(debug);
    str.WriteInteger(secVal);
  end
  else
  begin
    str.WriteInteger(0);
    str.WriteBoolean(debug);
    str.WriteInteger(0);
  end;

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

    p := PByte(str.Memory);
    crc := str.CalcCRC(p + wadPos + 12, str.Size - (wadPos + 12));
    p[wadPos + 4] := Byte(crc and $FF);
    p[wadPos + 5] := Byte((crc shr 8) and $FF);
    p[wadPos + 6] := Byte((crc shr 16) and $FF);
    p[wadPos + 7] := Byte((crc shr 24) and $FF);

    str.DecryptWad(wadPos);

    try
      str.SaveToFile(fn);
    except
      Result := 5;
      str.Free;
      Exit;
    end;
    str.Free;
  end
  else
    str.Free;
end;

function StandAloneSaveFile(const fn, dir: string; debug, istest: Boolean): Boolean;
var
  err: Integer;
begin
  Result := True;
  Progress_Show('Saving Executable...');
  try
    err := SaveStandAlone(fn, dir, debug, istest);
  finally
    Progress_Hide;
  end;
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

function StandAlone_Create_Normal(fn: string): string;
begin
  Result := '';
  if fn <> '' then
    StandAloneForm.StandAloneDialog.FileName := ChangeFileExt(fn, '.exe');
  if StandAloneForm.StandAloneDialog.Execute then
  begin
    Screen.Cursor := crHourGlass;
    Result := StandAloneForm.StandAloneDialog.FileName;
    StandAloneSaveFile(StandAloneForm.StandAloneDialog.FileName, '', False, False);
    Screen.Cursor := crDefault;
  end;
end;

function StandAlone_Create_Test(fn: string; debug: Boolean): string;
begin
  Result := ExtractFileName(fn);
  if Result = '' then
    Result := 'game';
  Result := tempdir + DirectorySeparator + ChangeFileExt(Result, '.exe');
  Screen.Cursor := crHourGlass;
  if FileExists(Result) then
  begin
    if not SysUtils.DeleteFile(Result) then
      Result := File_TempFile('.exe');
  end;
  if not StandAloneSaveFile(Result, ExtractFilePath(fn), debug, True) then
    Result := '';
  Screen.Cursor := crDefault;
end;

function StandAloneCreateNormalCallback(const FileName: string; Target: Integer): string;
begin
  Result := StandAlone_Create_Normal(FileName);
end;

function StandAloneCreateTestCallback(const FileName: string; Debug: Boolean; Target: Integer): string;
begin
  Result := StandAlone_Create_Test(FileName, Debug);
end;

initialization
  Compile_OnCreateNormal := StandAloneCreateNormalCallback;
  Compile_OnCreateTest := StandAloneCreateTestCallback;

end.
