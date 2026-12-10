unit Maker_Preferences;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,
  ComCtrls, Spin, Registry
  {$IFDEF DARWIN}
  , MacOSAll, CarbonProc
  {$ENDIF}
  {$IFDEF WINDOWS}
  , Windows
  {$ENDIF};

type
  TPreferencesForm = class(TForm)
    CancelBtn: TButton;
    OKBtn: TButton;
    PageControl1: TPageControl;
    MaxBackupValue: TSpinEdit;
    UndoValue: TSpinEdit;
    IndentValue: TSpinEdit;
    TabSheet1: TTabSheet;
    TabSheet4: TTabSheet;
    GroupBox1: TGroupBox;
    GroupBox4: TGroupBox;
    ColorDialog1: TColorDialog;
    ShowRecentCheck: TCheckBox;
    HideWaitCheck: TCheckBox;
    BackupCheck: TCheckBox;
    WarningCheck: TCheckBox;
    FontDialog1: TFontDialog;
    TabSheet2: TTabSheet;
    EditorDialog: TOpenDialog;
    GroupUndoCheck: TCheckBox;
    AutomaticIndentCheck: TCheckBox;
    Label1: TLabel;
    Label2: TLabel;
    TabSheet3: TTabSheet;
    GroupBox2: TGroupBox;
    GroupBox3: TGroupBox;
    RadioEditor1: TRadioButton;
    RadioEditor2: TRadioButton;
    EditorEdit: TEdit;
    EditorButton: TButton;
    GroupBox6: TGroupBox;
    ColorShape: TShape;
    ColorList: TListBox;
    ChangeColorBtn: TButton;
    ColorCodeCheck: TCheckBox;
    FontButton: TButton;
    RadioCode1: TRadioButton;
    RadioCode2: TRadioButton;
    CodeEdit: TEdit;
    CodeButton: TButton;
    TabSheet5: TTabSheet;
    GroupBox5: TGroupBox;
    RemoveOutsideCheck: TCheckBox;
    GroupBox7: TGroupBox;
    GroupBox8: TGroupBox;
    ActionHintsCheck: TCheckBox;
    SpriteOriginCheck: TCheckBox;
    LoadLastCheck: TCheckBox;
    Label3: TLabel;
    RememberRoomSettingsCheck: TCheckBox;
    TabSheet6: TTabSheet;
    GroupBox9: TGroupBox;
    WaveEditorEdit: TEdit;
    WaveEditorBtn: TButton;
    Label5: TLabel;
    MidiEditorEdit: TEdit;
    MidiEditorBtn: TButton;
    Label6: TLabel;
    Mp3EditorEdit: TEdit;
    Mp3EditorBtn: TButton;
    Label7: TLabel;
    SmartTabsCheck: TCheckBox;
    ShowProgressCheck: TCheckBox;
    FunctionHelpCheck: TCheckBox;
    RemoveTempCheck: TCheckBox;
    NoWebsiteCheck: TCheckBox;
    procedure ColorListClick(Sender: TObject);
    procedure ChangeColorBtnClick(Sender: TObject);
    procedure FontButtonClick(Sender: TObject);
    procedure EditorButtonClick(Sender: TObject);
    procedure CodeButtonClick(Sender: TObject);
    procedure WaveEditorBtnClick(Sender: TObject);
    procedure MidiEditorBtnClick(Sender: TObject);
    procedure Mp3EditorBtnClick(Sender: TObject);
    procedure FormCanResize(Sender: TObject; var NewWidth, NewHeight: Integer;
      var Resize: Boolean);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  PreferencesForm: TPreferencesForm;
  pref_recentfiles: array[0..7] of string;
  pref_showrecent: Boolean;
  pref_loadlast: Boolean;
  pref_backup: Boolean;
  pref_maxbackup: Integer;
  pref_showprogress: Boolean;
  pref_removetemp: Boolean;
  pref_hidewait: Boolean;
  pref_warning: Boolean;
  pref_actionhints: Boolean;
  pref_removeoutside: Boolean;
  pref_rememberroomsettings: Boolean;
  pref_spriteorigin: Boolean;
  pref_sounddir: string;
  pref_spritedir: string;
  pref_backgrounddir: string;
  pref_gamedir: string;
  pref_scriptdir: string;
  pref_tiledir: string;
  pref_stripdir: string;
  pref_formleft: Integer;
  pref_formwidth: Integer;
  pref_formtop: Integer;
  pref_formheight: Integer;
  pref_formmaximized: Boolean;
  pref_colorcode: Boolean;
  pref_colors: array[0..15] of TColor;
  pref_groupundo: Boolean;
  pref_automaticindent: Boolean;
  pref_smarttabs: Boolean;
  pref_undovalue: Integer;
  pref_indentvalue: Integer;
  pref_codeeditorinternal: Boolean;
  pref_codeeditor: string;
  pref_functionhelp: Boolean;
  pref_fontname: string;
  pref_fontsize: Integer;
  pref_imageeditorinternal: Boolean;
  pref_imageeditor: string;
  pref_waveeditor: string;
  pref_midieditor: string;
  pref_mp3editor: string;
  pref_advanced: Boolean;
  pref_nowebsite: Boolean;
  mainkey: string;

function Reg_CheckKey(key: string): Boolean;
function Reg_Check(key: string): Boolean;
procedure Reg_WriteBoolean(key: string; val: Boolean);
procedure Reg_WriteInteger(key: string; val: Integer);
procedure Reg_WriteString(key, val: string);
function Reg_ReadBoolean(key: string; def: Boolean): Boolean;
function Reg_ReadInteger(key: string; def: Integer): Integer;
function Reg_ReadString(key, def: string): string;

procedure Preferences_Load;
procedure Preferences_Save;
procedure Preferences_AddRecentFile(fn: string);
procedure Preferences_DeleteRecentFile(ind: Integer);
procedure Preferences_ShowForm;

implementation

{$R *.lfm}

var
  reg: TRegistry = nil;

function Reg_CheckKey(key: string): Boolean;
begin
  if reg = nil then
    reg := TRegistry.Create;
  Result := reg.KeyExists(key);
end;

function Reg_Check(key: string): Boolean;
begin
  if reg = nil then
    reg := TRegistry.Create;
  reg.OpenKey(mainkey, True);
  Result := reg.ValueExists(key);
  reg.CloseKey;
end;

procedure Reg_WriteBoolean(key: string; val: Boolean);
begin
  if reg = nil then
    reg := TRegistry.Create;
  reg.OpenKey(mainkey, True);
  reg.WriteBool(key, val);
  reg.CloseKey;
end;

procedure Reg_WriteInteger(key: string; val: Integer);
begin
  if reg = nil then
    reg := TRegistry.Create;
  reg.OpenKey(mainkey, True);
  reg.WriteInteger(key, val);
  reg.CloseKey;
end;

procedure Reg_WriteString(key, val: string);
begin
  if reg = nil then
    reg := TRegistry.Create;
  reg.OpenKey(mainkey, True);
  reg.WriteString(key, val);
  reg.CloseKey;
end;

function Reg_ReadBoolean(key: string; def: Boolean): Boolean;
begin
  Result := def;
  if reg = nil then
    reg := TRegistry.Create;
  if reg.KeyExists(mainkey) then
  begin
    reg.OpenKey(mainkey, True);
    if reg.ValueExists(key) then
      Result := reg.ReadBool(key);
    reg.CloseKey;
  end;
end;

function Reg_ReadInteger(key: string; def: Integer): Integer;
begin
  Result := def;
  if reg = nil then
    reg := TRegistry.Create;
  if reg.KeyExists(mainkey) then
  begin
    reg.OpenKey(mainkey, True);
    if reg.ValueExists(key) then
      Result := reg.ReadInteger(key);
    reg.CloseKey;
  end;
end;

function Reg_ReadString(key, def: string): string;
begin
  Result := def;
  if reg = nil then
    reg := TRegistry.Create;
  if reg.KeyExists(mainkey) then
  begin
    reg.OpenKey(mainkey, True);
    if reg.ValueExists(key) then
      Result := reg.ReadString(key);
    reg.CloseKey;
  end;
end;

procedure Preferences_Load;

  function GetAssociatedApplication(ext: string): string;
  {$IFDEF DARWIN}
  var
    inExtension, outStr: CFStringRef;
    outAppRef: FSRef;
    url: CFURLRef;
    status: OSStatus;
  begin
    Result := '';
    CreateCFString(ext, inExtension);
    status := LSGetApplicationForInfo(kLSUnknownType, kLSUnknownCreator,
      inExtension, kLSRolesEditor, @outAppRef, nil);
    FreeCFString(inExtension);
    if status = noErr then
    begin
      url := CFURLCreateFromFSRef(kCFAllocatorDefault, outAppRef);
      if url <> nil then
      begin
        outStr := CFURLCopyFileSystemPath(url, kCFURLPOSIXPathStyle);
        Result := CFStringToStr(outStr);
        FreeCFString(outStr);
        CFRelease(url);
      end
      else
        Result := '';
    end
    else
      Result := '';
  end;
  {$ELSE}
  {$IFDEF WINDOWS}
  var
    r: TRegistry;
    progId, cmd: string;
    p: Integer;
  begin
    Result := '';
    try
      r := TRegistry.Create(KEY_READ);
      try
        r.RootKey := HKEY_CLASSES_ROOT;
        if r.OpenKeyReadOnly('.' + ext) then
        begin
          progId := r.ReadString('');
          r.CloseKey;
          if (progId <> '') and r.OpenKeyReadOnly(progId + '\shell\open\command') then
          begin
            cmd := Trim(r.ReadString(''));
            r.CloseKey;
            if cmd <> '' then
            begin
              if cmd[1] = '"' then
              begin
                Delete(cmd, 1, 1);
                p := Pos('"', cmd);
                if p > 0 then
                  cmd := Copy(cmd, 1, p - 1);
              end
              else
              begin
                p := Pos(' ', cmd);
                if p > 0 then
                  cmd := Copy(cmd, 1, p - 1);
              end;
              if FileExists(cmd) then
                Result := cmd;
            end;
          end;
        end;
      finally
        r.Free;
      end;
    except
      Result := '';
    end;
  end;
  {$ELSE}
  begin
    Result := '';
  end;
  {$ENDIF}
  {$ENDIF}

var
  i: Integer;
begin
  if Reg_CheckKey('\Software\Game Maker\Version 7\Preferences') then
    mainkey := '\Software\Game Maker\Version 7\Preferences'
  else
    mainkey := '\Software\Game Maker\Version 6\Preferences';

  for i := 0 to 7 do
    pref_recentfiles[i] := Reg_ReadString('Recent' + IntToStr(i), '');

  pref_showrecent := Reg_ReadBoolean('ShowRecent', True);
  pref_loadlast := Reg_ReadBoolean('LoadLast', False);
  pref_backup := Reg_ReadBoolean('Backup', True);
  pref_maxbackup := Reg_ReadInteger('MaxBackup', 1);
  pref_showprogress := Reg_ReadBoolean('ShowProgress', True);
  pref_removetemp := Reg_ReadBoolean('RemoveTemp', True);
  pref_hidewait := Reg_ReadBoolean('HideWait', True);
  pref_warning := Reg_ReadBoolean('Warning', False);
  pref_actionhints := Reg_ReadBoolean('ActionHints', True);
  pref_removeoutside := Reg_ReadBoolean('RemoveOutside', True);
  pref_rememberroomsettings := Reg_ReadBoolean('RememberRoomSettings', False);
  pref_spriteorigin := Reg_ReadBoolean('SpriteOrigin', True);

  pref_sounddir := Reg_ReadString('SoundDir', ExtractFilePath(Application.ExeName) + 'Sounds');
  pref_spritedir := Reg_ReadString('SpriteDir', ExtractFilePath(Application.ExeName) + 'Sprites');
  pref_backgrounddir := Reg_ReadString('BackgroundDir', ExtractFilePath(Application.ExeName) + 'Backgrounds');
  pref_gamedir := Reg_ReadString('GameDir', ExtractFilePath(Application.ExeName) + 'Examples');
  pref_scriptdir := Reg_ReadString('ScriptDir', ExtractFilePath(Application.ExeName) + 'Scripts');
  pref_tiledir := Reg_ReadString('TileDir', ExtractFilePath(Application.ExeName) + 'Tiles');
  pref_stripdir := Reg_ReadString('StripDir', ExtractFilePath(Application.ExeName) + 'Strips');

  pref_formleft := (Screen.Width - 780) div 2;
  pref_formwidth := 780;
  pref_formtop := (Screen.Height - 560) div 2;
  pref_formheight := 560;
  pref_formmaximized := Reg_ReadBoolean('FormMaximized', False);
  if not pref_formmaximized then
  begin
    pref_formleft := Reg_ReadInteger('FormLeft', pref_formleft);
    pref_formwidth := Reg_ReadInteger('FormWidth', pref_formwidth);
    pref_formtop := Reg_ReadInteger('FormTop', pref_formtop);
    pref_formheight := Reg_ReadInteger('FormHeight', pref_formheight);
    if (pref_formleft < 0) or (pref_formleft > Screen.Width) then
      pref_formleft := 0;
    if (pref_formtop < 0) or (pref_formtop > Screen.Height) then
      pref_formtop := 0;
    if pref_formleft > Screen.Width - 200 then
      pref_formleft := Screen.Width - 200;
    if pref_formtop > Screen.Height - 200 then
      pref_formtop := Screen.Height - 200;
  end;

  pref_colorcode := Reg_ReadBoolean('ColorCode', True);
  pref_colors[0] := Reg_ReadInteger('Color0', 0);
  pref_colors[1] := Reg_ReadInteger('Color1', 0);
  pref_colors[2] := Reg_ReadInteger('Color2', $8000);
  pref_colors[3] := Reg_ReadInteger('Color3', 8388736);
  pref_colors[4] := Reg_ReadInteger('Color4', 8388736);
  pref_colors[5] := Reg_ReadInteger('Color5', 8388736);
  pref_colors[6] := Reg_ReadInteger('Color6', 8388736);
  pref_colors[7] := Reg_ReadInteger('Color7', 8388736);
  pref_colors[8] := Reg_ReadInteger('Color8', 8388736);
  pref_colors[9] := Reg_ReadInteger('Color9', 16711680);
  pref_colors[10] := Reg_ReadInteger('Color10', 16711680);
  pref_colors[11] := Reg_ReadInteger('Color11', 12582912);
  pref_colors[12] := Reg_ReadInteger('Color12', 128);
  pref_colors[13] := Reg_ReadInteger('Color13', 8388736);
  pref_colors[14] := Reg_ReadInteger('Color14', 8388736);
  pref_colors[15] := Reg_ReadInteger('Color15', 8388736);

  pref_fontname := Reg_ReadString('FontName', {$IFDEF DARWIN}'Monaco'{$ELSE}'Courier New'{$ENDIF});
  pref_fontsize := Reg_ReadInteger('FontSize', {$IFDEF DARWIN}14{$ELSE}10{$ENDIF});
  pref_groupundo := Reg_ReadBoolean('GroupUndo', True);
  pref_automaticindent := Reg_ReadBoolean('AutomaticIndent', True);
  pref_smarttabs := Reg_ReadBoolean('SmartTabs', False);
  pref_undovalue := Reg_ReadInteger('UndoValue', 32);
  pref_indentvalue := Reg_ReadInteger('IndentValue', 4);
  pref_codeeditorinternal := Reg_ReadBoolean('CodeEditorInternal', True);
  pref_codeeditor := Reg_ReadString('CodeEditor', GetAssociatedApplication('txt'));
  pref_functionhelp := Reg_ReadBoolean('FunctionHelp', True);
  pref_imageeditorinternal := Reg_ReadBoolean('ImageEditorInternal', True);
  pref_imageeditor := Reg_ReadString('ImageEditor', GetAssociatedApplication('gif'));
  pref_waveeditor := Reg_ReadString('WaveEditor', GetAssociatedApplication('wav'));
  pref_midieditor := Reg_ReadString('MidiEditor', GetAssociatedApplication('mid'));
  pref_mp3editor := Reg_ReadString('Mp3Editor', GetAssociatedApplication('mp3'));

  if Reg_Check('Advanced') then
    pref_advanced := Reg_ReadBoolean('Advanced', True)
  else
    pref_advanced := MessageDlg(
      'Game Maker can run in simple mode or advanced mode. If you are an inexperienced user you better use simple mode.  The mode can be changed later in the File menu.' + #13#13 +
      'Do you want to enable Advanced mode?',
      mtConfirmation, [mbYes, mbNo], 0) = mrYes;
  pref_nowebsite := Reg_ReadBoolean('NoWebsite', False);
end;

procedure Preferences_Save;
var
  i: Integer;
begin
  mainkey := '\Software\Game Maker\Version 7\Preferences';
  for i := 0 to 7 do
    if pref_recentfiles[i] <> '' then
      Reg_WriteString('Recent' + IntToStr(i), pref_recentfiles[i]);

  Reg_WriteBoolean('ShowRecent', pref_showrecent);
  Reg_WriteBoolean('LoadLast', pref_loadlast);
  Reg_WriteBoolean('Backup', pref_backup);
  Reg_WriteInteger('MaxBackup', pref_maxbackup);
  Reg_WriteBoolean('ShowProgress', pref_showprogress);
  Reg_WriteBoolean('RemoveTemp', pref_removetemp);
  Reg_WriteBoolean('HideWait', pref_hidewait);
  Reg_WriteBoolean('Warning', pref_warning);
  Reg_WriteBoolean('ActionHints', pref_actionhints);
  Reg_WriteBoolean('RemoveOutside', pref_removeoutside);
  Reg_WriteBoolean('RememberRoomSettings', pref_rememberroomsettings);
  Reg_WriteBoolean('SpriteOrigin', pref_spriteorigin);
  Reg_WriteString('SoundDir', pref_sounddir);
  Reg_WriteString('SpriteDir', pref_spritedir);
  Reg_WriteString('BackgroundDir', pref_backgrounddir);
  Reg_WriteString('GameDir', pref_gamedir);
  Reg_WriteString('ScriptDir', pref_scriptdir);
  Reg_WriteString('TileDir', pref_tiledir);
  Reg_WriteString('StripDir', pref_stripdir);
  Reg_WriteInteger('FormLeft', pref_formleft);
  Reg_WriteInteger('FormWidth', pref_formwidth);
  Reg_WriteInteger('FormTop', pref_formtop);
  Reg_WriteInteger('FormHeight', pref_formheight);
  Reg_WriteBoolean('FormMaximized', pref_formmaximized);
  Reg_WriteBoolean('ColorCode', pref_colorcode);
  Reg_WriteInteger('Color0', pref_colors[0]);
  Reg_WriteInteger('Color1', pref_colors[1]);
  Reg_WriteInteger('Color2', pref_colors[2]);
  Reg_WriteInteger('Color3', pref_colors[3]);
  Reg_WriteInteger('Color4', pref_colors[4]);
  Reg_WriteInteger('Color5', pref_colors[5]);
  Reg_WriteInteger('Color6', pref_colors[6]);
  Reg_WriteInteger('Color7', pref_colors[7]);
  Reg_WriteInteger('Color8', pref_colors[8]);
  Reg_WriteInteger('Color9', pref_colors[9]);
  Reg_WriteInteger('Color10', pref_colors[10]);
  Reg_WriteInteger('Color11', pref_colors[11]);
  Reg_WriteInteger('Color12', pref_colors[12]);
  Reg_WriteInteger('Color13', pref_colors[13]);
  Reg_WriteInteger('Color14', pref_colors[14]);
  Reg_WriteInteger('Color15', pref_colors[15]);
  Reg_WriteString('FontName', pref_fontname);
  Reg_WriteInteger('FontSize', pref_fontsize);
  Reg_WriteBoolean('GroupUndo', pref_groupundo);
  Reg_WriteBoolean('AutomaticIndent', pref_automaticindent);
  Reg_WriteBoolean('SmartTabs', pref_smarttabs);
  Reg_WriteInteger('UndoValue', pref_undovalue);
  Reg_WriteInteger('IndentValue', pref_indentvalue);
  Reg_WriteBoolean('CodeEditorInternal', pref_codeeditorinternal);
  Reg_WriteString('CodeEditor', pref_codeeditor);
  Reg_WriteBoolean('FunctionHelp', pref_functionhelp);
  Reg_WriteBoolean('ImageEditorInternal', pref_imageeditorinternal);
  Reg_WriteString('ImageEditor', pref_imageeditor);
  if pref_waveeditor <> '' then
    Reg_WriteString('WaveEditor', pref_waveeditor);
  if pref_midieditor <> '' then
    Reg_WriteString('MidiEditor', pref_midieditor);
  if pref_mp3editor <> '' then
    Reg_WriteString('Mp3Editor', pref_mp3editor);
  Reg_WriteBoolean('Advanced', pref_advanced);
  Reg_WriteBoolean('NoWebsite', pref_nowebsite);
end;

procedure Preferences_AddRecentFile(fn: string);
var
  pos, i: Integer;
begin
  if fn = '' then
    Exit;
  pos := 7;
  for i := 0 to 7 do
    if pref_recentfiles[i] = fn then
      pos := i;
  for i := pos downto 1 do
    pref_recentfiles[i] := pref_recentfiles[i - 1];
  pref_recentfiles[0] := fn;
end;

procedure Preferences_DeleteRecentFile(ind: Integer);
var
  i: Integer;
begin
  if (ind < 0) or (ind > 7) then
    Exit;
  for i := ind to 6 do
    pref_recentfiles[i] := pref_recentfiles[i + 1];
  pref_recentfiles[7] := '';
end;

procedure Preferences_ShowForm;
var
  col: array[0..15] of TColor;
  i: Integer;
begin
  with PreferencesForm do
  begin
    {$IFNDEF DARWIN}
    EditorDialog.DefaultExt := '.exe';
    EditorDialog.Filter := 'Programs|*.exe|All Files|*.*';
    EditorDialog.InitialDir := '';
    {$ENDIF}
    ShowRecentCheck.Checked := pref_showrecent;
    LoadLastCheck.Checked := pref_loadlast;
    ShowProgressCheck.Checked := pref_showprogress;
    RemoveTempCheck.Checked := pref_removetemp;
    HideWaitCheck.Checked := pref_hidewait;
    BackupCheck.Checked := pref_backup;
    MaxBackupValue.Value := pref_maxbackup;
    for i := 0 to 15 do
      col[i] := pref_colors[i];
    SpriteOriginCheck.Checked := pref_spriteorigin;
    ActionHintsCheck.Checked := pref_actionhints;
    RemoveOutsideCheck.Checked := pref_removeoutside;
    RememberRoomSettingsCheck.Checked := pref_rememberroomsettings;
    ColorCodeCheck.Checked := pref_colorcode;
    GroupUndoCheck.Checked := pref_groupundo;
    AutomaticIndentCheck.Checked := pref_automaticindent;
    SmartTabsCheck.Checked := pref_smarttabs;
    UndoValue.Value := pref_undovalue;
    IndentValue.Value := pref_indentvalue;
    ColorList.ItemIndex := 0;
    ColorShape.Brush.Color := pref_colors[0];
    WarningCheck.Checked := pref_warning;
    NoWebsiteCheck.Checked := pref_nowebsite;
    FontDialog1.Font.Name := pref_fontname;
    FontDialog1.Font.Size := pref_fontsize;
    RadioCode1.Checked := pref_codeeditorinternal;
    RadioCode2.Checked := not pref_codeeditorinternal;
    CodeEdit.Text := pref_codeeditor;
    FunctionHelpCheck.Checked := pref_functionhelp;
    RadioEditor1.Checked := pref_imageeditorinternal;
    RadioEditor2.Checked := not pref_imageeditorinternal;
    EditorEdit.Text := pref_imageeditor;
    WaveEditorEdit.Text := pref_waveeditor;
    MidiEditorEdit.Text := pref_midieditor;
    Mp3EditorEdit.Text := pref_mp3editor;

    if ShowModal = mrOk then
    begin
      pref_showrecent := ShowRecentCheck.Checked;
      pref_loadlast := LoadLastCheck.Checked;
      pref_hidewait := HideWaitCheck.Checked;
      pref_backup := BackupCheck.Checked;
      pref_showprogress := ShowProgressCheck.Checked;
      pref_removetemp := RemoveTempCheck.Checked;
      pref_maxbackup := MaxBackupValue.Value;
      pref_spriteorigin := SpriteOriginCheck.Checked;
      pref_actionhints := ActionHintsCheck.Checked;
      pref_removeoutside := RemoveOutsideCheck.Checked;
      pref_rememberroomsettings := RememberRoomSettingsCheck.Checked;
      pref_colorcode := ColorCodeCheck.Checked;
      pref_groupundo := GroupUndoCheck.Checked;
      pref_automaticindent := AutomaticIndentCheck.Checked;
      pref_smarttabs := SmartTabsCheck.Checked;
      pref_undovalue := UndoValue.Value;
      pref_indentvalue := IndentValue.Value;
      pref_warning := WarningCheck.Checked;
      pref_nowebsite := NoWebsiteCheck.Checked;
      pref_fontname := FontDialog1.Font.Name;
      pref_fontsize := FontDialog1.Font.Size;
      pref_codeeditorinternal := RadioCode1.Checked;
      if pref_codeeditor <> CodeEdit.Text then
        pref_codeeditor := CodeEdit.Text;
      pref_functionhelp := FunctionHelpCheck.Checked;
      pref_imageeditorinternal := RadioEditor1.Checked;
      pref_imageeditor := EditorEdit.Text;
      pref_waveeditor := WaveEditorEdit.Text;
      pref_midieditor := MidiEditorEdit.Text;
      pref_mp3editor := Mp3EditorEdit.Text;
      Preferences_Save;
    end
    else
    begin
      for i := 0 to 15 do
        pref_colors[i] := col[i];
    end;
  end;
end;

procedure TPreferencesForm.CodeButtonClick(Sender: TObject);
begin
  if EditorDialog.Execute then
  begin
    RadioCode2.Checked := True;
    CodeEdit.Text := EditorDialog.FileName;
  end;
end;

procedure TPreferencesForm.ColorListClick(Sender: TObject);
begin
  if (ColorList.ItemIndex >= 0) and (ColorList.ItemIndex <= 15) then
    ColorShape.Brush.Color := pref_colors[ColorList.ItemIndex];
end;

procedure TPreferencesForm.ChangeColorBtnClick(Sender: TObject);
begin
  if (ColorList.ItemIndex < 0) or (ColorList.ItemIndex > 15) then
    Exit;
  ColorDialog1.Color := pref_colors[ColorList.ItemIndex];
  if ColorDialog1.Execute then
  begin
    pref_colors[ColorList.ItemIndex] := ColorDialog1.Color;
    ColorShape.Brush.Color := pref_colors[ColorList.ItemIndex];
  end;
end;

procedure TPreferencesForm.FontButtonClick(Sender: TObject);
begin
  FontDialog1.Execute;
end;

procedure TPreferencesForm.EditorButtonClick(Sender: TObject);
begin
  if EditorDialog.Execute then
  begin
    RadioEditor2.Checked := True;
    EditorEdit.Text := EditorDialog.FileName;
  end;
end;

procedure TPreferencesForm.WaveEditorBtnClick(Sender: TObject);
begin
  if EditorDialog.Execute then
    WaveEditorEdit.Text := EditorDialog.FileName;
end;

procedure TPreferencesForm.MidiEditorBtnClick(Sender: TObject);
begin
  if EditorDialog.Execute then
    MidiEditorEdit.Text := EditorDialog.FileName;
end;

procedure TPreferencesForm.Mp3EditorBtnClick(Sender: TObject);
begin
  if EditorDialog.Execute then
    Mp3EditorEdit.Text := EditorDialog.FileName;
end;

procedure TPreferencesForm.FormCanResize(Sender: TObject; var NewWidth,
  NewHeight: Integer; var Resize: Boolean);
begin
  Resize := False;
end;

initialization
  try
    Preferences_Load;
    Reg_WriteBoolean('MakerRunning', True);
    Reg_WriteString('Directory', ExtractFilePath(Application.ExeName));
  except
  end;

finalization
  try
    Preferences_Save;
    Reg_WriteBoolean('MakerRunning', False);
  except
  end;
  if reg <> nil then
  begin
    reg.Free;
    reg := nil;
  end;

end.
