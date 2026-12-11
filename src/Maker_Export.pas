unit Maker_Export;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Buttons;

type
  TExportForm = class(TForm)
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
    HelpCheck: TCheckBox;
    SettingsCheck: TCheckBox;
    procedure AllBtnClick(Sender: TObject);
    procedure NoneBtnClick(Sender: TObject);
  private
  public
  end;

var
  ExportForm: TExportForm;

procedure Resources_Export(fn: string);

implementation

{$R *.lfm}

uses
  Support_Stream, Resource_Tree,
  Sprite_Main, Sound_Main, Background_Main, Path_Main, Script_Main,
  Font_Main, TimeLine_Main, Object_Main, Room_Main, Constant_Main,
  DataNew_Main, Extension_Main, Trigger_Main, Help_Main, Option_Main;

procedure SaveExportFile(fn: string);
var
  str, cstr, sub: CStream;
  i, n: Integer;
begin
  str := CStream.Create;
  try
    str.WriteInteger(800);

    // Sprites
    str.WriteBoolean(ExportForm.SpritesCheck.Checked);
    str.WriteInteger(Sprite_Number);
    for i := 0 to Sprite_Number - 1 do
    begin
      str.WriteBoolean(Sprite_Exists(i));
      str.WriteString(Sprite_Name(i));
      str.WriteReal(Sprite_LastChanged(i));
      if ExportForm.SpritesCheck.Checked and Sprite_Exists(i) then
        Sprite_Data(i).SaveToStream(str, False);
    end;
    ResourceTree_SavePaths(str, 2);

    // Sounds
    str.WriteBoolean(ExportForm.SoundsCheck.Checked);
    str.WriteInteger(Sound_Number);
    for i := 0 to Sound_Number - 1 do
    begin
      str.WriteBoolean(Sound_Exists(i));
      str.WriteString(Sound_Name(i));
      str.WriteReal(Sound_LastChanged(i));
      if ExportForm.SoundsCheck.Checked and Sound_Exists(i) then
        Sound_Data(i).SaveToStream(str);
    end;
    ResourceTree_SavePaths(str, 3);

    // Backgrounds
    str.WriteBoolean(ExportForm.BackgroundsCheck.Checked);
    str.WriteInteger(Background_Number);
    for i := 0 to Background_Number - 1 do
    begin
      str.WriteBoolean(Background_Exists(i));
      str.WriteString(Background_Name(i));
      str.WriteReal(Background_LastChanged(i));
      if ExportForm.BackgroundsCheck.Checked and Background_Exists(i) then
        Background_Data(i).SaveToStream(str, False);
    end;
    ResourceTree_SavePaths(str, 6);

    // Paths
    str.WriteBoolean(ExportForm.PathsCheck.Checked);
    str.WriteInteger(Path_Number);
    for i := 0 to Path_Number - 1 do
    begin
      str.WriteBoolean(Path_Exists(i));
      str.WriteString(Path_Name(i));
      str.WriteReal(Path_LastChanged(i));
      if ExportForm.PathsCheck.Checked and Path_Exists(i) then
        Path_Data(i).SaveToStream(str, False);
    end;
    ResourceTree_SavePaths(str, 8);

    // Scripts
    str.WriteBoolean(ExportForm.ScriptsCheck.Checked);
    str.WriteInteger(Script_Number);
    for i := 0 to Script_Number - 1 do
    begin
      str.WriteBoolean(Script_Exists(i));
      str.WriteString(Script_Name(i));
      str.WriteReal(Script_LastChanged(i));
      if ExportForm.ScriptsCheck.Checked and Script_Exists(i) then
        Script_Data(i).SaveToStream(str, False);
    end;
    ResourceTree_SavePaths(str, 7);

    // Fonts
    str.WriteBoolean(ExportForm.FontsCheck.Checked);
    str.WriteInteger(Font_Number);
    for i := 0 to Font_Number - 1 do
    begin
      str.WriteBoolean(Font_Exists(i));
      str.WriteString(Font_Name(i));
      str.WriteReal(Font_LastChanged(i));
      if ExportForm.FontsCheck.Checked and Font_Exists(i) then
        Font_Data(i).SaveToStream(str, False);
    end;
    ResourceTree_SavePaths(str, 9);

    // Time Lines
    str.WriteBoolean(ExportForm.TimelinesCheck.Checked);
    str.WriteInteger(TimeLine_Number);
    for i := 0 to TimeLine_Number - 1 do
    begin
      str.WriteBoolean(TimeLine_Exists(i));
      str.WriteString(TimeLine_Name(i));
      str.WriteReal(TimeLine_LastChanged(i));
      if ExportForm.TimelinesCheck.Checked and TimeLine_Exists(i) then
        TimeLine_Data(i).SaveToStream(str);
    end;
    ResourceTree_SavePaths(str, 12);

    // Objects
    str.WriteBoolean(ExportForm.ObjectsCheck.Checked);
    str.WriteInteger(Object_Number);
    for i := 0 to Object_Number - 1 do
    begin
      str.WriteBoolean(Object_Exists(i));
      str.WriteString(Object_Name(i));
      str.WriteReal(Object_LastChanged(i));
      if ExportForm.ObjectsCheck.Checked and Object_Exists(i) then
        Object_Data(i).SaveToStream(str);
    end;
    ResourceTree_SavePaths(str, 1);

    // Rooms
    str.WriteBoolean(ExportForm.RoomsCheck.Checked);
    str.WriteInteger(Room_Number);
    for i := 0 to Room_Number - 1 do
    begin
      str.WriteBoolean(Room_Exists(i));
      str.WriteString(Room_Name(i));
      str.WriteReal(Room_LastChanged(i));
      if ExportForm.RoomsCheck.Checked and Room_Exists(i) then
        Room_Data(i).SaveToStream(str, False);
    end;
    ResourceTree_SavePaths(str, 4);

    // Constants
    str.WriteBoolean(ExportForm.ConstantsCheck.Checked);
    str.WriteReal(Constant_LastChanged);
    if ExportForm.ConstantsCheck.Checked then
    begin
      str.WriteInteger(const_numb);
      for i := 0 to const_numb - 1 do
      begin
        str.WriteString(const_name[i]);
        str.WriteString(const_val[i]);
      end;
    end;

    // Include Files
    str.WriteBoolean(ExportForm.IncludefilesCheck.Checked);
    str.WriteInteger(DataFile_Number);
    for i := 0 to DataFile_Number - 1 do
    begin
      str.WriteBoolean(DataFile_Exists(i));
      str.WriteString(DataFile_Name(i));
      str.WriteReal(DataFile_LastChanged(i));
      if ExportForm.IncludefilesCheck.Checked and DataFile_Exists(i) then
        DataFile_Data(i).SaveToStream(str, False);
    end;

    // Extension Packages
    str.WriteBoolean(ExportForm.ExtensionsCheck.Checked);
    n := 0;
    for i := 0 to Extension_Number - 1 do
      if Extension_Used(i) then
        Inc(n);
    str.WriteInteger(n);
    for i := 0 to Extension_Number - 1 do
      if Extension_Used(i) then
        str.WriteString(Extension_Name(i));

    // Trigger Events
    str.WriteBoolean(ExportForm.TriggersCheck.Checked);
    str.WriteReal(Trigger_LastChanged);
    str.WriteInteger(Trigger_Number);
    for i := 0 to Trigger_Number - 1 do
    begin
      str.WriteBoolean(Trigger_Exists(i));
      str.WriteString(Trigger_Name(i));
      if ExportForm.TriggersCheck.Checked and Trigger_Exists(i) then
        Trigger_Data(i).SaveToStream(str);
    end;

    // Game Information (Help)
    str.WriteBoolean(ExportForm.HelpCheck.Checked);
    str.WriteReal(Help_LastChanged);
    if ExportForm.HelpCheck.Checked then
    begin
      sub := CStream.Create;
      try
        Help_Save(sub, False);
        str.WriteStream(sub);
      finally
        sub.Free;
      end;
    end;

    // Global Game Settings (Options)
    str.WriteBoolean(ExportForm.SettingsCheck.Checked);
    str.WriteReal(Option_GetLastChanged);
    if ExportForm.SettingsCheck.Checked then
    begin
      sub := CStream.Create;
      try
        Option_Save(sub, False);
        str.WriteStream(sub);
      finally
        sub.Free;
      end;
    end;

    cstr := CStream.Create;
    try
      cstr.WriteStreamC(str);
      cstr.SaveToFile(fn);
    finally
      cstr.Free;
    end;
  finally
    str.Free;
  end;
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

procedure Resources_Export(fn: string);
begin
  if CheckUniqueNames then
  begin
    if ExportForm = nil then
      ExportForm := TExportForm.Create(Application);
    ExportForm.AllBtnClick(nil);
    if ExportForm.ShowModal <> mrCancel then
      SaveExportFile(fn);
  end
  else
    ShowMessage('Not all resources have different names. Resources can only be exported if all have different names.');
end;

procedure TExportForm.AllBtnClick(Sender: TObject);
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

procedure TExportForm.NoneBtnClick(Sender: TObject);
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

end.
