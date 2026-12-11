unit Sound_DirectX;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, ExtCtrls;

function DSound_Init: Boolean;
function DSound_Close: Boolean;
function DSound_LoadFromFile(fname: string; kind: Integer): Integer;
function DSound_LoadFromStream(str: TMemoryStream; kind: Integer): Integer;
procedure DSound_Free(id: Integer);
procedure DSound_FreeAll;
procedure DSound_GlobalVolume(vol: Double);
procedure DSound_Play(id: Integer; loop: Boolean);
procedure DSound_Stop(id: Integer);
procedure DSound_SetVolume(id: Integer; vol: Double; time: Integer = 0);
procedure DSound_SetPan(id: Integer; pan: Double);
procedure DSound_SetEffects(id: Integer; effects: Integer);

implementation

uses
  Support_File
  {$IFDEF WINDOWS}
  , Windows, MMSystem
  {$ENDIF};

type
  TSoundSlot = record
    InUse: Boolean;
    Kind: Integer;
    UseMCI: Boolean;
    Alias: string;
    FileName: string;
    TempFile: Boolean;
    Volume: Double;
    Pan: Double;
    Effects: Integer;
    Looping: Boolean;
  end;

  TLoopHelper = class(TObject)
  public
    procedure OnLoopTimer(Sender: TObject);
  end;

var
  SoundSlots: array of TSoundSlot = nil;
  SoundCount: Integer = 0;
  Initialized: Boolean = False;
  GlobalVol: Double = 1.0;
  ActiveLoopId: Integer = -1;
  LoopTimer: TTimer = nil;
  LoopHelper: TLoopHelper = nil;

{$IFDEF WINDOWS}
function MciSend(const Cmd: string): MCIERROR;
var
  wCmd: UnicodeString;
begin
  wCmd := UnicodeString(Cmd);
  Result := mciSendStringW(PWideChar(wCmd), nil, 0, 0);
end;

function MciQueryInt(const Cmd: string): Integer;
var
  wCmd: UnicodeString;
  buf: array[0..127] of WideChar;
begin
  Result := 0;
  FillChar(buf, SizeOf(buf), 0);
  wCmd := UnicodeString(Cmd);
  if mciSendStringW(PWideChar(wCmd), @buf[0], Length(buf) - 1, 0) = 0 then
    Result := StrToIntDef(Trim(string(UnicodeString(PWideChar(@buf[0])))), 0);
end;

procedure ApplySlotMix(id: Integer);
var
  effVol, mciVol, leftVol, rightVol: Integer;
  p: Double;
begin
  if (id < 0) or (id >= SoundCount) or (not SoundSlots[id].InUse) then
    Exit;
  if not SoundSlots[id].UseMCI then
    Exit;

  effVol := Round(SoundSlots[id].Volume * GlobalVol * 1000.0);
  if effVol < 0 then
    effVol := 0
  else if effVol > 1000 then
    effVol := 1000;
  mciVol := effVol;

  p := SoundSlots[id].Pan;
  if p < -1.0 then
    p := -1.0
  else if p > 1.0 then
    p := 1.0;

  if p > 0.0 then
  begin
    leftVol := Round(mciVol * (1.0 - p));
    rightVol := mciVol;
  end
  else if p < 0.0 then
  begin
    leftVol := mciVol;
    rightVol := Round(mciVol * (1.0 + p));
  end
  else
  begin
    leftVol := mciVol;
    rightVol := mciVol;
  end;

  MciSend('setaudio ' + SoundSlots[id].Alias + ' volume to ' + IntToStr(mciVol));
  MciSend('setaudio ' + SoundSlots[id].Alias + ' left volume to ' + IntToStr(leftVol));
  MciSend('setaudio ' + SoundSlots[id].Alias + ' right volume to ' + IntToStr(rightVol));
end;

function OpenSlotMCI(id: Integer): Boolean;
var
  fn, ext, aliasName: string;
  err: MCIERROR;
begin
  Result := False;
  fn := SoundSlots[id].FileName;
  aliasName := SoundSlots[id].Alias;
  ext := LowerCase(ExtractFileExt(fn));

  if (ext = '.mid') or (ext = '.midi') or (ext = '.rmi') then
    err := MciSend('open "' + fn + '" type sequencer alias ' + aliasName)
  else
  begin
    err := MciSend('open "' + fn + '" type mpegvideo alias ' + aliasName);
    if err <> 0 then
      err := MciSend('open "' + fn + '" type waveaudio alias ' + aliasName);
    if err <> 0 then
      err := MciSend('open "' + fn + '" alias ' + aliasName);
  end;

  if err = 0 then
  begin
    MciSend('set ' + aliasName + ' time format milliseconds');
    SoundSlots[id].UseMCI := True;
    ApplySlotMix(id);
    Result := True;
  end;
end;
{$ENDIF}

function DetectStreamExt(str: TMemoryStream; kind: Integer): string;
var
  oldPos: Int64;
  hdr: array[0..3] of Byte;
begin
  Result := '.wav';
  if (str = nil) or (str.Size < 4) then
  begin
    if kind = 1 then
      Result := '.mid';
    Exit;
  end;

  oldPos := str.Position;
  try
    str.Position := 0;
    str.ReadBuffer(hdr[0], 4);
    if (hdr[0] = Ord('R')) and (hdr[1] = Ord('I')) and
       (hdr[2] = Ord('F')) and (hdr[3] = Ord('F')) then
      Result := '.wav'
    else if (hdr[0] = Ord('M')) and (hdr[1] = Ord('T')) and
            (hdr[2] = Ord('h')) and (hdr[3] = Ord('d')) then
      Result := '.mid'
    else if ((hdr[0] = Ord('I')) and (hdr[1] = Ord('D')) and (hdr[2] = Ord('3'))) or
            ((hdr[0] = $FF) and ((hdr[1] and $E0) = $E0)) then
      Result := '.mp3'
    else if (hdr[0] = Ord('O')) and (hdr[1] = Ord('g')) and
            (hdr[2] = Ord('g')) and (hdr[3] = Ord('S')) then
      Result := '.ogg'
    else if kind = 1 then
      Result := '.mid';
  finally
    str.Position := oldPos;
  end;
end;

function AllocSlot(kind: Integer): Integer;
var
  i: Integer;
begin
  i := 0;
  while (i < SoundCount) and SoundSlots[i].InUse do
    Inc(i);
  if i = SoundCount then
  begin
    SetLength(SoundSlots, SoundCount + 1);
    Inc(SoundCount);
  end;
  SoundSlots[i].InUse := True;
  SoundSlots[i].Kind := kind;
  SoundSlots[i].UseMCI := False;
  SoundSlots[i].Alias := 'gm81_snd_' + IntToStr(i);
  SoundSlots[i].FileName := '';
  SoundSlots[i].TempFile := False;
  SoundSlots[i].Volume := 1.0;
  SoundSlots[i].Pan := 0.0;
  SoundSlots[i].Effects := 0;
  SoundSlots[i].Looping := False;
  Result := i;
end;

procedure TLoopHelper.OnLoopTimer(Sender: TObject);
begin
  if (ActiveLoopId >= 0) and (ActiveLoopId < SoundCount) and
     SoundSlots[ActiveLoopId].InUse and SoundSlots[ActiveLoopId].Looping then
  begin
    {$IFDEF WINDOWS}
    if SoundSlots[ActiveLoopId].UseMCI then
      MciSend('play ' + SoundSlots[ActiveLoopId].Alias + ' from 0');
    {$ENDIF}
  end
  else if LoopTimer <> nil then
    LoopTimer.Enabled := False;
end;

function DSound_Init: Boolean;
begin
  if Initialized then
    DSound_Close;
  SoundSlots := nil;
  SoundCount := 0;
  ActiveLoopId := -1;
  GlobalVol := 1.0;

  if LoopHelper = nil then
    LoopHelper := TLoopHelper.Create;
  if LoopTimer = nil then
  begin
    LoopTimer := TTimer.Create(nil);
    LoopTimer.Enabled := False;
    LoopTimer.OnTimer := LoopHelper.OnLoopTimer;
  end;

  Initialized := True;
  Result := True;
end;

function DSound_Close: Boolean;
begin
  DSound_FreeAll;
  if LoopTimer <> nil then
  begin
    LoopTimer.Enabled := False;
    FreeAndNil(LoopTimer);
  end;
  FreeAndNil(LoopHelper);
  ActiveLoopId := -1;
  Result := Initialized;
  Initialized := False;
end;

function DSound_LoadFromFile(fname: string; kind: Integer): Integer;
var
  id: Integer;
begin
  Result := -1;
  if not FileExists(fname) then
    Exit;
  if not Initialized then
    DSound_Init;

  id := AllocSlot(kind);
  SoundSlots[id].FileName := fname;
  SoundSlots[id].TempFile := False;
  {$IFDEF WINDOWS}
  OpenSlotMCI(id);
  {$ENDIF}
  Result := id;
end;

function DSound_LoadFromStream(str: TMemoryStream; kind: Integer): Integer;
var
  id: Integer;
  ext, fn: string;
begin
  Result := -1;
  if (str = nil) or (str.Size <= 0) then
    Exit;
  if not Initialized then
    DSound_Init;

  ext := DetectStreamExt(str, kind);
  fn := File_TempFile(ext);
  try
    str.SaveToFile(fn);
  except
    Exit;
  end;

  id := AllocSlot(kind);
  SoundSlots[id].FileName := fn;
  SoundSlots[id].TempFile := True;
  {$IFDEF WINDOWS}
  OpenSlotMCI(id);
  {$ENDIF}
  Result := id;
end;

procedure DSound_Free(id: Integer);
begin
  if (id < 0) or (id >= SoundCount) or (not SoundSlots[id].InUse) then
    Exit;
  DSound_Stop(id);
  {$IFDEF WINDOWS}
  if SoundSlots[id].UseMCI then
    MciSend('close ' + SoundSlots[id].Alias);
  {$ENDIF}
  if SoundSlots[id].TempFile and (SoundSlots[id].FileName <> '') and
     FileExists(SoundSlots[id].FileName) then
    SysUtils.DeleteFile(SoundSlots[id].FileName);
  SoundSlots[id].InUse := False;
  SoundSlots[id].UseMCI := False;
  SoundSlots[id].FileName := '';
  SoundSlots[id].TempFile := False;
end;

procedure DSound_FreeAll;
var
  i: Integer;
begin
  for i := 0 to SoundCount - 1 do
    DSound_Free(i);
  SoundSlots := nil;
  SoundCount := 0;
  ActiveLoopId := -1;
end;

procedure DSound_GlobalVolume(vol: Double);
var
  i: Integer;
begin
  if vol < 0.0 then
    vol := 0.0
  else if vol > 1.0 then
    vol := 1.0;
  GlobalVol := vol;
  {$IFDEF WINDOWS}
  for i := 0 to SoundCount - 1 do
    if SoundSlots[i].InUse then
      ApplySlotMix(i);
  {$ENDIF}
end;

procedure DSound_Play(id: Integer; loop: Boolean);
{$IFDEF WINDOWS}
var
  err: MCIERROR;
  lenMs: Integer;
  flags: DWORD;
  wFile: UnicodeString;
{$ENDIF}
begin
  if (id < 0) or (id >= SoundCount) or (not SoundSlots[id].InUse) then
    Exit;

  SoundSlots[id].Looping := loop;
  if LoopTimer <> nil then
    LoopTimer.Enabled := False;

  {$IFDEF WINDOWS}
  if SoundSlots[id].UseMCI then
  begin
    ApplySlotMix(id);
    if loop then
    begin
      err := MciSend('play ' + SoundSlots[id].Alias + ' from 0 repeat');
      if err <> 0 then
      begin
        MciSend('play ' + SoundSlots[id].Alias + ' from 0');
        lenMs := MciQueryInt('status ' + SoundSlots[id].Alias + ' length');
        if (lenMs > 0) and (LoopTimer <> nil) then
        begin
          ActiveLoopId := id;
          LoopTimer.Interval := Cardinal(lenMs);
          LoopTimer.Enabled := True;
        end;
      end;
    end
    else
      MciSend('play ' + SoundSlots[id].Alias + ' from 0');
  end
  else if FileExists(SoundSlots[id].FileName) then
  begin
    flags := SND_FILENAME or SND_ASYNC;
    if loop then
      flags := flags or SND_LOOP;
    wFile := UnicodeString(SoundSlots[id].FileName);
    PlaySoundW(PWideChar(wFile), 0, flags);
  end;
  {$ENDIF}
end;

procedure DSound_Stop(id: Integer);
begin
  if (id < 0) or (id >= SoundCount) or (not SoundSlots[id].InUse) then
    Exit;
  SoundSlots[id].Looping := False;
  if ActiveLoopId = id then
  begin
    ActiveLoopId := -1;
    if LoopTimer <> nil then
      LoopTimer.Enabled := False;
  end;
  {$IFDEF WINDOWS}
  if SoundSlots[id].UseMCI then
    MciSend('stop ' + SoundSlots[id].Alias)
  else
    PlaySoundW(nil, 0, 0);
  {$ENDIF}
end;

procedure DSound_SetVolume(id: Integer; vol: Double; time: Integer = 0);
begin
  if (id < 0) or (id >= SoundCount) or (not SoundSlots[id].InUse) then
    Exit;
  if vol < 0.0 then
    vol := 0.0
  else if vol > 1.0 then
    vol := 1.0;
  SoundSlots[id].Volume := vol;
  {$IFDEF WINDOWS}
  ApplySlotMix(id);
  {$ENDIF}
end;

procedure DSound_SetPan(id: Integer; pan: Double);
begin
  if (id < 0) or (id >= SoundCount) or (not SoundSlots[id].InUse) then
    Exit;
  if pan < -1.0 then
    pan := -1.0
  else if pan > 1.0 then
    pan := 1.0;
  SoundSlots[id].Pan := pan;
  {$IFDEF WINDOWS}
  ApplySlotMix(id);
  {$ENDIF}
end;

procedure DSound_SetEffects(id: Integer; effects: Integer);
begin
  if (id < 0) or (id >= SoundCount) or (not SoundSlots[id].InUse) then
    Exit;
  SoundSlots[id].Effects := effects;
end;

finalization
  DSound_Close;

end.
