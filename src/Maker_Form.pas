unit Maker_Form;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Types, Forms, Controls, Graphics, Dialogs, ComCtrls,
  ExtCtrls, Menus, Registry;

type
  TMainForm = class(TForm)
    MenuItem1: TMenuItem;
    TutorialAndSample: TMenuItem;
    ReportABug: TMenuItem;
    ToolBar: TToolBar;
    Sep1: TToolButton;
    NewBtn: TToolButton;
    OpenBtn: TToolButton;
    SaveBtn: TToolButton;
    RunBtn: TToolButton;
    MainMenu: TMainMenu;
    File1: TMenuItem;
    Play1: TMenuItem;
    Help1: TMenuItem;
    New1: TMenuItem;
    Open1: TMenuItem;
    N2: TMenuItem;
    Save1: TMenuItem;
    SaveAs1: TMenuItem;
    Createstandalone1: TMenuItem;
    N4: TMenuItem;
    Exit1: TMenuItem;
    N5: TMenuItem;
    AboutGameMaker1: TMenuItem;
    Run1: TMenuItem;
    Debug1: TMenuItem;
    CheckTimer: TTimer;
    Website1: TMenuItem;
    N6: TMenuItem;
    FileOpenDialog: TOpenDialog;
    FileSaveDialog: TSaveDialog;
    Contents1: TMenuItem;
    ToolButton1: TToolButton;
    HelpBtn: TToolButton;
    RunDebugBtn: TToolButton;
    ResourceMenu: TPopupMenu;
    Add1: TMenuItem;
    Duplicate1: TMenuItem;
    MenuSep5: TMenuItem;
    AddGroup1: TMenuItem;
    MenuItem2: TMenuItem;
    Delete1: TMenuItem;
    MenuItem3: TMenuItem;
    Rename1: TMenuItem;
    MenuItem4: TMenuItem;
    Properties1: TMenuItem;
    Splitter1: TSplitter;
    Add2: TMenuItem;
    Edit1: TMenuItem;
    Window1: TMenuItem;
    Cascade1: TMenuItem;
    N1: TMenuItem;
    ArrangeIcons1: TMenuItem;
    N7: TMenuItem;
    CloseAll1: TMenuItem;
    AddObject1: TMenuItem;
    AddRoom1: TMenuItem;
    AddSprite1: TMenuItem;
    AddSound1: TMenuItem;
    AddBackground1: TMenuItem;
    AddScript1: TMenuItem;
    AddObjectBtn: TToolButton;
    AddRoomBtn: TToolButton;
    AddSpriteBtn: TToolButton;
    AddSoundBtn: TToolButton;
    AddBackgroundBtn: TToolButton;
    AddScriptBtn: TToolButton;
    ToolButton8: TToolButton;
    Add3: TMenuItem;
    Duplicate2: TMenuItem;
    MenuSep4: TMenuItem;
    AddGroup2: TMenuItem;
    N9: TMenuItem;
    Delete2: TMenuItem;
    N10: TMenuItem;
    Rename2: TMenuItem;
    N11: TMenuItem;
    Properties2: TMenuItem;
    N12: TMenuItem;
    Preferences1: TMenuItem;
    Recent1: TMenuItem;
    Recent2: TMenuItem;
    Recent3: TMenuItem;
    Recent4: TMenuItem;
    MenuSep1: TMenuItem;
    ImportScriptsDialog: TOpenDialog;
    ExportScriptsDialog: TSaveDialog;
    MenuSep3: TMenuItem;
    ShowObjectInformation1: TMenuItem;
    AddPath1: TMenuItem;
    AddPathBtn: TToolButton;
    N15: TMenuItem;
    ChangeGameOptions1: TMenuItem;
    ChangeGameInformation1: TMenuItem;
    ChangeInformationBtn: TToolButton;
    ChangeOptionsBtn: TToolButton;
    ToolButton2: TToolButton;
    MergeGame1: TMenuItem;
    FileMergeDialog: TOpenDialog;
    AddFont1: TMenuItem;
    AddFontBtn: TToolButton;
    AdvancedMode1: TMenuItem;
    HiddenResourceTree: TTreeView;
    Recent5: TMenuItem;
    Recent6: TMenuItem;
    AddTimeLine1: TMenuItem;
    AddTimeLineBtn: TToolButton;
    Forum1: TMenuItem;
    RecentFiles1: TMenuItem;
    Recent7: TMenuItem;
    Recent8: TMenuItem;
    MenuSep6: TMenuItem;
    MenuSep8: TMenuItem;
    Sort1: TMenuItem;
    OnlineHelpMenu: TMenuItem;
    Scripts1: TMenuItem;
    ImportScripts1: TMenuItem;
    ExportScripts1: TMenuItem;
    N8: TMenuItem;
    CheckResourceNames1: TMenuItem;
    N13: TMenuItem;
    ShowResourceNames1: TMenuItem;
    FindResource1: TMenuItem;
    CheckAllScripts1: TMenuItem;
    SearchinScripts1: TMenuItem;
    N14: TMenuItem;
    ShowBuiltinVariables1: TMenuItem;
    ShowBuiltinFunctions1: TMenuItem;
    Export1: TMenuItem;
    ShowConstants1: TMenuItem;
    ExpandResourceTree1: TMenuItem;
    CollapseResourceTree1: TMenuItem;
    ToolButton3: TToolButton;
    CreateExecBtn: TToolButton;
    ExtensionsMenu: TMenuItem;
    ShowExtensionFunctions1: TMenuItem;
    N18: TMenuItem;
    Panel1: TPanel;
    ResourceTree: TTreeView;
    LogoPanel: TPanel;
    LogoImage: TImage;
    ChangeExtensionPackages1: TMenuItem;
    ChangeExtensionsBtn: TToolButton;
    PublishyourGame1: TMenuItem;
    PublishBtn: TToolButton;
    Book1: TMenuItem;

    procedure FormDropFiles(Sender: TObject; const FileNames: array of String);
    procedure FormShow(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure FormCreate(Sender: TObject);
    procedure Help1Click(Sender: TObject);
    procedure HelpNewsClick(Sender: TObject);
    procedure TutorialAndSampleClick(Sender: TObject);
    procedure ReportABugClick(Sender: TObject);
    procedure New1Click(Sender: TObject);
    procedure Open1Click(Sender: TObject);
    procedure Save1Click(Sender: TObject);
    procedure Exit1Click(Sender: TObject);
    procedure SaveAs1Click(Sender: TObject);
    procedure Createstandalone1Click(Sender: TObject);
    procedure File1Click(Sender: TObject);
    procedure AboutGameMaker1Click(Sender: TObject);
    procedure Run1Click(Sender: TObject);
    procedure Debug1Click(Sender: TObject);
    procedure CheckTimerTimer(Sender: TObject);
    procedure Website1Click(Sender: TObject);
    procedure Contents1Click(Sender: TObject);
    procedure FormHide(Sender: TObject);
    procedure ResourceTreeDblClick(Sender: TObject);
    procedure ResourceTreeChange(Sender: TObject; Node: TTreeNode);
    procedure ResourceTreeContextPopup(Sender: TObject; MousePos: TPoint;
      var Handled: Boolean);
    procedure Add1Click(Sender: TObject);
    procedure Duplicate1Click(Sender: TObject);
    procedure AddGroup1Click(Sender: TObject);
    procedure Delete1Click(Sender: TObject);
    procedure Rename1Click(Sender: TObject);
    procedure Properties1Click(Sender: TObject);
    procedure ResourceTreeEdited(Sender: TObject; Node: TTreeNode;
      var S: string);
    procedure ResourceTreeEditing(Sender: TObject; Node: TTreeNode;
      var AllowEdit: Boolean);
    procedure ResourceTreeDragDrop(Sender, Source: TObject; X, Y: Integer);
    procedure ResourceTreeDragOver(Sender, Source: TObject; X, Y: Integer;
      State: TDragState; var Accept: Boolean);
    procedure ResourceTreeMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure ResourceTreeCustomDrawItem(Sender: TCustomTreeView;
      Node: TTreeNode; State: TCustomDrawState; var DefaultDraw: Boolean);
    procedure Cascade1Click(Sender: TObject);
    procedure ArrangeIcons1Click(Sender: TObject);
    procedure CloseAll1Click(Sender: TObject);
    procedure AddObject1Click(Sender: TObject);
    procedure AddRoom1Click(Sender: TObject);
    procedure AddSprite1Click(Sender: TObject);
    procedure AddSound1Click(Sender: TObject);
    procedure AddBackground1Click(Sender: TObject);
    procedure AddScript1Click(Sender: TObject);
    procedure Edit1Click(Sender: TObject);
    procedure Preferences1Click(Sender: TObject);
    procedure RecentClick(Sender: TObject);
    procedure ResourceTreeExpanded(Sender: TObject; Node: TTreeNode);
    procedure ResourceTreeCollapsed(Sender: TObject; Node: TTreeNode);
    procedure ImportScripts1Click(Sender: TObject);
    procedure ExportScripts1Click(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure ShowObjectInformation1Click(Sender: TObject);
    procedure AddPath1Click(Sender: TObject);
    procedure ChangeGameOptions1Click(Sender: TObject);
    procedure ChangeGameInformation1Click(Sender: TObject);
    procedure MergeGame1Click(Sender: TObject);
    procedure AddFont1Click(Sender: TObject);
    procedure AdvancedMode1Click(Sender: TObject);
    procedure Add2Click(Sender: TObject);
    procedure ResourceMenuPopup(Sender: TObject);
    procedure AddTimeLine1Click(Sender: TObject);
    procedure Forum1Click(Sender: TObject);
    procedure FindResource1Click(Sender: TObject);
    procedure Sort1Click(Sender: TObject);
    procedure OnlineHelpMenuClick(Sender: TObject);
    procedure Scripts1Click(Sender: TObject);
    procedure CheckResourceNames1Click(Sender: TObject);
    procedure ShowResourceNames1Click(Sender: TObject);
    procedure CheckAllScripts1Click(Sender: TObject);
    procedure SearchinScripts1Click(Sender: TObject);
    procedure ShowBuiltinVariables1Click(Sender: TObject);
    procedure ShowBuiltinFunctions1Click(Sender: TObject);
    procedure ShowConstants1Click(Sender: TObject);
    procedure ExpandResourceTree1Click(Sender: TObject);
    procedure CollapseResourceTree1Click(Sender: TObject);
    procedure ExtensionsMenuClick(Sender: TObject);
    procedure ShowExtensionFunctions1Click(Sender: TObject);
    procedure Registration1Click(Sender: TObject);
    procedure LogoPanelResize(Sender: TObject);
    procedure ChangeExtensionsBtnClick(Sender: TObject);
    procedure PublishyourGame1Click(Sender: TObject);
    procedure Book1Click(Sender: TObject);
    procedure Window1Click(Sender: TObject);
  private
    function CheckChanged: Boolean;
    procedure WindowMenuItemClick(Sender: TObject);
  public
    procedure CreateExtensionMenuItems;
    procedure CorrectMDIPosition(frm: TForm);
  end;

var
  MainForm: TMainForm;
  GameMakerNews: Pointer;
  dragnode: TTreeNode;

implementation

uses
  Maker_Images, Resource_Icon,
  Maker_Preferences, Maker_Pro, Maker_About, Maker_StandAlone,
  Resource_Main, Resource_Tree, Library_Main, Extension_Main,
  Option_Main, Help_Main, Help_Form,
  Sound_Main, Sound_Class, Sprite_Main, Sprite_Class,
  Background_Main, Background_Class, Path_Main, Script_Main,
  Font_Main, TimeLine_Main, Object_Main, Room_Main,
  Object_Information, Script_Information,
  Support_File, Support_ButtonDialog, Support_CmdLineCheck;

{$R *.lfm}

var
  gamefilename: string = '';
  wanttoloadfile: string = '';
  gamemakerlaunched: Boolean = False;
  bringnewstofront: Boolean = False;
  firstshow: Boolean = True;

{$IFDEF DARWIN}
function YYSound_CreateWebView(url, title, json: PAnsiChar;
  x, y, w, h: Integer): Pointer; cdecl; external;
procedure YYSound_ShowWebView(view: Pointer); cdecl; external;
procedure YYSound_HideWebView(view: Pointer); cdecl; external;
function YYSound_IsWebViewVisible(view: Pointer): Integer; cdecl; external;
{$ELSE}
function YYSound_CreateWebView(url, title, json: PAnsiChar;
  x, y, w, h: Integer): Pointer; cdecl;
begin
  Result := nil;
end;

procedure YYSound_ShowWebView(view: Pointer); cdecl;
begin
end;

procedure YYSound_HideWebView(view: Pointer); cdecl;
begin
end;

function YYSound_IsWebViewVisible(view: Pointer): Integer; cdecl;
begin
  Result := 0;
end;
{$ENDIF}

procedure HTML_HELP_CONTENTS;
begin
  File_ShellExecute('open', '"' + ExtractFilePath(Application.ExeName) + 'help/index.html"', '', False);
end;

procedure HTML_HELP_CLOSE;
begin
end;

procedure AssociateFile;
var
  reg: TRegistry;
begin
  try
    reg := TRegistry.Create;
    try
      reg.RootKey := HKEY_CLASSES_ROOT;
      if reg.OpenKey({$IFDEF DARWIN}'/.gm6'{$ELSE}'\.gm6'{$ENDIF}, True) then
      begin
        reg.WriteString('', 'gm6file');
        reg.CloseKey;
      end;
      if reg.OpenKey({$IFDEF DARWIN}'/gm6file'{$ELSE}'\gm6file'{$ENDIF}, True) then
      begin
        reg.WriteString('', 'Game Maker File');
        reg.CloseKey;
      end;
      if reg.OpenKey({$IFDEF DARWIN}'/gm6file/Shell/open/command'{$ELSE}'\gm6file\Shell\open\command'{$ENDIF}, True) then
      begin
        reg.WriteString('', '"' + Application.ExeName + '" %1');
        reg.CloseKey;
      end;
      reg.RootKey := HKEY_CLASSES_ROOT;
      if reg.OpenKey({$IFDEF DARWIN}'/.gmk'{$ELSE}'\.gmk'{$ENDIF}, True) then
      begin
        reg.WriteString('', 'gmkfile');
        reg.CloseKey;
      end;
      if reg.OpenKey({$IFDEF DARWIN}'/gmkfile'{$ELSE}'\gmkfile'{$ENDIF}, True) then
      begin
        reg.WriteString('', 'Game Maker File');
        reg.CloseKey;
      end;
      if reg.OpenKey({$IFDEF DARWIN}'/gmkfile/Shell/open/command'{$ELSE}'\gmkfile\Shell\open\command'{$ENDIF}, True) then
      begin
        reg.WriteString('', '"' + Application.ExeName + '" %1');
        reg.CloseKey;
      end;
    finally
      reg.Free;
    end;
  except
  end;
end;

function TMainForm.CheckChanged: Boolean;
var
  res: Integer;
begin
  Result := True;
  if Resource_Changed then
  begin
    res := MessageDlg('Game has been changed. Save Changes?',
      mtConfirmation, [mbYes, mbNo, mbCancel], 0);
    if res = mrYes then
      Save1Click(Self)
    else if res = mrCancel then
      Result := False;
  end;
end;

procedure TMainForm.CreateExtensionMenuItems;
var
  i, n: Integer;
  list: array[0..10000] of Integer;
  mi: TMenuItem;
begin
  for i := ExtensionsMenu.Count - 1 downto 0 do
    ExtensionsMenu.Items[i].Free;
  n := Extension_HelpFiles(list);
  if n <> 0 then
  begin
    ExtensionsMenu.Visible := pref_advanced;
    for i := 0 to n - 1 do
    begin
      mi := TMenuItem.Create(MainForm);
      mi.Caption := Extension_Name(list[i]);
      mi.Tag := list[i];
      mi.OnClick := ExtensionsMenuClick;
      ExtensionsMenu.Insert(0, mi);
    end;
  end
  else
    ExtensionsMenu.Visible := False;
end;

procedure TMainForm.FormCreate(Sender: TObject);
begin
  AssociateFile;
  Left := pref_formleft;
  Width := pref_formwidth;
  Top := pref_formtop;
  Height := pref_formheight;
  if pref_formmaximized then
    WindowState := wsMaximized;
  if pref_advanced and pref_removetemp then
    File_RemoveTempDirs;
  bringnewstofront := True;
end;

procedure TMainForm.Help1Click(Sender: TObject);
begin
end;

procedure TMainForm.HelpNewsClick(Sender: TObject);
begin
  YYSound_ShowWebView(GameMakerNews);
end;

procedure TMainForm.TutorialAndSampleClick(Sender: TObject);
begin
  File_ShellExecute('open', 'http://wiki.yoyogames.com/images/d/d6/Assets.zip', '', False);
end;

procedure TMainForm.ReportABugClick(Sender: TObject);
begin
  File_ShellExecute('open', 'http://gm4mac.yoyogames.com/', '', False);
end;

procedure TMainForm.FormDestroy(Sender: TObject);
begin
  pref_formleft := Left;
  pref_formwidth := Width;
  pref_formtop := Top;
  pref_formheight := Height;
  pref_formmaximized := (WindowState = wsMaximized);
end;

procedure TMainForm.FormShow(Sender: TObject);
var
  i: Integer;
  s, json: string;

  procedure LoadGameFile(fn: string);
  begin
    if Resource_Load(fn) then
      Preferences_AddRecentFile(fn);
  end;

begin
  if Screen.Width < 800 then
  begin
    if MessageDlg(
      'Game Maker requires a screen resolution of at least 800x600. ' +
      'Running it on a lower resolution can cause serious problems. ' +
      'Do you still want to continue?',
      mtWarning, [mbYes, mbNo], 0) <> mrYes then
    begin
      Application.Terminate;
      Exit;
    end;
  end;

  PublishBtn.Visible := pref_advanced;
  AddPathBtn.Visible := pref_advanced;
  AddScriptBtn.Visible := pref_advanced;
  AddFontBtn.Visible := pref_advanced;
  AddTimeLineBtn.Visible := pref_advanced;
  ChangeExtensionsBtn.Visible := pref_advanced;
  LogoPanel.Visible := not pref_nowebsite;
  CheckTimer.Enabled := True;

  if firstshow then
  begin
    Extension_Read;
    CreateExtensionMenuItems;
    Library_Init_Standard;
    Resource_Init;

    gamefilename := '';
    for i := 1 to ParamCount - 1 do
    begin
      s := ParamStr(i);
      if (Length(s) > 0) and (s[1] = '-') and (s = '-YYOpenFilename') then
        gamefilename := ParamStr(i + 1);
    end;
    if (gamefilename = '') and (wanttoloadfile <> '') then
      gamefilename := wanttoloadfile;
    {$IFNDEF DARWIN}
    if (gamefilename = '') and (ParamCount >= 1) and FileExists(ParamStr(1)) then
      gamefilename := ParamStr(1);
    {$ENDIF}
    if (gamefilename = '') and pref_loadlast and FileExists(pref_recentfiles[0]) then
      gamefilename := pref_recentfiles[0];

    if FileExists(gamefilename) then
      LoadGameFile(gamefilename);

    firstshow := False;
  end;

  json := '{ ';
  if Pro_Check then
    json := json + ' "pro" : 1,'
  else
    json := json + ' "pro" : 0,';
  if pref_advanced then
    json := json + ' "advanced" : 1,'
  else
    json := json + ' "advanced" : 0,';
  if g_LicenceHash <> '' then
  begin
    json := json + ' "platform" : "mac",';
    json := json + ' "license" : "' + g_LicenceHash + '",';
  end
  else
  begin
    json := json + ' "platform" : "macapp",';
    json := json + ' "license" : "xxxxx",';
  end;
  json := json + ' "hashGM" : "' + g_HashGM + '",';
  json := json + ' "hashYoYo" : "' + g_HashYoYo + '",';
  json := json + ' "hashMain" : "' + g_HashMain + '",';
  json := json + ' "ver" : "' + g_VersionNumber + '",';
  json := json + ' "macAddress" : "' + g_MacAddress + '"';
  json := json + ' }';

  GameMakerNews := YYSound_CreateWebView(
    'http://store.yoyogames.com/gm4mac/news.php',
    'Game Maker News',
    PAnsiChar(AnsiString(json)),
    0, 0, 800, 600);
  gamemakerlaunched := True;
end;

procedure TMainForm.FormDropFiles(Sender: TObject; const FileNames: array of String);
var
  i, imgchoice: Integer;
  ext, base: string;
  node: TTreeNode;
begin
  imgchoice := -1;
  for i := 0 to High(FileNames) do
  begin
    ext := ExtractFileExt(FileNames[i]);
    base := ChangeFileExt(ExtractFileName(FileNames[i]), '');

    if (CompareText(ext, '.wav') = 0) or
       (CompareText(ext, '.mid') = 0) or
       (CompareText(ext, '.mp3') = 0) then
    begin
      node := ResourceTree_Add(SoundRoot, 3, 3);
      Sound_Data(Sound_Number - 1).LoadFromFile(FileNames[i]);
      Sound_SetName(Sound_Number - 1, Sound_Name(Sound_Number - 1) + '_' + base);
      ResourceTree_Properties(node);
    end;

    if (CompareText(ext, '.gif') = 0) or
       (CompareText(ext, '.bmp') = 0) or
       (CompareText(ext, '.png') = 0) or
       (CompareText(ext, '.psp') = 0) or
       (CompareText(ext, '.pcd') = 0) or
       (CompareText(ext, '.pic') = 0) or
       (CompareText(ext, '.pcx') = 0) or
       (CompareText(ext, '.ico') = 0) or
       (CompareText(ext, '.emf') = 0) or
       (CompareText(ext, '.wmf') = 0) or
       (CompareText(ext, '.tif') = 0) or
       (CompareText(ext, '.tiff') = 0) or
       (CompareText(ext, '.jpg') = 0) or
       (CompareText(ext, '.jpeg') = 0) then
    begin
      if imgchoice < 0 then
        imgchoice := ShowButtonDialog(
          'What resource to create?',
          'Please indicate the type of resource you want to create.',
          3, 'Sprite', 'Background', 'Cancel');
      if imgchoice = 1 then
      begin
        node := ResourceTree_Add(SpriteRoot, 3, 2);
        Sprite_Data(Sprite_Number - 1).LoadFromFile(FileNames[i]);
        Sprite_SetName(Sprite_Number - 1, Sprite_Name(Sprite_Number - 1) + '_' + base);
        ResourceTree_Properties(node);
      end
      else if imgchoice = 2 then
      begin
        node := ResourceTree_Add(BackgroundRoot, 3, 6);
        Background_Data(Background_Number - 1).LoadFromFile(FileNames[i]);
        Background_SetName(Background_Number - 1, Background_Name(Background_Number - 1) + '_' + base);
        ResourceTree_Properties(node);
      end;
    end;

    if CompareText(ext, '.gml') = 0 then
      Script_Import(FileNames[i]);

    if (CompareText(ext, '.gm6') = 0) or (CompareText(ext, '.gmk') = 0) then
    begin
      if gamemakerlaunched then
      begin
        if CheckChanged then
        begin
          gamefilename := FileNames[i];
          Screen.Cursor := crHourGlass;
          if Resource_Load(gamefilename) then
            Preferences_AddRecentFile(gamefilename);
          Screen.Cursor := crDefault;
        end;
      end
      else
        wanttoloadfile := FileNames[i];
    end;
  end;
end;

procedure TMainForm.FormHide(Sender: TObject);
begin
  CheckTimer.Enabled := False;
end;

procedure TMainForm.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
  CloseAll1Click(CloseAll1);
  CanClose := CheckChanged;
  if CanClose then
    HTML_HELP_CLOSE;
end;

procedure TMainForm.CheckTimerTimer(Sender: TObject);
var
  s: string;
begin
  if bringnewstofront then
  begin
    YYSound_ShowWebView(GameMakerNews);
    bringnewstofront := False;
  end;
  {$IFDEF DARWIN}
  s := 'Game Maker for Mac OS X';
  {$ELSE}
  s := 'Game Maker';
  {$ENDIF}
  if Pro_Check then
    s := s + ' Pro'
  else
    s := s + ' Lite';
  if not pref_advanced then
    s := s + ' (Simple Mode)';
  s := s + ': ';
  if gamefilename <> '' then
    s := s + ExtractFileName(gamefilename)
  else
    s := s + '<new game>';
  if Resource_Changed then
    s := s + '*';
  Caption := s;
end;

procedure TMainForm.CorrectMDIPosition(frm: TForm);
var
  l, t, maxw, maxh: Integer;
begin
  if frm.WindowState <> wsMaximized then
  begin
    l := frm.Left;
    t := frm.Top;
    maxw := ClientWidth - ResourceTree.Width - 8;
    maxh := ClientHeight - ResourceTree.Top - 8;
    if l + frm.Width > maxw then
      l := maxw - frm.Width;
    if l < 0 then
      l := 50;
    if t + frm.Height > maxh then
      t := maxh - frm.Height;
    if t < 0 then
      t := 50;
    frm.SetBounds(l, t, frm.Width, frm.Height);
  end;
end;

procedure TMainForm.File1Click(Sender: TObject);
begin
  PublishyourGame1.Visible := pref_advanced;
  MergeGame1.Visible := pref_advanced;
  MenuSep1.Visible := pref_advanced;
  AdvancedMode1.Checked := pref_advanced;

  Recent1.Visible := pref_showrecent and (pref_recentfiles[0] <> '');
  Recent2.Visible := pref_showrecent and (pref_recentfiles[1] <> '');
  Recent3.Visible := pref_showrecent and (pref_recentfiles[2] <> '');
  Recent4.Visible := pref_showrecent and (pref_recentfiles[3] <> '');
  Recent5.Visible := pref_showrecent and (pref_recentfiles[4] <> '');
  Recent6.Visible := pref_showrecent and (pref_recentfiles[5] <> '');
  Recent7.Visible := pref_showrecent and (pref_recentfiles[6] <> '');
  Recent8.Visible := pref_showrecent and (pref_recentfiles[7] <> '');

  if Recent1.Visible then
    Recent1.Caption := '&1 ' + ExtractFileName(pref_recentfiles[0]);
  if Recent2.Visible then
    Recent2.Caption := '&2 ' + ExtractFileName(pref_recentfiles[1]);
  if Recent3.Visible then
    Recent3.Caption := '&3 ' + ExtractFileName(pref_recentfiles[2]);
  if Recent4.Visible then
    Recent4.Caption := '&4 ' + ExtractFileName(pref_recentfiles[3]);
  if Recent5.Visible then
    Recent5.Caption := '&5 ' + ExtractFileName(pref_recentfiles[4]);
  if Recent6.Visible then
    Recent6.Caption := '&6 ' + ExtractFileName(pref_recentfiles[5]);
  if Recent7.Visible then
    Recent7.Caption := '&7 ' + ExtractFileName(pref_recentfiles[6]);
  if Recent8.Visible then
    Recent8.Caption := '&8 ' + ExtractFileName(pref_recentfiles[7]);
end;

procedure TMainForm.New1Click(Sender: TObject);
begin
  CloseAll1Click(CloseAll1);
  if CheckChanged then
  begin
    gamefilename := '';
    Resource_Init;
  end;
end;

procedure TMainForm.Open1Click(Sender: TObject);
begin
  CloseAll1Click(CloseAll1);
  if CheckChanged then
  begin
    if DirectoryExists(pref_gamedir) then
      FileOpenDialog.InitialDir := pref_gamedir
    else
      FileOpenDialog.InitialDir := '';
    if FileOpenDialog.Execute then
    begin
      if CompareText(ExtractFileExt(FileOpenDialog.FileName), '.gmd') = 0 then
      begin
        if MessageDlg(
          'You are loading a game created with an older version of Game Maker.' +
          'This file can be loaded but due to changes in the program it might  not work correctly. ' +
          'Do you still want to load it?',
          mtConfirmation, [mbYes, mbNo], 0) = mrNo then
          Exit;
      end;
      pref_gamedir := ExtractFilePath(FileOpenDialog.FileName);
      gamefilename := FileOpenDialog.FileName;
      Screen.Cursor := crHourGlass;
      try
        if Resource_Load(gamefilename) then
        begin
          if CompareText(ExtractFileExt(gamefilename), '.gm6') = 0 then
            Preferences_AddRecentFile(gamefilename);
          if CompareText(ExtractFileExt(gamefilename), '.gmk') = 0 then
            Preferences_AddRecentFile(gamefilename);
        end;
      finally
        Screen.Cursor := crDefault;
      end;
    end;
  end;
end;

procedure TMainForm.Save1Click(Sender: TObject);
begin
  if (gamefilename <> '') and (CompareText(ExtractFileExt(gamefilename), '.gmk') = 0) then
  begin
    Screen.Cursor := crHourGlass;
    Resource_Save(gamefilename);
    Screen.Cursor := crDefault;
  end
  else
    SaveAs1Click(Sender);
end;

procedure TMainForm.SaveAs1Click(Sender: TObject);
begin
  if DirectoryExists(pref_gamedir) then
    FileSaveDialog.InitialDir := pref_gamedir
  else
    FileSaveDialog.InitialDir := '';
  FileSaveDialog.FileName := ChangeFileExt(gamefilename, '.gmk');
  if FileSaveDialog.Execute then
  begin
    pref_gamedir := ExtractFilePath(FileSaveDialog.FileName);
    gamefilename := FileSaveDialog.FileName;
    if FileExists(gamefilename) then
    begin
      if MessageDlg('File ' + ExtractFileName(gamefilename) +
        'already exists. Do you want to overwrite it?',
        mtConfirmation, [mbYes, mbNo], 0) = mrNo then
        Exit;
    end;
    Screen.Cursor := crHourGlass;
    Resource_Save(gamefilename);
    Screen.Cursor := crDefault;
    Preferences_AddRecentFile(gamefilename);
  end;
end;

procedure TMainForm.Createstandalone1Click(Sender: TObject);
begin
  if Room_Number <> 0 then
    StandAlone_Create_Normal(gamefilename)
  else
    ShowMessage('A game must have at least one room to run.');
end;

procedure TMainForm.PublishyourGame1Click(Sender: TObject);
begin
  File_ShellExecute('open', 'http://www.yoyogames.com/publish', '', False);
end;

procedure TMainForm.MergeGame1Click(Sender: TObject);
begin
  if (FileMergeDialog.InitialDir = '') and DirectoryExists(pref_gamedir) then
    FileMergeDialog.InitialDir := pref_gamedir;
  if FileMergeDialog.Execute then
  begin
    Screen.Cursor := crHourGlass;
    if not Resource_Merge(FileMergeDialog.FileName) then
      ShowMessage('Error merging game. File might have become corrupted.');
    Screen.Cursor := crDefault;
  end;
end;

procedure TMainForm.AdvancedMode1Click(Sender: TObject);
var
  res: Integer;
begin
  if Resource_Changed then
  begin
    res := MessageDlg(
      'The game will be closed before changing the mode. Do you want to save the changes?',
      mtConfirmation, [mbYes, mbNo, mbCancel], 0);
    if res = mrYes then
      Save1Click(Self)
    else if res = mrCancel then
      Exit;
  end
  else if gamefilename <> '' then
  begin
    if MessageDlg('The game will be closed before changing the mode.',
      mtConfirmation, [mbOK, mbCancel], 0) <> mrOK then
      Exit;
  end;

  pref_advanced := not pref_advanced;
  AdvancedMode1.Checked := pref_advanced;
  PublishBtn.Visible := pref_advanced;
  AddPathBtn.Visible := pref_advanced;
  AddScriptBtn.Visible := pref_advanced;
  AddFontBtn.Visible := pref_advanced;
  AddTimeLineBtn.Visible := pref_advanced;
  ChangeExtensionsBtn.Visible := pref_advanced;
  Scripts1.Visible := pref_advanced;
  ExtensionsMenu.Visible := pref_advanced;
  gamefilename := '';
  Resource_Init;
end;

procedure TMainForm.Preferences1Click(Sender: TObject);
begin
  Preferences_ShowForm;
  LogoPanel.Visible := not pref_nowebsite;
end;

procedure TMainForm.RecentClick(Sender: TObject);
var
  idx: Integer;
begin
  idx := TMenuItem(Sender).Tag;
  if FileExists(pref_recentfiles[idx]) then
  begin
    if CheckChanged then
    begin
      gamefilename := pref_recentfiles[idx];
      Screen.Cursor := crHourGlass;
      Resource_Load(gamefilename);
      Preferences_AddRecentFile(gamefilename);
      Screen.Cursor := crDefault;
    end;
  end
  else
  begin
    ShowMessage('Cannot find the file.');
    Preferences_DeleteRecentFile(idx);
  end;
end;

procedure TMainForm.Exit1Click(Sender: TObject);
begin
  MainForm.Close;
end;

procedure TMainForm.Edit1Click(Sender: TObject);
begin
  ShowObjectInformation1.Visible := pref_advanced;
  MenuSep3.Visible := pref_advanced;
  AddGroup2.Visible := pref_advanced;
  MenuSep4.Visible := pref_advanced;
  FindResource1.Visible := pref_advanced;
  MenuSep6.Visible := pref_advanced;

  Add3.Caption := Add1.Caption;
  Add3.Enabled := Add1.Enabled and (ResourceTree.Selected <> nil);

  Duplicate2.Caption := Duplicate1.Caption;
  Duplicate2.Enabled := Duplicate1.Enabled and (ResourceTree.Selected <> nil);

  AddGroup2.Caption := AddGroup1.Caption;
  AddGroup2.Enabled := AddGroup1.Enabled and (ResourceTree.Selected <> nil);

  Delete2.Caption := Delete1.Caption;
  Delete2.Enabled := Delete1.Enabled and (ResourceTree.Selected <> nil);

  Rename2.Caption := Rename1.Caption;
  Rename2.Enabled := Rename1.Enabled and (ResourceTree.Selected <> nil);

  Properties2.Caption := Properties1.Caption;
  Properties2.Enabled := Properties1.Enabled and (ResourceTree.Selected <> nil);
end;

procedure TMainForm.ResourceMenuPopup(Sender: TObject);
begin
  AddGroup1.Visible := pref_advanced;
  MenuSep5.Visible := pref_advanced;
  Sort1.Visible := pref_advanced;
  MenuSep8.Visible := pref_advanced;
  ExpandResourceTree1.Visible := pref_advanced;
  CollapseResourceTree1.Visible := pref_advanced;
end;

procedure TMainForm.FindResource1Click(Sender: TObject);
var
  nm: string;
  ind: Integer;
begin
  nm := '';
  if InputQuery('Finding a Resource', 'Resource name:', nm) then
  begin
    ind := Object_Find(nm);
    if ind >= 0 then
    begin
      Object_EditProperties(ind);
      Exit;
    end;
    ind := Room_Find(nm);
    if ind >= 0 then
    begin
      Room_EditProperties(ind);
      Exit;
    end;
    ind := Sprite_Find(nm);
    if ind >= 0 then
    begin
      Sprite_EditProperties(ind);
      Exit;
    end;
    ind := Sound_Find(nm);
    if ind >= 0 then
    begin
      Sound_EditProperties(ind);
      Exit;
    end;
    ind := Background_Find(nm);
    if ind >= 0 then
    begin
      Background_EditProperties(ind);
      Exit;
    end;
    ind := Path_Find(nm);
    if ind >= 0 then
    begin
      Path_EditProperties(ind);
      Exit;
    end;
    ind := Font_Find(nm);
    if ind >= 0 then
    begin
      Font_EditProperties(ind);
      Exit;
    end;
    ind := TimeLine_Find(nm);
    if ind >= 0 then
    begin
      TimeLine_EditProperties(ind);
      Exit;
    end;
    ind := Script_Find(nm);
    if ind >= 0 then
    begin
      Script_EditProperties(ind);
      Exit;
    end;
    ShowMessage('Cannot find resource ' + nm);
  end;
end;

procedure TMainForm.ExpandResourceTree1Click(Sender: TObject);
begin
  ResourceTree_Expand;
end;

procedure TMainForm.CollapseResourceTree1Click(Sender: TObject);
begin
  ResourceTree_Collapse;
end;

procedure TMainForm.ShowObjectInformation1Click(Sender: TObject);
begin
  Object_ShowAllInformation;
end;

procedure TMainForm.Add2Click(Sender: TObject);
begin
  AddPath1.Visible := pref_advanced;
  AddScript1.Visible := pref_advanced;
  AddFont1.Visible := pref_advanced;
  AddTimeLine1.Visible := pref_advanced;
  ChangeExtensionPackages1.Visible := pref_advanced;
end;

procedure TMainForm.AddObject1Click(Sender: TObject);
begin
  ResourceTree_Properties(ResourceTree_Add(ObjectRoot, 3, 1));
end;

procedure TMainForm.AddRoom1Click(Sender: TObject);
begin
  ResourceTree_Properties(ResourceTree_Add(RoomRoot, 3, 4));
end;

procedure TMainForm.AddSprite1Click(Sender: TObject);
begin
  ResourceTree_Properties(ResourceTree_Add(SpriteRoot, 3, 2));
end;

procedure TMainForm.AddSound1Click(Sender: TObject);
begin
  ResourceTree_Properties(ResourceTree_Add(SoundRoot, 3, 3));
end;

procedure TMainForm.AddBackground1Click(Sender: TObject);
begin
  ResourceTree_Properties(ResourceTree_Add(BackgroundRoot, 3, 6));
end;

procedure TMainForm.AddPath1Click(Sender: TObject);
begin
  ResourceTree_Properties(ResourceTree_Add(PathRoot, 3, 8));
end;

procedure TMainForm.AddScript1Click(Sender: TObject);
begin
  ResourceTree_Properties(ResourceTree_Add(ScriptRoot, 3, 7));
end;

procedure TMainForm.AddFont1Click(Sender: TObject);
begin
  ResourceTree_Properties(ResourceTree_Add(FontRoot, 3, 9));
end;

procedure TMainForm.AddTimeLine1Click(Sender: TObject);
begin
  ResourceTree_Properties(ResourceTree_Add(TimeLineRoot, 3, 12));
end;

procedure TMainForm.ChangeGameOptions1Click(Sender: TObject);
begin
  Option_EditProperties;
end;

procedure TMainForm.ChangeGameInformation1Click(Sender: TObject);
begin
  Help_EditProperties;
end;

procedure TMainForm.ChangeExtensionsBtnClick(Sender: TObject);
begin
  Extension_EditProperties;
end;

procedure TMainForm.Scripts1Click(Sender: TObject);
begin
  ExportScripts1.Caption := '&Export All Scripts...';
  if (ResourceTree.Selected <> nil) and (ResourceTree_Kind(ResourceTree.Selected) = 7) then
  begin
    case ResourceTree_Type(ResourceTree.Selected) of
      2: ExportScripts1.Caption := '&Export Group of Scripts...';
      3: ExportScripts1.Caption := '&Export Selected Script...';
    end;
  end;
end;

procedure TMainForm.ImportScripts1Click(Sender: TObject);
begin
  if DirectoryExists(pref_scriptdir) then
    ImportScriptsDialog.InitialDir := pref_scriptdir
  else
    ImportScriptsDialog.InitialDir := '';
  if ImportScriptsDialog.Execute then
  begin
    pref_scriptdir := ExtractFilePath(ImportScriptsDialog.FileName);
    ExportScriptsDialog.FileName := ImportScriptsDialog.FileName;
    Script_Import(ImportScriptsDialog.FileName);
  end;
end;

procedure TMainForm.ExportScripts1Click(Sender: TObject);
begin
  if DirectoryExists(pref_scriptdir) then
    ExportScriptsDialog.InitialDir := pref_scriptdir
  else
    ExportScriptsDialog.InitialDir := '';
  if ExportScriptsDialog.Execute then
  begin
    pref_scriptdir := ExtractFilePath(ExportScriptsDialog.FileName);
    if (ResourceTree.Selected <> nil) and (ResourceTree_Kind(ResourceTree.Selected) = 7) then
      Script_Export_Group(ExportScriptsDialog.FileName, ResourceTree.Selected)
    else
      Script_Export(ExportScriptsDialog.FileName);
  end;
end;

procedure TMainForm.ShowBuiltinVariables1Click(Sender: TObject);
begin
  ScriptInfo_ShowAllVariables;
end;

procedure TMainForm.ShowBuiltinFunctions1Click(Sender: TObject);
begin
  ScriptInfo_ShowAllFunctions;
end;

procedure TMainForm.ShowExtensionFunctions1Click(Sender: TObject);
begin
  ScriptInfo_ShowExtensionFunctions;
end;

procedure TMainForm.ShowConstants1Click(Sender: TObject);
begin
  ScriptInfo_ShowAllConstants;
end;

procedure TMainForm.ShowResourceNames1Click(Sender: TObject);
begin
  ScriptInfo_ShowNamesSorted;
end;

procedure TMainForm.SearchinScripts1Click(Sender: TObject);
var
  s: string;
begin
  s := '';
  if InputQuery('Search in All Scripts', 'Search String:', s) then
    ScriptInfo_ShowScriptsFind(s);
end;

procedure TMainForm.CheckResourceNames1Click(Sender: TObject);
begin
  ScriptInfo_ShowNamesErrors;
end;

procedure TMainForm.CheckAllScripts1Click(Sender: TObject);
begin
  ScriptInfo_ShowScriptsErrors;
end;

procedure RunGame(debug: Boolean);
var
  hasroom, newsvis, helpvis: Boolean;
  i: Integer;
  fn, runnerdir: string;
begin
  hasroom := False;
  for i := 0 to Room_Number - 1 do
    if Room_Exists(i) then
      hasroom := True;
  if not hasroom then
  begin
    ShowMessage('A game must have at least one room to run.');
    Exit;
  end;

  newsvis := YYSound_IsWebViewVisible(GameMakerNews) <> 0;
  fn := StandAlone_Create_Test(gamefilename, debug);
  if fn <> '' then
  begin
    runnerdir := ExtractFilePath(Application.ExeName) + '../../../';
    if runnerdir = '' then
      runnerdir := ExtractFilePath(fn);
    helpvis := False;
    if pref_hidewait then
    begin
      MainForm.Hide;
      helpvis := HelpForm.Visible;
      HelpForm.Hide;
      YYSound_HideWebView(GameMakerNews);
    end;

    {$IFDEF DARWIN}
    if not File_ShellExecute(fn + '/Contents/MacOS/YoYo70',
      '-YYDir "' + ExtractFilePath(gamefilename) + '"', '', pref_hidewait) then
      ShowMessage('Failed to run the game :' + fn);
    if pref_hidewait then
      File_ShellExecute('rm', '-rf "' + fn + '"', '', True);
    {$ELSE}
    if not File_ShellExecute(fn,
      '-YYDir "' + ExtractFilePath(gamefilename) + '"',
      ExtractFilePath(gamefilename), pref_hidewait) then
      ShowMessage('Failed to run the game :' + fn);
    if pref_hidewait then
      DeleteFile(fn);
    {$ENDIF}

    if pref_hidewait then
    begin
      MainForm.Show;
      if helpvis then
        HelpForm.Show;
      if newsvis then
        YYSound_ShowWebView(GameMakerNews)
      else
        YYSound_HideWebView(GameMakerNews);
    end;
  end;
end;

procedure TMainForm.Run1Click(Sender: TObject);
begin
  RunGame(False);
end;

procedure TMainForm.Debug1Click(Sender: TObject);
begin
  RunGame(True);
end;

procedure TMainForm.Cascade1Click(Sender: TObject);
begin
end;

procedure TMainForm.ArrangeIcons1Click(Sender: TObject);
begin
end;

procedure TMainForm.CloseAll1Click(Sender: TObject);
begin
end;

procedure TMainForm.Contents1Click(Sender: TObject);
begin
  HTML_HELP_CONTENTS;
end;

procedure TMainForm.OnlineHelpMenuClick(Sender: TObject);
begin
  File_ShellExecute('open', 'http://wiki.yoyogames.com/index.php/Main_Page', '', False);
end;

procedure TMainForm.Book1Click(Sender: TObject);
begin
  File_ShellExecute('open', 'http://book.gamemaker.nl/', '', False);
end;

procedure TMainForm.Window1Click(Sender: TObject);
var
  i: Integer;
  mi: TMenuItem;
begin
  Window1.Clear;
  for i := 0 to Screen.FormCount - 1 do
  begin
    if Screen.Forms[i].Visible then
    begin
      mi := TMenuItem.Create(Window1);
      mi.Caption := Screen.Forms[i].Caption;
      mi.Tag := i;
      mi.OnClick := WindowMenuItemClick;
      if Screen.Forms[i].Active then
        mi.Checked := True;
      Window1.Add(mi);
    end;
  end;
end;

procedure TMainForm.WindowMenuItemClick(Sender: TObject);
var
  idx: Integer;
begin
  idx := TMenuItem(Sender).Tag;
  if (idx >= 0) and (idx < Screen.FormCount) then
    Screen.Forms[idx].BringToFront;
end;

procedure TMainForm.ExtensionsMenuClick(Sender: TObject);
var
  fn: string;
begin
  {$IFDEF DARWIN}
  fn := ExtractFilePath(Application.ExeName) + '../Resources/extensions/' +
        Extension_HelpFile(TMenuItem(Sender).Tag);
  {$ELSE}
  fn := ExtractFilePath(Application.ExeName) + 'extensions' + DirectorySeparator +
        Extension_HelpFile(TMenuItem(Sender).Tag);
  {$ENDIF}
  if not FileExists(fn) then
    fn := Extension_Directory + Extension_HelpFile(TMenuItem(Sender).Tag);
  File_ShellExecute('open', fn, '', False);
end;

procedure TMainForm.Registration1Click(Sender: TObject);
begin
  Pro_Show;
end;

procedure TMainForm.Website1Click(Sender: TObject);
begin
  File_ShellExecute('open', 'http://www.yoyogames.com/', '', False);
end;

procedure TMainForm.Forum1Click(Sender: TObject);
begin
  File_ShellExecute('open', 'http://gmc.yoyogames.com/', '', False);
end;

procedure TMainForm.AboutGameMaker1Click(Sender: TObject);
begin
  AboutDialog.ShowModal;
end;

procedure TMainForm.ResourceTreeExpanded(Sender: TObject; Node: TTreeNode);
begin
  ResourceTree.Selected := Node;
  ResourceTree.Repaint;
end;

procedure TMainForm.ResourceTreeCollapsed(Sender: TObject; Node: TTreeNode);
begin
  ResourceTree.Selected := Node;
  ResourceTree.Repaint;
end;

procedure TMainForm.ResourceTreeDblClick(Sender: TObject);
begin
  if (ResourceTree.Selected <> nil) and (ResourceTree_Type(ResourceTree.Selected) = 3) then
    Properties1Click(Sender);
end;

procedure TMainForm.ResourceTreeChange(Sender: TObject; Node: TTreeNode);
var
  rtype, rkind: Integer;
  actstr: string;
begin
  rtype := ResourceTree_Type(ResourceTree.Selected);
  rkind := ResourceTree_Kind(ResourceTree.Selected);

  Add1.Enabled := (rkind <> 10) and (rkind <> 11) and (rkind <> 13);
  AddGroup1.Enabled := (rkind <> 10) and (rkind <> 11) and (rkind <> 13);
  Duplicate1.Enabled := (rtype <> 1) and (rtype <> 2) and (rkind <> 10) and (rkind <> 11) and (rkind <> 13);
  Delete1.Enabled := (rtype <> 1) and (rkind <> 10) and (rkind <> 11) and (rkind <> 13);
  Rename1.Enabled := (rtype <> 1) and (rkind <> 10) and (rkind <> 11) and (rkind <> 13);
  Properties1.Enabled := (rtype = 3);
  Sort1.Enabled := ((rtype = 1) or (rtype = 2)) and (rkind <> 10) and (rkind <> 11) and (rkind <> 13);

  Export1.Visible := (rkind = 7);
  if rtype = 1 then
    Export1.Caption := 'Export All Scripts...'
  else if rtype = 2 then
    Export1.Caption := 'Export Group of Scripts...'
  else
    Export1.Caption := 'Export Selected Script...';

  actstr := 'Create ';
  case rtype of
    1, 2:
      begin
        actstr := 'Create ';
        AddGroup1.Caption := 'Create Group';
      end;
    3:
      begin
        actstr := 'Insert ';
        AddGroup1.Caption := 'Insert Group';
      end;
  end;

  case rkind of
    1:  Add1.Caption := actstr + 'Object';
    2:  Add1.Caption := actstr + 'Sprite';
    3:  Add1.Caption := actstr + 'Sound';
    4:  Add1.Caption := actstr + 'Room';
    6:  Add1.Caption := actstr + 'Background';
    7:  Add1.Caption := actstr + 'Script';
    8:  Add1.Caption := actstr + 'Path';
    9:  Add1.Caption := actstr + 'Font';
    12: Add1.Caption := actstr + 'Time Line';
  end;
end;

procedure TMainForm.ResourceTreeContextPopup(Sender: TObject; MousePos: TPoint;
  var Handled: Boolean);
var
  node: TTreeNode;
begin
  node := ResourceTree.GetNodeAt(MousePos.X, MousePos.Y);
  if node <> nil then
    ResourceTree.Selected := node;
  Handled := (node = nil);
end;

procedure TMainForm.LogoPanelResize(Sender: TObject);
begin
  LogoImage.Left := (LogoPanel.Width - LogoImage.Width) div 2;
end;

procedure TMainForm.Add1Click(Sender: TObject);
var
  rkind: Integer;
begin
  if ResourceTree.Selected <> nil then
  begin
    rkind := ResourceTree_Kind(ResourceTree.Selected);
    ResourceTree_Properties(ResourceTree_Add(ResourceTree.Selected, 3, rkind));
  end;
end;

procedure TMainForm.Duplicate1Click(Sender: TObject);
begin
  if ResourceTree.Selected <> nil then
    ResourceTree_Properties(ResourceTree_Duplicate(ResourceTree.Selected));
end;

procedure TMainForm.AddGroup1Click(Sender: TObject);
var
  rkind: Integer;
begin
  if ResourceTree.Selected <> nil then
  begin
    rkind := ResourceTree_Kind(ResourceTree.Selected);
    ResourceTree_Add(ResourceTree.Selected, 2, rkind);
  end;
end;

procedure TMainForm.Sort1Click(Sender: TObject);
begin
  if ResourceTree.Selected <> nil then
    if ResourceTree.Selected.AlphaSort then
      ResourceTree_Changed := True;
end;

procedure TMainForm.Delete1Click(Sender: TObject);
begin
  if ResourceTree.Selected = nil then
    Exit;
  if ResourceTree_Type(ResourceTree.Selected) = 2 then
  begin
    if MessageDlg('You are about to delete group ' + ResourceTree.Selected.Text +
      ' with all items it contains. This will be permanent. Continue?',
      mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
      Exit;
  end
  else if ResourceTree_Type(ResourceTree.Selected) = 3 then
  begin
    if MessageDlg('You are about to delete ' + ResourceTree.Selected.Text +
      '. This will be permanent. Continue?',
      mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
      Exit;
  end
  else
    Exit;
  ResourceTree_Delete(ResourceTree.Selected);
end;

procedure TMainForm.Rename1Click(Sender: TObject);
begin
  if ResourceTree.Selected <> nil then
    ResourceTree.Selected.EditText;
end;

procedure TMainForm.Properties1Click(Sender: TObject);
begin
  if ResourceTree.Selected <> nil then
    ResourceTree_Properties(ResourceTree.Selected);
end;

procedure TMainForm.ResourceTreeEditing(Sender: TObject; Node: TTreeNode;
  var AllowEdit: Boolean);
begin
  AllowEdit := ResourceTree.Selected.Level > 0;
end;

procedure TMainForm.ResourceTreeEdited(Sender: TObject; Node: TTreeNode;
  var S: string);
begin
  ResourceTree_ChangeName(Node, S);
end;

procedure TMainForm.ResourceTreeMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  dragnode := ResourceTree.GetNodeAt(X, Y);
  if (dragnode <> nil) and (dragnode.Level = 0) then
    dragnode := nil;
end;

procedure TMainForm.ResourceTreeDragOver(Sender, Source: TObject; X, Y: Integer;
  State: TDragState; var Accept: Boolean);
var
  node: TTreeNode;
begin
  Accept := False;
  if dragnode = nil then
    Exit;
  if Source is TTreeView then
  begin
    node := ResourceTree.GetNodeAt(X, Y);
    if node <> nil then
    begin
      if (dragnode = node) or (ResourceTree_Kind(dragnode) <> ResourceTree_Kind(node)) then
        Accept := False
      else
        Accept := True;
    end;
  end;
end;

procedure TMainForm.ResourceTreeDragDrop(Sender, Source: TObject; X, Y: Integer);
var
  node: TTreeNode;
begin
  node := ResourceTree.GetNodeAt(X, Y);
  if (node <> nil) and (dragnode <> nil) and (dragnode <> node) then
  begin
    case ResourceTree_Type(node) of
      1:
        dragnode.MoveTo(node, naAddChild);
      2:
        if not node.HasAsParent(dragnode) then
          dragnode.MoveTo(node, naAddChild);
      3:
        if not node.HasAsParent(dragnode) then
          dragnode.MoveTo(node, naInsert);
    end;
    ResourceTree_Changed := True;
  end;
end;

procedure TMainForm.ResourceTreeCustomDrawItem(Sender: TCustomTreeView;
  Node: TTreeNode; State: TCustomDrawState; var DefaultDraw: Boolean);
var
  rtype, rkind, rindex, img: Integer;
  nm: string;
  r: TRect;
begin
  DefaultDraw := False;
  rtype := ResourceTree_Type(Node);
  rkind := ResourceTree_Kind(Node);
  rindex := ResourceTree_Index(Node);
  img := ResourceTree_ImageIndex(Node);

  if rtype = 1 then
    ResourceTree.Canvas.Font.Style := [fsBold]
  else
    ResourceTree.Canvas.Font.Style := [];

  if (rtype = 3) and (rkind <> 10) and (rkind <> 11) and (rkind <> 13) then
  begin
    case rkind of
      1:  nm := Object_Name(rindex);
      2:  nm := Sprite_Name(rindex);
      3:  nm := Sound_Name(rindex);
      4:  nm := Room_Name(rindex);
      6:  nm := Background_Name(rindex);
      7:  nm := Script_Name(rindex);
      8:  nm := Path_Name(rindex);
      9:  nm := Font_Name(rindex);
      12: nm := TimeLine_Name(rindex);
      else nm := Node.Text;
    end;
    if nm <> Node.Text then
      Node.Text := nm;
  end;

  {$IFDEF DARWIN}
  if cdsSelected in State then
  begin
    ResourceTree.Canvas.Brush.Color := clHighlight;
    r := Node.DisplayRect(True);
    ResourceTree.Canvas.FillRect(r);
  end;
  {$ELSE}
  r := Node.DisplayRect(False);
  if cdsSelected in State then
  begin
    ResourceTree.Canvas.Brush.Color := clHighlight;
    ResourceTree.Canvas.Font.Color := clHighlightText;
    ResourceTree.Canvas.FillRect(Node.DisplayRect(True));
  end
  else
  begin
    ResourceTree.Canvas.Brush.Color := clWindow;
    ResourceTree.Canvas.Font.Color := clWindowText;
    ResourceTree.Canvas.FillRect(r);
  end;
  {$ENDIF}

  r := Node.DisplayRect(False);
  r.Left := r.Left + ResourceTree.Indent * Node.Level;

  if Node.HasChildren then
  begin
    ResourceTree.Canvas.Brush.Color := {$IFDEF DARWIN}clHighlight{$ELSE}clWindow{$ENDIF};
    ResourceTree.Canvas.Pen.Color := clBlack;
    ResourceTree.Canvas.Rectangle(r.Left + 4, r.Top + 4, r.Left + 13, r.Top + 13);
    if Node.Expanded then
    begin
      ResourceTree.Canvas.Pen.Color := clRed;
      ResourceTree.Canvas.Line(r.Left + 5, r.Top + 8, r.Left + 12, r.Top + 8);
    end
    else
    begin
      ResourceTree.Canvas.Pen.Color := clGreen;
      ResourceTree.Canvas.Line(r.Left + 5, r.Top + 8, r.Left + 12, r.Top + 8);
      ResourceTree.Canvas.Line(r.Left + 8, r.Top + 5, r.Left + 8, r.Top + 12);
    end;
  end
  else
  begin
    ResourceTree.Canvas.Brush.Color := {$IFDEF DARWIN}clHighlight{$ELSE}clWindow{$ENDIF};
    ResourceTree.Canvas.Pen.Color := clGray;
    ResourceTree.Canvas.Rectangle(r.Left + 4, r.Top + 4, r.Left + 13, r.Top + 13);
  end;

  r.Left := r.Left + ResourceTree.Indent;
  ResourceTree.Images.Draw(ResourceTree.Canvas, r.Left, r.Top, img, True);
  r.Left := r.Left + ResourceTree.Images.Width;
  {$IFNDEF DARWIN}
  ResourceTree.Canvas.Brush.Style := bsClear;
  {$ENDIF}
  ResourceTree.Canvas.TextOut(r.Left + 2, r.Top + 2, Node.Text);
  {$IFNDEF DARWIN}
  ResourceTree.Canvas.Brush.Style := bsSolid;
  {$ENDIF}
end;

end.
