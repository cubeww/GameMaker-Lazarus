unit Maker_Form;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Types, Forms, Controls, Graphics, Dialogs, ComCtrls,
  ExtCtrls, StdCtrls, Buttons, Menus, Registry, GM81_Compat;

type
  TMainForm = class(TForm)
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
    ImportResources1: TMenuItem;
    ImportDialog: TOpenDialog;
    AddFont1: TMenuItem;
    AddFontBtn: TToolButton;
    N17: TMenuItem;
    AdvancedMode1: TMenuItem;
    HiddenResourceTree: TTreeView;
    Recent5: TMenuItem;
    Recent6: TMenuItem;
    AddTimeLine1: TMenuItem;
    AddTimeLineBtn: TToolButton;
    Wiki1: TMenuItem;
    RecentFiles1: TMenuItem;
    Recent7: TMenuItem;
    Recent8: TMenuItem;
    MenuSep6: TMenuItem;
    XPManifest1: TXPManifest;
    MenuSep8: TMenuItem;
    Sort1: TMenuItem;
    TutorialMenu: TMenuItem;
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
    N16: TMenuItem;
    Export1: TMenuItem;
    ShowConstants1: TMenuItem;
    ExpandResourceTree1: TMenuItem;
    CollapseResourceTree1: TMenuItem;
    ToolButton3: TToolButton;
    CreateExecBtn: TToolButton;
    ExtensionsMenu: TMenuItem;
    ShowExtensionFunctions1: TMenuItem;
    RegistrationBtn: TToolButton;
    N18: TMenuItem;
    Upgrade1: TMenuItem;
    Panel1: TPanel;
    ResourceTree: TTreeView;
    LogoPanel: TPanel;
    LogoImage: TImage;
    ChangeExtensionPackages1: TMenuItem;
    ChangeExtensionsBtn: TToolButton;
    PublishyourGame1: TMenuItem;
    PublishBtn: TToolButton;
    News1: TMenuItem;
    Forum1: TMenuItem;
    N3: TMenuItem;
    ClearList1: TMenuItem;
    DefineTriggers1: TMenuItem;
    ExportResources1: TMenuItem;
    ExportDialog: TSaveDialog;
    N19: TMenuItem;
    DefineConstants1: TMenuItem;
    IncludedFiles1: TMenuItem;
    MoreTutorials1: TMenuItem;
    TutorialPanel: TPanel;
    PreviousBtn: TBitBtn;
    NextBtn: TBitBtn;
    CancelBtn: TBitBtn;
    ShowCheck: TCheckBox;
    TutorialBrowser: TWebBrowser;
    TutorialsLabel: TLabel;
    TutorialsList: TComboBox;
    ransparentBackgroundSettings1: TMenuItem;
    ExportTo1: TMenuItem;
    PC1: TMenuItem;
    MacOSX1: TMenuItem;
    iPhone1: TMenuItem;
    iPad1: TMenuItem;
    Android1: TMenuItem;
    PSP1: TMenuItem;
    HTML51: TMenuItem;
    All1: TMenuItem;
    N20: TMenuItem;
    None1: TMenuItem;
    iPhoneiPad1: TMenuItem;
    ReportaBug1: TMenuItem;
    t1: TTimer;
    t2: TTimer;
    aa4: TTimer;
    LCfile: TMenuItem;
    O1: TMenuItem;
    ReleaseNotes1: TMenuItem;

    procedure FormShow(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure FormCreate(Sender: TObject);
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
    procedure ResourceTreeAdvancedCustomDrawItem(Sender: TCustomTreeView;
      Node: TTreeNode; State: TCustomDrawState; Stage: TCustomDrawStage;
      var PaintImages, DefaultDraw: Boolean);
    procedure ResourceTreeMouseMove(Sender: TObject; Shift: TShiftState;
      X, Y: Integer);
    procedure ResourceTreeMouseLeave(Sender: TObject);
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
    procedure ImportResources1Click(Sender: TObject);
    procedure AddFont1Click(Sender: TObject);
    procedure AdvancedMode1Click(Sender: TObject);
    procedure Add2Click(Sender: TObject);
    procedure ResourceMenuPopup(Sender: TObject);
    procedure AddTimeLine1Click(Sender: TObject);
    procedure Wiki1Click(Sender: TObject);
    procedure FindResource1Click(Sender: TObject);
    procedure Sort1Click(Sender: TObject);
    procedure TutorialMenuClick(Sender: TObject);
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
    procedure Upgrade1Click(Sender: TObject);
    procedure LogoPanelResize(Sender: TObject);
    procedure ChangeExtensionsBtnClick(Sender: TObject);
    procedure PublishyourGame1Click(Sender: TObject);
    procedure News1Click(Sender: TObject);
    procedure Forum1Click(Sender: TObject);
    procedure ClearList1Click(Sender: TObject);
    procedure DefineTriggers1Click(Sender: TObject);
    procedure ExportResources1Click(Sender: TObject);
    procedure DefineConstants1Click(Sender: TObject);
    procedure IncludedFiles1Click(Sender: TObject);
    procedure MoreTutorials1Click(Sender: TObject);
    procedure TutorialPanelResize(Sender: TObject);
    procedure PreviousBtnClick(Sender: TObject);
    procedure NextBtnClick(Sender: TObject);
    procedure CancelBtnClick(Sender: TObject);
    procedure ShowCheckClick(Sender: TObject);
    procedure TutorialsListClick(Sender: TObject);
    procedure Activation1Click(Sender: TObject);
    procedure ransparentBackgroundSettings1Click(Sender: TObject);
    procedure All1Click(Sender: TObject);
    procedure PC1Click(Sender: TObject);
    procedure MacOSX1Click(Sender: TObject);
    procedure iPhone1Click(Sender: TObject);
    procedure iPad1Click(Sender: TObject);
    procedure Android1Click(Sender: TObject);
    procedure PSP1Click(Sender: TObject);
    procedure HTML51Click(Sender: TObject);
    procedure None1Click(Sender: TObject);
    procedure iPhoneiPad1Click(Sender: TObject);
    procedure ReportaBug1Click(Sender: TObject);
    procedure ResourceTreeKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure ResourceTreeKeyUp(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure t1Timer(Sender: TObject);
    procedure A4(Sender: TObject);
    procedure aa4Timer(Sender: TObject);
    procedure LCfileClick(Sender: TObject);
    procedure OpenGMFolder1Click(Sender: TObject);
    procedure ReleaseNotes1Click(Sender: TObject);
    procedure FormDropFiles(Sender: TObject; const FileNames: array of string);
  private
    FAllowTreeRename: Boolean;
    FHotNode: TTreeNode;
    function CheckChanged: Boolean;
    procedure AsyncFixMDIChild(Data: PtrInt);
  public
    procedure CreateExtensionMenuItems;
    procedure CorrectMDIPosition(frm: TForm);
  end;

var
  MainForm: TMainForm;
  dragnode: TTreeNode = nil;
  closingall: Boolean = False;

implementation

uses
  {$IFDEF WINDOWS}
  Windows,
  {$ENDIF}
  Themes, LCLType, LCLIntf,
  Maker_Images, Resource_Icon,
  Maker_Preferences, Maker_Registration, Maker_RegisterForm,
  Maker_Lite_Nag, Maker_Beta, Maker_News, Maker_About,
  Maker_Compile, Maker_StandAlone, Maker_Export, Maker_Import,
  Resource_Main, Resource_Tree, Library_Main, Extension_Main,
  Option_Main, Help_Main, Help_Form,
  Trigger_Main, Constant_Main, DataNew_Main, DataNew_MainForm,
  Sound_Main, Sound_Class, Sprite_Main, Sprite_Class,
  Background_Main, Background_Class, Path_Main, Script_Main,
  Font_Main, TimeLine_Main, TimeLine_Information, Object_Main, Room_Main,
  Object_Information, Script_Information,
  Editor_TransparencyForm,
  Support_File, Support_ButtonDialog;

{$R *.lfm}

var
  gamefilename: string = '';
  firstshow: Boolean = True;
  checkingchanged: Integer = 0;
  resourcetree_modkey: Boolean = False;
  tutorialdir: string = '';
  tutorialpage: Integer = 1;

{$IFDEF WINDOWS}
type
  THtmlHelpAFunc = function(hwndCaller: HWND; pszFile: PAnsiChar;
    uCommand: UINT; dwData: DWORD_PTR): HWND; stdcall;

const
  HH_DISPLAY_TOPIC = $0000;
  HH_CLOSE_ALL     = $0012;

var
  hhctrlHandle: HMODULE = 0;
  HtmlHelpAProc: THtmlHelpAFunc = nil;
  mdiclientHwnd: HWND = 0;
  oldMDIClientProc: LONG_PTR = 0;

function MDIClientSubclassProc(Wnd: HWND; Msg: UINT; WParam: WPARAM; LParam: LPARAM): LRESULT; stdcall;
var
  r: Windows.TRect;
  prevProc: LONG_PTR;
begin
  if Msg = WM_ERASEBKGND then
  begin
    Windows.GetClientRect(Wnd, r);
    Windows.FillRect(HDC(WParam), r, Windows.GetSysColorBrush(COLOR_BTNFACE));
    Result := 1;
    Exit;
  end;
  if Msg = WM_NCDESTROY then
  begin
    prevProc := oldMDIClientProc;
    if (Wnd = mdiclientHwnd) and (prevProc <> 0) then
    begin
      Windows.SetWindowLongPtrW(Wnd, GWL_WNDPROC, prevProc);
      oldMDIClientProc := 0;
      mdiclientHwnd := 0;
    end;
    if prevProc <> 0 then
      Result := Windows.CallWindowProcW(Windows.WNDPROC(prevProc), Wnd, Msg, WParam, LParam)
    else
      Result := Windows.DefWindowProcW(Wnd, Msg, WParam, LParam);
    Exit;
  end;
  if oldMDIClientProc <> 0 then
    Result := Windows.CallWindowProcW(Windows.WNDPROC(oldMDIClientProc), Wnd, Msg, WParam, LParam)
  else
    Result := Windows.DefWindowProcW(Wnd, Msg, WParam, LParam);
end;

procedure SetupMDIClientAppearance(cli: HWND);
var
  exStyle: LONG;
begin
  if (cli = 0) or (cli = mdiclientHwnd) then Exit;
  exStyle := Windows.GetWindowLongW(cli, GWL_EXSTYLE);
  if (exStyle and WS_EX_CLIENTEDGE) = 0 then
    Windows.SetWindowLongW(cli, GWL_EXSTYLE, exStyle or WS_EX_CLIENTEDGE);
  oldMDIClientProc := Windows.SetWindowLongPtrW(cli, GWL_WNDPROC, LONG_PTR(@MDIClientSubclassProc));
  mdiclientHwnd := cli;
  Windows.SetWindowPos(cli, 0, 0, 0, 0, 0,
    SWP_NOMOVE or SWP_NOSIZE or SWP_NOZORDER or SWP_NOACTIVATE or SWP_FRAMECHANGED);
  Windows.RedrawWindow(cli, nil, 0,
    RDW_ERASE or RDW_FRAME or RDW_INVALIDATE or RDW_ALLCHILDREN);
end;

procedure RestoreMDIClientAppearance;
begin
  if (mdiclientHwnd <> 0) and (oldMDIClientProc <> 0) then
  begin
    if Windows.IsWindow(mdiclientHwnd) then
      Windows.SetWindowLongPtrW(mdiclientHwnd, GWL_WNDPROC, oldMDIClientProc);
    oldMDIClientProc := 0;
    mdiclientHwnd := 0;
  end;
end;

procedure LoadHtmlHelp;
begin
  if hhctrlHandle = 0 then
  begin
    hhctrlHandle := LoadLibrary('hhctrl.ocx');
    if hhctrlHandle <> 0 then
      HtmlHelpAProc := THtmlHelpAFunc(GetProcAddress(hhctrlHandle, 'HtmlHelpA'));
  end;
end;
{$ENDIF}

procedure HTML_HELP_CONTENTS;
var
  chmPath, htmlPath: string;
  {$IFDEF WINDOWS}
  chmAnsi: AnsiString;
  {$ENDIF}
begin
  chmPath := ExtractFilePath(Application.ExeName) + 'Game_Maker.chm';
  {$IFDEF WINDOWS}
  if FileExists(chmPath) then
  begin
    LoadHtmlHelp;
    if Assigned(HtmlHelpAProc) then
    begin
      chmAnsi := AnsiString(chmPath);
      HtmlHelpAProc(0, PAnsiChar(chmAnsi), HH_DISPLAY_TOPIC, 0);
      Exit;
    end;
    File_ShellExecute('open', chmPath, '', False);
    Exit;
  end;
  {$ENDIF}
  htmlPath := ExtractFilePath(Application.ExeName) + 'help' + DirectorySeparator + 'index.html';
  if FileExists(htmlPath) then
    File_ShellExecute('open', htmlPath, '', False)
  else if FileExists(chmPath) then
    File_ShellExecute('open', chmPath, '', False);
end;

procedure HTML_HELP_CLOSE;
begin
  {$IFDEF WINDOWS}
  if Assigned(HtmlHelpAProc) then
    HtmlHelpAProc(0, nil, HH_CLOSE_ALL, 0);
  {$ENDIF}
end;

procedure RegisterExtensionKey(reg: TRegistry; const ext, baseKey, fileType: string);
begin
  if not reg.KeyExists(baseKey + ext) then
  begin
    if reg.OpenKey(baseKey + ext, True) then
    begin
      reg.WriteString('', fileType);
      reg.CloseKey;
    end;
    if reg.OpenKey(baseKey + '\' + fileType, True) then
    begin
      reg.WriteString('', 'Game Maker File');
      reg.CloseKey;
    end;
    if reg.OpenKey(baseKey + '\' + fileType + '\Shell\open\command', True) then
    begin
      reg.WriteString('', '"' + Application.ExeName + '" "%1"');
      reg.CloseKey;
    end;
  end;
end;

procedure AssociateFile;
var
  reg: TRegistry;
begin
  {$IFDEF WINDOWS}
  try
    reg := TRegistry.Create;
    try
      reg.RootKey := HKEY_CLASSES_ROOT;
      RegisterExtensionKey(reg, '\.gm6', '', 'gm6file');
      RegisterExtensionKey(reg, '\.gmk', '', 'gmkfile');
      RegisterExtensionKey(reg, '\.gm81', '', 'gm81file');
      reg.RootKey := HKEY_CURRENT_USER;
      RegisterExtensionKey(reg, '\.gm6', '\Software\Classes', 'gm6file');
      RegisterExtensionKey(reg, '\.gmk', '\Software\Classes', 'gmkfile');
      RegisterExtensionKey(reg, '\.gm81', '\Software\Classes', 'gm81file');
    finally
      reg.Free;
    end;
  except
  end;
  {$ENDIF}
end;

procedure TutorialShowPage(page: Integer);
var
  pageStr, nextStr: string;
begin
  if MainForm = nil then
    Exit;
  pageStr := tutorialdir + 'page' + IntToStr(page div 10) + IntToStr(page mod 10) + '.html';
  MainForm.TutorialBrowser.Navigate(pageStr);
  MainForm.PreviousBtn.Visible := (page > 1);
  nextStr := tutorialdir + 'page' + IntToStr((page + 1) div 10) + IntToStr((page + 1) mod 10) + '.html';
  MainForm.NextBtn.Visible := FileExists(nextStr);
  tutorialpage := page;
end;

procedure CreateTutorialMenuItems;
var
  i: Integer;
  tutDir: string;
  sr: TSearchRec;
  mi: TMenuItem;
begin
  if MainForm = nil then
    Exit;
  for i := MainForm.TutorialMenu.Count - 1 downto 0 do
    MainForm.TutorialMenu.Items[i].Free;
  MainForm.TutorialsList.Items.Clear;

  tutDir := ExtractFilePath(Application.ExeName) + 'Tutorials';
  if DirectoryExists(tutDir) then
  begin
    if FindFirst(tutDir + DirectorySeparator + '*', faDirectory, sr) = 0 then
    begin
      try
        repeat
          if ((sr.Attr and faDirectory) <> 0) and
             (sr.Name <> '.') and (sr.Name <> '..') and
             DirectoryExists(tutDir + DirectorySeparator + sr.Name) then
          begin
            mi := TMenuItem.Create(MainForm);
            mi.Caption := '&' + sr.Name;
            mi.OnClick := MainForm.TutorialMenuClick;
            MainForm.TutorialMenu.Add(mi);
            MainForm.TutorialsList.Items.Add(sr.Name);
          end;
        until FindNext(sr) <> 0;
      finally
        SysUtils.FindClose(sr);
      end;
    end;
  end;

  MainForm.TutorialMenu.Visible := MainForm.TutorialsList.Items.Count >= 1;
  MainForm.TutorialsLabel.Visible := MainForm.TutorialsList.Items.Count > 1;
  MainForm.TutorialsList.Visible := MainForm.TutorialsList.Items.Count > 1;
end;

function TutorialExists(const name: string): Boolean;
begin
  Result := FileExists(ExtractFilePath(Application.ExeName) +
    'Tutorials' + DirectorySeparator + name + DirectorySeparator + 'page01.html');
end;

procedure TutorialHide;
begin
  if MainForm <> nil then
    MainForm.TutorialPanel.Visible := False;
end;

procedure TutorialShow(const name: string);
var
  i: Integer;
begin
  if MainForm = nil then
    Exit;
  if TutorialExists(name) then
  begin
    tutorialdir := ExtractFilePath(Application.ExeName) +
      'Tutorials' + DirectorySeparator + name + DirectorySeparator;
    MainForm.TutorialPanel.Visible := True;
    MainForm.TutorialPanelResize(MainForm.TutorialPanel);
    MainForm.ShowCheck.Checked := pref_tutorial;
    for i := 0 to MainForm.TutorialsList.Items.Count - 1 do
    begin
      if MainForm.TutorialsList.Items[i] = name then
        MainForm.TutorialsList.ItemIndex := i;
    end;
    TutorialShowPage(1);
  end
  else
    TutorialHide;
end;

{ TMainForm }

function TMainForm.CheckChanged: Boolean;
var
  res: Integer;
begin
  Result := True;
  if Resource_Changed then
  begin
    if checkingchanged <> 0 then
    begin
      Result := False;
      Exit;
    end;
    checkingchanged := 1;
    try
      res := MessageDlg('Game has been changed. Save Changes?',
        mtConfirmation, [mbYes, mbNo, mbCancel], 0);
      if res = mrYes then
        Save1Click(Self)
      else if res = mrCancel then
        Result := False;
    finally
      Dec(checkingchanged);
    end;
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
  AllowDropFiles := True;
  OnDropFiles := FormDropFiles;
  SetBounds(pref_formleft, pref_formtop, pref_formwidth, pref_formheight);
  if pref_formmaximized then
    WindowState := wsMaximized;
  if pref_advanced and pref_removetemp then
    File_RemoveTempDirs;
  CreateTutorialMenuItems;
end;

procedure TMainForm.FormDestroy(Sender: TObject);
begin
  {$IFDEF WINDOWS}
  RestoreMDIClientAppearance;
  {$ENDIF}
  pref_formmaximized := (WindowState = wsMaximized);
  WindowState := wsNormal;
  Application.ProcessMessages;
  pref_formleft := Left;
  pref_formwidth := Width;
  pref_formtop := Top;
  pref_formheight := Height;
end;

procedure TMainForm.FormShow(Sender: TObject);
var
  i: Integer;
  pro: Boolean;
begin
  {$IFDEF WINDOWS}
  SetupMDIClientAppearance(ClientHandle);
  {$ENDIF}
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
  Scripts1.Visible := pref_advanced;
  ExtensionsMenu.Visible := pref_advanced;
  LogoPanel.Visible := not pref_nowebsite;

  pro := Pro_Check;
  RegistrationBtn.Visible := not pro;
  Upgrade1.Visible := not pro;
  LCfile.Visible := False;
  N18.Visible := Upgrade1.Visible or LCfile.Visible;

  CheckTimer.Enabled := True;

  if firstshow then
  begin
    Extension_InitDirectories;
    Extension_Read;
    CreateExtensionMenuItems;
    Library_Init_Standard;

    pro := Pro_Check;
    RegistrationBtn.Visible := not pro;
    Upgrade1.Visible := not pro;
    N18.Visible := Upgrade1.Visible or LCfile.Visible;

    News_Show(False);
    Resource_Init;

    gamefilename := '';
    if ParamCount > 0 then
    begin
      gamefilename := ParamStr(1);
      for i := 2 to ParamCount do
        gamefilename := gamefilename + ' ' + ParamStr(i);
      if Resource_Load(gamefilename) then
        Preferences_AddRecentFile(gamefilename);
    end
    else if pref_loadlast and FileExists(pref_recentfiles[0]) then
    begin
      gamefilename := pref_recentfiles[0];
      if Resource_Load(gamefilename) then
        Preferences_AddRecentFile(gamefilename);
    end;

    if pref_tutorial then
      TutorialShow('1 - Your First Game')
    else
      TutorialHide;

    firstshow := False;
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
  notpro: Boolean;
begin
  notpro := not Pro_Check;
  RegistrationBtn.Visible := notpro;
  Upgrade1.Visible := notpro;
  N18.Visible := Upgrade1.Visible or LCfile.Visible;

  if gamefilename <> '' then
    s := ExtractFileName(gamefilename)
  else
    s := '<new game>';
  if Resource_Changed then
    s := s + '*';
  s := s + ' - GameMaker 8.1 ';
  if Pro_Check then
    s := s + 'Standard'
  else
    s := s + 'Lite';
  if not pref_advanced then
    s := s + ' (Simple Mode)';
  Caption := s;
  Application.Title := s;
end;

procedure TMainForm.FormDropFiles(Sender: TObject; const FileNames: array of string);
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

    if CompareText(ext, '.gmbck') = 0 then
    begin
      node := ResourceTree_Add(BackgroundRoot, 3, 6);
      Background_Data(Background_Number - 1).LoadFromFile(FileNames[i]);
      Background_SetName(Background_Number - 1, Background_Name(Background_Number - 1) + '_' + base);
      Background_Icon_Changed(Background_Number - 1);
      ResourceTree_Properties(node);
    end;

    if CompareText(ext, '.gmspr') = 0 then
    begin
      node := ResourceTree_Add(SpriteRoot, 3, 2);
      Sprite_Data(Sprite_Number - 1).LoadFromFile(FileNames[i]);
      Sprite_SetName(Sprite_Number - 1, Sprite_Name(Sprite_Number - 1) + '_' + base);
      Sprite_Icon_Changed(Sprite_Number - 1);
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
        Sprite_Icon_Changed(Sprite_Number - 1);
        ResourceTree_Properties(node);
      end
      else if imgchoice = 2 then
      begin
        node := ResourceTree_Add(BackgroundRoot, 3, 6);
        Background_Data(Background_Number - 1).LoadFromFile(FileNames[i]);
        Background_SetName(Background_Number - 1, Background_Name(Background_Number - 1) + '_' + base);
        Background_Icon_Changed(Background_Number - 1);
        ResourceTree_Properties(node);
      end;
    end;

    if CompareText(ext, '.gml') = 0 then
      Script_Import(FileNames[i]);

    if (CompareText(ext, '.gm6') = 0) or
       (CompareText(ext, '.gmk') = 0) or
       (CompareText(ext, '.gm81') = 0) then
    begin
      CloseAll1Click(CloseAll1);
      if CheckChanged then
      begin
        gamefilename := FileNames[i];
        Screen.Cursor := crHourGlass;
        try
          if Resource_Load(gamefilename) then
            Preferences_AddRecentFile(gamefilename);
        finally
          Screen.Cursor := crDefault;
        end;
      end;
    end;
  end;
end;

procedure TMainForm.CorrectMDIPosition(frm: TForm);
var
  l, t, w, h, maxw, maxh: Integer;
  {$IFDEF WINDOWS}
  wr, cr, ar: TRect;
  pt: TPoint;
  ncW, ncH, adjW, adjH: Integer;
  style: DWORD;
  {$ENDIF}
begin
  if (frm = nil) or (frm.WindowState = wsMaximized) then
    Exit;
  l := frm.Left;
  t := frm.Top;
  w := frm.Width;
  h := frm.Height;
  {$IFDEF WINDOWS}
  ncW := 0;
  ncH := 0;
  { Work around Lazarus Win32 TWin32WSCustomForm.CreateHandle assigning the
    outer GetWindowRect back to lForm.BoundsRect on fsMDIChild forms, which
    inflates ClientWidth/ClientHeight by the AdjustFormClientToWindowSize delta
    and corrupts Left/Top to screen coordinates. }
  if (frm.FormStyle = fsMDIChild) and frm.HandleAllocated then
  begin
    Windows.GetWindowRect(frm.Handle, wr);
    Windows.GetClientRect(frm.Handle, cr);
    ncW := (wr.Right - wr.Left) - (cr.Right - cr.Left);
    ncH := (wr.Bottom - wr.Top) - (cr.Bottom - cr.Top);
    if Windows.GetProp(frm.Handle, 'GM_MDI_SIZE_FIXED') = 0 then
    begin
      pt.X := wr.Left;
      pt.Y := wr.Top;
      if Windows.GetParent(frm.Handle) <> 0 then
        Windows.ScreenToClient(Windows.GetParent(frm.Handle), pt);
      l := pt.X;
      t := pt.Y;
      case frm.BorderStyle of
        bsSizeable: style := WS_OVERLAPPEDWINDOW;
        bsSingle, bsDialog: style := WS_CAPTION or WS_BORDER or WS_SYSMENU;
        bsToolWindow: style := WS_CAPTION or WS_BORDER or WS_SYSMENU;
        bsSizeToolWin: style := WS_OVERLAPPEDWINDOW;
      else
        style := 0;
      end;
      FillChar(ar, SizeOf(ar), 0);
      if style <> 0 then
        Windows.AdjustWindowRectEx(ar, style, False, 0);
      adjW := ar.Right - ar.Left;
      adjH := ar.Bottom - ar.Top;
      if (adjW > 0) and (w > adjW) then
        w := w - adjW;
      if (adjH > 0) and (h > adjH) then
        h := h - adjH;
      if (frm.Constraints.MinWidth > 0) and (w < frm.Constraints.MinWidth) then
        w := frm.Constraints.MinWidth;
      if (frm.Constraints.MinHeight > 0) and (h < frm.Constraints.MinHeight) then
        h := frm.Constraints.MinHeight;
      Windows.SetProp(frm.Handle, 'GM_MDI_SIZE_FIXED', 1);
    end;
  end;
  maxw := ClientWidth - ResourceTree.Width - 8;
  maxh := ClientHeight - ResourceTree.Top - 8;
  if l + w + ncW > maxw then
    l := maxw - (w + ncW);
  if l < 0 then
    l := 0;
  if t + h + ncH > maxh then
    t := maxh - (h + ncH);
  if t < 0 then
    t := 0;
  {$ELSE}
  maxw := ClientWidth - ResourceTree.Width - 8;
  maxh := ClientHeight - ResourceTree.Top - 8;
  if l + w > maxw then
    l := maxw - w;
  if l < 0 then
    l := 0;
  if t + h > maxh then
    t := maxh - h;
  if t < 0 then
    t := 0;
  {$ENDIF}
  frm.SetBounds(l, t, w, h);
  {$IFDEF WINDOWS}
  if (frm.FormStyle = fsMDIChild) and frm.HandleAllocated then
  begin
    frm.InvalidateClientRectCache(True);
    frm.ReAlign;
    if Assigned(frm.OnResize) then
      frm.OnResize(frm);
    Application.QueueAsyncCall(AsyncFixMDIChild, PtrInt(frm));
  end;
  {$ENDIF}
end;

procedure TMainForm.AsyncFixMDIChild(Data: PtrInt);
var
  i: Integer;
  frm: TForm;
  found: Boolean;
  {$IFDEF WINDOWS}
  wr: TRect;
  wrW, wrH: Integer;
  {$ENDIF}
begin
  frm := TForm(Pointer(Data));
  found := False;
  for i := 0 to Screen.FormCount - 1 do
    if Screen.Forms[i] = frm then
    begin
      found := True;
      Break;
    end;
  if (not found) or (frm.FormStyle <> fsMDIChild) or
     (frm.WindowState <> wsNormal) or (not frm.HandleAllocated) then
    Exit;
  {$IFDEF WINDOWS}
  { Force a flicker-free +1px -> 0px Win32 resize cycle once the MDI child is
    shown and activated so Windows delivers a real WM_SIZE, clearing any stale
    LCL ClientRect cache left over from Lazarus's MDIChild CreateHandle. }
  Windows.GetWindowRect(frm.Handle, wr);
  wrW := wr.Right - wr.Left;
  wrH := wr.Bottom - wr.Top;
  if (wrW > 0) and (wrH > 0) then
  begin
    Windows.SetWindowPos(frm.Handle, 0, 0, 0, wrW + 1, wrH + 1,
      SWP_NOMOVE or SWP_NOZORDER or SWP_NOACTIVATE or SWP_NOREDRAW);
    Windows.SetWindowPos(frm.Handle, 0, 0, 0, wrW, wrH,
      SWP_NOMOVE or SWP_NOZORDER or SWP_NOACTIVATE);
  end;
  frm.InvalidateClientRectCache(True);
  frm.ReAlign;
  if Assigned(frm.OnResize) then
    frm.OnResize(frm);
  {$ENDIF}
end;

procedure TMainForm.File1Click(Sender: TObject);
begin
  PublishyourGame1.Visible := pref_advanced;
  ImportResources1.Visible := pref_advanced;
  ExportResources1.Visible := pref_advanced;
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

procedure TMainForm.OpenGMFolder1Click(Sender: TObject);
begin
  File_ShellExecute('explorer.exe', '/select, "' + Application.ExeName + '"', '', False);
end;

procedure TMainForm.Open1Click(Sender: TObject);
var
  ext: string;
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
          ext := ExtractFileExt(gamefilename);
          if (CompareText(ext, '.gm6') = 0) or
             (CompareText(ext, '.gmk') = 0) or
             (CompareText(ext, '.gm81') = 0) then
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
  if (gamefilename <> '') and (CompareText(ExtractFileExt(gamefilename), '.gm81') = 0) then
  begin
    Screen.Cursor := crHourGlass;
    try
      Resource_Save(gamefilename);
    finally
      Screen.Cursor := crDefault;
    end;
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
  FileSaveDialog.DefaultExt := 'gm81';
  FileSaveDialog.FileName := ChangeFileExt(ExtractFileName(gamefilename), '.gm81');
  if FileSaveDialog.Execute then
  begin
    pref_gamedir := ExtractFilePath(FileSaveDialog.FileName);
    gamefilename := FileSaveDialog.FileName;
    Screen.Cursor := crHourGlass;
    try
      Resource_Save(gamefilename);
    finally
      Screen.Cursor := crDefault;
    end;
    Preferences_AddRecentFile(gamefilename);
  end;
end;

procedure TMainForm.Createstandalone1Click(Sender: TObject);
var
  i: Integer;
  hasroom: Boolean;
begin
  hasroom := False;
  for i := 0 to Room_Number - 1 do
    if Room_Exists(i) then
      hasroom := True;
  if hasroom then
    CompileForm.SaveOutput(0, gamefilename)
  else
    ShowMessage('A game must have at least one room to run.');
end;

procedure TMainForm.PublishyourGame1Click(Sender: TObject);
begin
  File_ShellExecute('open', 'http://gm.yoyogames.com/publish.php', '', False);
end;

procedure TMainForm.ransparentBackgroundSettings1Click(Sender: TObject);
begin
  ShowTranspForm;
end;

procedure TMainForm.ImportResources1Click(Sender: TObject);
begin
  if Pro_Check then
  begin
    if ImportDialog.Execute then
    begin
      CloseAll1Click(CloseAll1);
      try
        Resources_Import(ImportDialog.FileName);
      except
        ShowMessage('Unexpected error occured while importing resources.');
      end;
    end;
  end
  else
    ShowMessage('Importing and exporting of resources is not available in the Lite Edition.');
end;

procedure TMainForm.ExportResources1Click(Sender: TObject);
begin
  if Pro_Check then
  begin
    if ExportDialog.Execute then
    begin
      try
        Resources_Export(ExportDialog.FileName);
      except
        ShowMessage('Unexpected error occured while exporting resources.');
      end;
    end;
  end
  else
    ShowMessage('Importing and exporting of resources is not available in the Lite Edition.');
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

  CloseAll1Click(CloseAll1);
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

procedure TMainForm.All1Click(Sender: TObject);
begin
  if PC1.Enabled then PC1.Checked := True;
  if MacOSX1.Enabled then MacOSX1.Checked := True;
  if iPhone1.Enabled then iPhone1.Checked := True;
  if iPhoneiPad1.Enabled then iPhoneiPad1.Checked := True;
  if iPad1.Enabled then iPad1.Checked := True;
  if Android1.Enabled then Android1.Checked := True;
  if PSP1.Enabled then PSP1.Checked := True;
  if HTML51.Enabled then HTML51.Checked := True;
end;

procedure TMainForm.None1Click(Sender: TObject);
begin
  PC1.Checked := True;
  if MacOSX1.Enabled then MacOSX1.Checked := False;
  if iPhone1.Enabled then iPhone1.Checked := False;
  if iPad1.Enabled then iPad1.Checked := False;
  if Android1.Enabled then Android1.Checked := False;
  if PSP1.Enabled then PSP1.Checked := False;
  if HTML51.Enabled then HTML51.Checked := False;
  if iPhoneiPad1.Enabled then iPhoneiPad1.Checked := False;
end;

procedure TMainForm.PC1Click(Sender: TObject);
begin
  ShowMessage('The PC version must always be exported.');
  PC1.Checked := True;
end;

procedure TMainForm.MacOSX1Click(Sender: TObject);
begin
  MacOSX1.Checked := not MacOSX1.Checked;
end;

procedure TMainForm.iPhone1Click(Sender: TObject);
begin
  iPhone1.Checked := not iPhone1.Checked;
end;

procedure TMainForm.iPad1Click(Sender: TObject);
begin
  iPad1.Checked := not iPad1.Checked;
end;

procedure TMainForm.iPhoneiPad1Click(Sender: TObject);
begin
  iPhoneiPad1.Checked := not iPhoneiPad1.Checked;
end;

procedure TMainForm.Android1Click(Sender: TObject);
begin
  Android1.Checked := not Android1.Checked;
end;

procedure TMainForm.PSP1Click(Sender: TObject);
begin
  PSP1.Checked := not PSP1.Checked;
end;

procedure TMainForm.HTML51Click(Sender: TObject);
begin
  HTML51.Checked := not HTML51.Checked;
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
  if (idx >= 0) and (idx <= 7) and FileExists(pref_recentfiles[idx]) then
  begin
    CloseAll1Click(CloseAll1);
    if CheckChanged then
    begin
      gamefilename := pref_recentfiles[idx];
      Screen.Cursor := crHourGlass;
      try
        Resource_Load(gamefilename);
        Preferences_AddRecentFile(gamefilename);
      finally
        Screen.Cursor := crDefault;
      end;
    end;
  end
  else
  begin
    ShowMessage('Cannot find the file.');
    Preferences_DeleteRecentFile(idx);
  end;
end;

procedure TMainForm.ReleaseNotes1Click(Sender: TObject);
begin
  File_ShellExecute('open', 'http://store.yoyogames.com/downloads/gm4win/release-notes.html', '', False);
end;

procedure TMainForm.ClearList1Click(Sender: TObject);
var
  i: Integer;
begin
  for i := 7 downto 0 do
    Preferences_DeleteRecentFile(i);
end;

procedure TMainForm.Exit1Click(Sender: TObject);
begin
  Close;
end;

procedure TMainForm.Edit1Click(Sender: TObject);
begin
  ShowObjectInformation1.Visible := pref_advanced;
  MenuSep3.Visible := pref_advanced;
  AddGroup2.Visible := pref_advanced;
  MenuSep4.Visible := pref_advanced;
  FindResource1.Visible := pref_advanced;
  MenuSep6.Visible := pref_advanced;
  ExpandResourceTree1.Visible := pref_advanced;
  CollapseResourceTree1.Visible := pref_advanced;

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
  if ResourceTree.Selected <> nil then
    Export1.Visible := (ResourceTree_Kind(ResourceTree.Selected) = 7)
  else
    Export1.Visible := False;
  N16.Visible := Export1.Visible;
  AddGroup1.Visible := pref_advanced;
  MenuSep5.Visible := pref_advanced;
  Sort1.Visible := pref_advanced;
  MenuSep8.Visible := pref_advanced;
end;

procedure TMainForm.FindResource1Click(Sender: TObject);
var
  nm: string;
  ind: Integer;
begin
  if not pref_advanced then
    Exit;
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
  N19.Visible := pref_advanced;
  DefineConstants1.Visible := pref_advanced;
  DefineTriggers1.Visible := pref_advanced;
  IncludedFiles1.Visible := pref_advanced;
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
  if pref_advanced then
    ResourceTree_Properties(ResourceTree_Add(PathRoot, 3, 8));
end;

procedure TMainForm.AddScript1Click(Sender: TObject);
begin
  if pref_advanced then
    ResourceTree_Properties(ResourceTree_Add(ScriptRoot, 3, 7));
end;

procedure TMainForm.AddFont1Click(Sender: TObject);
begin
  if pref_advanced then
    ResourceTree_Properties(ResourceTree_Add(FontRoot, 3, 9));
end;

procedure TMainForm.AddTimeLine1Click(Sender: TObject);
begin
  if pref_advanced then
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
  if pref_advanced then
    Extension_EditProperties;
end;

procedure TMainForm.DefineConstants1Click(Sender: TObject);
begin
  if pref_advanced then
    Constant_EditProperties;
end;

procedure TMainForm.DefineTriggers1Click(Sender: TObject);
begin
  if pref_advanced then
    Trigger_EditProperties(0);
end;

procedure TMainForm.IncludedFiles1Click(Sender: TObject);
begin
  if pref_advanced then
    DataFile_ShowMainForm;
end;

procedure TMainForm.Scripts1Click(Sender: TObject);
var
  i: Integer;
begin
  ExportScripts1.Caption := '&Export All Scripts...';
  if (ResourceTree.Selected <> nil) and (ResourceTree_Kind(ResourceTree.Selected) = 7) then
  begin
    case ResourceTree_Type(ResourceTree.Selected) of
      2: ExportScripts1.Caption := '&Export Group of Scripts...';
      3: ExportScripts1.Caption := '&Export Selected Script...';
    end;
  end;
  ExportScripts1.Enabled := False;
  for i := 0 to Script_Number - 1 do
    if Script_Exists(i) then
      ExportScripts1.Enabled := True;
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
  hasroom: Boolean;
  i: Integer;
begin
  if (MainForm = nil) or (not MainForm.Enabled) then
    Exit;
  hasroom := False;
  for i := 0 to Room_Number - 1 do
    if Room_Exists(i) then
      hasroom := True;
  if hasroom then
    CompileForm.Run(0, gamefilename, debug)
  else
    ShowMessage('A game must have at least one room to run.');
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
  Cascade;
end;

procedure TMainForm.ArrangeIcons1Click(Sender: TObject);
begin
  ArrangeIcons;
end;

procedure TMainForm.CloseAll1Click(Sender: TObject);
var
  i: Integer;
begin
  closingall := True;
  try
    for i := MDIChildCount - 1 downto 0 do
      MDIChildren[i].Close;
    if HelpForm <> nil then
      HelpForm.Hide;
  finally
    closingall := False;
  end;
end;

procedure TMainForm.Contents1Click(Sender: TObject);
begin
  HTML_HELP_CONTENTS;
end;

procedure TMainForm.TutorialMenuClick(Sender: TObject);
var
  s: string;
begin
  s := TMenuItem(Sender).Caption;
  if (Length(s) > 0) and (s[1] = '&') then
    Delete(s, 1, 1);
  TutorialShow(s);
end;

procedure TMainForm.TutorialPanelResize(Sender: TObject);
begin
  TutorialPanel.Width := 260;
  ShowCheck.Top := TutorialPanel.Height - ShowCheck.Height - 4;
  TutorialsList.Top := ShowCheck.Top - TutorialsList.Height - 4;
  TutorialsLabel.Top := ShowCheck.Top - TutorialsLabel.Height - 8;
  PreviousBtn.Top := TutorialsList.Top - PreviousBtn.Height - 4;
  NextBtn.Top := PreviousBtn.Top;
  CancelBtn.Top := PreviousBtn.Top;
  TutorialBrowser.Left := 4;
  TutorialBrowser.Top := 4;
  TutorialBrowser.Width := TutorialPanel.Width - 8;
  TutorialBrowser.Height := PreviousBtn.Top - TutorialBrowser.Top - 8;
end;

procedure TMainForm.PreviousBtnClick(Sender: TObject);
begin
  TutorialShowPage(tutorialpage - 1);
end;

procedure TMainForm.NextBtnClick(Sender: TObject);
begin
  TutorialShowPage(tutorialpage + 1);
end;

procedure TMainForm.CancelBtnClick(Sender: TObject);
begin
  TutorialPanel.Visible := False;
end;

procedure TMainForm.ShowCheckClick(Sender: TObject);
begin
  pref_tutorial := ShowCheck.Checked;
end;

procedure TMainForm.TutorialsListClick(Sender: TObject);
begin
  if TutorialsList.ItemIndex >= 0 then
    TutorialShow(TutorialsList.Items[TutorialsList.ItemIndex]);
end;

procedure TMainForm.ExtensionsMenuClick(Sender: TObject);
var
  fn: string;
begin
  fn := ExtractFilePath(Application.ExeName) + 'extensions' + DirectorySeparator +
        Extension_HelpFile(TMenuItem(Sender).Tag);
  if not FileExists(fn) then
    fn := Extension_Directory + Extension_HelpFile(TMenuItem(Sender).Tag);
  File_ShellExecute('open', fn, '', False);
end;

procedure TMainForm.Upgrade1Click(Sender: TObject);
begin
  if not Pro_Check then
  begin
    if MakerLiteNag <> nil then
      MakerLiteNag.Show;
  end;
end;

procedure TMainForm.Activation1Click(Sender: TObject);
var
  notpro: Boolean;
begin
  if not Pro_Check then
  begin
    Pro_Upgrade;
    notpro := not Pro_Check;
    RegistrationBtn.Visible := notpro;
    Upgrade1.Visible := notpro;
    N18.Visible := Upgrade1.Visible or LCfile.Visible;
  end;
end;

procedure TMainForm.News1Click(Sender: TObject);
begin
  News_Show(True);
end;

procedure TMainForm.MoreTutorials1Click(Sender: TObject);
begin
  File_ShellExecute('open', 'http://gm.yoyogames.com/tutorials.php', '', False);
end;

procedure TMainForm.Website1Click(Sender: TObject);
begin
  File_ShellExecute('open', 'http://gm.yoyogames.com/website.php', '', False);
end;

procedure TMainForm.Forum1Click(Sender: TObject);
begin
  File_ShellExecute('open', 'http://gm.yoyogames.com/forum.php', '', False);
end;

procedure TMainForm.Wiki1Click(Sender: TObject);
begin
  File_ShellExecute('open', 'http://gm.yoyogames.com/wiki.php', '', False);
end;

procedure TMainForm.ReportaBug1Click(Sender: TObject);
begin
  File_ShellExecute('open',
    'http://bugs.yoyogames.com/set_project.php?project_id=14&view_all_bug_page.php',
    '', False);
end;

procedure TMainForm.LCfileClick(Sender: TObject);
var
  dlg: TOpenDialog;
  fn: string;
  reg: TRegistry;
begin
  fn := '';
  dlg := TOpenDialog.Create(nil);
  try
    dlg.InitialDir := GetCurrentDir;
    dlg.Options := [ofFileMustExist];
    dlg.Filter := 'Please select the license verification file|*.yoyo';
    dlg.FilterIndex := 2;
    if dlg.Execute then
      fn := dlg.FileName;
  finally
    dlg.Free;
  end;
  if fn <> '' then
  begin
    reg := TRegistry.Create;
    try
      reg.RootKey := HKEY_CURRENT_USER;
      if reg.OpenKey('\Software\Game Maker', True) then
      begin
        reg.WriteString('lfile', fn);
        reg.CloseKey;
      end;
    finally
      reg.Free;
    end;
    ShowMessage('For these settings to take effect, you must restart GameMaker');
  end;
end;

procedure TMainForm.AboutGameMaker1Click(Sender: TObject);
begin
  AboutDialog.ShowModal;
end;

procedure TMainForm.t1Timer(Sender: TObject);
begin
  t1.Interval := Random(600000) + 231614;
end;

procedure TMainForm.A4(Sender: TObject);
begin
  t2.Interval := Random(600000) + 141614;
end;

procedure TMainForm.aa4Timer(Sender: TObject);
begin
  aa4.Interval := Random(600000) + 89614;
end;

procedure TMainForm.ResourceTreeExpanded(Sender: TObject; Node: TTreeNode);
begin
  ResourceTree.Selected := Node;
end;

procedure TMainForm.ResourceTreeCollapsed(Sender: TObject; Node: TTreeNode);
begin
  ResourceTree.Selected := Node;
end;

procedure TMainForm.ResourceTreeKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  resourcetree_modkey := (ssCtrl in Shift) or (ssAlt in Shift);
end;

procedure TMainForm.ResourceTreeKeyUp(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  resourcetree_modkey := (ssCtrl in Shift) or (ssAlt in Shift);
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
  if ResourceTree.Selected = nil then
    Exit;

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
  N16.Visible := Export1.Visible;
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
  if pref_advanced and (ResourceTree.Selected <> nil) then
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
{$IFDEF WINDOWS}
var
  KeyState: TKeyboardState;
{$ENDIF}
begin
  {$IFDEF WINDOWS}
  if GetKeyboardState(KeyState) then
  begin
    if ((KeyState[Ord('R')] and $80) <> 0) and
       (((KeyState[VK_LCONTROL] and $80) <> 0) or ((KeyState[VK_RCONTROL] and $80) <> 0)) then
    begin
      FindResource1Click(Sender);
      Exit;
    end;
  end;
  {$ENDIF}
  if (ResourceTree.Selected <> nil) and (ResourceTree.Selected.Level > 0) then
  begin
    FAllowTreeRename := True;
    try
      ResourceTree.Selected.EditText;
    finally
      FAllowTreeRename := False;
    end;
  end;
end;

procedure TMainForm.Properties1Click(Sender: TObject);
begin
  if ResourceTree.Selected <> nil then
    ResourceTree_Properties(ResourceTree.Selected);
end;

procedure TMainForm.ResourceTreeEditing(Sender: TObject; Node: TTreeNode;
  var AllowEdit: Boolean);
begin
  AllowEdit := FAllowTreeRename and (not resourcetree_modkey) and
    (Node <> nil) and (Node.Level > 0);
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
  begin
    ResourceTree.EndDrag(False);
    Exit;
  end;
  if Source = ResourceTree then
  begin
    node := ResourceTree.GetNodeAt(X, Y);
    if node <> nil then
      Accept := (node <> dragnode) and (ResourceTree_Kind(dragnode) = ResourceTree_Kind(node));
  end;
end;

procedure TMainForm.ResourceTreeDragDrop(Sender, Source: TObject; X, Y: Integer);
var
  node, nextSib: TTreeNode;
  r: TRect;
begin
  node := ResourceTree.GetNodeAt(X, Y);
  if (node <> nil) and (dragnode <> nil) and (dragnode <> node) then
  begin
    if node.HasAsParent(dragnode) then
      Exit;
    case ResourceTree_Type(node) of
      1:
        dragnode.MoveTo(node, naAddChildFirst);
      2:
        dragnode.MoveTo(node, naAddChild);
      3:
        begin
          r := node.DisplayRect(False);
          if Y >= (r.Top + r.Bottom) div 2 then
          begin
            nextSib := node.GetNextSibling;
            if nextSib <> nil then
              dragnode.MoveTo(nextSib, naInsert)
            else
              dragnode.MoveTo(node, naAdd);
          end
          else
            dragnode.MoveTo(node, naInsert);
        end;
    end;
    ResourceTree_Changed := True;
  end;
end;

procedure TMainForm.ResourceTreeCustomDrawItem(Sender: TCustomTreeView;
  Node: TTreeNode; State: TCustomDrawState; var DefaultDraw: Boolean);
var
  rtype, rkind, rindex, img: Integer;
  nm: string;
begin
  DefaultDraw := True;
  if Node = nil then
    Exit;

  rtype := ResourceTree_Type(Node);
  rkind := ResourceTree_Kind(Node);
  rindex := ResourceTree_Index(Node);
  img := ResourceTree_ImageIndex(Node);

  if rtype = 1 then
    ResourceTree.Canvas.Font.Style := [fsBold]
  else
    ResourceTree.Canvas.Font.Style := [];

  if img < 0 then
    img := 0;
  if img <> Node.ImageIndex then
    Node.ImageIndex := img;
  if img <> Node.SelectedIndex then
    Node.SelectedIndex := img;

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
    else
      nm := Node.Text;
    end;
    if nm <> Node.Text then
      Node.Text := nm;
  end;
end;

const
  crTreeHand = 100;

procedure TMainForm.ResourceTreeMouseMove(Sender: TObject; Shift: TShiftState;
  X, Y: Integer);
var
  nd: TTreeNode;
begin
  if Screen.Cursors[crTreeHand] = 0 then
    Screen.Cursors[crTreeHand] := Screen.Cursors[crHandPoint];
  nd := ResourceTree.GetNodeAt(X, Y);
  if nd <> nil then
    ResourceTree.Cursor := crTreeHand
  else
    ResourceTree.Cursor := crDefault;
  if nd <> FHotNode then
  begin
    FHotNode := nd;
    ResourceTree.Invalidate;
  end;
end;

procedure TMainForm.ResourceTreeMouseLeave(Sender: TObject);
begin
  ResourceTree.Cursor := crDefault;
  if FHotNode <> nil then
  begin
    FHotNode := nil;
    ResourceTree.Invalidate;
  end;
end;

procedure TMainForm.ResourceTreeAdvancedCustomDrawItem(Sender: TCustomTreeView;
  Node: TTreeNode; State: TCustomDrawState; Stage: TCustomDrawStage;
  var PaintImages, DefaultDraw: Boolean);
var
  rtype, iconX, iconY: Integer;
  tr, hotRect: TRect;
  Details: TThemedElementDetails;
begin
  DefaultDraw := True;
  if Node = nil then
    Exit;

  if Stage = cdPrePaint then
  begin
    ResourceTreeCustomDrawItem(Sender, Node, State, DefaultDraw);
    if Node.ImageIndex <= 0 then
      PaintImages := False;
    Exit;
  end;

  if (Stage = cdPostPaint) and (Node = FHotNode) and
     (not (cdsSelected in State)) and (not ResourceTree.IsEditing) then
  begin
    rtype := ResourceTree_Type(Node);
    if rtype = 1 then
      ResourceTree.Canvas.Font.Style := [fsBold]
    else
      ResourceTree.Canvas.Font.Style := [];
    ResourceTree.Canvas.Font.Color := clWindowText;

    tr := Node.DisplayRect(True);
    iconX := Node.DisplayIconLeft;
    if (ResourceTree.Images <> nil) and (Node.ImageIndex >= 0) and (iconX < tr.Left) then
      hotRect := Types.Rect(iconX - 1, tr.Top, tr.Right + 2, tr.Bottom)
    else
      hotRect := Types.Rect(tr.Left - 1, tr.Top, tr.Right + 2, tr.Bottom);

    ResourceTree.Canvas.Brush.Style := bsSolid;
    ResourceTree.Canvas.Brush.Color := ResourceTree.Color;
    ResourceTree.Canvas.FillRect(hotRect);

    if ThemeServices.ThemesEnabled then
    begin
      Details := ThemeServices.GetElementDetails(ttItemHot);
      ThemeServices.DrawElement(ResourceTree.Canvas.Handle, Details, hotRect, nil);
    end
    else
    begin
      ResourceTree.Canvas.Brush.Color := $FFF3E5;
      ResourceTree.Canvas.Pen.Color := $FFE8CC;
      ResourceTree.Canvas.Rectangle(hotRect);
    end;

    if (ResourceTree.Images <> nil) and (Node.ImageIndex > 0) and
       (Node.ImageIndex < ResourceTree.Images.Count) then
    begin
      iconY := tr.Top + (tr.Bottom - tr.Top - ResourceTree.Images.Height) div 2;
      ResourceTree.Images.Draw(ResourceTree.Canvas, iconX + 1, iconY, Node.ImageIndex);
    end;

    if Node.Text <> '' then
    begin
      Inc(tr.Left, 2);
      ResourceTree.Canvas.Brush.Style := bsClear;
      LCLIntf.DrawText(ResourceTree.Canvas.Handle, PChar(Node.Text), Length(Node.Text),
        tr, DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);
    end;
  end;
end;

end.
