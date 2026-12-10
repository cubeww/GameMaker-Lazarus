unit Script_Form;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ComCtrls, ExtCtrls,
  StdCtrls, Menus, PrintersDlgs, SynEdit, SynHighlighterCpp, SynHighligherGML,
  Script_Class;

type
  TScriptForm = class(TForm)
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
    PrintDialog1: TPrintDialog;
    ReplaceBtn: TToolButton;
    FindBtn: TToolButton;
    UndoBtn: TToolButton;
    ToolButton4: TToolButton;
    Timer1: TTimer;
    Label2: TLabel;
    NameEdit: TEdit;
    FindDialog1: TFindDialog;
    ReplaceDialog1: TReplaceDialog;
    EditMenu: TPopupMenu;
    Undo1: TMenuItem;
    N1: TMenuItem;
    Cut1: TMenuItem;
    Copy1: TMenuItem;
    Paste1: TMenuItem;
    Delete1: TMenuItem;
    SelectAll1: TMenuItem;
    N2: TMenuItem;
    GotoLine1: TMenuItem;
    Find1: TMenuItem;
    Replace1: TMenuItem;
    SearchAgain1: TMenuItem;
    N3: TMenuItem;
    LoadfromFile1: TMenuItem;
    SavetoFile1: TMenuItem;
    Print1: TMenuItem;
    N4: TMenuItem;
    ColorCode1: TMenuItem;
    RedoBtn: TToolButton;
    Redo1: TMenuItem;
    N5: TMenuItem;
    ResourceProperties1: TMenuItem;
    StatusBar: TStatusBar;
    Panel1: TPanel;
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
    procedure NameEditChange(Sender: TObject);
    procedure GotoLine1Click(Sender: TObject);
    procedure Find1Click(Sender: TObject);
    procedure Replace1Click(Sender: TObject);
    procedure EditMenuPopup(Sender: TObject);
    procedure FindDialog1Find(Sender: TObject);
    procedure ReplaceDialog1Replace(Sender: TObject);
    procedure ReplaceDialog1Find(Sender: TObject);
    procedure SelectAll1Click(Sender: TObject);
    procedure Delete1Click(Sender: TObject);
    procedure ColorCode1Click(Sender: TObject);
    procedure RedoBtnClick(Sender: TObject);
    procedure ResourceProperties1Click(Sender: TObject);
    procedure HelpListDblClick(Sender: TObject);
    procedure FormKeyPress(Sender: TObject; var Key: Char);
  private
    thescript: CScript;
    origscript: CScript;
    origname: string;
    changed: Boolean;
    theindex: Integer;
    inchange: Boolean;
    docolor: Boolean;
    oldcolor: Boolean;
    procedure FillInForm;
    procedure ColorCodeAll;
    procedure UncolorCodeAll;
    procedure InitFunctionHelp;
    procedure ShowFunctionHelp;
    procedure ReplaceFunctionHelp;
  public
    { Public declarations }
  end;

function Script_ShowForm(ind: Integer): TScriptForm;

implementation

uses
  Clipbrd, Support_SynEditUtils, Support_TextProcessing, Support_ValuesDialog,
  Code_Check, Code_Help, Action_Code, Maker_Preferences, Maker_Form,
  Maker_Images, Resource_Tree, Script_Main, Object_Main, Sprite_Main,
  Sound_Main, Background_Main, Path_Main, Font_Main, TimeLine_Main, Room_Main;

{$R *.lfm}

function Script_ShowForm(ind: Integer): TScriptForm;
begin
  Result := TScriptForm.Create(nil);
  Result.thescript := Script_Data(ind);
  Result.theindex := ind;
  Result.origscript := CScript.Create;
  Result.origscript.Assign(Result.thescript);
  Result.origname := Script_Name(ind);
  Result.changed := False;
  Result.inchange := False;
  Result.docolor := pref_colorcode;
  Result.oldcolor := pref_colorcode;
  Result.SynGMLSyn1 := TSynGMLSyn.Create(Result);
  Result.TextObj.Highlighter := Result.SynGMLSyn1;
  Result.SynGMLSyn1.InvalidAttri.Foreground := pref_colors[0];
  Result.SynGMLSyn1.KeyAttri.Foreground := pref_colors[1];
  Result.SynGMLSyn1.CommentAttri.Foreground := pref_colors[2];
  Result.SynGMLSyn1.ObjectAttri.Foreground := pref_colors[3];
  Result.SynGMLSyn1.RoomAttri.Foreground := pref_colors[3];
  Result.SynGMLSyn1.SpriteAttri.Foreground := pref_colors[5];
  Result.SynGMLSyn1.SoundAttri.Foreground := pref_colors[6];
  Result.SynGMLSyn1.BackgroundAttri.Foreground := pref_colors[7];
  Result.SynGMLSyn1.ScriptAttri.Foreground := pref_colors[8];
  Result.SynGMLSyn1.LVariableAttri.Foreground := pref_colors[9];
  Result.SynGMLSyn1.GVariableAttri.Foreground := pref_colors[10];
  Result.SynGMLSyn1.FunctionAttri.Foreground := pref_colors[11];
  Result.SynGMLSyn1.ConstantAttri.Foreground := pref_colors[12];
  Result.SynGMLSyn1.PathAttri.Foreground := pref_colors[13];
  Result.SynGMLSyn1.FontAttri.Foreground := pref_colors[14];
  Result.SynGMLSyn1.TimelineAttri.Foreground := pref_colors[15];
  Result.FillInForm;
  MainForm.CorrectMDIPosition(Result);
  Result.ModalResult := mrCancel;
  Result.BringToFront;
end;

procedure TScriptForm.FillInForm;
begin
  NameEdit.Text := Script_Name(theindex);
  inchange := True;
  TextObj.Font.Name := pref_fontname;
  TextObj.Font.Size := pref_fontsize;
  TextObj.Text := thescript.script;
  TextObj.ClearUndo;
  inchange := False;
  ColorCodeAll;
  InitFunctionHelp;
  ShowFunctionHelp;
end;

procedure TScriptForm.NameEditChange(Sender: TObject);
begin
  if NameEdit.Text <> Script_Name(theindex) then
  begin
    Script_SetName(theindex, NameEdit.Text);
    ResourceTree_Repaint;
    Script_Changed := True;
    changed := True;
  end;
end;

procedure TScriptForm.ColorCodeAll;
begin
  if docolor then
  begin
    inchange := True;
    ActiveControl := nil;
    ActiveControl := TextObj;
    inchange := False;
  end;
end;

procedure TScriptForm.UncolorCodeAll;
begin
  inchange := True;
  ActiveControl := nil;
  ActiveControl := TextObj;
  inchange := False;
end;

procedure TScriptForm.InitFunctionHelp;
begin
  HelpList.Visible := pref_functionhelp;
  HelpSplitter.Visible := pref_functionhelp;
  HelpList.Items.Clear;
end;

procedure TScriptForm.ShowFunctionHelp;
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

procedure TScriptForm.ReplaceFunctionHelp;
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
    TextObjSelectionChange(nil);
    TextObjChange(nil);
    TextObj.SetFocus;
  end;
end;

procedure TScriptForm.OKBtnClick(Sender: TObject);
begin
  ModalResult := mrOK;
  Close;
end;

procedure TScriptForm.FormCreate(Sender: TObject);
begin
  SetSystemKeystrokes(TextObj);
end;

procedure TScriptForm.LoadBtnClick(Sender: TObject);
begin
  if OpenDialog1.Execute then
  begin
    SaveDialog1.FileName := OpenDialog1.FileName;
    TextObj.Lines.LoadFromFile(OpenDialog1.FileName);
    ColorCodeAll;
  end;
end;

procedure TScriptForm.SaveBtnClick(Sender: TObject);
begin
  if SaveDialog1.Execute then
    TextObj.Lines.SaveToFile(SaveDialog1.FileName);
end;

procedure TScriptForm.PrintBtnClick(Sender: TObject);
begin
  if (PrintDialog1 <> nil) and PrintDialog1.Execute then
  begin
  end;
end;

procedure TScriptForm.UndoBtnClick(Sender: TObject);
begin
  TextObj.Undo;
end;

procedure TScriptForm.RedoBtnClick(Sender: TObject);
begin
  TextObj.Redo;
end;

procedure TScriptForm.CutBtnClick(Sender: TObject);
begin
  TextObj.CutToClipboard;
end;

procedure TScriptForm.CopyBtnClick(Sender: TObject);
begin
  TextObj.CopyToClipboard;
end;

procedure TScriptForm.PasteBtnClick(Sender: TObject);
var
  s: string;
begin
  if Clipboard.HasFormat(CF_TEXT) then
  begin
    s := Clipboard.AsText;
    Clipboard.AsText := s;
    TextObj.PasteFromClipboard;
  end;
end;

procedure TScriptForm.CheckBtnClick(Sender: TObject);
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
    TextObj.SelStart := pos;
    TextObj.SelEnd := pos + Length(TextObj.Lines[code_error_line - 1]);
    TextObj.CaretX := code_error_position;
    TextObj.CaretY := code_error_line;
    TextObj.SetFocus;
  end;
end;

procedure TScriptForm.EditMenuPopup(Sender: TObject);
begin
  Undo1.Enabled := TextObj.CanUndo;
  Redo1.Enabled := TextObj.CanRedo;
  Copy1.Enabled := TextObj.SelEnd > 0;
  Delete1.Enabled := Copy1.Enabled;
  Cut1.Enabled := Copy1.Enabled;
  Paste1.Enabled := Clipboard.HasFormat(CF_TEXT);
  ColorCode1.Checked := docolor;
end;

procedure TScriptForm.Delete1Click(Sender: TObject);
begin
  TextObj.ClearSelection;
end;

procedure TScriptForm.SelectAll1Click(Sender: TObject);
begin
  TextObj.SelectAll;
end;

procedure TScriptForm.GotoLine1Click(Sender: TObject);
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

procedure TScriptForm.ReplaceDialog1Find(Sender: TObject);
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

procedure TScriptForm.FindDialog1Find(Sender: TObject);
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

procedure TScriptForm.ReplaceDialog1Replace(Sender: TObject);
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

procedure TScriptForm.Find1Click(Sender: TObject);
begin
  if TextObj.SelAvail then
    FindDialog1.FindText := TextObj.SelText;
  FindDialog1.Execute;
end;

procedure TScriptForm.Replace1Click(Sender: TObject);
begin
  if TextObj.SelAvail then
    ReplaceDialog1.FindText := TextObj.SelText;
  ReplaceDialog1.Execute;
end;

procedure TScriptForm.ColorCode1Click(Sender: TObject);
begin
  docolor := not docolor;
  if docolor then
    ColorCodeAll
  else
    UncolorCodeAll;
end;

procedure TScriptForm.ResourceProperties1Click(Sender: TObject);
var
  pos, ind: Integer;
  str: string;
begin
  str := '';
  pos := TextObj.SelStart;
  while (pos > 0) and
    (((TextObj.Text[pos] >= 'a') and (TextObj.Text[pos] <= 'z')) or
     ((TextObj.Text[pos] >= 'A') and (TextObj.Text[pos] <= 'Z')) or
     ((TextObj.Text[pos] >= '0') and (TextObj.Text[pos] <= '9')) or
     (TextObj.Text[pos] = '_')) do
    Dec(pos);
  Inc(pos);
  while (pos <= Length(TextObj.Text)) and
    (((TextObj.Text[pos] >= 'a') and (TextObj.Text[pos] <= 'z')) or
     ((TextObj.Text[pos] >= 'A') and (TextObj.Text[pos] <= 'Z')) or
     ((TextObj.Text[pos] >= '0') and (TextObj.Text[pos] <= '9')) or
     (TextObj.Text[pos] = '_')) do
  begin
    str := str + TextObj.Text[pos];
    Inc(pos);
  end;
  ind := Script_Find(str);
  if ind >= 0 then
    Script_EditProperties(ind)
  else
  begin
    ind := Object_Find(str);
    if ind >= 0 then
      Object_EditProperties(ind)
    else
    begin
      ind := Sprite_Find(str);
      if ind >= 0 then
        Sprite_EditProperties(ind)
      else
      begin
        ind := Sound_Find(str);
        if ind >= 0 then
          Sound_EditProperties(ind)
        else
        begin
          ind := Background_Find(str);
          if ind >= 0 then
            Background_EditProperties(ind)
          else
          begin
            ind := Path_Find(str);
            if ind >= 0 then
              Path_EditProperties(ind)
            else
            begin
              ind := Font_Find(str);
              if ind >= 0 then
                Font_EditProperties(ind)
              else
              begin
                ind := TimeLine_Find(str);
                if ind >= 0 then
                  TimeLine_EditProperties(ind)
                else
                begin
                  ind := Room_Find(str);
                  if ind >= 0 then
                    Room_EditProperties(ind);
                end;
              end;
            end;
          end;
        end;
      end;
    end;
  end;
end;

procedure TScriptForm.TextObjChange(Sender: TObject);
begin
  if inchange then
    Exit;
  UndoBtn.Enabled := TextObj.CanUndo;
  RedoBtn.Enabled := TextObj.CanRedo;
  thescript.script := TextObj.Text;
  Script_Changed := True;
  changed := True;
  StatusBar.Panels[0].Text := Format('%4d/%d: %3d',
    [TextObj.CaretY + 1, TextObj.Lines.Count, TextObj.CaretX + 1]);
  if TextObj.InsertMode then
    StatusBar.Panels[1].Text := 'INS'
  else
    StatusBar.Panels[1].Text := 'OVR';
  CopyBtn.Enabled := TextObj.SelAvail;
  CutBtn.Enabled := CopyBtn.Enabled;
  PasteBtn.Enabled := Clipboard.HasFormat(CF_TEXT);
  UndoBtn.Enabled := TextObj.CanUndo;
  RedoBtn.Enabled := TextObj.CanRedo;
  ShowFunctionHelp;
end;

procedure TScriptForm.TextObjSelectionChange(Sender: TObject);
begin
  if not inchange then
  begin
    if TextObj.InsertMode then
      StatusBar.Panels[1].Text := 'INS'
    else
      StatusBar.Panels[1].Text := 'OVR';
    ShowFunctionHelp;
  end;
end;

procedure TScriptForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
var
  res: Integer;
begin
  if changed and Script_Changed and (ModalResult <> mrOK) then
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
      thescript.Assign(origscript);
      Script_SetName(theindex, origname);
    end;
  end;
  ReplaceDialog1.CloseDialog;
  FindDialog1.CloseDialog;
  Application.ProcessMessages;
  CloseAction := caFree;
  origscript.Free;
  Script_Properties_Closed(theindex);
end;

procedure TScriptForm.FormResize(Sender: TObject);
begin
end;

procedure TScriptForm.Timer1Timer(Sender: TObject);
var
  f: TFont;
begin
  if (TextObj.Font.Name <> pref_fontname) or (TextObj.Font.Size <> pref_fontsize) then
  begin
    inchange := True;
    f := TFont.Create;
    f.Name := pref_fontname;
    f.Size := pref_fontsize;
    TextObj.Font.Assign(f);
    f.Free;
    inchange := False;
  end;
  if oldcolor <> pref_colorcode then
  begin
    oldcolor := pref_colorcode;
    docolor := pref_colorcode;
    if docolor then
      ColorCodeAll
    else
      UncolorCodeAll;
  end;
  StatusBar.Panels[0].Text := Format('%4d/%d: %3d',
    [TextObj.CaretY + 1, TextObj.Lines.Count, TextObj.CaretX + 1]);
  if TextObj.InsertMode then
    StatusBar.Panels[1].Text := 'INS'
  else
    StatusBar.Panels[1].Text := 'OVR';
  CopyBtn.Enabled := TextObj.SelAvail;
  CutBtn.Enabled := CopyBtn.Enabled;
  PasteBtn.Enabled := Clipboard.HasFormat(CF_TEXT);
  UndoBtn.Enabled := TextObj.CanUndo;
  RedoBtn.Enabled := TextObj.CanRedo;
end;

procedure TScriptForm.HelpListDblClick(Sender: TObject);
begin
  ReplaceFunctionHelp;
end;

procedure TScriptForm.FormKeyPress(Sender: TObject; var Key: Char);
begin
  if Key = #16 then
    ReplaceFunctionHelp;
end;

end.
