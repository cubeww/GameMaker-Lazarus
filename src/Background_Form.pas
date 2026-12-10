unit Background_Form;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, StdCtrls,
  Spin, ExtDlgs,
  Background_Class;

type
  TBackgroundForm = class(TForm)
    Panel1: TPanel;
    OKBtn: TButton;
    ScrollBox1: TScrollBox;
    BackgroundImage: TImage;
    OpenPictureDialog1: TOpenPictureDialog;
    NameEdit: TEdit;
    NameLabel: TLabel;
    TileWidthValue: TSpinEdit;
    TileHeightValue: TSpinEdit;
    TileXoffValue: TSpinEdit;
    TileYoffValue: TSpinEdit;
    TileHSepValue: TSpinEdit;
    TileVSepValue: TSpinEdit;
    WidthLabel: TLabel;
    HeightLabel: TLabel;
    FileBtn: TButton;
    TransparentCheck: TCheckBox;
    EditBtn: TButton;
    TilePropertyGroup: TGroupBox;
    Label4: TLabel;
    Label5: TLabel;
    Label3: TLabel;
    Label8: TLabel;
    Label9: TLabel;
    Label10: TLabel;
    SmoothCheck: TCheckBox;
    PreloadCheck: TCheckBox;
    TileSetCheck: TCheckBox;
    procedure OKBtnClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FileBtnClick(Sender: TObject);
    procedure EditBtnClick(Sender: TObject);
    procedure TransparentCheckClick(Sender: TObject);
    procedure NameEditChange(Sender: TObject);
    procedure TileBtnClick(Sender: TObject);
    procedure PreloadCheckClick(Sender: TObject);
    procedure SmoothCheckClick(Sender: TObject);
    procedure TileSetCheckClick(Sender: TObject);
    procedure TileWidthValueChange(Sender: TObject);
    procedure TileHeightValueChange(Sender: TObject);
    procedure TileXoffValueChange(Sender: TObject);
    procedure TileYoffValueChange(Sender: TObject);
    procedure TileHSepValueChange(Sender: TObject);
    procedure TileVSepValueChange(Sender: TObject);
  private
    theback: CBackground;
    backupback: CBackground;
    backupname: string;
    ischanged: Boolean;
    theindex: Integer;
    procedure FillInPicture;
    procedure FillInForm;
  public
    { Public declarations }
  end;

function Background_ShowForm(ind: Integer): TBackgroundForm;

implementation

uses
  Background_Main, Image_EditForm, Support_Bitmap24, Resource_Tree,
  Maker_Preferences, Maker_Form;

{$R *.lfm}

function Background_ShowForm(ind: Integer): TBackgroundForm;
begin
  Result := TBackgroundForm.Create(nil);
  with Result do
  begin
    MainForm.CorrectMDIPosition(Result);
    SmoothCheck.Visible := pref_advanced;
    PreloadCheck.Visible := pref_advanced;
    TileSetCheck.Visible := pref_advanced;
    theback := Background_Data(ind);
    theindex := ind;
    backupback := CBackground.Create;
    backupback.Assign(theback);
    backupname := Background_Name(ind);
    ischanged := False;
    FillInForm;
    ModalResult := mrCancel;
    BringToFront;
  end;
end;

procedure TBackgroundForm.FillInPicture;
var
  bmp, picbmp: TBitmap;
  nx, ny, i, j, x, y: Integer;
begin
  bmp := theback.GetBitmapDD;
  if bmp = nil then
    BackgroundImage.Visible := False
  else
  begin
    BackgroundImage.Picture.Assign(bmp);
    BackgroundImage.Width := bmp.Width;
    BackgroundImage.Height := bmp.Height;
    if theback.tileset and (theback.tilewidth > 2) and (theback.tileheight > 2) then
    begin
      picbmp := BackgroundImage.Picture.Bitmap;
      picbmp.Canvas.Pen.Color := clWhite;
      picbmp.Canvas.Pen.Mode := pmXor;
      picbmp.Canvas.Pen.Width := 1;
      picbmp.Canvas.Brush.Style := bsClear;
      nx := (picbmp.Width div theback.tilewidth) + 1;
      for i := 0 to nx do
      begin
        ny := (picbmp.Height div theback.tileheight) + 1;
        for j := 0 to ny do
        begin
          x := theback.tilehoff + i * (theback.tilewidth + theback.tilehsep);
          y := theback.tilevoff + j * (theback.tileheight + theback.tilevsep);
          picbmp.Canvas.Rectangle(x, y, x + theback.tilewidth, y + theback.tileheight);
        end;
      end;
    end;
    BackgroundImage.Visible := True;
  end;
  if bmp <> nil then
    bmp.Free;
end;

procedure TBackgroundForm.FillInForm;
begin
  NameEdit.Text := Background_Name(theindex);
  WidthLabel.Caption := 'Width: ' + IntToStr(theback.width);
  HeightLabel.Caption := 'Height: ' + IntToStr(theback.height);
  FillInPicture;
  TransparentCheck.Checked := theback.transparent;
  SmoothCheck.Checked := theback.smooth;
  PreloadCheck.Checked := theback.preload;
  TileSetCheck.Checked := theback.tileset;
  TileWidthValue.Value := theback.tilewidth;
  TileHeightValue.Value := theback.tileheight;
  TileXoffValue.Value := theback.tilehoff;
  TileYoffValue.Value := theback.tilevoff;
  TileHSepValue.Value := theback.tilehsep;
  TileVSepValue.Value := theback.tilevsep;
  if pref_advanced and theback.tileset then
  begin
    Panel1.Width := TilePropertyGroup.Left + TilePropertyGroup.Width + 8;
    TilePropertyGroup.Visible := True;
  end
  else
  begin
    Panel1.Width := TilePropertyGroup.Left - 8;
    TilePropertyGroup.Visible := False;
  end;
end;

procedure TBackgroundForm.TileBtnClick(Sender: TObject);
begin
end;

procedure TBackgroundForm.NameEditChange(Sender: TObject);
begin
  if NameEdit.Text <> Background_Name(theindex) then
  begin
    Background_SetName(theindex, NameEdit.Text);
    ResourceTree_Repaint;
    Background_Changed := True;
    ischanged := True;
  end;
end;

procedure TBackgroundForm.FileBtnClick(Sender: TObject);
begin
  if DirectoryExists(pref_backgrounddir) then
    OpenPictureDialog1.InitialDir := pref_backgrounddir
  else
    OpenPictureDialog1.InitialDir := '';
  if OpenPictureDialog1.Execute then
  begin
    pref_backgrounddir := ExtractFilePath(OpenPictureDialog1.FileName);
    if theback.LoadFromFile(OpenPictureDialog1.FileName) then
    begin
      Background_Changed := True;
      ischanged := True;
      FillInForm;
      Background_Icon_Changed(theindex);
    end
    else
      ShowMessage('Failed to load the file.');
  end;
end;

procedure TBackgroundForm.TransparentCheckClick(Sender: TObject);
begin
  if TransparentCheck.Checked <> theback.transparent then
  begin
    theback.transparent := TransparentCheck.Checked;
    Background_Changed := True;
    ischanged := True;
  end;
end;

procedure TBackgroundForm.SmoothCheckClick(Sender: TObject);
begin
  if SmoothCheck.Checked <> theback.smooth then
  begin
    theback.smooth := SmoothCheck.Checked;
    Background_Changed := True;
    ischanged := True;
  end;
end;

procedure TBackgroundForm.PreloadCheckClick(Sender: TObject);
begin
  if PreloadCheck.Checked <> theback.preload then
  begin
    theback.preload := PreloadCheck.Checked;
    Background_Changed := True;
    ischanged := True;
  end;
end;

procedure TBackgroundForm.TileSetCheckClick(Sender: TObject);
begin
  if TileSetCheck.Checked <> theback.tileset then
  begin
    theback.tileset := TileSetCheck.Checked;
    FillInForm;
    Background_Changed := True;
    ischanged := True;
  end;
end;

procedure TBackgroundForm.TileWidthValueChange(Sender: TObject);
begin
  if TileWidthValue.Value <> theback.tilewidth then
  begin
    theback.tilewidth := TileWidthValue.Value;
    FillInForm;
    Background_Changed := True;
    ischanged := True;
  end;
end;

procedure TBackgroundForm.TileHeightValueChange(Sender: TObject);
begin
  if TileHeightValue.Value <> theback.tileheight then
  begin
    theback.tileheight := TileHeightValue.Value;
    FillInForm;
    Background_Changed := True;
    ischanged := True;
  end;
end;

procedure TBackgroundForm.TileXoffValueChange(Sender: TObject);
begin
  if TileXoffValue.Value <> theback.tilehoff then
  begin
    theback.tilehoff := TileXoffValue.Value;
    FillInForm;
    Background_Changed := True;
    ischanged := True;
  end;
end;

procedure TBackgroundForm.TileYoffValueChange(Sender: TObject);
begin
  if TileYoffValue.Value <> theback.tilevoff then
  begin
    theback.tilevoff := TileYoffValue.Value;
    FillInForm;
    Background_Changed := True;
    ischanged := True;
  end;
end;

procedure TBackgroundForm.TileHSepValueChange(Sender: TObject);
begin
  if TileHSepValue.Value <> theback.tilehsep then
  begin
    theback.tilehsep := TileHSepValue.Value;
    FillInForm;
    Background_Changed := True;
    ischanged := True;
  end;
end;

procedure TBackgroundForm.TileVSepValueChange(Sender: TObject);
begin
  if TileVSepValue.Value <> theback.tilevsep then
  begin
    theback.tilevsep := TileVSepValue.Value;
    FillInForm;
    Background_Changed := True;
    ischanged := True;
  end;
end;

procedure TBackgroundForm.EditBtnClick(Sender: TObject);
var
  bmp: TBitmap;
  nextact: Integer;
begin
  bmp := theback.GetBitmapDI;
  if bmp = nil then
    bmp := Bitmap24_CreateColor(64, 64, clWhite);
  if Image_Edit(bmp, True, theback.transparent, True, False, False, nextact) then
  begin
    theback.AssignBitmap(bmp);
    Background_Changed := True;
    ischanged := True;
    FillInPicture;
    WidthLabel.Caption := 'Width: ' + IntToStr(theback.width);
    HeightLabel.Caption := 'Height: ' + IntToStr(theback.height);
    Background_Icon_Changed(theindex);
  end;
  bmp.Free;
end;

procedure TBackgroundForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
var
  res: Integer;
begin
  if ischanged and Background_Changed and (ModalResult <> mrOK) then
  begin
    res := MessageDlg(
      StringReplace('Save the changes to background \1?', '\1', Background_Name(theindex), [rfReplaceAll]),
      mtWarning, [mbYes, mbNo, mbCancel], 0);
    if res = mrCancel then
    begin
      CloseAction := caNone;
      Exit;
    end;
    if res = mrNo then
    begin
      theback.Assign(backupback);
      Background_SetName(theindex, backupname);
    end;
  end;
  CloseAction := caFree;
  backupback.Free;
  Background_Properties_Closed(theindex);
end;

procedure TBackgroundForm.OKBtnClick(Sender: TObject);
begin
  ModalResult := mrOK;
  Close;
end;

end.
