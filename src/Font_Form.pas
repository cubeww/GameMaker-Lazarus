unit Font_Form;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,
  Buttons, MOcomponents,
  Font_Class;

type
  TFontForm = class(TForm)
    OKBtn: TBitBtn;
    Label2: TLabel;
    NameEdit: TEdit;
    Label1: TLabel;
    Label3: TLabel;
    FontList: TComboBox;
    SizeValue: TValueEdit;
    BoldCheck: TCheckBox;
    ItalicCheck: TCheckBox;
    GroupBox1: TGroupBox;
    Label4: TLabel;
    FirstValue: TValueEdit;
    LastValue: TValueEdit;
    NormalBtn: TButton;
    AllBtn: TButton;
    DigitsBtn: TButton;
    LettersBtn: TButton;
    Label5: TLabel;
    CharsetCombo: TComboBox;
    Memo1: TMemo;
    ExamplePanel: TMemo;
    CharsetName: TLabel;
    AntiAliasCombo: TComboBox;
    Label6: TLabel;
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
    procedure CharsetComboChange(Sender: TObject);
    procedure Memo1Change(Sender: TObject);
    procedure AntiAliasComboChange(Sender: TObject);
  private
    thefont: CFont;
    backup: CFont;
    backupname: string;
    changed: Boolean;
    theindex: Integer;
    procedure FillInForm;
    procedure UpdatePreviewFont;
  public
    { Public declarations }
  end;

function Font_ShowForm(ind: Integer): TFontForm;

implementation

uses
  {$IFDEF WINDOWS}
  Windows,
  {$ENDIF}
  Font_Main, Maker_Preferences, Maker_Form, Resource_Tree;

{$R *.lfm}

{$IFDEF WINDOWS}
function EnumTrueTypeFontsProc(var LogFont: TLogFontW; var TextMetric: TTextMetricW;
  FontType: DWORD; Data: LPARAM): Integer; stdcall;
var
  sl: TStringList;
  face: string;
begin
  if (FontType <> DEVICE_FONTTYPE) and (FontType <> RASTER_FONTTYPE) then
  begin
    sl := TStringList(Data);
    face := UTF8Encode(UnicodeString(PWideChar(@LogFont.lfFaceName[0])));
    if (face <> '') and (sl.IndexOf(face) < 0) then
      sl.Add(face);
  end;
  Result := 1;
end;
{$ENDIF}

function GetAvailableFonts: TStringList;
{$IFDEF WINDOWS}
var
  dc: HDC;
{$ENDIF}
begin
  Result := TStringList.Create;
  {$IFDEF WINDOWS}
  dc := GetDC(0);
  try
    EnumFontsW(dc, nil, @EnumTrueTypeFontsProc, LPARAM(Result));
  finally
    ReleaseDC(0, dc);
  end;
  Result.Sort;
  {$ELSE}
  Result.Assign(Screen.Fonts);
  Result.Sort;
  {$ENDIF}
end;

function CharsetIndexToDisplayName(idx: Integer): string;
begin
  case idx of
    0:  Result := 'Western Europe';
    2:  Result := 'Eastern Europe';
    3:  Result := 'Cyrillic';
    4:  Result := 'Symbol';
    5:  Result := 'Japanese';
    6:  Result := 'Korean (Hangul)';
    7:  Result := 'Chinese (Simplified)';
    8:  Result := 'Chinese (Traditionel)';
    9:  Result := 'Korean (Johab)';
    10: Result := 'Hebrew';
    11: Result := 'Arabic';
    12: Result := 'Greek';
    13: Result := 'Turkish';
    14: Result := 'Vietnamese';
    15: Result := 'Thai';
    16: Result := 'Mac';
    17: Result := 'Baltic';
    18: Result := 'OEM';
  else
    Result := 'Machine Default';
  end;
end;

function CharsetIndexToCode(idx: Integer): Integer;
begin
  case idx of
    0:  Result := 0;
    1:  Result := 1;
    2:  Result := 238;
    3:  Result := 204;
    4:  Result := 2;
    5:  Result := 128;
    6:  Result := 129;
    7:  Result := 134;
    8:  Result := 136;
    9:  Result := 130;
    10: Result := 177;
    11: Result := 178;
    12: Result := 161;
    13: Result := 162;
    14: Result := 163;
    15: Result := 222;
    16: Result := 77;
    17: Result := 186;
    18: Result := 255;
  else
    Result := 1;
  end;
end;

function CharsetCodeToIndex(cs: Integer): Integer;
begin
  case cs of
    0:   Result := 0;
    1:   Result := 1;
    2:   Result := 4;
    77:  Result := 16;
    128: Result := 5;
    129: Result := 6;
    130: Result := 9;
    134: Result := 7;
    136: Result := 8;
    161: Result := 12;
    162: Result := 13;
    163: Result := 14;
    177: Result := 10;
    178: Result := 11;
    186: Result := 17;
    204: Result := 3;
    222: Result := 15;
    238: Result := 2;
    255: Result := 18;
  else
    Result := 1;
  end;
end;

function Font_ShowForm(ind: Integer): TFontForm;
var
  fonts: TStringList;
begin
  Result := TFontForm.Create(nil);
  if MainForm <> nil then
    MainForm.CorrectMDIPosition(Result);
  Result.thefont := Font_Data(ind);
  Result.theindex := ind;
  Result.backup := CFont.Create;
  Result.backup.Assign(Result.thefont);
  Result.backupname := Font_Name(ind);
  Result.changed := False;
  fonts := GetAvailableFonts;
  try
    Result.FontList.Items.Assign(fonts);
  finally
    fonts.Free;
  end;
  Result.FillInForm;
  Result.ModalResult := mrCancel;
  if pref_fonttext <> '' then
  begin
    Result.Memo1.Text := pref_fonttext;
    Result.ExamplePanel.Text := pref_fonttext;
  end;
end;

procedure TFontForm.UpdatePreviewFont;
var
  fnt: TFont;
begin
  fnt := thefont.GetFont;
  try
    ExamplePanel.Font.Assign(fnt);
  finally
    fnt.Free;
  end;
end;

procedure TFontForm.FillInForm;
var
  ind: Integer;
begin
  NameEdit.Text := Font_Name(theindex);
  Caption := 'Font Properties: ' + NameEdit.Text;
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
  UpdatePreviewFont;
  CharsetCombo.ItemIndex := CharsetCodeToIndex(thefont.charset);
  CharsetName.Caption := CharsetIndexToDisplayName(CharsetCombo.ItemIndex);
  if (thefont.aa >= 0) and (thefont.aa < AntiAliasCombo.Items.Count) then
    AntiAliasCombo.ItemIndex := thefont.aa
  else
    AntiAliasCombo.ItemIndex := 3;
end;

procedure TFontForm.NameEditChange(Sender: TObject);
begin
  if Font_Name(theindex) <> NameEdit.Text then
  begin
    Caption := 'Font Properties: ' + NameEdit.Text;
    Font_SetName(theindex, NameEdit.Text);
    ResourceTree_Repaint;
    Font_SetChanged(theindex);
    changed := True;
  end;
end;

procedure TFontForm.FontListChange(Sender: TObject);
begin
  if (FontList.ItemIndex >= 0) and
     (thefont.name <> FontList.Items[FontList.ItemIndex]) then
  begin
    thefont.name := FontList.Items[FontList.ItemIndex];
    Font_SetChanged(theindex);
    changed := True;
    UpdatePreviewFont;
  end;
end;

procedure TFontForm.CharsetComboChange(Sender: TObject);
begin
  thefont.charset := CharsetIndexToCode(CharsetCombo.ItemIndex);
  Memo1Change(Sender);
  Font_SetChanged(theindex);
  changed := True;
  UpdatePreviewFont;
  ExamplePanel.Font.CharSet := TFontCharSet(thefont.charset);
  CharsetName.Caption := CharsetIndexToDisplayName(CharsetCombo.ItemIndex);
end;

procedure TFontForm.SizeValueChange(Sender: TObject);
begin
  if SizeValue.Value <> thefont.size then
  begin
    thefont.size := SizeValue.Value;
    Font_SetChanged(theindex);
    changed := True;
    UpdatePreviewFont;
  end;
end;

procedure TFontForm.AntiAliasComboChange(Sender: TObject);
begin
  if (AntiAliasCombo.ItemIndex >= 0) and (AntiAliasCombo.ItemIndex <> thefont.aa) then
  begin
    thefont.aa := AntiAliasCombo.ItemIndex;
    Font_SetChanged(theindex);
    changed := True;
    UpdatePreviewFont;
  end;
end;

procedure TFontForm.BoldCheckClick(Sender: TObject);
begin
  if BoldCheck.Checked <> thefont.bold then
  begin
    thefont.bold := BoldCheck.Checked;
    Font_SetChanged(theindex);
    changed := True;
    UpdatePreviewFont;
  end;
end;

procedure TFontForm.ItalicCheckClick(Sender: TObject);
begin
  if ItalicCheck.Checked <> thefont.italic then
  begin
    thefont.italic := ItalicCheck.Checked;
    Font_SetChanged(theindex);
    changed := True;
    UpdatePreviewFont;
  end;
end;

procedure TFontForm.FirstValueChange(Sender: TObject);
begin
  if FirstValue.Value <> thefont.first then
  begin
    thefont.first := FirstValue.Value;
    Font_SetChanged(theindex);
    changed := True;
  end;
end;

procedure TFontForm.LastValueChange(Sender: TObject);
begin
  if LastValue.Value <> thefont.last then
  begin
    thefont.last := LastValue.Value;
    Font_SetChanged(theindex);
    changed := True;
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

procedure TFontForm.Memo1Change(Sender: TObject);
var
  sl: TStringList;
  i: Integer;
begin
  pref_fonttext := Memo1.Text;
  sl := TStringList.Create;
  try
    for i := 0 to Memo1.Lines.Count - 1 do
      sl.Add(Font_ConvertToCharset(Memo1.Lines[i], thefont));
    ExamplePanel.Lines.Clear;
    ExamplePanel.Lines.AddStrings(sl);
  finally
    sl.Free;
  end;
end;

procedure TFontForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
var
  res: Integer;
begin
  if changed and pref_warning and (ModalResult <> mrOk) then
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
