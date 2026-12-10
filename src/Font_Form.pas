unit Font_Form;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,
  Spin, Font_Class;

type
  TFontForm = class(TForm)
    OKBtn: TButton;
    Label2: TLabel;
    NameEdit: TEdit;
    Label1: TLabel;
    Label3: TLabel;
    FontList: TComboBox;
    BoldCheck: TCheckBox;
    ItalicCheck: TCheckBox;
    GroupBox1: TGroupBox;
    Label4: TLabel;
    NormalBtn: TButton;
    AllBtn: TButton;
    ExamplePanel: TPanel;
    DigitsBtn: TButton;
    LettersBtn: TButton;
    SizeValue: TSpinEdit;
    FirstValue: TSpinEdit;
    LastValue: TSpinEdit;
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure OKBtnClick(Sender: TObject);
    procedure NameEditChange(Sender: TObject);
    procedure FontListChange(Sender: TObject);
    procedure SizeValueChange(Sender: TObject);
    procedure BoldCheckClick(Sender: TObject);
    procedure ItalicCheckClick(Sender: TObject);
    procedure FirstValueChange(Sender: TObject);
    procedure LastValueChange(Sender: TObject);
    procedure NormalBtnClick(Sender: TObject);
    procedure AllBtnClick(Sender: TObject);
    procedure DigitsBtnClick(Sender: TObject);
    procedure LettersBtnClick(Sender: TObject);
  private
    thefont: CFont;
    backup: CFont;
    backupname: string;
    changed: Boolean;
    theindex: Integer;
    procedure FillInForm;
  public
  end;

function Font_ShowForm(ind: Integer): TFontForm;

implementation

uses
  Font_Main, Maker_Form, Resource_Tree;

{$R *.lfm}

function Font_ShowForm(ind: Integer): TFontForm;
var
  i: Integer;
begin
  Result := TFontForm.Create(nil);
  MainForm.CorrectMDIPosition(Result);
  Result.thefont := Font_Data(ind);
  Result.theindex := ind;
  Result.backup := CFont.Create;
  Result.backup.Assign(Result.thefont);
  Result.backupname := Font_Name(ind);
  Result.changed := False;
  for i := 0 to Screen.Fonts.Count - 1 do
    Result.FontList.Items.Add(Screen.Fonts[i]);
  Result.FillInForm;
  Result.ModalResult := mrCancel;
  Result.BringToFront;
end;

procedure TFontForm.FillInForm;
var
  ind: Integer;
  fnt: TFont;
begin
  NameEdit.Text := Font_Name(theindex);
  ind := FontList.Items.IndexOf(thefont.name);
  if ind < 0 then
  begin
    thefont.name := 'Arial';
    ind := FontList.Items.IndexOf(thefont.name);
  end;
  if (ind < 0) and (FontList.Items.Count > 0) then
  begin
    thefont.name := FontList.Items[0];
    ind := 0;
  end;
  FontList.ItemIndex := ind;
  SizeValue.Value := thefont.size;
  BoldCheck.Checked := thefont.bold;
  ItalicCheck.Checked := thefont.italic;
  FirstValue.Value := thefont.first;
  LastValue.Value := thefont.last;
  fnt := thefont.GetFont;
  ExamplePanel.Font := fnt;
  fnt.Free;
end;

procedure TFontForm.NameEditChange(Sender: TObject);
begin
  if Font_Name(theindex) <> NameEdit.Text then
  begin
    Font_SetName(theindex, NameEdit.Text);
    ResourceTree_Repaint;
    Font_Changed := True;
    changed := True;
  end;
end;

procedure TFontForm.FontListChange(Sender: TObject);
var
  fnt: TFont;
begin
  if (FontList.ItemIndex >= 0) and (thefont.name <> FontList.Items[FontList.ItemIndex]) then
  begin
    thefont.name := FontList.Items[FontList.ItemIndex];
    Font_Changed := True;
    changed := True;
    fnt := thefont.GetFont;
    ExamplePanel.Font := fnt;
    fnt.Free;
  end;
end;

procedure TFontForm.SizeValueChange(Sender: TObject);
var
  fnt: TFont;
begin
  if SizeValue.Value <> thefont.size then
  begin
    thefont.size := SizeValue.Value;
    Font_Changed := True;
    changed := True;
    fnt := thefont.GetFont;
    ExamplePanel.Font := fnt;
    fnt.Free;
  end;
end;

procedure TFontForm.BoldCheckClick(Sender: TObject);
var
  fnt: TFont;
begin
  if BoldCheck.Checked <> thefont.bold then
  begin
    thefont.bold := BoldCheck.Checked;
    Font_Changed := True;
    changed := True;
    fnt := thefont.GetFont;
    ExamplePanel.Font := fnt;
    fnt.Free;
  end;
end;

procedure TFontForm.ItalicCheckClick(Sender: TObject);
var
  fnt: TFont;
begin
  if ItalicCheck.Checked <> thefont.italic then
  begin
    thefont.italic := ItalicCheck.Checked;
    Font_Changed := True;
    changed := True;
    fnt := thefont.GetFont;
    ExamplePanel.Font := fnt;
    fnt.Free;
  end;
end;

procedure TFontForm.FirstValueChange(Sender: TObject);
begin
  if FirstValue.Value <> thefont.first then
  begin
    thefont.first := FirstValue.Value;
    Font_Changed := True;
    changed := True;
    if LastValue.Value < FirstValue.Value then
      LastValue.Value := FirstValue.Value;
  end;
end;

procedure TFontForm.LastValueChange(Sender: TObject);
begin
  if LastValue.Value <> thefont.last then
  begin
    thefont.last := LastValue.Value;
    Font_Changed := True;
    changed := True;
    if FirstValue.Value > LastValue.Value then
      FirstValue.Value := LastValue.Value;
  end;
end;

procedure TFontForm.NormalBtnClick(Sender: TObject);
begin
  FirstValue.Value := 32;
  LastValue.Value := 127;
end;

procedure TFontForm.AllBtnClick(Sender: TObject);
begin
  FirstValue.Value := 0;
  LastValue.Value := 255;
end;

procedure TFontForm.DigitsBtnClick(Sender: TObject);
begin
  FirstValue.Value := 48;
  LastValue.Value := 57;
end;

procedure TFontForm.LettersBtnClick(Sender: TObject);
begin
  FirstValue.Value := 65;
  LastValue.Value := 122;
end;

procedure TFontForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
var
  res: Integer;
begin
  if changed and Font_Changed and (ModalResult <> mrOk) then
  begin
    res := MessageDlg('Save the changes to ' + Font_Name(theindex) + '?',
      mtWarning, [mbYes, mbNo, mbCancel], 0);
    if res = mrCancel then
    begin
      CloseAction := caNone;
      Exit;
    end;
    if res = mrNo then
    begin
      thefont.Assign(backup);
      Font_SetName(theindex, backupname);
    end;
  end;
  CloseAction := caFree;
  backup.Free;
  Font_Properties_Closed(theindex);
end;

procedure TFontForm.OKBtnClick(Sender: TObject);
begin
  ModalResult := mrOk;
  Close;
end;

end.
