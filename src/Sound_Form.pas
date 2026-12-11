unit Sound_Form;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, StdCtrls,
  Buttons, ComCtrls,
  Sound_Class;

type
  TSoundForm = class(TForm)
    OpenDialog1: TOpenDialog;
    OKBtn: TBitBtn;
    NameLabel: TLabel;
    NameEdit: TEdit;
    SaveDialog1: TSaveDialog;
    SaveBtn: TBitBtn;
    FileBtn: TBitBtn;
    AdvancedPanel: TPanel;
    PreloadCheck: TCheckBox;
    EditSoundBtn: TBitBtn;
    PlayBtn: TBitBtn;
    StopBtn: TBitBtn;
    KindGroup: TRadioGroup;
    EffectsGroup: TGroupBox;
    ChorusCheck: TCheckBox;
    EchoCheck: TCheckBox;
    GargleCheck: TCheckBox;
    FlangerCheck: TCheckBox;
    ReverbCheck: TCheckBox;
    VolumeBar: TTrackBar;
    VolumeLabel: TLabel;
    PanBar: TTrackBar;
    PanLabel: TLabel;
    FileNameLabel: TLabel;
    procedure FileBtnClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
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
  Sound_Main, Support_File, Resource_Tree, Maker_Preferences,
  Maker_Registration, Maker_Form;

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
    if MainForm <> nil then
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
  end;
end;

procedure TSoundForm.FillInForm;
var
  showFx: Boolean;
begin
  updating := True;
  NameEdit.Text := Sound_Name(theindex);
  Caption := 'Sound Properties: ' + NameEdit.Text;
  FileNameLabel.Caption := 'Filename: ' + thesound.origname;
  KindGroup.ItemIndex := thesound.kind;
  showFx := (thesound.kind <> 3);
  EffectsGroup.Visible := showFx;
  VolumeBar.Visible := showFx;
  VolumeLabel.Visible := showFx;
  PanBar.Visible := showFx;
  PanLabel.Visible := showFx;
  ChorusCheck.Checked := (thesound.effects and 1) <> 0;
  EchoCheck.Checked := (thesound.effects and 2) <> 0;
  FlangerCheck.Checked := (thesound.effects and 4) <> 0;
  GargleCheck.Checked := (thesound.effects and 8) <> 0;
  ReverbCheck.Checked := (thesound.effects and 16) <> 0;
  VolumeBar.Position := Round(thesound.volume * 100.0);
  PanBar.Position := Round(thesound.pan * 50.0);
  PreloadCheck.Checked := thesound.preload;
  updating := False;
end;

procedure TSoundForm.NameEditChange(Sender: TObject);
begin
  if updating then
    Exit;
  if NameEdit.Text <> Sound_Name(theindex) then
  begin
    Caption := 'Sound Properties: ' + NameEdit.Text;
    Sound_SetName(theindex, NameEdit.Text);
    ResourceTree_Repaint;
    Sound_SetChanged(theindex);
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
    Sound_SetChanged(theindex);
    ischanged := True;
  end;
end;

procedure TSoundForm.KindGroupClick(Sender: TObject);
begin
  if updating then
    Exit;
  if thesound.kind <> KindGroup.ItemIndex then
  begin
    thesound.Stop;
    thesound.kind := KindGroup.ItemIndex;
    FillInForm;
    ResourceTree_Repaint;
    Sound_SetChanged(theindex);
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
    ShowMessage('Sound effects are only available in the Standard Edition.');
    Exit;
  end;
  eff := 0;
  if ChorusCheck.Checked then
    eff := eff or 1;
  if EchoCheck.Checked then
    eff := eff or 2;
  if FlangerCheck.Checked then
    eff := eff or 4;
  if GargleCheck.Checked then
    eff := eff or 8;
  if ReverbCheck.Checked then
    eff := eff or 16;
  if eff <> thesound.effects then
  begin
    thesound.SetEffects(eff);
    Sound_SetChanged(theindex);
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
    Sound_SetChanged(theindex);
    ischanged := True;
  end;
end;

procedure TSoundForm.VolumeBarChange(Sender: TObject);
begin
  if updating then
    Exit;
  if VolumeBar.Position / 100.0 <> thesound.volume then
  begin
    thesound.SetVolume(VolumeBar.Position / 100.0);
    Sound_SetChanged(theindex);
    ischanged := True;
  end;
end;

procedure TSoundForm.PanBarChange(Sender: TObject);
begin
  if updating then
    Exit;
  if PanBar.Position / 50.0 <> thesound.pan then
  begin
    thesound.SetPan(PanBar.Position / 50.0);
    Sound_SetChanged(theindex);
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
  Hide;
  File_Execute(ed, '"' + fn + '"', ExtractFilePath(ed), True);
  Show;
  if FileExists(fn) then
  begin
    thesound.LoadFromFile(fn);
    FillInForm;
    DeleteFile(fn);
    Sound_SetChanged(theindex);
    ischanged := True;
  end
  else
    ShowMessage('Failed to read back the sound file.');
end;

procedure TSoundForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
var
  res: Integer;
begin
  if thesound <> nil then
    thesound.Stop;
  if ischanged and pref_warning and (ModalResult <> mrOk) then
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
      if (thesound <> nil) and (backupsound <> nil) then
        thesound.Assign(backupsound);
      Sound_SetName(theindex, backupname);
    end;
  end;
  CloseAction := caFree;
  FreeAndNil(backupsound);
  Sound_Properties_Closed(theindex);
end;

procedure TSoundForm.OKBtnClick(Sender: TObject);
begin
  ModalResult := mrOk;
  Close;
end;

procedure TSoundForm.PlayBtnClick(Sender: TObject);
begin
  if thesound <> nil then
  begin
    thesound.Stop;
    thesound.Play;
  end;
end;

procedure TSoundForm.StopBtnClick(Sender: TObject);
begin
  if thesound <> nil then
    thesound.Stop;
end;

procedure TSoundForm.FormDeactivate(Sender: TObject);
begin
  if thesound <> nil then
    thesound.Stop;
end;

procedure TSoundForm.FormDestroy(Sender: TObject);
begin
  if thesound <> nil then
    thesound.Stop;
end;

end.
