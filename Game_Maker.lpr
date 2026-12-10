program Game_Maker;

{$mode delphi}{$H+}

uses
  {$IFDEF UNIX}{$IFDEF UseCThreads}
  cthreads,
  {$ENDIF}{$ENDIF}
  Interfaces, // this includes the LCL widgetset
  Forms, SysUtils, Menus,
  Printer4Lazarus,
  RichMemo,
  GifAnim,
  GifReader,
  ZlibEx,
  Support_OS,
  Support_Stream,
  Support_Color,
  Support_Various,
  Support_TextProcessing,
  Support_SynEditUtils,
  Support_Menu,
  Support_File,
  Support_ButtonDialog,
  Support_ValuesDialog,
  Support_CmdLineCheck,
  Support_Bitmap24,
  Support_Progress,
  Graphics_Bitmap32,
  Graphics_SimpleImage,
  Code_ColorCode,
  Code_Variable,
  Code_Check,
  Code_Constant,
  Code_Function,
  Code_Help,
  Code_Phase1,
  Code_Phase2,
  Code_Phase3,
  SynHighligherGML,
  Library_Actions,
  Library_Library,
  Library_Main,
  Action_Class,
  Action_Main,
  Action_Code,
  Action_Form,
  Event_Class,
  Event_Name,
  Event_Form,
  Animation_Class,
  Animation_Create,
  Animation_Placement,
  Animation_Strip,
  Animation_Form,
  Image_NewDialog,
  Image_GradientDialog,
  Image_ValueDialog,
  Image_ResizeDialog,
  Image_HueDialog,
  Image_EditForm,
  DataNew_Class,
  DataNew_Form,
  DataNew_Main,
  DataOld_Main,
  Extension_Class,
  Extension_Install,
  Extension_Form,
  Extension_Main,
  Sprite_Class,
  Sprite_Form,
  Sprite_Main,
  Background_Class,
  Background_Form,
  Background_Main,
  Sound_Class,
  Sound_Form,
  Sound_Main,
  Font_Class,
  Font_Form,
  Font_Main,
  Path_Class,
  Path_Form,
  Path_Main,
  Script_Class,
  Script_Form,
  Script_Information,
  Script_Main,
  TimeLine_Class,
  TimeLine_Form,
  TimeLine_Main,
  Object_Class,
  Object_Form,
  Object_Information,
  Object_Main,
  Room_Class,
  Room_Form,
  Room_Main,
  Help_Main,
  Help_Options,
  Help_Form,
  Option_Main,
  Option_Form,
  Resource_Icon,
  Resource_Tree,
  Resource_Main,
  Maker_Images,
  Maker_SoftWrap,
  Maker_Preferences,
  Maker_Pro,
  Maker_About,
  Maker_StandAlone,
  Maker_Form;

var
  BaseConfigDir: string;

function CopyMenuItem(OwnerMenu, SrcItem: TMenuItem; HideOriginal: Boolean): TMenuItem;
begin
  Result := TMenuItem.Create(OwnerMenu);
  Result.Caption := SrcItem.Caption;
  Result.OnClick := SrcItem.OnClick;
  if HideOriginal then
    SrcItem.Visible := False;
end;

procedure TweakMainMenu;
{$IFDEF DARWIN}
var
  AppMenu, MItem: TMenuItem;
begin
  MainForm.Exit1.Visible := False;
  AppMenu := TMenuItem.Create(MainForm.MainMenu);
  AppMenu.Caption := #$EF#$A3#$BF;
  MainForm.MainMenu.Items.Insert(0, AppMenu);
  MItem := CopyMenuItem(AppMenu, MainForm.AboutGameMaker1, True);
  AppMenu.Add(MItem);
  AppMenu.AddSeparator;
  MItem := CopyMenuItem(AppMenu, MainForm.Preferences1, True);
  AppMenu.Add(MItem);
end;
{$ELSE}
begin
  // Standard Windows menu layout preserves File->Exit, Help->About, File->Preferences.
end;
{$ENDIF}

procedure MyMakeDirectory(dir: string);
begin
  if not DirectoryExists(dir) then
    ForceDirectories(dir);
end;

{$R *.res}

begin
  {$IFDEF DARWIN}
  BaseConfigDir := File_HomeDir + '/Library/com.yoyogames.gamemaker';
  Extension_Directory := BaseConfigDir + '/extensions/';
  Library_Directory := BaseConfigDir + '/lib/';
  {$ELSE}
  BaseConfigDir := IncludeTrailingPathDelimiter(File_HomeDir) + 'GameMaker';
  Extension_Directory := BaseConfigDir + PathDelim + 'extensions' + PathDelim;
  Library_Directory := BaseConfigDir + PathDelim + 'lib' + PathDelim;
  {$ENDIF}

  Application.Title := 'Game Maker';
  Application.Initialize;

  {$IFDEF DARWIN}
  if PerformGameMakerCheck then
  {$ENDIF}
  begin
    Application.CreateForm(TMainForm, MainForm);
    Application.CreateForm(TImagesForm, ImagesForm);
    Application.CreateForm(TAboutDialog, AboutDialog);
    Application.CreateForm(THelpForm, HelpForm);
    Application.CreateForm(TPreferencesForm, PreferencesForm);
    Application.CreateForm(TOptionForm, OptionForm);
    Application.CreateForm(TResourceIconForm, ResourceIconForm);
    Application.CreateForm(TStandAloneForm, StandAloneForm);
    Application.CreateForm(TRegistrationForm, RegistrationForm);
    Application.CreateForm(TProgressForm, ProgressForm);
    Application.CreateForm(TEditSpriteForm, EditSpriteForm);
    Application.CreateForm(TEventForm, EventForm);
    Application.CreateForm(TImgEditForm, ImgEditForm);
    Application.CreateForm(TActionForm, ActionForm);
    Application.CreateForm(TCodeForm, CodeForm);
    Application.CreateForm(TValuesDialog, ValuesDialog);
    Application.CreateForm(TResizeDialog, ResizeDialog);
    Application.CreateForm(TGradientDialog, GradientDialog);
    Application.CreateForm(TValueDialog, ValueDialog);
    Application.CreateForm(TPlacementForm, PlacementForm);
    Application.CreateForm(TExtensionForm, ExtensionForm);
    Application.CreateForm(TExtInstallForm, ExtInstallForm);
    Application.CreateForm(THelpOptionsForm, HelpOptionsForm);
    Application.CreateForm(THueDialog, HueDialog);
    Application.CreateForm(TStripForm, StripForm);
    Application.CreateForm(TDataFileForm, DataFileForm);

    MyMakeDirectory(BaseConfigDir);
    MyMakeDirectory(Library_Directory);
    MyMakeDirectory(Extension_Directory);

    TweakMainMenu;
    Application.Run;
  end;
end.
