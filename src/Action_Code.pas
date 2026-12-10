unit Action_Code;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ComCtrls, ExtCtrls,
  StdCtrls, Buttons, Menus, PrintersDlgs, SynEdit, SynHighlighterCpp,
  SynEditTypes, SynHighligherGML;

type
  TCodeForm = class(TForm)
    PrintDialog1: TPrintDialog;
    PrintDialog2: TPrintDialog;
    SynCppSyn1: TSynCppSyn;
    SynGMLSyn1: TSynGMLSyn;
    TextObj: TSynEdit;
    ToolBar: TToolBar;
    OKBtn: TToolButton;
    ToolButton2: TToolButton;
    CheckBtn: TToolButton;
    ToolButton1: TToolButton;
    GotoLineBtn: TToolButton;
    CutBtn: TToolButton;
    CopyBtn: TToolButton;
    PasteBtn: TToolButton;
    ToolButton10: TToolButton;
    OpenDialog1: TOpenDialog;
    SaveDialog1: TSaveDialog;
    ReplaceBtn: TToolButton;
    FindBtn: TToolButton;
    UndoBtn: TToolButton;
    ToolButton4: TToolButton;
    Timer1: TTimer;
    WhoPanel: TPanel;
    WhoMenuBtn: TSpeedButton;
    WhoSelf: TRadioButton;
    WhoOther: TRadioButton;
    WhoObject: TRadioButton;
    WhoName: TEdit;
    AppliesLabel: TLabel;
    EditMenu: TPopupMenu;
    Undo1: TMenuItem;
    N1: TMenuItem;
    Cut1: TMenuItem;
    Copy1: TMenuItem;
    Paste1: TMenuItem;
    N2: TMenuItem;
    GotoLine1: TMenuItem;
    Find1: TMenuItem;
    Replace1: TMenuItem;
    SearchAgain1: TMenuItem;
    FindDialog1: TFindDialog;
    Delete1: TMenuItem;
    SelectAll1: TMenuItem;
    ReplaceDialog1: TReplaceDialog;
    N3: TMenuItem;
    LoadfromFile1: TMenuItem;
    SavetoFile1: TMenuItem;
    Print1: TMenuItem;
    ColorCode1: TMenuItem;
    HelpBtn: TToolButton;
    ToolButton5: TToolButton;
    RedoBtn: TToolButton;
    Redo1: TMenuItem;
    N5: TMenuItem;
    StatusBar: TStatusBar;
    HelpPanel: TPanel;
    HelpList: TListBox;
    HelpSplitter: TSplitter;
    PrintBtn: TToolButton;
    ToolButton3: TToolButton;
    procedure FormCreate(Sender: TObject);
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
    procedure TextObjChange(Sender: TObject);
    procedure TextObjSelectionChange(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);
    procedure WhoSelfClick(Sender: TObject);
    procedure WhoNameClick(Sender: TObject);
    procedure GotoLine1Click(Sender: TObject);
    procedure Find1Click(Sender: TObject);
    procedure Replace1Click(Sender: TObject);
    procedure EditMenuPopup(Sender: TObject);
    procedure FindDialog1Find(Sender: TObject);
    procedure Delete1Click(Sender: TObject);
    procedure SelectAll1Click(Sender: TObject);
    procedure ReplaceDialog1Find(Sender: TObject);
    procedure ReplaceDialog1Replace(Sender: TObject);
    procedure ColorCode1Click(Sender: TObject);
    procedure HelpBtnClick(Sender: TObject);
    procedure RedoBtnClick(Sender: TObject);
    procedure FormKeyPress(Sender: TObject; var Key: Char);
    procedure HelpListDblClick(Sender: TObject);
  private
    changed: Boolean;
    savechanges: Boolean;
    inchange: Boolean;
    docolor: Boolean;
    oldcolor: Boolean;
    iscode: Boolean;
    procedure ColorCodeAll;
    procedure UncolorCodeAll;
    procedure InitFunctionHelp;
    procedure ShowFunctionHelp;
    procedure ReplaceFunctionHelp;
  public
    { Public declarations }
  end;

var
  CodeForm: TCodeForm;
  fpos: Integer;
  found: Boolean;

function Action_ShowCodeForm(var str: string; var who: Integer;
  capt: string; iscode, allowwho: Boolean): Boolean;

implementation

uses
  Clipbrd, Support_SynEditUtils, Support_TextProcessing, Support_ValuesDialog,
  Code_Check, Code_Help, Maker_Preferences, Maker_Form, Maker_Images,
  Object_Main, Resource_Tree;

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
  CodeForm.iscode := iscode;
  CodeForm.CheckBtn.Visible := iscode;
  CodeForm.inchange := True;
  CodeForm.TextObj.Font.Name := pref_fontname;
  CodeForm.TextObj.Font.Size := pref_fontsize;
  CodeForm.TextObj.Text := str;
  CodeForm.TextObj.ClearUndo;
  CodeForm.TextObj.SelStart := 0;
  CodeForm.UndoBtn.Enabled := CodeForm.TextObj.CanUndo;
  CodeForm.RedoBtn.Enabled := CodeForm.TextObj.CanRedo;
  CodeForm.inchange := False;
  CodeForm.docolor := pref_colorcode;
  CodeForm.oldcolor := pref_colorcode;
  CodeForm.SynGMLSyn1 := TSynGMLSyn.Create(CodeForm);
  CodeForm.TextObj.Highlighter := CodeForm.SynGMLSyn1;
  CodeForm.SynGMLSyn1.InvalidAttri.Foreground := pref_colors[0];
  CodeForm.SynGMLSyn1.KeyAttri.Foreground := pref_colors[1];
  CodeForm.SynGMLSyn1.CommentAttri.Foreground := pref_colors[2];
  CodeForm.SynGMLSyn1.ObjectAttri.Foreground := pref_colors[3];
  CodeForm.SynGMLSyn1.RoomAttri.Foreground := pref_colors[3];
  CodeForm.SynGMLSyn1.SpriteAttri.Foreground := pref_colors[5];
  CodeForm.SynGMLSyn1.SoundAttri.Foreground := pref_colors[6];
  CodeForm.SynGMLSyn1.BackgroundAttri.Foreground := pref_colors[7];
  CodeForm.SynGMLSyn1.ScriptAttri.Foreground := pref_colors[8];
  CodeForm.SynGMLSyn1.LVariableAttri.Foreground := pref_colors[9];
  CodeForm.SynGMLSyn1.GVariableAttri.Foreground := pref_colors[10];
  CodeForm.SynGMLSyn1.FunctionAttri.Foreground := pref_colors[11];
  CodeForm.SynGMLSyn1.ConstantAttri.Foreground := pref_colors[12];
  CodeForm.SynGMLSyn1.PathAttri.Foreground := pref_colors[13];
  CodeForm.SynGMLSyn1.FontAttri.Foreground := pref_colors[14];
  CodeForm.SynGMLSyn1.TimelineAttri.Foreground := pref_colors[15];
  CodeForm.changed := False;
  CodeForm.savechanges := False;
  CodeForm.InitFunctionHelp;
  CodeForm.ShowFunctionHelp;
  CodeForm.ShowModal;
  if CodeForm.savechanges and CodeForm.changed then
  begin
    if allowwho then
      who := GetWho;
    str := CodeForm.TextObj.Text;
    Result := True;
  end
  else
    Result := False;
end;

procedure TCodeForm.ColorCodeAll;
begin
  if docolor and iscode then
  begin
    inchange := True;
    ActiveControl := nil;
    ActiveControl := TextObj;
    inchange := False;
  end;
end;

procedure TCodeForm.UncolorCodeAll;
begin
end;

procedure TCodeForm.InitFunctionHelp;
begin
  HelpList.Visible := pref_functionhelp;
  HelpSplitter.Visible := pref_functionhelp;
  HelpList.Items.Clear;
end;

procedure TCodeForm.ShowFunctionHelp;
var
  pos: Integer;
  str: string;
  lst: TStringList;
begin
  HelpList.Visible := pref_functionhelp;
  HelpSplitter.Visible := pref_functionhelp;
  if pref_functionhelp then
  begin
    str := '';
    pos := TextObj.SelStart - 1;
    while (pos >= 1) and IsNameChar(TextObj.Text[pos]) do
      Dec(pos);
    Inc(pos);
    while (pos <= Length(TextObj.Text)) and (pos > 0) and IsNameChar(TextObj.Text[pos]) do
    begin
      str := str + TextObj.Text[pos];
      Inc(pos);
    end;
    if Length(str) >= 2 then
    begin
      lst := TStringList.Create;
      Code_Help_Functions(str, lst);
      if lst.Count > 0 then
      begin
        HelpList.Items.Assign(lst);
        HelpList.ItemIndex := 0;
        HelpList.TopIndex := 0;
      end;
      lst.Free;
    end;
  end;
end;

procedure TCodeForm.ReplaceFunctionHelp;
var
  str, res: string;
  i: Integer;
begin
  if (HelpList.ItemIndex >= 0) and (HelpList.ItemIndex < HelpList.Items.Count) then
  begin
    inchange := True;
    SelectCurrentWord(TextObj);
    str := HelpList.Items[HelpList.ItemIndex];
    res := '';
    for i := 1 to Length(str) do
    begin
      if not IsNameChar(str[i]) then
        Break;
      res := res + str[i];
    end;
    TextObj.SelText := res;
    inchange := False;
    TextObjChange(nil);
    TextObj.SetFocus;
  end;
end;

procedure TCodeForm.OKBtnClick(Sender: TObject);
begin
  savechanges := True;
  Close;
end;

procedure TCodeForm.FormCreate(Sender: TObject);
begin
  SetSystemKeystrokes(TextObj);
end;

procedure TCodeForm.LoadBtnClick(Sender: TObject);
begin
  if OpenDialog1.Execute then
  begin
    SaveDialog1.FileName := OpenDialog1.FileName;
    TextObj.Lines.LoadFromFile(OpenDialog1.FileName);
  end;
end;

procedure TCodeForm.SaveBtnClick(Sender: TObject);
begin
  if SaveDialog1.Execute then
    TextObj.Lines.SaveToFile(SaveDialog1.FileName);
end;

procedure TCodeForm.PrintBtnClick(Sender: TObject);
begin
  if PrintDialog1.Execute then
  begin
  end;
end;

procedure TCodeForm.UndoBtnClick(Sender: TObject);
begin
  TextObj.Undo;
end;

procedure TCodeForm.RedoBtnClick(Sender: TObject);
begin
  TextObj.Redo;
end;

procedure TCodeForm.CutBtnClick(Sender: TObject);
begin
  TextObj.CutToClipboard;
end;

procedure TCodeForm.CopyBtnClick(Sender: TObject);
begin
  TextObj.CopyToClipboard;
end;

procedure TCodeForm.PasteBtnClick(Sender: TObject);
var
  s: string;
  l1, l2: Integer;
begin
  if Clipboard.HasFormat(CF_TEXT) then
  begin
    s := Clipboard.AsText;
    Clipboard.AsText := s;
    l1 := TextObj.CaretY;
    TextObj.PasteFromClipboard;
    l2 := TextObj.CaretY;
  end;
end;

procedure TCodeForm.CheckBtnClick(Sender: TObject);
var
  i, pos: Integer;
begin
  if Code_Syntax_Check_Program(TextObj.Text) then
    StatusBar.Panels[2].Text := ''
  else
  begin
    StatusBar.Panels[2].Text := ' ERROR at line ' + IntToStr(code_error_line) +
      ' pos ' + IntToStr(code_error_position) + ': ' + code_error_description;
    pos := 1;
    for i := 0 to code_error_line - 2 do
      pos := pos + Length(TextObj.Lines[i]) + 1;
    TextObj.SelectionMode := smNormal;
    TextObj.SelStart := pos;
    TextObj.SelEnd := pos + Length(TextObj.Lines[code_error_line - 1]);
    TextObj.CaretX := code_error_position;
    TextObj.CaretY := code_error_line;
    TextObj.SetFocus;
  end;
end;

procedure TCodeForm.EditMenuPopup(Sender: TObject);
begin
  Undo1.Enabled := TextObj.CanUndo;
  Redo1.Enabled := TextObj.CanRedo;
  Copy1.Enabled := TextObj.SelEnd > 0;
  Delete1.Enabled := Copy1.Enabled;
  Cut1.Enabled := Copy1.Enabled;
  Paste1.Enabled := Clipboard.HasFormat(CF_TEXT);
  ColorCode1.Checked := docolor;
end;

procedure TCodeForm.Delete1Click(Sender: TObject);
begin
  TextObj.ClearSelection;
end;

procedure TCodeForm.SelectAll1Click(Sender: TObject);
begin
  TextObj.SelectAll;
end;

procedure TCodeForm.GotoLine1Click(Sender: TObject);
var
  line: Integer;
begin
  line := TextObj.CaretY + 1;
  if Query1Value('Goto Line', 'Line:', line) then
  begin
    TextObj.SetFocus;
    TextObj.CaretY := line - 1;
  end;
end;

procedure SetSelLength(var syn: TSynEdit; len: Integer);
begin
  syn.SelEnd := syn.SelStart + len;
end;

procedure TCodeForm.ReplaceDialog1Find(Sender: TObject);
var
  len, txtlen, p: Integer;
  findstr: string;
begin
  found := False;
  len := Length(ReplaceDialog1.FindText);
  txtlen := Length(TextObj.Text);
  findstr := ReplaceDialog1.FindText;
  if frMatchCase in ReplaceDialog1.Options then
    p := Pos(findstr, Copy(TextObj.Text, fpos + 1, txtlen - fpos))
  else
    p := Pos(AnsiLowerCase(findstr), AnsiLowerCase(Copy(TextObj.Text, fpos + 1, txtlen - fpos)));
  if p > 0 then
  begin
    fpos := fpos + p;
    TextObj.SetFocus;
    ActiveControl := TextObj;
    TextObj.SelStart := fpos;
    SetSelLength(TextObj, len);
    found := True;
    fpos := fpos + len - 1;
  end
  else
  begin
    if not (frReplaceAll in ReplaceDialog1.Options) then
      ShowMessage('Text ' + ReplaceDialog1.FindText + ' not found!');
    fpos := 0;
  end;
end;

procedure TCodeForm.FindDialog1Find(Sender: TObject);
var
  len, txtlen, p: Integer;
  findstr: string;
begin
  found := False;
  len := Length(FindDialog1.FindText);
  txtlen := Length(TextObj.Text);
  findstr := FindDialog1.FindText;
  if frMatchCase in FindDialog1.Options then
    p := Pos(findstr, Copy(TextObj.Text, fpos + 1, txtlen - fpos))
  else
    p := Pos(AnsiLowerCase(findstr), AnsiLowerCase(Copy(TextObj.Text, fpos + 1, txtlen - fpos)));
  if p > 0 then
  begin
    fpos := fpos + p;
    TextObj.SetFocus;
    ActiveControl := TextObj;
    TextObj.SelStart := fpos;
    SetSelLength(TextObj, len);
    found := True;
    fpos := fpos + len - 1;
  end
  else
  begin
    ShowMessage('Text ' + FindDialog1.FindText + ' not found!');
    fpos := 0;
  end;
end;

procedure TCodeForm.ReplaceDialog1Replace(Sender: TObject);
var
  cnt: Integer;
  msg: string;
begin
  if not found then
  begin
    ReplaceDialog1Find(Sender);
    if Length(TextObj.SelText) > 0 then
      TextObj.SelText := ReplaceDialog1.ReplaceText;
  end
  else
  begin
    if Length(TextObj.SelText) > 0 then
      TextObj.SelText := ReplaceDialog1.ReplaceText;
  end;
  found := False;
  SetSelLength(TextObj, 0);
  if frReplaceAll in ReplaceDialog1.Options then
  begin
    cnt := 0;
    repeat
      ReplaceDialog1Find(Sender);
      if Length(TextObj.SelText) > 0 then
      begin
        TextObj.SelText := ReplaceDialog1.ReplaceText;
        Inc(cnt);
      end;
    until not found;
    if cnt > 0 then
      Inc(cnt);
    msg := IntToStr(cnt) + '  replacements made.';
    ShowMessage(PChar(msg));
  end;
end;

procedure TCodeForm.Find1Click(Sender: TObject);
begin
  if TextObj.SelEnd > 0 then
    FindDialog1.FindText := TextObj.SelText;
  FindDialog1.Execute;
end;

procedure TCodeForm.Replace1Click(Sender: TObject);
begin
  if TextObj.SelEnd > 0 then
    ReplaceDialog1.FindText := TextObj.SelText;
  ReplaceDialog1.Execute;
end;

procedure TCodeForm.ColorCode1Click(Sender: TObject);
begin
  docolor := not docolor;
  if docolor then
    ColorCodeAll
  else
    UncolorCodeAll;
end;

procedure TCodeForm.TextObjChange(Sender: TObject);
begin
  if inchange then
    Exit;
  UndoBtn.Enabled := TextObj.CanUndo;
  RedoBtn.Enabled := TextObj.CanRedo;
  changed := True;
  StatusBar.Panels[0].Text := Format('%4d/%d: %3d',
    [TextObj.CaretY + 1, TextObj.Lines.Count, TextObj.CaretX + 1]);
  if TextObj.InsertMode then
    StatusBar.Panels[1].Text := 'INS'
  else
    StatusBar.Panels[1].Text := 'OVR';
  CopyBtn.Enabled := TextObj.SelEnd > 0;
  CutBtn.Enabled := CopyBtn.Enabled;
  PasteBtn.Enabled := Clipboard.HasFormat(CF_TEXT);
  UndoBtn.Enabled := TextObj.CanUndo;
  RedoBtn.Enabled := TextObj.CanRedo;
  ShowFunctionHelp;
end;

procedure TCodeForm.TextObjSelectionChange(Sender: TObject);
begin
  if not inchange then
    ShowFunctionHelp;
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
  ReplaceDialog1.CloseDialog;
  FindDialog1.CloseDialog;
  Application.ProcessMessages;
end;

procedure TCodeForm.FormResize(Sender: TObject);
begin
end;

procedure TCodeForm.Timer1Timer(Sender: TObject);
begin
  PasteBtn.Enabled := Clipboard.HasFormat(CF_TEXT);
  StatusBar.Panels[1].Text := 'OVR';
end;

procedure TCodeForm.HelpBtnClick(Sender: TObject);
begin
  MainForm.Contents1Click(Sender);
end;

procedure TCodeForm.FormKeyPress(Sender: TObject; var Key: Char);
begin
  if Key = #16 then
    ReplaceFunctionHelp;
end;

procedure TCodeForm.HelpListDblClick(Sender: TObject);
begin
  ReplaceFunctionHelp;
end;

end.
