unit Sound_Form;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, StdCtrls,
  Buttons, ComCtrls,
  Sound_Class;

type
  TSoundForm = class(TForm)
    FileNameLabel: TLabel;
    OpenDialog1: TOpenDialog;
    OKBtn: TButton;
    NameLabel: TLabel;
    NameEdit: TEdit;
    SaveDialog1: TSaveDialog;
    SaveBtn: TButton;
    FileBtn: TButton;
    AdvancedPanel: TPanel;
    PreloadCheck: TCheckBox;
    EditSoundBtn: TButton;
    PlayBtn: TBitBtn;
    StopBtn: TBitBtn;
    VolumeBar: TTrackBar;
    VolumeLabel: TLabel;
    PanBar: TTrackBar;
    PanLabel: TLabel;
    procedure FileBtnClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormCreate(Sender: TObject);
    procedure OKBtnClick(Sender: TObject);
    procedure PreloadCheckClick(Sender: TObject);
    procedure NameEditChange(Sender: TObject);
    procedure SaveBtnClick(Sender: TObject);
    procedure EditSoundBtnClick(Sender: TObject);
    procedure PlayBtnClick(Sender: TObject);
    procedure StopBtnClick(Sender: TObject);
    procedure KindGroupClick(Sender: TObject);
    procedure ChorusCheckClick(Sender: TObject);
    procedure VolumeBarChange(Sender: TObject);
    procedure PanBarChange(Sender: TObject);
    procedure FormDeactivate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
  private
    thesound: CSound;
    backupsound: CSound;
    backupname: string;
    ischanged: Boolean;
    theindex: Integer;
    updating: Boolean;
    procedure FillInForm;
  public
    { Public declarations }
  end;

function Sound_ShowForm(ind: Integer): TSoundForm;

implementation

uses
  Sound_Main, Support_File, Resource_Tree, Maker_Preferences, Maker_Pro,
  Maker_Form;

{$R *.lfm}

function Sound_ShowForm(ind: Integer): TSoundForm;
begin
  Result := TSoundForm.Create(nil);
  with Result do
  begin
    AdvancedPanel.Visible := pref_advanced;
    if not pref_advanced then
    begin
      OKBtn.Top := AdvancedPanel.Top;
      ClientHeight := OKBtn.Top + 33;
    end;
    MainForm.CorrectMDIPosition(Result);
    thesound := Sound_Data(ind);
    theindex := ind;
    backupsound := CSound.Create;
    backupsound.Assign(thesound);
    backupname := Sound_Name(ind);
    ischanged := False;
    updating := False;
    FillInForm;
    ModalResult := mrCancel;
    BringToFront;
  end;
end;

procedure TSoundForm.FillInForm;
begin
  updating := True;
  NameEdit.Text := Sound_Name(theindex);
  FileNameLabel.Caption := 'Filename: ' + thesound.origname;
  VolumeBar.Position := Round(100.0 * thesound.volume);
  PanBar.Position := Round(50.0 * thesound.pan);
  PreloadCheck.Checked := thesound.preload;
  updating := False;
end;

procedure TSoundForm.FormCreate(Sender: TObject);
begin
end;

procedure TSoundForm.KindGroupClick(Sender: TObject);
begin
end;

procedure TSoundForm.NameEditChange(Sender: TObject);
begin
  if updating then
    Exit;
  if NameEdit.Text <> Sound_Name(theindex) then
  begin
    Sound_SetName(theindex, NameEdit.Text);
    ResourceTree_Repaint;
    Sound_Changed := True;
    ischanged := True;
  end;
end;

procedure TSoundForm.FileBtnClick(Sender: TObject);
begin
  thesound.Stop;
  if DirectoryExists(pref_sounddir) then
    OpenDialog1.InitialDir := pref_sounddir
  else
    OpenDialog1.InitialDir := '';
  if OpenDialog1.Execute then
  begin
    pref_sounddir := ExtractFilePath(OpenDialog1.FileName);
    thesound.LoadFromFile(OpenDialog1.FileName);
    FillInForm;
    ResourceTree_Repaint;
    Sound_Changed := True;
    ischanged := True;
  end;
end;

procedure TSoundForm.ChorusCheckClick(Sender: TObject);
var
  eff: Integer;
begin
  if updating then
    Exit;
  if not Pro_Check then
  begin
    updating := True;
    TCheckBox(Sender).Checked := False;
    updating := False;
    ShowMessage('Only available in the Pro Edition.');
    Exit;
  end;
  eff := 0;
  if eff <> thesound.effects then
  begin
    thesound.SetEffects(eff);
    Sound_Changed := True;
    ischanged := True;
  end;
end;

procedure TSoundForm.PreloadCheckClick(Sender: TObject);
begin
  if updating then
    Exit;
  if PreloadCheck.Checked <> thesound.preload then
  begin
    thesound.preload := PreloadCheck.Checked;
    Sound_Changed := True;
    ischanged := True;
  end;
end;

procedure TSoundForm.VolumeBarChange(Sender: TObject);
begin
  if updating then
    Exit;
  if thesound.volume <> VolumeBar.Position / 100.0 then
  begin
    thesound.SetVolume(VolumeBar.Position / 100.0);
    Sound_Changed := True;
    ischanged := True;
  end;
end;

procedure TSoundForm.PanBarChange(Sender: TObject);
begin
  if updating then
    Exit;
  if thesound.pan <> PanBar.Position / 50.0 then
  begin
    thesound.SetPan(PanBar.Position / 50.0);
    Sound_Changed := True;
    ischanged := True;
  end;
end;

procedure TSoundForm.SaveBtnClick(Sender: TObject);
begin
  if CompareText(thesound.ftype, '.wav') = 0 then
  begin
    SaveDialog1.Filter := 'wave files|*.wav';
    SaveDialog1.DefaultExt := 'wav';
  end
  else if CompareText(thesound.ftype, '.mid') = 0 then
  begin
    SaveDialog1.Filter := 'midi files|*.mid';
    SaveDialog1.DefaultExt := 'mid';
  end
  else if CompareText(thesound.ftype, '.mp3') = 0 then
  begin
    SaveDialog1.Filter := 'mp3 files|*.mp3';
    SaveDialog1.DefaultExt := 'mp3';
  end
  else
  begin
    SaveDialog1.Filter := 'all files|*.*';
    SaveDialog1.DefaultExt := '';
  end;
  if SaveDialog1.Execute then
    thesound.SaveToFile(SaveDialog1.FileName);
end;

procedure TSoundForm.EditSoundBtnClick(Sender: TObject);
var
  ed, fn: string;
begin
  thesound.Stop;
  ed := '';
  if CompareText(thesound.ftype, '.wav') = 0 then
    ed := pref_waveeditor
  else if CompareText(thesound.ftype, '.mid') = 0 then
    ed := pref_midieditor
  else if CompareText(thesound.ftype, '.mp3') = 0 then
    ed := pref_mp3editor;
  if (ed = '') or (not FileExists(ed)) then
  begin
    ShowMessage('No valid external editor has been indicated for this type of sound. You can specify this editor in the Preferences.');
    Exit;
  end;
  fn := File_TempFile(thesound.ftype);
  thesound.SaveToFile(fn);
  {$IFDEF DARWIN}
  File_ShellExecute('open', '-W -n -a "' + ed + '" "' + fn + '"', '', True);
  {$ELSE}
  File_ShellExecute(ed, '"' + fn + '"', '', True);
  {$ENDIF}
  if FileExists(fn) then
  begin
    thesound.LoadFromFile(fn);
    FillInForm;
    DeleteFile(fn);
  end
  else
    ShowMessage('Failed to read back the sound file.');
end;

procedure TSoundForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
var
  res: Integer;
begin
  thesound.Stop;
  if ischanged and Sound_Changed and (ModalResult <> mrOK) then
  begin
    res := MessageDlg(
      StringReplace('Save the changes to sound \1?', '\1', Sound_Name(theindex), [rfReplaceAll]),
      mtWarning, [mbYes, mbNo, mbCancel], 0);
    if res = mrCancel then
    begin
      CloseAction := caNone;
      Exit;
    end;
    if res = mrNo then
    begin
      thesound.Assign(backupsound);
      Sound_SetName(theindex, backupname);
    end;
  end;
  CloseAction := caFree;
  backupsound.Free;
  Sound_Properties_Closed(theindex);
end;

procedure TSoundForm.OKBtnClick(Sender: TObject);
begin
  ModalResult := mrOK;
  Close;
end;

procedure TSoundForm.PlayBtnClick(Sender: TObject);
begin
  thesound.Stop;
  if thesound.GetSoundId < 0 then
    thesound.Restore;
  thesound.Play(-1);
end;

procedure TSoundForm.StopBtnClick(Sender: TObject);
begin
  thesound.Stop;
end;

procedure TSoundForm.FormDeactivate(Sender: TObject);
begin
  thesound.Stop;
end;

procedure TSoundForm.FormDestroy(Sender: TObject);
begin
  thesound.Stop;
end;

end.
