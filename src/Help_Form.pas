unit Help_Form;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ComCtrls, StdCtrls,
  Menus, Spin, PrintersDlgs, Clipbrd,
  RichMemo, Maker_Images;

type
  THelpForm = class(TForm)
    Editor: TRichMemo;
    FontSize: TSpinEdit;
    ToolBar: TToolBar;
    CutButton: TToolButton;
    CopyButton: TToolButton;
    PasteButton: TToolButton;
    ToolButton10: TToolButton;
    FontName: TComboBox;
    ToolButton11: TToolButton;
    BoldButton: TToolButton;
    ItalicButton: TToolButton;
    UnderlineButton: TToolButton;
    ToolButton16: TToolButton;
    LeftAlign: TToolButton;
    CenterAlign: TToolButton;
    RightAlign: TToolButton;
    ToolButton20: TToolButton;
    BulletsButton: TToolButton;
    ToolButton1: TToolButton;
    ToolButton2: TToolButton;
    ColorButton: TToolButton;
    ColorDialog1: TColorDialog;
    PrintBtn: TToolButton;
    MainMenu1: TMainMenu;
    File1: TMenuItem;
    Loadfromafile1: TMenuItem;
    Savetoafile1: TMenuItem;
    N1: TMenuItem;
    Print1: TMenuItem;
    N2: TMenuItem;
    Closesavingchanges1: TMenuItem;
    Edit1: TMenuItem;
    Undo1: TMenuItem;
    N4: TMenuItem;
    Cut1: TMenuItem;
    Copy1: TMenuItem;
    Paste1: TMenuItem;
    N5: TMenuItem;
    Selectall1: TMenuItem;
    N6: TMenuItem;
    Gotoline1: TMenuItem;
    Format1: TMenuItem;
    Font1: TMenuItem;
    N3: TMenuItem;
    Bold1: TMenuItem;
    Italic1: TMenuItem;
    Underline1: TMenuItem;
    N7: TMenuItem;
    Color1: TMenuItem;
    Alignleft1: TMenuItem;
    Aligncenter1: TMenuItem;
    Alignright1: TMenuItem;
    N9: TMenuItem;
    Bulletedlist1: TMenuItem;
    OpenDialog1: TOpenDialog;
    SaveDialog1: TSaveDialog;
    PrintDialog1: TPrintDialog;
    FontDialog1: TFontDialog;
    ToolButton3: TToolButton;
    OKButton: TToolButton;
    ToolButton5: TToolButton;
    BackColorBtn: TToolButton;
    BackgroundColor1: TMenuItem;
    N10: TMenuItem;
    StatusBar1: TStatusBar;
    N8: TMenuItem;
    Options1: TMenuItem;
    OptionsBtn: TToolButton;
    ToolButton6: TToolButton;
    procedure EditorKeyUp(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure EditorMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure EditorSelectionChange(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure Undo1Click(Sender: TObject);
    procedure Cut1Click(Sender: TObject);
    procedure Copy1Click(Sender: TObject);
    procedure Paste1Click(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure BoldButtonClick(Sender: TObject);
    procedure ItalicButtonClick(Sender: TObject);
    procedure Align1Click(Sender: TObject);
    procedure FontNameChange(Sender: TObject);
    procedure UnderlineButtonClick(Sender: TObject);
    procedure BulletsButtonClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure EditorChange(Sender: TObject);
    procedure Color1Click(Sender: TObject);
    procedure FontSizeStrChange(Sender: TObject);
    procedure Selectall1Click(Sender: TObject);
    procedure Gotoline1Click(Sender: TObject);
    procedure Loadfromafile1Click(Sender: TObject);
    procedure Savetoafile1Click(Sender: TObject);
    procedure Closesavingchanges1Click(Sender: TObject);
    procedure Print1Click(Sender: TObject);
    procedure Font1Click(Sender: TObject);
    procedure Bold1Click(Sender: TObject);
    procedure Italic1Click(Sender: TObject);
    procedure Underline1Click(Sender: TObject);
    procedure Bulletedlist1Click(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure BackgroundColor1Click(Sender: TObject);
    procedure Options1Click(Sender: TObject);
  private
    FUpdating: Boolean;
    backup: TMemoryStream;
    oldcolor: TColor;
    changed: Boolean;
    fp: TFontParams;
    procedure GetFontNames;
    procedure UpdateForm;
  public
    { Public declarations }
  end;

var
  HelpForm: THelpForm;

procedure Help_ShowForm(str: TMemoryStream);

implementation

{$R *.lfm}

uses
  Help_Main, Help_Options;

procedure Help_ShowForm(str: TMemoryStream);
begin
  HelpForm.backup := TMemoryStream.Create;
  if str <> nil then
    HelpForm.backup.LoadFromStream(str);
  HelpForm.Editor.Clear;
  HelpForm.backup.Position := 0;
  HelpForm.Editor.LoadRichText(HelpForm.backup);
  HelpForm.backup.Position := 0;
  HelpForm.oldcolor := HelpForm.Editor.Color;
  HelpForm.changed := False;
  HelpForm.ModalResult := mrCancel;
  HelpForm.Show;
end;

procedure THelpForm.GetFontNames;
var
  i: Integer;
begin
  for i := 0 to Screen.Fonts.Count - 1 do
    FontName.Items.Add(Screen.Fonts[i]);
  FontName.Sorted := True;
end;

procedure THelpForm.UpdateForm;
begin
  if Visible then
  begin
    FUpdating := True;
    BoldButton.Down := fsBold in fp.Style;
    ItalicButton.Down := fsItalic in fp.Style;
    UnderlineButton.Down := fsUnderline in fp.Style;
    FontSize.Value := fp.Size;
    FontName.ItemIndex := FontName.Items.IndexOf(fp.Name);
    CopyButton.Enabled := Editor.SelLength > 0;
    CutButton.Enabled := CopyButton.Enabled;
    PasteButton.Enabled := Clipboard.HasFormat(CF_TEXT);
    Bold1.Checked := BoldButton.Down;
    Italic1.Checked := ItalicButton.Down;
    Underline1.Checked := UnderlineButton.Down;
    Bulletedlist1.Checked := BulletsButton.Down;
    Alignleft1.Checked := LeftAlign.Down;
    Aligncenter1.Checked := CenterAlign.Down;
    Alignright1.Checked := RightAlign.Down;
    Undo1.Enabled := Editor.CanUndo;
    Cut1.Enabled := CutButton.Enabled;
    Copy1.Enabled := CopyButton.Enabled;
    Paste1.Enabled := PasteButton.Enabled;
    StatusBar1.Panels[0].Text := IntToStr(Editor.CaretPos.X + 1) + ':';
    StatusBar1.Panels[1].Text := IntToStr(Editor.CaretPos.Y + 1);
    if Editor.CanUndo then
      StatusBar1.Panels[2].Text := 'Modified'
    else
      StatusBar1.Panels[2].Text := '';
    if Editor.CanFocus then
      Editor.SetFocus;
    FUpdating := False;
  end;
end;

procedure THelpForm.Loadfromafile1Click(Sender: TObject);
var
  fs: TFileStream;
begin
  if OpenDialog1.Execute then
  begin
    SaveDialog1.FileName := OpenDialog1.FileName;
    fs := TFileStream.Create(OpenDialog1.FileName, fmOpenRead or fmShareDenyNone);
    try
      Editor.LoadRichText(fs);
    finally
      fs.Free;
    end;
  end;
end;

procedure THelpForm.Savetoafile1Click(Sender: TObject);
var
  fs: TFileStream;
begin
  if SaveDialog1.Execute then
  begin
    fs := TFileStream.Create(SaveDialog1.FileName, fmCreate);
    try
      Editor.SaveRichText(fs);
    finally
      fs.Free;
    end;
  end;
end;

procedure THelpForm.Options1Click(Sender: TObject);
begin
  Help_ShowOptions;
end;

procedure THelpForm.Print1Click(Sender: TObject);
begin
end;

procedure THelpForm.Closesavingchanges1Click(Sender: TObject);
begin
  HelpForm.ModalResult := mrOK;
  HelpForm.Close;
end;

procedure THelpForm.Undo1Click(Sender: TObject);
begin
  Editor.Undo;
  UpdateForm;
end;

procedure THelpForm.Cut1Click(Sender: TObject);
begin
  Editor.CutToClipboard;
  UpdateForm;
end;

procedure THelpForm.Copy1Click(Sender: TObject);
begin
  Editor.CopyToClipboard;
  UpdateForm;
end;

procedure THelpForm.Paste1Click(Sender: TObject);
begin
  Editor.PasteFromClipboard;
  UpdateForm;
end;

procedure THelpForm.Selectall1Click(Sender: TObject);
begin
  Editor.SelectAll;
  UpdateForm;
end;

procedure THelpForm.Gotoline1Click(Sender: TObject);
var
  ln: Integer;
begin
  try
    ln := Editor.CaretPos.Y;
    ln := StrToInt(InputBox('Goto Line', 'line number:', IntToStr(ln)));
  except
    Exit;
  end;
  Editor.CaretPos := Point(0, ln);
  Editor.SelLength := 0;
  UpdateForm;
end;

procedure THelpForm.Font1Click(Sender: TObject);
begin
  FontDialog1.Font.Assign(Editor.Font);
  if FontDialog1.Execute then
  begin
    Editor.Font.Assign(FontDialog1.Font);
    fp.Name := FontDialog1.Font.Name;
    fp.Size := FontDialog1.Font.Size;
    fp.Color := FontDialog1.Font.Color;
    fp.Style := FontDialog1.Font.Style;
    Editor.SetTextAttributes(Editor.SelStart, Editor.SelLength, fp);
    UpdateForm;
  end;
end;

procedure THelpForm.Bold1Click(Sender: TObject);
begin
  BoldButton.Down := not BoldButton.Down;
  BoldButtonClick(Sender);
end;

procedure THelpForm.Italic1Click(Sender: TObject);
begin
  ItalicButton.Down := not ItalicButton.Down;
  ItalicButtonClick(Sender);
end;

procedure THelpForm.Underline1Click(Sender: TObject);
begin
  UnderlineButton.Down := not UnderlineButton.Down;
  UnderlineButtonClick(Sender);
end;

procedure THelpForm.Color1Click(Sender: TObject);
begin
  if FUpdating then Exit;
  ColorDialog1.Color := fp.Color;
  if ColorDialog1.Execute then
  begin
    fp.Color := ColorDialog1.Color;
    Editor.SetTextAttributes(Editor.SelStart, Editor.SelLength, fp);
    UpdateForm;
  end;
end;

procedure THelpForm.BackgroundColor1Click(Sender: TObject);
begin
  ColorDialog1.Color := Editor.Color;
  if ColorDialog1.Execute then
  begin
    Editor.Color := ColorDialog1.Color;
    help_changed := True;
    changed := True;
  end;
end;

procedure THelpForm.Align1Click(Sender: TObject);
begin
  if FUpdating then Exit;
  UpdateForm;
end;

procedure THelpForm.Bulletedlist1Click(Sender: TObject);
begin
  BulletsButton.Down := not BulletsButton.Down;
  BulletsButtonClick(Sender);
end;

procedure THelpForm.BoldButtonClick(Sender: TObject);
begin
  if FUpdating then Exit;
  if BoldButton.Down then
    fp.Style := fp.Style + [fsBold]
  else
    fp.Style := fp.Style - [fsBold];
  Editor.SetTextAttributes(Editor.SelStart, Editor.SelLength, fp);
  UpdateForm;
end;

procedure THelpForm.ItalicButtonClick(Sender: TObject);
begin
  if FUpdating then Exit;
  if ItalicButton.Down then
    fp.Style := fp.Style + [fsItalic]
  else
    fp.Style := fp.Style - [fsItalic];
  Editor.SetTextAttributes(Editor.SelStart, Editor.SelLength, fp);
  UpdateForm;
end;

procedure THelpForm.UnderlineButtonClick(Sender: TObject);
begin
  if FUpdating then Exit;
  if UnderlineButton.Down then
    fp.Style := fp.Style + [fsUnderline]
  else
    fp.Style := fp.Style - [fsUnderline];
  Editor.SetTextAttributes(Editor.SelStart, Editor.SelLength, fp);
  UpdateForm;
end;

procedure THelpForm.FontNameChange(Sender: TObject);
begin
  if FUpdating then Exit;
  if FontName.ItemIndex >= 0 then
  begin
    fp.Name := FontName.Items[FontName.ItemIndex];
    Editor.SetTextAttributes(Editor.SelStart, Editor.SelLength, fp);
    UpdateForm;
  end;
end;

procedure THelpForm.FontSizeStrChange(Sender: TObject);
begin
  if FUpdating then Exit;
  fp.Size := FontSize.Value;
  Editor.SetTextAttributes(Editor.SelStart, Editor.SelLength, fp);
  UpdateForm;
end;

procedure THelpForm.BulletsButtonClick(Sender: TObject);
begin
  if FUpdating then Exit;
  UpdateForm;
end;

procedure THelpForm.EditorSelectionChange(Sender: TObject);
begin
  UpdateForm;
end;

procedure THelpForm.EditorKeyUp(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  UpdateForm;
end;

procedure THelpForm.EditorMouseUp(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  UpdateForm;
end;

procedure THelpForm.EditorChange(Sender: TObject);
begin
  help_changed := True;
  changed := True;
  Undo1.Enabled := Editor.CanUndo;
  UpdateForm;
end;

procedure THelpForm.FormCreate(Sender: TObject);
begin
  GetFontNames;
  Editor.HandleNeeded;
end;

procedure THelpForm.FormShow(Sender: TObject);
begin
  if Editor.GetTextAttributes(Editor.SelStart, fp) then
  begin
    fp.Name := Editor.Font.Name;
    Editor.SetTextAttributes(Editor.SelStart, Editor.SelLength, fp);
    UpdateForm;
  end;
end;

procedure THelpForm.FormResize(Sender: TObject);
begin
  UpdateForm;
end;

procedure THelpForm.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
var
  res: Integer;
begin
  if (ModalResult <> mrOK) and changed then
  begin
    res := MessageDlg('Save changes in game information?', mtConfirmation,
      [mbYes, mbNo, mbCancel], 0);
    if res = mrCancel then
    begin
      CanClose := False;
      Exit;
    end;
    if res = mrNo then
    begin
      backup.Position := 0;
      Editor.LoadRichText(backup);
      Editor.Color := oldcolor;
    end;
  end;
  backup.Free;
  if helpopt_data <> nil then
    helpopt_data.Free;
  helpopt_data := TMemoryStream.Create;
  if Length(HelpForm.Editor.Lines.Text) > 0 then
    HelpForm.Editor.SaveRichText(helpopt_data);
  CanClose := True;
end;

end.
