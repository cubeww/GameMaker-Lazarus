unit Sound_Class;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils,
  Support_Stream;

type
  CSound = class(TObject)
  private
    handle: Integer;
    tempname: string;
  public
    kind: Integer;
    ftype: string;
    effects: Integer;
    origname: string;
    volume: Real;
    pan: Real;
    preload: Boolean;
    data: TMemoryStream;
    constructor Create;
    destructor Destroy; override;
    procedure Clear;
    procedure Assign(snd: CSound);
    function LoadFromFile(fname: string): Boolean;
    procedure SaveToFile(fname: string);
    function LoadFromStream(str: CStream): Boolean;
    function SaveToStream(str: CStream): Boolean;
    procedure Play;
    procedure Stop;
    procedure SetEffects(eff: Integer);
    procedure SetVolume(vol: Real);
    procedure SetPan(p: Real);
  end;

implementation

uses
  Support_File, Sound_DirectX;

{ CSound }

constructor CSound.Create;
begin
  inherited Create;
  data := nil;
  handle := -1;
  tempname := '';
  Clear;
end;

destructor CSound.Destroy;
begin
  Stop;
  if data <> nil then
    data.Free;
  data := nil;
  inherited Destroy;
end;

procedure CSound.Clear;
begin
  Stop;
  kind := 0;
  ftype := '';
  origname := '';
  if data <> nil then
    data.Free;
  data := nil;
  effects := 0;
  volume := 1.0;
  pan := 0.0;
  preload := True;
  handle := -1;
  tempname := '';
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

function CSound.LoadFromFile(fname: string): Boolean;
begin
  Result := False;
  if FileExists(fname) then
  begin
    if data <> nil then
      data.Free;
    data := TMemoryStream.Create;
    data.LoadFromFile(fname);
    ftype := ExtractFileExt(fname);
    origname := ExtractFileName(fname);
    if CompareText(ftype, '.wav') = 0 then
      kind := 0
    else if CompareText(ftype, '.mid') = 0 then
      kind := 1
    else
      kind := 3;
    Result := True;
  end;
end;

procedure CSound.SaveToFile(fname: string);
begin
  if data <> nil then
    data.SaveToFile(fname);
end;

function CSound.LoadFromStream(str: CStream): Boolean;
var
  ver: Integer;
begin
  Result := False;
  Clear;
  ver := str.ReadInteger;
  if (ver <> 440) and (ver <> 600) and (ver <> 800) then
    Exit;
  if ver = 440 then
  begin
    kind := str.ReadInteger;
    ftype := str.ReadString;
    origname := '';
    if kind >= 0 then
      data := str.ReadStreamC;
    if CompareText(ftype, '.wav') = 0 then
      kind := 0
    else if CompareText(ftype, '.mid') = 0 then
      kind := 1
    else
      kind := 3;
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
    begin
      if ver < 800 then
        data := str.ReadStreamC
      else
        data := str.ReadStream;
    end;
    effects := str.ReadInteger;
    volume := str.ReadReal;
    pan := str.ReadReal;
    preload := str.ReadBoolean;
  end;
  Result := True;
end;

function CSound.SaveToStream(str: CStream): Boolean;
begin
  str.WriteInteger(800);
  str.WriteInteger(kind);
  str.WriteString(ftype);
  str.WriteString(origname);
  str.WriteBoolean(data <> nil);
  if data <> nil then
    str.WriteStream(data);
  str.WriteInteger(effects);
  str.WriteReal(volume);
  str.WriteReal(pan);
  str.WriteBoolean(preload);
  Result := True;
end;

procedure CSound.Play;
begin
  if data <> nil then
  begin
    if handle >= 0 then
      Stop;
    DSound_Close;
    handle := -1;
    DSound_Init;
    DSound_GlobalVolume(1.0);
    if kind = 3 then
    begin
      tempname := File_TempFile(ftype);
      data.SaveToFile(tempname);
      handle := DSound_LoadFromFile(tempname, kind);
    end
    else
    begin
      handle := DSound_LoadFromStream(data, kind);
      DSound_SetEffects(handle, effects);
      DSound_SetVolume(handle, volume, 0);
      DSound_SetPan(handle, pan);
      tempname := '';
    end;
    DSound_Play(handle, True);
  end;
end;

procedure CSound.Stop;
begin
  if handle >= 0 then
  begin
    DSound_Close;
    handle := -1;
    if tempname <> '' then
    begin
      DeleteFile(tempname);
      tempname := '';
    end;
  end;
end;

procedure CSound.SetEffects(eff: Integer);
begin
  effects := eff;
  if handle >= 0 then
    DSound_SetEffects(handle, eff);
end;

procedure CSound.SetVolume(vol: Real);
begin
  volume := vol;
  if handle >= 0 then
    DSound_SetVolume(handle, volume, 0);
end;

procedure CSound.SetPan(p: Real);
begin
  pan := p;
  if handle >= 0 then
    DSound_SetPan(handle, pan);
end;

end.
