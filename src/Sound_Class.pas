unit Sound_Class;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils,
  Support_Stream, Support_File;

type
  CSound = class(TObject)
  public
    kind: Integer;
    ftype: string;
    origname: string;
    effects: Integer;
    volume: Real;
    pan: Real;
    preload: Boolean;
    data: TMemoryStream;
    soundid: Integer;
    tempfname: string;
    constructor Create;
    destructor Destroy; override;
    procedure Clear;
    function LoadFromStream(str: CStream): Boolean;
    function LoadFromFile(fname: string): Boolean; overload;
    function LoadFromFile(fname: string; akind: Integer; apreload: Boolean): Boolean; overload;
    function SaveToStream(str: CStream): Boolean;
    procedure SaveToFile(fname: string);
    procedure Prepare;
    procedure Restore;
    function GetSoundId: Integer;
    procedure Play(loop: Integer);
    procedure Stop;
    procedure SetEffects(eff: Integer);
    procedure Assign(snd: CSound);
    procedure SetPan(p: Real);
    procedure SetVolume(v: Real);
  end;

implementation

{$IFDEF DARWIN}
function YYSound_Init: Integer; cdecl; external;
function YYSound_Quit: Integer; cdecl; external;
function YYSound_Create(fname: PAnsiChar): Integer; cdecl; external;
procedure YYSound_Discard(id: Integer); cdecl; external;
procedure YYSound_Play(id: Integer; loop: LongBool); cdecl; external;
procedure YYSound_Stop(id: Integer); cdecl; external;
procedure YYSound_setVolume(id: Integer; vol: Integer); cdecl; external;
procedure YYSound_setPanning(id: Integer; pan: Integer); cdecl; external;
{$ELSE}
{$IFDEF WINDOWS}
uses
  MMSystem;
{$ENDIF}

type
  TWinSoundSlot = record
    InUse: Boolean;
    UseMCI: Boolean;
    Alias: string;
    FileName: string;
    Volume: Integer;   // 0..128
    Pan: Integer;      // -128..128
  end;

var
  SoundSlots: array of TWinSoundSlot;

{$IFDEF WINDOWS}
function MciExec(const Cmd: string): MCIERROR;
begin
  Result := mciSendStringA(PAnsiChar(AnsiString(Cmd)), nil, 0, 0);
end;

procedure ApplyWinSoundMix(id: Integer);
var
  mciVol, leftVol, rightVol, p: Integer;
begin
  if (id < 0) or (id >= Length(SoundSlots)) or (not SoundSlots[id].InUse) then
    Exit;
  if not SoundSlots[id].UseMCI then
    Exit;
  mciVol := Round((SoundSlots[id].Volume / 128.0) * 1000.0);
  if mciVol < 0 then
    mciVol := 0
  else if mciVol > 1000 then
    mciVol := 1000;
  p := SoundSlots[id].Pan;
  if p < -128 then
    p := -128
  else if p > 128 then
    p := 128;
  if p > 0 then
  begin
    leftVol := Round(mciVol * (128 - p) / 128.0);
    rightVol := mciVol;
  end
  else if p < 0 then
  begin
    leftVol := mciVol;
    rightVol := Round(mciVol * (128 + p) / 128.0);
  end
  else
  begin
    leftVol := mciVol;
    rightVol := mciVol;
  end;
  MciExec('setaudio ' + SoundSlots[id].Alias + ' volume to ' + IntToStr(mciVol));
  MciExec('setaudio ' + SoundSlots[id].Alias + ' left volume to ' + IntToStr(leftVol));
  MciExec('setaudio ' + SoundSlots[id].Alias + ' right volume to ' + IntToStr(rightVol));
end;
{$ENDIF}

function YYSound_Init: Integer;
begin
  SoundSlots := nil;
  Result := 0;
end;

function YYSound_Quit: Integer;
var
  i: Integer;
begin
  for i := 0 to Length(SoundSlots) - 1 do
  begin
    if SoundSlots[i].InUse then
    begin
      {$IFDEF WINDOWS}
      if SoundSlots[i].UseMCI then
      begin
        MciExec('stop ' + SoundSlots[i].Alias);
        MciExec('close ' + SoundSlots[i].Alias);
      end
      else
        PlaySoundA(nil, 0, 0);
      {$ENDIF}
      SoundSlots[i].InUse := False;
    end;
  end;
  SoundSlots := nil;
  Result := 0;
end;

function YYSound_Create(fname: PAnsiChar): Integer;
var
  i, idx: Integer;
  fn, ext, aliasName: string;
  {$IFDEF WINDOWS}
  err: MCIERROR;
  {$ENDIF}
begin
  Result := -1;
  if (fname = nil) or (fname^ = #0) then
    Exit;
  fn := string(fname);
  if not FileExists(fn) then
    Exit;

  idx := -1;
  for i := 0 to Length(SoundSlots) - 1 do
  begin
    if not SoundSlots[i].InUse then
    begin
      idx := i;
      Break;
    end;
  end;
  if idx = -1 then
  begin
    idx := Length(SoundSlots);
    SetLength(SoundSlots, idx + 1);
  end;

  aliasName := 'gm_snd_' + IntToStr(idx);
  SoundSlots[idx].InUse := True;
  SoundSlots[idx].UseMCI := False;
  SoundSlots[idx].Alias := aliasName;
  SoundSlots[idx].FileName := fn;
  SoundSlots[idx].Volume := 128;
  SoundSlots[idx].Pan := 0;

  {$IFDEF WINDOWS}
  ext := AnsiLowerCase(ExtractFileExt(fn));
  if (ext = '.mid') or (ext = '.midi') or (ext = '.rmi') then
    err := MciExec('open "' + fn + '" type sequencer alias ' + aliasName)
  else
  begin
    err := MciExec('open "' + fn + '" type mpegvideo alias ' + aliasName);
    if err <> 0 then
      err := MciExec('open "' + fn + '" alias ' + aliasName);
  end;
  if err = 0 then
    SoundSlots[idx].UseMCI := True;
  {$ENDIF}

  Result := idx;
end;

procedure YYSound_Discard(id: Integer);
begin
  if (id < 0) or (id >= Length(SoundSlots)) or (not SoundSlots[id].InUse) then
    Exit;
  {$IFDEF WINDOWS}
  if SoundSlots[id].UseMCI then
  begin
    MciExec('stop ' + SoundSlots[id].Alias);
    MciExec('close ' + SoundSlots[id].Alias);
  end
  else
    PlaySoundA(nil, 0, 0);
  {$ENDIF}
  SoundSlots[id].InUse := False;
  SoundSlots[id].UseMCI := False;
  SoundSlots[id].Alias := '';
  SoundSlots[id].FileName := '';
end;

procedure YYSound_Play(id: Integer; loop: LongBool);
{$IFDEF WINDOWS}
var
  err: MCIERROR;
  flags: DWORD;
{$ENDIF}
begin
  if (id < 0) or (id >= Length(SoundSlots)) or (not SoundSlots[id].InUse) then
    Exit;
  {$IFDEF WINDOWS}
  if SoundSlots[id].UseMCI then
  begin
    ApplyWinSoundMix(id);
    if loop then
    begin
      err := MciExec('play ' + SoundSlots[id].Alias + ' from 0 repeat');
      if err <> 0 then
        MciExec('play ' + SoundSlots[id].Alias + ' from 0');
    end
    else
      MciExec('play ' + SoundSlots[id].Alias + ' from 0');
  end
  else if FileExists(SoundSlots[id].FileName) then
  begin
    flags := SND_FILENAME or SND_ASYNC;
    if loop then
      flags := flags or SND_LOOP;
    PlaySoundA(PAnsiChar(AnsiString(SoundSlots[id].FileName)), 0, flags);
  end;
  {$ENDIF}
end;

procedure YYSound_Stop(id: Integer);
begin
  if (id < 0) or (id >= Length(SoundSlots)) or (not SoundSlots[id].InUse) then
    Exit;
  {$IFDEF WINDOWS}
  if SoundSlots[id].UseMCI then
    MciExec('stop ' + SoundSlots[id].Alias)
  else
    PlaySoundA(nil, 0, 0);
  {$ENDIF}
end;

procedure YYSound_setVolume(id: Integer; vol: Integer);
begin
  if (id < 0) or (id >= Length(SoundSlots)) or (not SoundSlots[id].InUse) then
    Exit;
  SoundSlots[id].Volume := vol;
  {$IFDEF WINDOWS}
  ApplyWinSoundMix(id);
  {$ENDIF}
end;

procedure YYSound_setPanning(id: Integer; pan: Integer);
begin
  if (id < 0) or (id >= Length(SoundSlots)) or (not SoundSlots[id].InUse) then
    Exit;
  SoundSlots[id].Pan := pan;
  {$IFDEF WINDOWS}
  ApplyWinSoundMix(id);
  {$ENDIF}
end;
{$ENDIF}

{ CSound }

constructor CSound.Create;
begin
  data := nil;
  soundid := -1;
  kind := -1;
  Clear;
end;

procedure CSound.Clear;
begin
  Stop;
  ftype := '';
  origname := '';
  effects := 0;
  volume := 1.0;
  pan := 0.0;
  preload := True;
  if data <> nil then
    data.Free;
  data := nil;
  if soundid >= 0 then
    YYSound_Discard(soundid);
  kind := -1;
  soundid := -1;
  tempfname := '';
end;

function CSound.LoadFromStream(str: CStream): Boolean;
var
  ver: Integer;
begin
  Result := False;
  Clear;
  ver := str.ReadInteger;
  if (ver <> 440) and (ver <> 600) then
    Exit;
  if ver = 440 then
  begin
    kind := str.ReadInteger;
    ftype := str.ReadString;
    origname := '';
    if kind >= 0 then
      data := str.ReadStreamC;
    str.ReadBoolean;
    str.ReadInteger;
    preload := not str.ReadBoolean;
  end
  else
  begin
    kind := str.ReadInteger;
    ftype := str.ReadString;
    origname := str.ReadString;
    if str.ReadBoolean then
      data := str.ReadStreamC;
    effects := str.ReadInteger;
    volume := str.ReadReal;
    pan := str.ReadReal;
    preload := str.ReadBoolean;
  end;
  Result := True;
end;

function CSound.LoadFromFile(fname: string): Boolean;
begin
  Result := False;
  {$IFDEF DARWIN}
  fname := StringReplace(fname, '\', '/', [rfReplaceAll]);
  {$ENDIF}
  fname := ExpandFileName(fname);
  if FileExists(fname) then
    Result := LoadFromFile(fname, kind, True);
end;

function CSound.LoadFromFile(fname: string; akind: Integer; apreload: Boolean): Boolean;
begin
  Result := False;
  Clear;
  {$IFDEF DARWIN}
  fname := StringReplace(fname, '\', '/', [rfReplaceAll]);
  {$ENDIF}
  fname := ExpandFileName(fname);
  if FileExists(fname) then
  begin
    ftype := AnsiLowerCase(ExtractFileExt(fname));
    origname := ExtractFileName(fname);
    data := TMemoryStream.Create;
    kind := akind;
    data.LoadFromFile(fname);
    preload := apreload;
    if CompareText(ftype, '.wav') = 0 then
      kind := 0
    else
      kind := 1;
    Prepare;
    Result := True;
  end;
end;

function CSound.SaveToStream(str: CStream): Boolean;
begin
  str.WriteInteger(600);
  str.WriteInteger(kind);
  str.WriteString(ftype);
  str.WriteString(origname);
  str.WriteBoolean(data <> nil);
  if data <> nil then
    str.WriteStreamC(data);
  str.WriteInteger(effects);
  str.WriteReal(volume);
  str.WriteReal(pan);
  str.WriteBoolean(preload);
  Result := True;
end;

procedure CSound.SaveToFile(fname: string);
begin
  if data <> nil then
  begin
    {$IFDEF DARWIN}
    fname := StringReplace(fname, '\', '/', [rfReplaceAll]);
    {$ENDIF}
    fname := ExpandFileName(fname);
    data.SaveToFile(fname);
  end;
end;

procedure CSound.Prepare;
begin
  if preload then
    Restore;
end;

procedure CSound.Restore;
begin
  if data <> nil then
  begin
    if tempfname = '' then
    begin
      tempfname := File_TempFileWithBase(origname, ftype);
      SaveToFile(tempfname);
    end;
    if soundid = -1 then
    begin
      soundid := YYSound_Create(PAnsiChar(AnsiString(tempfname)));
      YYSound_setVolume(soundid, Round(128.0 * volume));
      YYSound_setPanning(soundid, Round(128.0 * pan));
    end;
  end;
end;

function CSound.GetSoundId: Integer;
begin
  if soundid < 0 then
    Restore;
  Result := soundid;
end;

destructor CSound.Destroy;
begin
  Clear;
  inherited Destroy;
end;

procedure CSound.Play(loop: Integer);
begin
  if soundid < 0 then
    Restore;
  if soundid >= 0 then
    YYSound_Play(soundid, loop <> 0);
end;

procedure CSound.Stop;
begin
  if soundid >= 0 then
    YYSound_Stop(soundid);
end;

procedure CSound.SetEffects(eff: Integer);
begin
  effects := eff;
end;

procedure CSound.Assign(snd: CSound);
begin
  Clear;
  if snd <> nil then
  begin
    kind := snd.kind;
    ftype := snd.ftype;
    origname := snd.origname;
    if snd.data <> nil then
    begin
      data := TMemoryStream.Create;
      data.LoadFromStream(snd.data);
    end;
    effects := snd.effects;
    volume := snd.volume;
    pan := snd.pan;
    preload := snd.preload;
  end;
end;

procedure CSound.SetPan(p: Real);
begin
  pan := p;
  if soundid >= 0 then
    YYSound_setPanning(soundid, Round(128.0 * p));
end;

procedure CSound.SetVolume(v: Real);
begin
  volume := v;
  if soundid >= 0 then
    YYSound_setVolume(soundid, Round(128.0 * v));
end;

initialization
  YYSound_Init;

finalization
  YYSound_Quit;

end.
