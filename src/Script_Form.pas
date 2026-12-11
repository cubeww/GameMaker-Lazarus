unit Script_Form;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ComCtrls, ExtCtrls,
  StdCtrls, Buttons, LCLType, CodeEditor_Control, Script_Class;

type
  TScriptForm = class(TForm)
    ToolBar: TToolBar;
    OKBtn: TToolButton;
    ToolButton2: TToolButton;
    CheckBtn: TToolButton;
    ToolButton1: TToolButton;
    CutBtn: TToolButton;
    CopyBtn: TToolButton;
    PasteBtn: TToolButton;
    ToolButton10: TToolButton;
    FindBtn: TToolButton;
    UndoBtn: TToolButton;
    ToolButton4: TToolButton;
    Label2: TLabel;
    NameEdit: TEdit;
    RedoBtn: TToolButton;
    Panel1: TPanel;
    PrintBtn: TToolButton;
    ToolButton3: TToolButton;
    Timer1: TTimer;
    LoadBtn: TToolButton;
    SaveBtn: TToolButton;
    SearchPanel: TPanel;
    GroupBox1: TGroupBox;
    FindBox: TComboBox;
    FindNextBtn: TBitBtn;
    FindPreviousBtn: TBitBtn;
    FindFirstBtn: TBitBtn;
    FindLastBtn: TBitBtn;
    FindCaseCheck: TCheckBox;
    FindWholeCheck: TCheckBox;
    GroupBox2: TGroupBox;
    ReplaceBox: TComboBox;
    ReplaceNextBtn: TBitBtn;
    ReplacePreviousBtn: TBitBtn;
    ReplaceFirstBtn: TBitBtn;
    ReplaceLastBtn: TBitBtn;
    ReplaceAllBtn: TBitBtn;
    CodeCompletionButton: TToolButton;
    procedure OKBtnClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure LoadBtnClick(Sender: TObject);
    procedure SaveBtnClick(Sender: TObject);
    procedure PrintBtnClick(Sender: TObject);
    procedure UndoBtnClick(Sender: TObject);
    procedure CutBtnClick(Sender: TObject);
    procedure CopyBtnClick(Sender: TObject);
    procedure PasteBtnClick(Sender: TObject);
    procedure CheckBtnClick(Sender: TObject);
    procedure NameEditChange(Sender: TObject);
    procedure RedoBtnClick(Sender: TObject);
    procedure FindBtnClick(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);
    procedure FindBoxChange(Sender: TObject);
    procedure FindCaseCheckClick(Sender: TObject);
    procedure FindWholeCheckClick(Sender: TObject);
    procedure FindPreviousBtnClick(Sender: TObject);
    procedure FindNextBtnClick(Sender: TObject);
    procedure FindFirstBtnClick(Sender: TObject);
    procedure FindLastBtnClick(Sender: TObject);
    procedure ReplacePreviousBtnClick(Sender: TObject);
    procedure ReplaceNextBtnClick(Sender: TObject);
    procedure ReplaceFirstBtnClick(Sender: TObject);
    procedure ReplaceLastBtnClick(Sender: TObject);
    procedure ReplaceAllBtnClick(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure CodeCompletionButtonClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  private
    thescript: CScript;
    origscript: CScript;
    origname: string;
    changed: Boolean;
    theindex: Integer;
    procedure EditorChange(Sender: TObject);
    procedure FillSearchBoxes;
  public
    editor: TEditor;
  end;

function Script_ShowForm(ind: Integer): TScriptForm;

implementation

uses
  Maker_Preferences, Maker_Form, Maker_Images, Resource_Tree, Script_Main;

{$R *.lfm}

function Script_ShowForm(ind: Integer): TScriptForm;
begin
  Result := TScriptForm.Create(nil);
  Result.SetBounds(Result.Left, Result.Top, pref_scriptwidth, pref_scriptheight);
  Result.theindex := ind;
  Result.thescript := Script_Data(ind);
  Result.origscript := CScript.Create;
  Result.origscript.Assign(Result.thescript);
  Result.origname := Script_Name(ind);
  Result.changed := False;

  Result.editor := TEditor.Create(Result.Panel1);
  Result.ActiveControl := Result.editor;
  Result.editor.SetText(Result.thescript.script);
  Result.editor.OnChange := Result.EditorChange;
  Result.editor.TabOrder := 1;
  Result.editor.TabStop := True;
  if Result.Visible and Result.editor.CanFocus then
    Result.editor.SetFocus;

  Result.NameEdit.Text := Script_Name(ind);
  Result.FillSearchBoxes;
  Result.Caption := 'Script Properties: ' + Result.NameEdit.Text;
  if MainForm <> nil then
    MainForm.CorrectMDIPosition(Result);
  Result.ModalResult := mrCancel;
end;

procedure TScriptForm.FillSearchBoxes;
var
  i: Integer;
  ftxt, rtxt: string;
begin
  ftxt := FindBox.Text;
  FindBox.Items.Clear;
  for i := 0 to 16 do
    if pref_findstr[i] <> '' then
      FindBox.Items.Add(pref_findstr[i]);
  FindBox.Text := ftxt;

  rtxt := ReplaceBox.Text;
  ReplaceBox.Items.Clear;
  for i := 0 to 16 do
    if pref_replstr[i] <> '' then
      ReplaceBox.Items.Add(pref_replstr[i]);
  ReplaceBox.Text := rtxt;

  FindCaseCheck.Checked := pref_findcase;
  FindWholeCheck.Checked := pref_findwhole;
end;

procedure TScriptForm.NameEditChange(Sender: TObject);
begin
  if NameEdit.Text <> Script_Name(theindex) then
  begin
    Caption := 'Script Properties: ' + NameEdit.Text;
    Script_SetName(theindex, NameEdit.Text);
    ResourceTree_Repaint;
    Script_SetChanged(theindex);
    changed := True;
  end;
end;

procedure TScriptForm.EditorChange(Sender: TObject);
begin
  if thescript <> nil then
    thescript.script := editor.GetText;
  Script_SetChanged(theindex);
  changed := True;
end;

procedure TScriptForm.Timer1Timer(Sender: TObject);
begin
  if editor = nil then
    Exit;
  UndoBtn.Enabled := editor.CanUndo;
  RedoBtn.Enabled := editor.CanRedo;
  CutBtn.Enabled := editor.HasSelection;
  CopyBtn.Enabled := editor.HasSelection;
  PasteBtn.Enabled := editor.ClipboardCanPaste;
  CheckBtn.Down := pref_checkcode;
  CodeCompletionButton.Down := pref_autocompletion;
end;

procedure TScriptForm.CodeCompletionButtonClick(Sender: TObject);
begin
  pref_autocompletion := not pref_autocompletion;
  CodeCompletionButton.Down := pref_autocompletion;
end;

procedure TScriptForm.OKBtnClick(Sender: TObject);
begin
  ModalResult := mrOk;
  Close;
end;

procedure TScriptForm.LoadBtnClick(Sender: TObject);
begin
  editor.LoadFromFile;
end;

procedure TScriptForm.SaveBtnClick(Sender: TObject);
begin
  editor.SaveToFile;
end;

procedure TScriptForm.PrintBtnClick(Sender: TObject);
begin
  editor.PrintCode('Script: ' + Script_Name(theindex));
end;

procedure TScriptForm.UndoBtnClick(Sender: TObject);
begin
  editor.Undo;
end;

procedure TScriptForm.RedoBtnClick(Sender: TObject);
begin
  editor.Redo;
end;

procedure TScriptForm.CutBtnClick(Sender: TObject);
begin
  editor.CutToClipboard;
end;

procedure TScriptForm.CopyBtnClick(Sender: TObject);
begin
  editor.CopyToClipboard;
end;

procedure TScriptForm.PasteBtnClick(Sender: TObject);
begin
  editor.PasteFromClipboard;
end;

procedure TScriptForm.FindBtnClick(Sender: TObject);
begin
  SearchPanel.Visible := not SearchPanel.Visible;
  FindBtn.Down := SearchPanel.Visible;
  if SearchPanel.Visible then
    editor.SetSearch(FindBox.Text, FindCaseCheck.Checked, FindWholeCheck.Checked)
  else
    editor.SetSearch('', False, False);
end;

procedure TScriptForm.CheckBtnClick(Sender: TObject);
begin
  pref_checkcode := not pref_checkcode;
  CheckBtn.Down := pref_checkcode;
  editor.RefreshEditor;
end;

procedure TScriptForm.FindBoxChange(Sender: TObject);
begin
  editor.SetSearch(FindBox.Text, FindCaseCheck.Checked, FindWholeCheck.Checked);
end;

procedure TScriptForm.FindCaseCheckClick(Sender: TObject);
begin
  pref_findcase := FindCaseCheck.Checked;
  editor.SetSearch(FindBox.Text, FindCaseCheck.Checked, FindWholeCheck.Checked);
end;

procedure TScriptForm.FindWholeCheckClick(Sender: TObject);
begin
  pref_findwhole := FindWholeCheck.Checked;
  editor.SetSearch(FindBox.Text, FindCaseCheck.Checked, FindWholeCheck.Checked);
end;

procedure TScriptForm.FindFirstBtnClick(Sender: TObject);
begin
  if FindBox.Text <> '' then
  begin
    Preferences_AddFindStr(FindBox.Text);
    FillSearchBoxes;
    if not editor.FindFirst then
      ShowMessage('Search string cannot be found.');
  end;
end;

procedure TScriptForm.FindLastBtnClick(Sender: TObject);
begin
  if FindBox.Text <> '' then
  begin
    Preferences_AddFindStr(FindBox.Text);
    FillSearchBoxes;
    if not editor.FindLast then
      ShowMessage('Search string cannot be found.');
  end;
end;

procedure TScriptForm.FindNextBtnClick(Sender: TObject);
begin
  if FindBox.Text <> '' then
  begin
    Preferences_AddFindStr(FindBox.Text);
    FillSearchBoxes;
    if not editor.FindNext then
      ShowMessage('No more occurrences can be found.');
  end;
end;

procedure TScriptForm.FindPreviousBtnClick(Sender: TObject);
begin
  if FindBox.Text <> '' then
  begin
    Preferences_AddFindStr(FindBox.Text);
    FillSearchBoxes;
    if not editor.FindPrevious then
      ShowMessage('No more occurrences can be found.');
  end;
end;

procedure TScriptForm.ReplaceFirstBtnClick(Sender: TObject);
begin
  if FindBox.Text <> '' then
  begin
    Preferences_AddFindStr(FindBox.Text);
    Preferences_AddReplStr(ReplaceBox.Text);
    FillSearchBoxes;
    if not editor.ReplaceFirst(ReplaceBox.Text) then
      ShowMessage('No occurrences can be replaced.');
  end;
end;

procedure TScriptForm.ReplaceLastBtnClick(Sender: TObject);
begin
  if FindBox.Text <> '' then
  begin
    Preferences_AddFindStr(FindBox.Text);
    Preferences_AddReplStr(ReplaceBox.Text);
    FillSearchBoxes;
    if not editor.ReplaceLast(ReplaceBox.Text) then
      ShowMessage('No occurrences can be replaced.');
  end;
end;

procedure TScriptForm.ReplaceNextBtnClick(Sender: TObject);
begin
  if FindBox.Text <> '' then
  begin
    Preferences_AddFindStr(FindBox.Text);
    Preferences_AddReplStr(ReplaceBox.Text);
    FillSearchBoxes;
    if not editor.ReplaceNext(ReplaceBox.Text) then
      ShowMessage('No next occurrence can be replaced.');
  end;
end;

procedure TScriptForm.ReplacePreviousBtnClick(Sender: TObject);
begin
  if FindBox.Text <> '' then
  begin
    Preferences_AddFindStr(FindBox.Text);
    Preferences_AddReplStr(ReplaceBox.Text);
    FillSearchBoxes;
    if not editor.ReplacePrevious(ReplaceBox.Text) then
      ShowMessage('No previous occurrence can be replaced.');
  end;
end;

procedure TScriptForm.ReplaceAllBtnClick(Sender: TObject);
begin
  if FindBox.Text <> '' then
  begin
    Preferences_AddFindStr(FindBox.Text);
    Preferences_AddReplStr(ReplaceBox.Text);
    FillSearchBoxes;
    if not editor.ReplaceAll(ReplaceBox.Text) then
      ShowMessage('No occurrences can be replaced.');
  end;
end;

procedure TScriptForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
var
  res: Integer;
begin
  if changed and pref_warning and (ModalResult <> mrOk) then
  begin
    res := MessageDlg('Save the changes to ' + Script_Name(theindex) + '?',
      mtWarning, [mbYes, mbNo, mbCancel], 0);
    if res = mrCancel then
    begin
      CloseAction := caNone;
      Exit;
    end;
    if res = mrNo then
    begin
      if thescript <> nil then
        thescript.Assign(origscript);
      Script_SetName(theindex, origname);
    end;
  end;
  CloseAction := caFree;
  origscript.Free;
  Script_Properties_Closed(theindex);
end;

procedure TScriptForm.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (Key = VK_ESCAPE) and SearchPanel.Visible then
    editor.SetFocus;
  if (Key = Ord('F')) and (ssCtrl in Shift) and not (ssAlt in Shift) then
  begin
    SearchPanel.Visible := True;
    FindBtn.Down := SearchPanel.Visible;
    if SearchPanel.Visible then
      FindBox.SetFocus;
    editor.SetSearch(FindBox.Text, FindCaseCheck.Checked, FindWholeCheck.Checked);
  end;
end;

procedure TScriptForm.FormResize(Sender: TObject);
begin
  pref_scriptwidth := Width;
  pref_scriptheight := Height;
end;

end.
