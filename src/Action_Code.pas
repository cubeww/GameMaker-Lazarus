unit Action_Code;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ComCtrls, ExtCtrls,
  StdCtrls, Buttons, LCLType, CodeEditor_Control;

type
  TCodeForm = class(TForm)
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
    WhoPanel: TPanel;
    WhoMenuBtn: TSpeedButton;
    WhoSelf: TRadioButton;
    WhoOther: TRadioButton;
    WhoObject: TRadioButton;
    WhoName: TEdit;
    AppliesLabel: TLabel;
    HelpBtn: TToolButton;
    ToolButton5: TToolButton;
    RedoBtn: TToolButton;
    Panel1: TPanel;
    PrintBtn: TToolButton;
    ToolButton3: TToolButton;
    LoadBtn: TToolButton;
    SaveBtn: TToolButton;
    Timer1: TTimer;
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
    procedure FindBtnClick(Sender: TObject);
    procedure HelpBtnClick(Sender: TObject);
    procedure RedoBtnClick(Sender: TObject);
    procedure CutBtnClick(Sender: TObject);
    procedure CopyBtnClick(Sender: TObject);
    procedure PasteBtnClick(Sender: TObject);
    procedure CheckBtnClick(Sender: TObject);
    procedure WhoSelfClick(Sender: TObject);
    procedure WhoNameClick(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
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
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure CodeCompletionButtonClick(Sender: TObject);
  private
    editor: TEditor;
    changed: Boolean;
    savechanges: Boolean;
    procedure EditorChange(Sender: TObject);
    procedure FillSearchBoxes;
  public
    { Public declarations }
  end;

var
  CodeForm: TCodeForm;

function Action_ShowCodeForm(var str: string; var who: Integer;
  capt: string; iscode, allowwho: Boolean): Boolean;

implementation

uses
  Maker_Preferences, Maker_Form, Maker_Images, Object_Main, Resource_Tree;

{$R *.lfm}

procedure SetWho(who: Integer);
begin
  CodeForm.WhoName.Visible := False;
  CodeForm.WhoMenuBtn.Visible := False;
  CodeForm.WhoName.Text := Object_Name(who);
  CodeForm.WhoName.Tag := who;
  if who = -1 then
    CodeForm.WhoSelf.Checked := True
  else if who = -2 then
    CodeForm.WhoOther.Checked := True
  else
  begin
    CodeForm.WhoObject.Checked := True;
    CodeForm.WhoName.Visible := True;
    CodeForm.WhoMenuBtn.Visible := True;
  end;
end;

function GetWho: Integer;
begin
  if CodeForm.WhoSelf.Checked then
    Result := -1
  else if CodeForm.WhoOther.Checked then
    Result := -2
  else
    Result := CodeForm.WhoName.Tag;
end;

procedure TCodeForm.WhoSelfClick(Sender: TObject);
begin
  WhoName.Visible := WhoObject.Checked;
  WhoMenuBtn.Visible := WhoObject.Checked;
  changed := True;
end;

procedure TCodeForm.WhoNameClick(Sender: TObject);
var
  res: Integer;
begin
  res := ResourceTree_ShowPopupMenu(1, '');
  if res >= 0 then
  begin
    WhoName.Tag := res;
    WhoName.Text := Object_Name(res);
    changed := True;
  end;
end;

function Action_ShowCodeForm(var str: string; var who: Integer;
  capt: string; iscode, allowwho: Boolean): Boolean;
begin
  CodeForm.Caption := capt;
  CodeForm.WhoPanel.Visible := allowwho;
  if allowwho then
    SetWho(who);
  CodeForm.CheckBtn.Visible := iscode;
  CodeForm.changed := False;
  CodeForm.savechanges := False;
  CodeForm.editor.IsCode := iscode;
  CodeForm.editor.SetText(str);
  CodeForm.editor.OnChange := CodeForm.EditorChange;
  CodeForm.FillSearchBoxes;
  CodeForm.Timer1.Enabled := True;
  CodeForm.ShowModal;
  CodeForm.Timer1.Enabled := False;
  Result := CodeForm.savechanges and CodeForm.changed;
  if Result then
  begin
    if allowwho then
      who := GetWho;
    str := CodeForm.editor.GetText;
  end;
end;

procedure TCodeForm.FillSearchBoxes;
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

procedure TCodeForm.EditorChange(Sender: TObject);
begin
  changed := True;
end;

procedure TCodeForm.Timer1Timer(Sender: TObject);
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
  WhoPanel.Repaint;
end;

procedure TCodeForm.CodeCompletionButtonClick(Sender: TObject);
begin
  pref_autocompletion := not pref_autocompletion;
  CodeCompletionButton.Down := pref_autocompletion;
end;

procedure TCodeForm.OKBtnClick(Sender: TObject);
begin
  savechanges := True;
  Close;
end;

procedure TCodeForm.LoadBtnClick(Sender: TObject);
begin
  editor.LoadFromFile;
end;

procedure TCodeForm.SaveBtnClick(Sender: TObject);
begin
  editor.SaveToFile;
end;

procedure TCodeForm.PrintBtnClick(Sender: TObject);
begin
  editor.PrintCode('Code Action');
end;

procedure TCodeForm.UndoBtnClick(Sender: TObject);
begin
  editor.Undo;
end;

procedure TCodeForm.RedoBtnClick(Sender: TObject);
begin
  editor.Redo;
end;

procedure TCodeForm.CutBtnClick(Sender: TObject);
begin
  editor.CutToClipboard;
end;

procedure TCodeForm.CopyBtnClick(Sender: TObject);
begin
  editor.CopyToClipboard;
end;

procedure TCodeForm.PasteBtnClick(Sender: TObject);
begin
  editor.PasteFromClipboard;
end;

procedure TCodeForm.CheckBtnClick(Sender: TObject);
begin
  pref_checkcode := not pref_checkcode;
  CheckBtn.Down := pref_checkcode;
  editor.RefreshEditor;
end;

procedure TCodeForm.FindBtnClick(Sender: TObject);
begin
  SearchPanel.Visible := not SearchPanel.Visible;
  FindBtn.Down := SearchPanel.Visible;
  if SearchPanel.Visible then
    editor.SetSearch(FindBox.Text, FindCaseCheck.Checked, FindWholeCheck.Checked)
  else
    editor.SetSearch('', False, False);
end;

procedure TCodeForm.HelpBtnClick(Sender: TObject);
begin
  MainForm.Contents1Click(Sender);
end;

procedure TCodeForm.FindBoxChange(Sender: TObject);
begin
  editor.SetSearch(FindBox.Text, FindCaseCheck.Checked, FindWholeCheck.Checked);
end;

procedure TCodeForm.FindCaseCheckClick(Sender: TObject);
begin
  pref_findcase := FindCaseCheck.Checked;
  editor.SetSearch(FindBox.Text, FindCaseCheck.Checked, FindWholeCheck.Checked);
end;

procedure TCodeForm.FindWholeCheckClick(Sender: TObject);
begin
  pref_findwhole := FindWholeCheck.Checked;
  editor.SetSearch(FindBox.Text, FindCaseCheck.Checked, FindWholeCheck.Checked);
end;

procedure TCodeForm.FindFirstBtnClick(Sender: TObject);
begin
  if FindBox.Text <> '' then
  begin
    Preferences_AddFindStr(FindBox.Text);
    FillSearchBoxes;
    if not editor.FindFirst then
      ShowMessage('Search string cannot be found.');
  end;
end;

procedure TCodeForm.FindLastBtnClick(Sender: TObject);
begin
  if FindBox.Text <> '' then
  begin
    Preferences_AddFindStr(FindBox.Text);
    FillSearchBoxes;
    if not editor.FindLast then
      ShowMessage('Search string cannot be found.');
  end;
end;

procedure TCodeForm.FindNextBtnClick(Sender: TObject);
begin
  if FindBox.Text <> '' then
  begin
    Preferences_AddFindStr(FindBox.Text);
    FillSearchBoxes;
    if not editor.FindNext then
      ShowMessage('No more occurrences can be found.');
  end;
end;

procedure TCodeForm.FindPreviousBtnClick(Sender: TObject);
begin
  if FindBox.Text <> '' then
  begin
    Preferences_AddFindStr(FindBox.Text);
    FillSearchBoxes;
    if not editor.FindPrevious then
      ShowMessage('No more occurrences can be found.');
  end;
end;

procedure TCodeForm.ReplaceFirstBtnClick(Sender: TObject);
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

procedure TCodeForm.ReplaceLastBtnClick(Sender: TObject);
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

procedure TCodeForm.ReplaceNextBtnClick(Sender: TObject);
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

procedure TCodeForm.ReplacePreviousBtnClick(Sender: TObject);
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

procedure TCodeForm.ReplaceAllBtnClick(Sender: TObject);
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

procedure TCodeForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
var
  res: Integer;
begin
  if changed and (not savechanges) then
  begin
    res := MessageDlg('Save the changes to the code?', mtWarning,
      [mbYes, mbNo, mbCancel], 0);
    if res = mrCancel then
    begin
      CloseAction := caNone;
      Exit;
    end;
    if res = mrYes then
      savechanges := True;
  end;
end;

procedure TCodeForm.FormCreate(Sender: TObject);
begin
  editor := TEditor.Create(Panel1);
end;

procedure TCodeForm.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_F1 then
    HelpBtnClick(Sender);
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

procedure TCodeForm.FormResize(Sender: TObject);
begin
  pref_scriptwidth := Width;
  pref_scriptheight := Height;
end;

procedure TCodeForm.FormShow(Sender: TObject);
begin
  SetBounds(Left, Top, pref_scriptwidth, pref_scriptheight);
  if editor.CanFocus then
    editor.SetFocus;
end;

end.
