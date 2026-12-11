unit Maker_Import;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Buttons;

type
  TImportForm = class(TForm)
    ExportGroup: TGroupBox;
    SpritesCheck: TCheckBox;
    BackgroundsCheck: TCheckBox;
    AllBtn: TButton;
    NoneBtn: TButton;
    SoundsCheck: TCheckBox;
    PathsCheck: TCheckBox;
    ScriptsCheck: TCheckBox;
    TimelinesCheck: TCheckBox;
    FontsCheck: TCheckBox;
    ObjectsCheck: TCheckBox;
    RoomsCheck: TCheckBox;
    ConstantsCheck: TCheckBox;
    IncludefilesCheck: TCheckBox;
    ExtensionsCheck: TCheckBox;
    TriggersCheck: TCheckBox;
    OKBtn: TBitBtn;
    CancelBtn: TBitBtn;
    ConflictGroup: TGroupBox;
    OriginalBtn: TRadioButton;
    ReplaceBtn: TRadioButton;
    LastChangedBtn: TRadioButton;
    BothBtn: TRadioButton;
    HelpCheck: TCheckBox;
    SettingsCheck: TCheckBox;
    GroupCheck: TCheckBox;
    procedure AllBtnClick(Sender: TObject);
    procedure NoneBtnClick(Sender: TObject);
  private
  public
  end;

var
  ImportForm: TImportForm;

procedure Resources_Import(fn: string);
function Import_Sprite(ind: Integer): Integer;
function Import_Sound(ind: Integer): Integer;
function Import_Background(ind: Integer): Integer;
function Import_Path(ind: Integer): Integer;
function Import_Script(ind: Integer): Integer;
function Import_Font(ind: Integer): Integer;
function Import_TimeLine(ind: Integer): Integer;
function Import_Object(ind: Integer): Integer;
function Import_Room(ind: Integer): Integer;
function Import_Trigger(ind: Integer): Integer;

implementation

{$R *.lfm}

uses
  ComCtrls, Support_Stream, Resource_Tree,
  Action_Class,
  Sprite_Class, Sprite_Main,
  Sound_Class, Sound_Main,
  Background_Class, Background_Main,
  Path_Class, Path_Main,
  Script_Class, Script_Main,
  Font_Class, Font_Main,
  TimeLine_Class, TimeLine_Main,
  Object_Class, Object_Main,
  Room_Class, Room_Main,
  Constant_Main,
  DataNew_Class, DataNew_Main,
  Extension_Main, Library_Main,
  Trigger_Class, Trigger_Main,
  Help_Main, Option_Main;

var
  conflictmode: Integer = 3;
  groupname: string = '';

  // Sprites
  spr_items: array of CSprite = nil;
  spr_exists: array of Boolean = nil;
  spr_names: array of string = nil;
  spr_changed: array of TDateTime = nil;
  spr_map: array of Integer = nil;
  spr_numb: Integer = 0;
  spr_has: Boolean = False;
  spr_paths: array of string = nil;
  spr_pathidx: array of Integer = nil;

  // Sounds
  snd_items: array of CSound = nil;
  snd_exists: array of Boolean = nil;
  snd_names: array of string = nil;
  snd_changed: array of TDateTime = nil;
  snd_map: array of Integer = nil;
  snd_numb: Integer = 0;
  snd_has: Boolean = False;
  snd_paths: array of string = nil;
  snd_pathidx: array of Integer = nil;

  // Backgrounds
  bgr_items: array of CBackground = nil;
  bgr_exists: array of Boolean = nil;
  bgr_names: array of string = nil;
  bgr_changed: array of TDateTime = nil;
  bgr_map: array of Integer = nil;
  bgr_numb: Integer = 0;
  bgr_has: Boolean = False;
  bgr_paths: array of string = nil;
  bgr_pathidx: array of Integer = nil;

  // Paths
  pth_items: array of CPath = nil;
  pth_exists: array of Boolean = nil;
  pth_names: array of string = nil;
  pth_changed: array of TDateTime = nil;
  pth_map: array of Integer = nil;
  pth_numb: Integer = 0;
  pth_has: Boolean = False;
  pth_paths: array of string = nil;
  pth_pathidx: array of Integer = nil;

  // Scripts
  scr_items: array of CScript = nil;
  scr_exists: array of Boolean = nil;
  scr_names: array of string = nil;
  scr_changed: array of TDateTime = nil;
  scr_map: array of Integer = nil;
  scr_numb: Integer = 0;
  scr_has: Boolean = False;
  scr_paths: array of string = nil;
  scr_pathidx: array of Integer = nil;

  // Fonts
  fnt_items: array of CFont = nil;
  fnt_exists: array of Boolean = nil;
  fnt_names: array of string = nil;
  fnt_changed: array of TDateTime = nil;
  fnt_map: array of Integer = nil;
  fnt_numb: Integer = 0;
  fnt_has: Boolean = False;
  fnt_paths: array of string = nil;
  fnt_pathidx: array of Integer = nil;

  // Time Lines
  tl_items: array of CTimeLine = nil;
  tl_exists: array of Boolean = nil;
  tl_names: array of string = nil;
  tl_changed: array of TDateTime = nil;
  tl_map: array of Integer = nil;
  tl_numb: Integer = 0;
  tl_has: Boolean = False;
  tl_paths: array of string = nil;
  tl_pathidx: array of Integer = nil;

  // Objects
  obj_items: array of CObject = nil;
  obj_exists: array of Boolean = nil;
  obj_names: array of string = nil;
  obj_changed: array of TDateTime = nil;
  obj_map: array of Integer = nil;
  obj_numb: Integer = 0;
  obj_has: Boolean = False;
  obj_paths: array of string = nil;
  obj_pathidx: array of Integer = nil;

  // Rooms
  rm_items: array of CRoom = nil;
  rm_exists: array of Boolean = nil;
  rm_names: array of string = nil;
  rm_changed: array of TDateTime = nil;
  rm_map: array of Integer = nil;
  rm_numb: Integer = 0;
  rm_has: Boolean = False;
  rm_paths: array of string = nil;
  rm_pathidx: array of Integer = nil;

  // Constants
  cnst_names: array of string = nil;
  cnst_vals: array of string = nil;
  cnst_numb: Integer = 0;
  cnst_changed: TDateTime = 0;
  cnst_has: Boolean = False;

  // Include Files
  df_items: array of CDataFile = nil;
  df_exists: array of Boolean = nil;
  df_names: array of string = nil;
  df_changed: array of TDateTime = nil;
  df_numb: Integer = 0;
  df_has: Boolean = False;

  // Extensions
  ext_names: array of string = nil;
  ext_numb: Integer = 0;
  ext_has: Boolean = False;

  // Triggers
  trg_items: array of CTrigger = nil;
  trg_exists: array of Boolean = nil;
  trg_names: array of string = nil;
  trg_map: array of Integer = nil;
  trg_numb: Integer = 0;
  trg_changed: TDateTime = 0;
  trg_has: Boolean = False;

  // Help (Game Information)
  hlp_stream: CStream = nil;
  hlp_changed: TDateTime = 0;
  hlp_has: Boolean = False;

  // Options (Global Game Settings)
  opt_stream: CStream = nil;
  opt_changed: TDateTime = 0;
  opt_has: Boolean = False;

function ReadCStream(str: CStream): CStream;
var
  mem: TMemoryStream;
begin
  mem := str.ReadStream;
  try
    Result := CStream.Create;
    if mem.Size > 0 then
    begin
      mem.Position := 0;
      Result.CopyFrom(mem, mem.Size);
      Result.Position := 0;
    end;
  finally
    mem.Free;
  end;
end;

function ReadCompressedCStream(str: CStream): CStream;
var
  mem: TMemoryStream;
begin
  mem := str.ReadStreamC;
  try
    Result := CStream.Create;
    if mem.Size > 0 then
    begin
      mem.Position := 0;
      Result.CopyFrom(mem, mem.Size);
      Result.Position := 0;
    end;
  finally
    mem.Free;
  end;
end;

{ ---- Sprites ---- }

procedure LoadSprites(str: CStream);
var
  i, idx, len: Integer;
  p: string;
begin
  spr_has := str.ReadBoolean;
  spr_numb := str.ReadInteger;
  SetLength(spr_items, spr_numb);
  SetLength(spr_exists, spr_numb);
  SetLength(spr_names, spr_numb);
  SetLength(spr_changed, spr_numb);
  for i := 0 to spr_numb - 1 do
  begin
    spr_items[i] := nil;
    spr_exists[i] := str.ReadBoolean;
    spr_names[i] := str.ReadString;
    spr_changed[i] := str.ReadReal;
    if spr_has and spr_exists[i] then
    begin
      spr_items[i] := CSprite.Create;
      spr_items[i].LoadFromStream(str);
    end;
  end;
  SetLength(spr_paths, 0);
  SetLength(spr_pathidx, 0);
  while True do
  begin
    p := str.ReadString;
    idx := str.ReadInteger;
    if idx < 0 then
      Break;
    len := Length(spr_paths);
    SetLength(spr_paths, len + 1);
    SetLength(spr_pathidx, len + 1);
    spr_paths[len] := p;
    spr_pathidx[len] := idx;
  end;
end;

procedure ImportSprites(doimport: Boolean);
var
  i, idx, existing: Integer;
  node: TTreeNode;
begin
  SetLength(spr_map, spr_numb);
  for i := 0 to spr_numb - 1 do
    spr_map[i] := -1;
  for i := 0 to Length(spr_pathidx) - 1 do
  begin
    idx := spr_pathidx[i];
    spr_map[idx] := -1;
    if spr_exists[idx] then
    begin
      existing := Sprite_Find(spr_names[idx]);
      if doimport then
      begin
        if spr_items[idx] <> nil then
        begin
          if (existing < 0) or (conflictmode = 4) then
          begin
            if ImportForm.GroupCheck.Checked then
              node := ResourceTree_AddPath('/' + groupname + spr_paths[i], 2)
            else
              node := ResourceTree_AddPath(spr_paths[i], 2);
            spr_map[idx] := ResourceTree_Index(node);
            Sprite_SetName(spr_map[idx], spr_names[idx]);
            Sprite_SetLastChanged(spr_map[idx], spr_changed[idx]);
            Sprite_Data(spr_map[idx]).Assign(spr_items[idx]);
            Sprite_Icon_Changed(spr_map[idx]);
          end
          else if (conflictmode = 2) or ((conflictmode = 3) and (Sprite_LastChanged(existing) < spr_changed[idx])) then
          begin
            spr_map[idx] := existing;
            Sprite_SetLastChanged(existing, spr_changed[idx]);
            Sprite_Data(spr_map[idx]).Assign(spr_items[idx]);
            Sprite_Icon_Changed(spr_map[idx]);
          end;
          Sprite_Changed := True;
        end;
      end
      else
        spr_map[idx] := existing;
    end;
  end;
end;

procedure FreeSprites;
var
  i: Integer;
begin
  for i := 0 to spr_numb - 1 do
    spr_items[i].Free;
  spr_items := nil;
  spr_exists := nil;
  spr_names := nil;
  spr_changed := nil;
  spr_map := nil;
  spr_paths := nil;
  spr_pathidx := nil;
  spr_numb := 0;
end;

{ ---- Sounds ---- }

procedure LoadSounds(str: CStream);
var
  i, idx, len: Integer;
  p: string;
begin
  snd_has := str.ReadBoolean;
  snd_numb := str.ReadInteger;
  SetLength(snd_items, snd_numb);
  SetLength(snd_exists, snd_numb);
  SetLength(snd_names, snd_numb);
  SetLength(snd_changed, snd_numb);
  for i := 0 to snd_numb - 1 do
  begin
    snd_items[i] := nil;
    snd_exists[i] := str.ReadBoolean;
    snd_names[i] := str.ReadString;
    snd_changed[i] := str.ReadReal;
    if snd_has and snd_exists[i] then
    begin
      snd_items[i] := CSound.Create;
      snd_items[i].LoadFromStream(str);
    end;
  end;
  SetLength(snd_paths, 0);
  SetLength(snd_pathidx, 0);
  while True do
  begin
    p := str.ReadString;
    idx := str.ReadInteger;
    if idx < 0 then
      Break;
    len := Length(snd_paths);
    SetLength(snd_paths, len + 1);
    SetLength(snd_pathidx, len + 1);
    snd_paths[len] := p;
    snd_pathidx[len] := idx;
  end;
end;

procedure ImportSounds(doimport: Boolean);
var
  i, idx, existing: Integer;
  node: TTreeNode;
begin
  SetLength(snd_map, snd_numb);
  for i := 0 to snd_numb - 1 do
    snd_map[i] := -1;
  for i := 0 to Length(snd_pathidx) - 1 do
  begin
    idx := snd_pathidx[i];
    snd_map[idx] := -1;
    if snd_exists[idx] then
    begin
      existing := Sound_Find(snd_names[idx]);
      if doimport then
      begin
        if snd_items[idx] <> nil then
        begin
          if (existing < 0) or (conflictmode = 4) then
          begin
            if ImportForm.GroupCheck.Checked then
              node := ResourceTree_AddPath('/' + groupname + snd_paths[i], 3)
            else
              node := ResourceTree_AddPath(snd_paths[i], 3);
            snd_map[idx] := ResourceTree_Index(node);
            Sound_SetName(snd_map[idx], snd_names[idx]);
            Sound_SetLastChanged(snd_map[idx], snd_changed[idx]);
            Sound_Data(snd_map[idx]).Assign(snd_items[idx]);
          end
          else if (conflictmode = 2) or ((conflictmode = 3) and (Sound_LastChanged(existing) < snd_changed[idx])) then
          begin
            snd_map[idx] := existing;
            Sound_SetLastChanged(existing, snd_changed[idx]);
            Sound_Data(snd_map[idx]).Assign(snd_items[idx]);
          end;
          Sound_Changed := True;
        end;
      end
      else
        snd_map[idx] := existing;
    end;
  end;
end;

procedure FreeSounds;
var
  i: Integer;
begin
  for i := 0 to snd_numb - 1 do
    snd_items[i].Free;
  snd_items := nil;
  snd_exists := nil;
  snd_names := nil;
  snd_changed := nil;
  snd_map := nil;
  snd_paths := nil;
  snd_pathidx := nil;
  snd_numb := 0;
end;

{ ---- Backgrounds ---- }

procedure LoadBackgrounds(str: CStream);
var
  i, idx, len: Integer;
  p: string;
begin
  bgr_has := str.ReadBoolean;
  bgr_numb := str.ReadInteger;
  SetLength(bgr_items, bgr_numb);
  SetLength(bgr_exists, bgr_numb);
  SetLength(bgr_names, bgr_numb);
  SetLength(bgr_changed, bgr_numb);
  for i := 0 to bgr_numb - 1 do
  begin
    bgr_items[i] := nil;
    bgr_exists[i] := str.ReadBoolean;
    bgr_names[i] := str.ReadString;
    bgr_changed[i] := str.ReadReal;
    if bgr_has and bgr_exists[i] then
    begin
      bgr_items[i] := CBackground.Create;
      bgr_items[i].LoadFromStream(str);
    end;
  end;
  SetLength(bgr_paths, 0);
  SetLength(bgr_pathidx, 0);
  while True do
  begin
    p := str.ReadString;
    idx := str.ReadInteger;
    if idx < 0 then
      Break;
    len := Length(bgr_paths);
    SetLength(bgr_paths, len + 1);
    SetLength(bgr_pathidx, len + 1);
    bgr_paths[len] := p;
    bgr_pathidx[len] := idx;
  end;
end;

procedure ImportBackgrounds(doimport: Boolean);
var
  i, idx, existing: Integer;
  node: TTreeNode;
begin
  SetLength(bgr_map, bgr_numb);
  for i := 0 to bgr_numb - 1 do
    bgr_map[i] := -1;
  for i := 0 to Length(bgr_pathidx) - 1 do
  begin
    idx := bgr_pathidx[i];
    bgr_map[idx] := -1;
    if bgr_exists[idx] then
    begin
      existing := Background_Find(bgr_names[idx]);
      if doimport then
      begin
        if bgr_items[idx] <> nil then
        begin
          if (existing < 0) or (conflictmode = 4) then
          begin
            if ImportForm.GroupCheck.Checked then
              node := ResourceTree_AddPath('/' + groupname + bgr_paths[i], 6)
            else
              node := ResourceTree_AddPath(bgr_paths[i], 6);
            bgr_map[idx] := ResourceTree_Index(node);
            Background_SetName(bgr_map[idx], bgr_names[idx]);
            Background_SetLastChanged(bgr_map[idx], bgr_changed[idx]);
            Background_Data(bgr_map[idx]).Assign(bgr_items[idx]);
            Background_Icon_Changed(bgr_map[idx]);
          end
          else if (conflictmode = 2) or ((conflictmode = 3) and (Background_LastChanged(existing) < bgr_changed[idx])) then
          begin
            bgr_map[idx] := existing;
            Background_SetLastChanged(existing, bgr_changed[idx]);
            Background_Data(bgr_map[idx]).Assign(bgr_items[idx]);
            Background_Icon_Changed(bgr_map[idx]);
          end;
          Background_Changed := True;
        end;
      end
      else
        bgr_map[idx] := existing;
    end;
  end;
end;

procedure FreeBackgrounds;
var
  i: Integer;
begin
  for i := 0 to bgr_numb - 1 do
    bgr_items[i].Free;
  bgr_items := nil;
  bgr_exists := nil;
  bgr_names := nil;
  bgr_changed := nil;
  bgr_map := nil;
  bgr_paths := nil;
  bgr_pathidx := nil;
  bgr_numb := 0;
end;

{ ---- Paths ---- }

procedure LoadPaths(str: CStream);
var
  i, idx, len: Integer;
  p: string;
begin
  pth_has := str.ReadBoolean;
  pth_numb := str.ReadInteger;
  SetLength(pth_items, pth_numb);
  SetLength(pth_exists, pth_numb);
  SetLength(pth_names, pth_numb);
  SetLength(pth_changed, pth_numb);
  for i := 0 to pth_numb - 1 do
  begin
    pth_items[i] := nil;
    pth_exists[i] := str.ReadBoolean;
    pth_names[i] := str.ReadString;
    pth_changed[i] := str.ReadReal;
    if pth_has and pth_exists[i] then
    begin
      pth_items[i] := CPath.Create;
      pth_items[i].LoadFromStream(str);
    end;
  end;
  SetLength(pth_paths, 0);
  SetLength(pth_pathidx, 0);
  while True do
  begin
    p := str.ReadString;
    idx := str.ReadInteger;
    if idx < 0 then
      Break;
    len := Length(pth_paths);
    SetLength(pth_paths, len + 1);
    SetLength(pth_pathidx, len + 1);
    pth_paths[len] := p;
    pth_pathidx[len] := idx;
  end;
end;

procedure ImportPaths(doimport: Boolean);
var
  i, idx, existing: Integer;
  node: TTreeNode;
begin
  SetLength(pth_map, pth_numb);
  for i := 0 to pth_numb - 1 do
    pth_map[i] := -1;
  for i := 0 to Length(pth_pathidx) - 1 do
  begin
    idx := pth_pathidx[i];
    pth_map[idx] := -1;
    if pth_exists[idx] then
    begin
      existing := Path_Find(pth_names[idx]);
      if doimport then
      begin
        if pth_items[idx] <> nil then
        begin
          if (existing < 0) or (conflictmode = 4) then
          begin
            if ImportForm.GroupCheck.Checked then
              node := ResourceTree_AddPath('/' + groupname + pth_paths[i], 8)
            else
              node := ResourceTree_AddPath(pth_paths[i], 8);
            pth_map[idx] := ResourceTree_Index(node);
            Path_SetName(pth_map[idx], pth_names[idx]);
            Path_SetLastChanged(pth_map[idx], pth_changed[idx]);
            Path_Data(pth_map[idx]).Assign(pth_items[idx]);
          end
          else if (conflictmode = 2) or ((conflictmode = 3) and (Path_LastChanged(existing) < pth_changed[idx])) then
          begin
            pth_map[idx] := existing;
            Path_SetLastChanged(existing, pth_changed[idx]);
            Path_Data(pth_map[idx]).Assign(pth_items[idx]);
          end;
          Path_Changed := True;
        end;
      end
      else
        pth_map[idx] := existing;
    end;
  end;
end;

procedure FreePaths;
var
  i: Integer;
begin
  for i := 0 to pth_numb - 1 do
    pth_items[i].Free;
  pth_items := nil;
  pth_exists := nil;
  pth_names := nil;
  pth_changed := nil;
  pth_map := nil;
  pth_paths := nil;
  pth_pathidx := nil;
  pth_numb := 0;
end;

{ ---- Scripts ---- }

procedure LoadScripts(str: CStream);
var
  i, idx, len: Integer;
  p: string;
begin
  scr_has := str.ReadBoolean;
  scr_numb := str.ReadInteger;
  SetLength(scr_items, scr_numb);
  SetLength(scr_exists, scr_numb);
  SetLength(scr_names, scr_numb);
  SetLength(scr_changed, scr_numb);
  for i := 0 to scr_numb - 1 do
  begin
    scr_items[i] := nil;
    scr_exists[i] := str.ReadBoolean;
    scr_names[i] := str.ReadString;
    scr_changed[i] := str.ReadReal;
    if scr_has and scr_exists[i] then
    begin
      scr_items[i] := CScript.Create;
      scr_items[i].LoadFromStream(str);
    end;
  end;
  SetLength(scr_paths, 0);
  SetLength(scr_pathidx, 0);
  while True do
  begin
    p := str.ReadString;
    idx := str.ReadInteger;
    if idx < 0 then
      Break;
    len := Length(scr_paths);
    SetLength(scr_paths, len + 1);
    SetLength(scr_pathidx, len + 1);
    scr_paths[len] := p;
    scr_pathidx[len] := idx;
  end;
end;

procedure ImportScripts(doimport: Boolean);
var
  i, idx, existing: Integer;
  node: TTreeNode;
begin
  SetLength(scr_map, scr_numb);
  for i := 0 to scr_numb - 1 do
    scr_map[i] := -1;
  for i := 0 to Length(scr_pathidx) - 1 do
  begin
    idx := scr_pathidx[i];
    scr_map[idx] := -1;
    if scr_exists[idx] then
    begin
      existing := Script_Find(scr_names[idx]);
      if doimport then
      begin
        if scr_items[idx] <> nil then
        begin
          if (existing < 0) or (conflictmode = 4) then
          begin
            if ImportForm.GroupCheck.Checked then
              node := ResourceTree_AddPath('/' + groupname + scr_paths[i], 7)
            else
              node := ResourceTree_AddPath(scr_paths[i], 7);
            scr_map[idx] := ResourceTree_Index(node);
            Script_SetName(scr_map[idx], scr_names[idx]);
            Script_SetLastChanged(scr_map[idx], scr_changed[idx]);
            Script_Data(scr_map[idx]).Assign(scr_items[idx]);
          end
          else if (conflictmode = 2) or ((conflictmode = 3) and (Script_LastChanged(existing) < scr_changed[idx])) then
          begin
            scr_map[idx] := existing;
            Script_SetLastChanged(existing, scr_changed[idx]);
            Script_Data(scr_map[idx]).Assign(scr_items[idx]);
          end;
          Script_Changed := True;
        end;
      end
      else
        scr_map[idx] := existing;
    end;
  end;
end;

procedure FreeScripts;
var
  i: Integer;
begin
  for i := 0 to scr_numb - 1 do
    scr_items[i].Free;
  scr_items := nil;
  scr_exists := nil;
  scr_names := nil;
  scr_changed := nil;
  scr_map := nil;
  scr_paths := nil;
  scr_pathidx := nil;
  scr_numb := 0;
end;

{ ---- Fonts ---- }

procedure LoadFonts(str: CStream);
var
  i, idx, len: Integer;
  p: string;
begin
  fnt_has := str.ReadBoolean;
  fnt_numb := str.ReadInteger;
  SetLength(fnt_items, fnt_numb);
  SetLength(fnt_exists, fnt_numb);
  SetLength(fnt_names, fnt_numb);
  SetLength(fnt_changed, fnt_numb);
  for i := 0 to fnt_numb - 1 do
  begin
    fnt_items[i] := nil;
    fnt_exists[i] := str.ReadBoolean;
    fnt_names[i] := str.ReadString;
    fnt_changed[i] := str.ReadReal;
    if fnt_has and fnt_exists[i] then
    begin
      fnt_items[i] := CFont.Create;
      fnt_items[i].LoadFromStream(str);
    end;
  end;
  SetLength(fnt_paths, 0);
  SetLength(fnt_pathidx, 0);
  while True do
  begin
    p := str.ReadString;
    idx := str.ReadInteger;
    if idx < 0 then
      Break;
    len := Length(fnt_paths);
    SetLength(fnt_paths, len + 1);
    SetLength(fnt_pathidx, len + 1);
    fnt_paths[len] := p;
    fnt_pathidx[len] := idx;
  end;
end;

procedure ImportFonts(doimport: Boolean);
var
  i, idx, existing: Integer;
  node: TTreeNode;
begin
  SetLength(fnt_map, fnt_numb);
  for i := 0 to fnt_numb - 1 do
    fnt_map[i] := -1;
  for i := 0 to Length(fnt_pathidx) - 1 do
  begin
    idx := fnt_pathidx[i];
    fnt_map[idx] := -1;
    if fnt_exists[idx] then
    begin
      existing := Font_Find(fnt_names[idx]);
      if doimport then
      begin
        if fnt_items[idx] <> nil then
        begin
          if (existing < 0) or (conflictmode = 4) then
          begin
            if ImportForm.GroupCheck.Checked then
              node := ResourceTree_AddPath('/' + groupname + fnt_paths[i], 9)
            else
              node := ResourceTree_AddPath(fnt_paths[i], 9);
            fnt_map[idx] := ResourceTree_Index(node);
            Font_SetName(fnt_map[idx], fnt_names[idx]);
            Font_SetLastChanged(fnt_map[idx], fnt_changed[idx]);
            Font_Data(fnt_map[idx]).Assign(fnt_items[idx]);
          end
          else if (conflictmode = 2) or ((conflictmode = 3) and (Font_LastChanged(existing) < fnt_changed[idx])) then
          begin
            fnt_map[idx] := existing;
            Font_SetLastChanged(existing, fnt_changed[idx]);
            Font_Data(fnt_map[idx]).Assign(fnt_items[idx]);
          end;
          Font_Changed := True;
        end;
      end
      else
        fnt_map[idx] := existing;
    end;
  end;
end;

procedure FreeFonts;
var
  i: Integer;
begin
  for i := 0 to fnt_numb - 1 do
    fnt_items[i].Free;
  fnt_items := nil;
  fnt_exists := nil;
  fnt_names := nil;
  fnt_changed := nil;
  fnt_map := nil;
  fnt_paths := nil;
  fnt_pathidx := nil;
  fnt_numb := 0;
end;

{ ---- Time Lines ---- }

procedure LoadTimeLines(str: CStream);
var
  i, idx, len: Integer;
  p: string;
begin
  tl_has := str.ReadBoolean;
  tl_numb := str.ReadInteger;
  SetLength(tl_items, tl_numb);
  SetLength(tl_exists, tl_numb);
  SetLength(tl_names, tl_numb);
  SetLength(tl_changed, tl_numb);
  for i := 0 to tl_numb - 1 do
  begin
    tl_items[i] := nil;
    tl_exists[i] := str.ReadBoolean;
    tl_names[i] := str.ReadString;
    tl_changed[i] := str.ReadReal;
    if tl_has and tl_exists[i] then
    begin
      tl_items[i] := CTimeLine.Create;
      tl_items[i].LoadFromStream(str);
    end;
  end;
  SetLength(tl_paths, 0);
  SetLength(tl_pathidx, 0);
  while True do
  begin
    p := str.ReadString;
    idx := str.ReadInteger;
    if idx < 0 then
      Break;
    len := Length(tl_paths);
    SetLength(tl_paths, len + 1);
    SetLength(tl_pathidx, len + 1);
    tl_paths[len] := p;
    tl_pathidx[len] := idx;
  end;
end;

procedure ImportTimeLines(doimport: Boolean);
var
  i, idx, existing: Integer;
  node: TTreeNode;
begin
  SetLength(tl_map, tl_numb);
  for i := 0 to tl_numb - 1 do
    tl_map[i] := -1;
  for i := 0 to Length(tl_pathidx) - 1 do
  begin
    idx := tl_pathidx[i];
    tl_map[idx] := -1;
    if tl_exists[idx] then
    begin
      existing := TimeLine_Find(tl_names[idx]);
      if doimport then
      begin
        if tl_items[idx] <> nil then
        begin
          if (existing < 0) or (conflictmode = 4) then
          begin
            if ImportForm.GroupCheck.Checked then
              node := ResourceTree_AddPath('/' + groupname + tl_paths[i], 12)
            else
              node := ResourceTree_AddPath(tl_paths[i], 12);
            tl_map[idx] := ResourceTree_Index(node);
            TimeLine_SetName(tl_map[idx], tl_names[idx]);
            TimeLine_SetLastChanged(tl_map[idx], tl_changed[idx]);
            TimeLine_Data(tl_map[idx]).Assign(tl_items[idx]);
          end
          else if (conflictmode = 2) or ((conflictmode = 3) and (TimeLine_LastChanged(existing) < tl_changed[idx])) then
          begin
            tl_map[idx] := existing;
            TimeLine_SetLastChanged(existing, tl_changed[idx]);
            TimeLine_Data(tl_map[idx]).Assign(tl_items[idx]);
          end;
          TimeLine_Changed := True;
        end;
      end
      else
        tl_map[idx] := existing;
    end;
  end;
end;

procedure AdjustTimeLines;
var
  i: Integer;
begin
  for i := 0 to tl_numb - 1 do
    if (tl_map[i] >= 0) and TimeLine_Exists(tl_map[i]) then
      TimeLine_Data(tl_map[i]).Adjust(@Import_Sound, @Import_Sprite,
        @Import_Background, @Import_Path, @Import_Script, @Import_Object,
        @Import_Room, @Import_Font, @Import_TimeLine);
end;

procedure FreeTimeLines;
var
  i: Integer;
begin
  for i := 0 to tl_numb - 1 do
    tl_items[i].Free;
  tl_items := nil;
  tl_exists := nil;
  tl_names := nil;
  tl_changed := nil;
  tl_map := nil;
  tl_paths := nil;
  tl_pathidx := nil;
  tl_numb := 0;
end;

{ ---- Objects ---- }

procedure LoadObjects(str: CStream);
var
  i, idx, len: Integer;
  p: string;
begin
  obj_has := str.ReadBoolean;
  obj_numb := str.ReadInteger;
  SetLength(obj_items, obj_numb);
  SetLength(obj_exists, obj_numb);
  SetLength(obj_names, obj_numb);
  SetLength(obj_changed, obj_numb);
  for i := 0 to obj_numb - 1 do
  begin
    obj_items[i] := nil;
    obj_exists[i] := str.ReadBoolean;
    obj_names[i] := str.ReadString;
    obj_changed[i] := str.ReadReal;
    if obj_has and obj_exists[i] then
    begin
      obj_items[i] := CObject.Create;
      obj_items[i].LoadFromStream(str);
    end;
  end;
  SetLength(obj_paths, 0);
  SetLength(obj_pathidx, 0);
  while True do
  begin
    p := str.ReadString;
    idx := str.ReadInteger;
    if idx < 0 then
      Break;
    len := Length(obj_paths);
    SetLength(obj_paths, len + 1);
    SetLength(obj_pathidx, len + 1);
    obj_paths[len] := p;
    obj_pathidx[len] := idx;
  end;
end;

procedure ImportObjects(doimport: Boolean);
var
  i, idx, existing: Integer;
  node: TTreeNode;
begin
  SetLength(obj_map, obj_numb);
  for i := 0 to obj_numb - 1 do
    obj_map[i] := -1;
  for i := 0 to Length(obj_pathidx) - 1 do
  begin
    idx := obj_pathidx[i];
    obj_map[idx] := -1;
    if obj_exists[idx] then
    begin
      existing := Object_Find(obj_names[idx]);
      if doimport then
      begin
        if obj_items[idx] <> nil then
        begin
          if (existing < 0) or (conflictmode = 4) then
          begin
            if ImportForm.GroupCheck.Checked then
              node := ResourceTree_AddPath('/' + groupname + obj_paths[i], 1)
            else
              node := ResourceTree_AddPath(obj_paths[i], 1);
            obj_map[idx] := ResourceTree_Index(node);
            Object_SetName(obj_map[idx], obj_names[idx]);
            Object_SetLastChanged(obj_map[idx], obj_changed[idx]);
            Object_Data(obj_map[idx]).Assign(obj_items[idx]);
          end
          else if (conflictmode = 2) or ((conflictmode = 3) and (Object_LastChanged(existing) < obj_changed[idx])) then
          begin
            obj_map[idx] := existing;
            Object_SetLastChanged(existing, obj_changed[idx]);
            Object_Data(obj_map[idx]).Assign(obj_items[idx]);
          end;
          object_changed := True;
        end;
      end
      else
        obj_map[idx] := existing;
    end;
  end;
end;

procedure AdjustObjects;
var
  i: Integer;
begin
  for i := 0 to obj_numb - 1 do
    if (obj_map[i] >= 0) and Object_Exists(obj_map[i]) then
      Object_Data(obj_map[i]).Adjust(@Import_Sound, @Import_Sprite,
        @Import_Background, @Import_Path, @Import_Script, @Import_Object,
        @Import_Room, @Import_Font, @Import_TimeLine, @Import_Trigger);
end;

procedure FreeObjects;
var
  i: Integer;
begin
  for i := 0 to obj_numb - 1 do
    obj_items[i].Free;
  obj_items := nil;
  obj_exists := nil;
  obj_names := nil;
  obj_changed := nil;
  obj_map := nil;
  obj_paths := nil;
  obj_pathidx := nil;
  obj_numb := 0;
end;

{ ---- Rooms ---- }

procedure LoadRooms(str: CStream);
var
  i, idx, len: Integer;
  p: string;
begin
  rm_has := str.ReadBoolean;
  rm_numb := str.ReadInteger;
  SetLength(rm_items, rm_numb);
  SetLength(rm_exists, rm_numb);
  SetLength(rm_names, rm_numb);
  SetLength(rm_changed, rm_numb);
  for i := 0 to rm_numb - 1 do
  begin
    rm_items[i] := nil;
    rm_exists[i] := str.ReadBoolean;
    rm_names[i] := str.ReadString;
    rm_changed[i] := str.ReadReal;
    if rm_has and rm_exists[i] then
    begin
      rm_items[i] := CRoom.Create;
      rm_items[i].LoadFromStream(str);
    end;
  end;
  SetLength(rm_paths, 0);
  SetLength(rm_pathidx, 0);
  while True do
  begin
    p := str.ReadString;
    idx := str.ReadInteger;
    if idx < 0 then
      Break;
    len := Length(rm_paths);
    SetLength(rm_paths, len + 1);
    SetLength(rm_pathidx, len + 1);
    rm_paths[len] := p;
    rm_pathidx[len] := idx;
  end;
end;

procedure ImportRooms(doimport: Boolean);
var
  i, idx, existing: Integer;
  node: TTreeNode;
begin
  SetLength(rm_map, rm_numb);
  for i := 0 to rm_numb - 1 do
    rm_map[i] := -1;
  for i := 0 to Length(rm_pathidx) - 1 do
  begin
    idx := rm_pathidx[i];
    rm_map[idx] := -1;
    if rm_exists[idx] then
    begin
      existing := Room_Find(rm_names[idx]);
      if doimport then
      begin
        if rm_items[idx] <> nil then
        begin
          if (existing < 0) or (conflictmode = 4) then
          begin
            if ImportForm.GroupCheck.Checked then
              node := ResourceTree_AddPath('/' + groupname + rm_paths[i], 4)
            else
              node := ResourceTree_AddPath(rm_paths[i], 4);
            rm_map[idx] := ResourceTree_Index(node);
            Room_SetName(rm_map[idx], rm_names[idx]);
            Room_SetLastChanged(rm_map[idx], rm_changed[idx]);
            Room_Data(rm_map[idx]).Assign(rm_items[idx]);
          end
          else if (conflictmode = 2) or ((conflictmode = 3) and (Room_LastChanged(existing) < rm_changed[idx])) then
          begin
            rm_map[idx] := existing;
            Room_SetLastChanged(existing, rm_changed[idx]);
            Room_Data(rm_map[idx]).Assign(rm_items[idx]);
          end;
          Room_Changed := True;
        end;
      end
      else
        rm_map[idx] := existing;
    end;
  end;
end;

procedure AdjustRooms;
var
  i: Integer;
begin
  for i := 0 to rm_numb - 1 do
    if (rm_map[i] >= 0) and Room_Exists(rm_map[i]) then
      Room_Data(rm_map[i]).Adjust(@Import_Background, @Import_Object);
end;

procedure FreeRooms;
var
  i: Integer;
begin
  for i := 0 to rm_numb - 1 do
    rm_items[i].Free;
  rm_items := nil;
  rm_exists := nil;
  rm_names := nil;
  rm_changed := nil;
  rm_map := nil;
  rm_paths := nil;
  rm_pathidx := nil;
  rm_numb := 0;
end;

{ ---- Constants ---- }

procedure LoadConstants(str: CStream);
var
  i: Integer;
begin
  cnst_has := str.ReadBoolean;
  cnst_changed := str.ReadReal;
  cnst_numb := 0;
  cnst_names := nil;
  cnst_vals := nil;
  if cnst_has then
  begin
    cnst_numb := str.ReadInteger;
    SetLength(cnst_names, cnst_numb);
    SetLength(cnst_vals, cnst_numb);
    for i := 0 to cnst_numb - 1 do
    begin
      cnst_names[i] := str.ReadString;
      cnst_vals[i] := str.ReadString;
    end;
  end;
end;

procedure ImportConstants(doimport: Boolean);
var
  i, j, existing: Integer;
begin
  if not doimport then
    Exit;
  for i := 0 to cnst_numb - 1 do
  begin
    existing := -1;
    for j := 0 to const_numb - 1 do
      if const_name[j] = cnst_names[i] then
        existing := j;
    if (existing < 0) or (conflictmode = 4) then
    begin
      Inc(const_numb);
      SetLength(const_name, const_numb);
      SetLength(const_val, const_numb);
      const_name[const_numb - 1] := cnst_names[i];
      const_val[const_numb - 1] := cnst_vals[i];
      Constant_SetChanged;
    end
    else if (conflictmode = 2) or ((conflictmode = 3) and (Constant_LastChanged < cnst_changed)) then
    begin
      const_val[existing] := cnst_vals[i];
      Constant_SetChanged;
    end;
    Constant_Changed := True;
  end;
end;

procedure FreeConstants;
begin
  cnst_names := nil;
  cnst_vals := nil;
  cnst_numb := 0;
end;

{ ---- Include Files ---- }

procedure LoadDataFiles(str: CStream);
var
  i: Integer;
begin
  df_has := str.ReadBoolean;
  df_numb := str.ReadInteger;
  SetLength(df_items, df_numb);
  SetLength(df_exists, df_numb);
  SetLength(df_names, df_numb);
  SetLength(df_changed, df_numb);
  for i := 0 to df_numb - 1 do
  begin
    df_items[i] := nil;
    df_exists[i] := str.ReadBoolean;
    df_names[i] := str.ReadString;
    df_changed[i] := str.ReadReal;
    if df_has and df_exists[i] then
    begin
      df_items[i] := CDataFile.Create;
      df_items[i].LoadFromStream(str);
    end;
  end;
end;

procedure ImportDataFiles(doimport: Boolean);
var
  i, existing, idx: Integer;
begin
  if not doimport then
    Exit;
  for i := 0 to df_numb - 1 do
  begin
    if df_exists[i] then
    begin
      existing := DataFile_Find(df_names[i]);
      if df_items[i] <> nil then
      begin
        if (existing < 0) or (conflictmode = 4) then
        begin
          idx := DataFile_Add;
          DataFile_SetLastChanged(idx, df_changed[i]);
          DataFile_Data(idx).Assign(df_items[i]);
        end
        else if (conflictmode = 2) or ((conflictmode = 3) and (DataFile_LastChanged(existing) < df_changed[i])) then
        begin
          DataFile_SetLastChanged(existing, df_changed[i]);
          DataFile_Data(existing).Assign(df_items[i]);
        end;
        DataFile_Changed := True;
      end;
    end;
  end;
end;

procedure FreeDataFiles;
var
  i: Integer;
begin
  for i := 0 to df_numb - 1 do
    df_items[i].Free;
  df_items := nil;
  df_exists := nil;
  df_names := nil;
  df_changed := nil;
  df_numb := 0;
end;

{ ---- Extensions ---- }

procedure LoadExtensions(str: CStream);
var
  i: Integer;
begin
  ext_has := str.ReadBoolean;
  ext_numb := str.ReadInteger;
  SetLength(ext_names, ext_numb);
  for i := 0 to ext_numb - 1 do
    ext_names[i] := str.ReadString;
end;

procedure ImportExtensions(doimport: Boolean);
var
  i, ind: Integer;
begin
  if not doimport then
    Exit;
  for i := 0 to ext_numb - 1 do
  begin
    ind := Extension_Find(ext_names[i]);
    if ind >= 0 then
      Extension_Add(ind);
  end;
  Library_Init_Extension;
end;

procedure FreeExtensions;
begin
  ext_names := nil;
  ext_numb := 0;
end;

{ ---- Triggers ---- }

procedure LoadTriggers(str: CStream);
var
  i: Integer;
begin
  trg_has := str.ReadBoolean;
  trg_changed := str.ReadReal;
  trg_numb := str.ReadInteger;
  SetLength(trg_items, trg_numb);
  SetLength(trg_exists, trg_numb);
  SetLength(trg_names, trg_numb);
  for i := 0 to trg_numb - 1 do
  begin
    trg_items[i] := nil;
    trg_exists[i] := str.ReadBoolean;
    trg_names[i] := str.ReadString;
    if trg_has and trg_exists[i] then
    begin
      trg_items[i] := CTrigger.Create;
      trg_items[i].LoadFromStream(str);
    end;
  end;
end;

procedure ImportTriggers(doimport: Boolean);
var
  i, existing: Integer;
begin
  SetLength(trg_map, trg_numb);
  for i := 0 to trg_numb - 1 do
    trg_map[i] := -1;
  for i := 0 to trg_numb - 1 do
  begin
    trg_map[i] := -1;
    if trg_exists[i] then
    begin
      existing := Trigger_Find(trg_names[i]);
      if doimport then
      begin
        if trg_items[i] <> nil then
        begin
          if (existing < 0) or (conflictmode = 4) then
          begin
            trg_map[i] := Trigger_Add;
            Trigger_SetChanged;
            Trigger_Data(trg_map[i]).Assign(trg_items[i]);
          end
          else if (conflictmode = 2) or ((conflictmode = 3) and (Trigger_LastChanged < trg_changed)) then
          begin
            trg_map[i] := existing;
            Trigger_SetChanged;
            Trigger_Data(trg_map[i]).Assign(trg_items[i]);
          end;
          Trigger_Changed := True;
        end;
      end
      else
        trg_map[i] := existing;
    end;
  end;
end;

procedure FreeTriggers;
var
  i: Integer;
begin
  for i := 0 to trg_numb - 1 do
    trg_items[i].Free;
  trg_items := nil;
  trg_exists := nil;
  trg_names := nil;
  trg_map := nil;
  trg_numb := 0;
end;

{ ---- Help (Game Information) ---- }

procedure LoadHelp(str: CStream);
begin
  hlp_has := str.ReadBoolean;
  hlp_changed := str.ReadReal;
  FreeAndNil(hlp_stream);
  if hlp_has then
    hlp_stream := ReadCStream(str);
end;

procedure ImportHelp(doimport: Boolean);
begin
  if doimport and ((conflictmode = 2) or ((conflictmode = 3) and (Help_LastChanged < hlp_changed))) then
  begin
    if hlp_stream <> nil then
    begin
      hlp_stream.Position := 0;
      Help_Load(hlp_stream);
      help_changed := True;
    end;
  end;
end;

procedure FreeHelp;
begin
  if hlp_has then
    FreeAndNil(hlp_stream);
  hlp_has := False;
end;

{ ---- Options (Global Game Settings) ---- }

procedure LoadOptions(str: CStream);
begin
  opt_has := str.ReadBoolean;
  opt_changed := str.ReadReal;
  FreeAndNil(opt_stream);
  if opt_has then
    opt_stream := ReadCStream(str);
end;

procedure ImportOptions(doimport: Boolean);
begin
  if doimport and ((conflictmode = 2) or ((conflictmode = 3) and (Option_GetLastChanged < opt_changed))) then
  begin
    if opt_stream <> nil then
    begin
      opt_stream.Position := 0;
      Option_Load(opt_stream);
      Option_Changed := True;
    end;
  end;
end;

procedure FreeOptions;
begin
  if opt_has then
    FreeAndNil(opt_stream);
  opt_has := False;
end;

{ ---- Top-Level Load / Import / Free ---- }

function LoadImportFile(fn: string): Boolean;
var
  raw, str: CStream;
begin
  Result := False;
  groupname := ChangeFileExt(ExtractFileName(fn), '');
  raw := CStream.Create;
  try
    raw.LoadFromFile(fn);
    str := ReadCompressedCStream(raw);
  finally
    raw.Free;
  end;
  try
    if str.ReadInteger = 800 then
    begin
      LoadSprites(str);
      LoadSounds(str);
      LoadBackgrounds(str);
      LoadPaths(str);
      LoadScripts(str);
      LoadFonts(str);
      LoadTimeLines(str);
      LoadObjects(str);
      LoadRooms(str);
      LoadConstants(str);
      LoadDataFiles(str);
      LoadExtensions(str);
      LoadTriggers(str);
      LoadHelp(str);
      LoadOptions(str);
      Result := True;
    end
    else
      ShowMessage('This file is created with a newer version of Game Maker and cannot be imported.');
  finally
    str.Free;
  end;
end;

procedure PerformImport;
begin
  if ImportForm.OriginalBtn.Checked then
    conflictmode := 1;
  if ImportForm.ReplaceBtn.Checked then
    conflictmode := 2;
  if ImportForm.LastChangedBtn.Checked then
    conflictmode := 3;
  if ImportForm.BothBtn.Checked then
    conflictmode := 4;

  ImportSprites(spr_has and ImportForm.SpritesCheck.Checked);
  ImportSounds(snd_has and ImportForm.SoundsCheck.Checked);
  ImportBackgrounds(bgr_has and ImportForm.BackgroundsCheck.Checked);
  ImportPaths(pth_has and ImportForm.PathsCheck.Checked);
  ImportScripts(scr_has and ImportForm.ScriptsCheck.Checked);
  ImportFonts(fnt_has and ImportForm.FontsCheck.Checked);
  ImportTimeLines(tl_has and ImportForm.TimelinesCheck.Checked);
  ImportObjects(obj_has and ImportForm.ObjectsCheck.Checked);
  ImportRooms(rm_has and ImportForm.RoomsCheck.Checked);
  ImportConstants(cnst_has and ImportForm.ConstantsCheck.Checked);
  ImportDataFiles(df_has and ImportForm.IncludefilesCheck.Checked);
  ImportExtensions(ext_has and ImportForm.ExtensionsCheck.Checked);
  ImportTriggers(trg_has and ImportForm.TriggersCheck.Checked);
  ImportHelp(hlp_has and ImportForm.HelpCheck.Checked);
  ImportOptions(opt_has and ImportForm.SettingsCheck.Checked);

  if tl_has and ImportForm.TimelinesCheck.Checked then
    AdjustTimeLines;
  if obj_has and ImportForm.ObjectsCheck.Checked then
    AdjustObjects;
  if rm_has and ImportForm.RoomsCheck.Checked then
    AdjustRooms;

  ResourceTree_Repaint;
end;

procedure FreeImportData;
begin
  FreeSprites;
  FreeSounds;
  FreeBackgrounds;
  FreePaths;
  FreeScripts;
  FreeFonts;
  FreeTimeLines;
  FreeObjects;
  FreeRooms;
  FreeConstants;
  FreeDataFiles;
  FreeExtensions;
  FreeTriggers;
  FreeHelp;
  FreeOptions;
end;

function CheckUniqueNames: Boolean;
var
  i: Integer;
begin
  Result := False;
  for i := 0 to Sprite_Number - 1 do
    if Sprite_Exists(i) and (Sprite_Find(Sprite_Name(i)) <> i) then Exit;
  for i := 0 to Sound_Number - 1 do
    if Sound_Exists(i) and (Sound_Find(Sound_Name(i)) <> i) then Exit;
  for i := 0 to Background_Number - 1 do
    if Background_Exists(i) and (Background_Find(Background_Name(i)) <> i) then Exit;
  for i := 0 to Path_Number - 1 do
    if Path_Exists(i) and (Path_Find(Path_Name(i)) <> i) then Exit;
  for i := 0 to Script_Number - 1 do
    if Script_Exists(i) and (Script_Find(Script_Name(i)) <> i) then Exit;
  for i := 0 to Font_Number - 1 do
    if Font_Exists(i) and (Font_Find(Font_Name(i)) <> i) then Exit;
  for i := 0 to TimeLine_Number - 1 do
    if TimeLine_Exists(i) and (TimeLine_Find(TimeLine_Name(i)) <> i) then Exit;
  for i := 0 to Object_Number - 1 do
    if Object_Exists(i) and (Object_Find(Object_Name(i)) <> i) then Exit;
  for i := 0 to Room_Number - 1 do
    if Room_Exists(i) and (Room_Find(Room_Name(i)) <> i) then Exit;
  for i := 0 to DataFile_Number - 1 do
    if DataFile_Exists(i) and (DataFile_Find(DataFile_Name(i)) <> i) then Exit;
  for i := 0 to Extension_Number - 1 do
    if Extension_Exists(i) and (Extension_Find(Extension_Name(i)) <> i) then Exit;
  for i := 0 to Trigger_Number - 1 do
    if Trigger_Exists(i) and (Trigger_Find(Trigger_Name(i)) <> i) then Exit;
  Result := True;
end;

procedure Resources_Import(fn: string);
begin
  if CheckUniqueNames then
  begin
    if ImportForm = nil then
      ImportForm := TImportForm.Create(Application);
    if LoadImportFile(fn) then
    begin
      ImportForm.SpritesCheck.Enabled := spr_has;
      ImportForm.SoundsCheck.Enabled := snd_has;
      ImportForm.BackgroundsCheck.Enabled := bgr_has;
      ImportForm.PathsCheck.Enabled := pth_has;
      ImportForm.ScriptsCheck.Enabled := scr_has;
      ImportForm.FontsCheck.Enabled := fnt_has;
      ImportForm.TimelinesCheck.Enabled := tl_has;
      ImportForm.ObjectsCheck.Enabled := obj_has;
      ImportForm.RoomsCheck.Enabled := rm_has;
      ImportForm.ConstantsCheck.Enabled := cnst_has;
      ImportForm.IncludefilesCheck.Enabled := df_has;
      ImportForm.ExtensionsCheck.Enabled := ext_has;
      ImportForm.TriggersCheck.Enabled := trg_has;
      ImportForm.HelpCheck.Enabled := hlp_has;
      ImportForm.SettingsCheck.Enabled := opt_has;
      ImportForm.AllBtnClick(nil);
      if ImportForm.ShowModal <> mrCancel then
        PerformImport;
    end;
    FreeImportData;
  end
  else
    ShowMessage('Not all current resources have different names. Resources can only be imported if all have different names.');
end;

{ ---- Public Resource ID Remapping Functions ---- }

function Import_Sprite(ind: Integer): Integer;
begin
  Result := -1;
  if (ind >= 0) and (ind < spr_numb) then
    Result := spr_map[ind];
end;

function Import_Sound(ind: Integer): Integer;
begin
  Result := -1;
  if (ind >= 0) and (ind < snd_numb) then
    Result := snd_map[ind];
end;

function Import_Background(ind: Integer): Integer;
begin
  Result := -1;
  if (ind >= 0) and (ind < bgr_numb) then
    Result := bgr_map[ind];
end;

function Import_Path(ind: Integer): Integer;
begin
  Result := -1;
  if (ind >= 0) and (ind < pth_numb) then
    Result := pth_map[ind];
end;

function Import_Script(ind: Integer): Integer;
begin
  Result := -1;
  if (ind >= 0) and (ind < scr_numb) then
    Result := scr_map[ind];
end;

function Import_Font(ind: Integer): Integer;
begin
  Result := -1;
  if (ind >= 0) and (ind < fnt_numb) then
    Result := fnt_map[ind];
end;

function Import_TimeLine(ind: Integer): Integer;
begin
  Result := -1;
  if (ind >= 0) and (ind < tl_numb) then
    Result := tl_map[ind];
end;

function Import_Object(ind: Integer): Integer;
begin
  Result := -1;
  if (ind >= 0) and (ind < obj_numb) then
    Result := obj_map[ind];
end;

function Import_Room(ind: Integer): Integer;
begin
  Result := -1;
  if (ind >= 0) and (ind < rm_numb) then
    Result := rm_map[ind];
end;

function Import_Trigger(ind: Integer): Integer;
begin
  Result := -1;
  if (ind >= 0) and (ind < trg_numb) then
    Result := trg_map[ind];
end;

{ ---- TImportForm ---- }

procedure TImportForm.AllBtnClick(Sender: TObject);
begin
  SpritesCheck.Checked := True;
  SoundsCheck.Checked := True;
  BackgroundsCheck.Checked := True;
  PathsCheck.Checked := True;
  ScriptsCheck.Checked := True;
  FontsCheck.Checked := True;
  TimelinesCheck.Checked := True;
  ObjectsCheck.Checked := True;
  RoomsCheck.Checked := True;
  ConstantsCheck.Checked := True;
  IncludefilesCheck.Checked := True;
  ExtensionsCheck.Checked := True;
  TriggersCheck.Checked := True;
  HelpCheck.Checked := True;
  SettingsCheck.Checked := True;
end;

procedure TImportForm.NoneBtnClick(Sender: TObject);
begin
  SpritesCheck.Checked := False;
  SoundsCheck.Checked := False;
  BackgroundsCheck.Checked := False;
  PathsCheck.Checked := False;
  ScriptsCheck.Checked := False;
  FontsCheck.Checked := False;
  TimelinesCheck.Checked := False;
  ObjectsCheck.Checked := False;
  RoomsCheck.Checked := False;
  ConstantsCheck.Checked := False;
  IncludefilesCheck.Checked := False;
  ExtensionsCheck.Checked := False;
  TriggersCheck.Checked := False;
  HelpCheck.Checked := False;
  SettingsCheck.Checked := False;
end;

finalization
  FreeImportData;

end.
