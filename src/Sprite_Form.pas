unit Sprite_Form;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, StdCtrls,
  Buttons, Spin, ExtDlgs,
  Sprite_Class;

type
  TSpriteForm = class(TForm)
    EditBtn: TButton;
    FileBtn: TButton;
    HeightLabel: TLabel;
    ImageLabel: TStaticText;
    NameEdit: TEdit;
    NameLabel: TLabel;
    NextBtn: TSpeedButton;
    NumberLabel: TLabel;
    OKBtn: TButton;
    OpenPictureDialog1: TOpenPictureDialog;
    Panel1: TPanel;
    Panel2: TPanel;
    PreviousBtn: TSpeedButton;
    ScrollBox1: TScrollBox;
    ShowLabel: TLabel;
    XOriginValue: TSpinEdit;
    YOriginValue: TSpinEdit;
    LeftValue: TSpinEdit;
    RightValue: TSpinEdit;
    TopValue: TSpinEdit;
    BottomValue: TSpinEdit;
    SpriteImage: TImage;
    AdvancedPanel: TPanel;
    GroupBox1: TGroupBox;
    Label2: TLabel;
    Label3: TLabel;
    TransparentCheck: TCheckBox;
    WidthLabel: TLabel;
    GroupBox2: TGroupBox;
    Label4: TLabel;
    Label5: TLabel;
    Label6: TLabel;
    Label7: TLabel;
    AutomaticBtn: TRadioButton;
    ManualBtn: TRadioButton;
    FullImageBtn: TRadioButton;
    CollisionCheck: TCheckBox;
    SmoothCheck: TCheckBox;
    PreloadCheck: TCheckBox;
    CenterOriginBtn: TButton;
    procedure FileBtnClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure PreviousBtnClick(Sender: TObject);
    procedure NextBtnClick(Sender: TObject);
    procedure EditBtnClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure OKBtnClick(Sender: TObject);
    procedure SpriteImagePaint(Sender: TObject);
    procedure TransparentCheckClick(Sender: TObject);
    procedure XOriginValueChange(Sender: TObject);
    procedure YOriginValueChange(Sender: TObject);
    procedure LeftValueChange(Sender: TObject);
    procedure RightValueChange(Sender: TObject);
    procedure TopValueChange(Sender: TObject);
    procedure BottomValueChange(Sender: TObject);
    procedure CollisionCheckClick(Sender: TObject);
    procedure BoundingBoxBtnClick(Sender: TObject);
    procedure NameEditChange(Sender: TObject);
    procedure SpriteImageMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure SpriteImageMouseMove(Sender: TObject; Shift: TShiftState;
      X, Y: Integer);
    procedure CenterOriginBtnClick(Sender: TObject);
    procedure SmoothCheckClick(Sender: TObject);
    procedure PreloadCheckClick(Sender: TObject);
  private
    thesprite: CSprite;
    backupsprite: CSprite;
    backupname: string;
    ischanged: Boolean;
    theindex: Integer;
    current: Integer;
    procedure FillInPicture;
    procedure FillInForm;
    procedure SetBoundingBox;
  public
    { Public declarations }
  end;

function Sprite_ShowForm(ind: Integer): TSpriteForm;

implementation

uses
  Sprite_Main, Animation_Form, Resource_Tree, Maker_Preferences, Maker_Form;

{$R *.lfm}

function Sprite_ShowForm(ind: Integer): TSpriteForm;
begin
  Result := TSpriteForm.Create(nil);
  with Result do
  begin
    AdvancedPanel.Visible := pref_advanced;
    MainForm.CorrectMDIPosition(Result);
    thesprite := Sprite_Data(ind);
    theindex := ind;
    backupsprite := CSprite.Create;
    backupsprite.Assign(thesprite);
    backupname := Sprite_Name(ind);
    ischanged := False;
    FillInForm;
    ModalResult := mrCancel;
    BringToFront;
  end;
end;

procedure TSpriteForm.FillInPicture;
var
  bmp: TBitmap;
  x, y: Integer;
begin
  if thesprite.number = 0 then
  begin
    SpriteImage.Visible := False;
    PreviousBtn.Visible := False;
    NextBtn.Visible := False;
    ImageLabel.Visible := False;
    ShowLabel.Visible := False;
    Exit;
  end;
  bmp := thesprite.GetBitmapDD(current);
  SpriteImage.Width := bmp.Width;
  SpriteImage.Height := bmp.Height;
  SpriteImage.Picture.Assign(bmp);
  bmp.Free;
  ImageLabel.Caption := IntToStr(current);
  SpriteImage.Visible := True;
  ShowLabel.Visible := thesprite.number > 1;
  ImageLabel.Visible := thesprite.number > 1;
  PreviousBtn.Visible := current > 0;
  NextBtn.Visible := current < thesprite.number - 1;
  if pref_advanced and pref_spriteorigin then
  begin
    x := thesprite.xorigin;
    y := thesprite.yorigin;
    bmp := SpriteImage.Picture.Bitmap;
    bmp.Canvas.Pen.Color := clWhite;
    bmp.Canvas.Pen.Mode := pmXor;
    bmp.Canvas.Pen.Width := 1;
    bmp.Canvas.MoveTo(x - 32, y);
    bmp.Canvas.LineTo(x + 32, y);
    bmp.Canvas.MoveTo(x, y - 32);
    bmp.Canvas.LineTo(x, y + 32);
    bmp.Canvas.Brush.Style := bsClear;
    bmp.Canvas.Rectangle(thesprite.bbox);
  end;
end;

procedure TSpriteForm.FillInForm;
begin
  NameEdit.Text := Sprite_Name(theindex);
  WidthLabel.Caption := 'Width: ' + IntToStr(thesprite.width);
  HeightLabel.Caption := 'Height: ' + IntToStr(thesprite.height);
  NumberLabel.Caption := 'Number of subimages: ' + IntToStr(thesprite.number);
  current := 0;
  FillInPicture;
  TransparentCheck.Checked := thesprite.transparent;
  SmoothCheck.Checked := thesprite.smooth;
  PreloadCheck.Checked := thesprite.preload;
  CollisionCheck.Checked := thesprite.precise;
  XOriginValue.Value := thesprite.xorigin;
  YOriginValue.Value := thesprite.yorigin;
  BeginFormUpdate;
  AutomaticBtn.Checked := thesprite.bbmode = 0;
  FullImageBtn.Checked := thesprite.bbmode = 1;
  ManualBtn.Checked := thesprite.bbmode = 2;
  LeftValue.Value := thesprite.bbox.Left;
  RightValue.Value := thesprite.bbox.Right;
  TopValue.Value := thesprite.bbox.Top;
  BottomValue.Value := thesprite.bbox.Bottom;
  LeftValue.Enabled := ManualBtn.Checked;
  RightValue.Enabled := ManualBtn.Checked;
  TopValue.Enabled := ManualBtn.Checked;
  BottomValue.Enabled := ManualBtn.Checked;
  EndFormUpdate;
end;

procedure TSpriteForm.FormCreate(Sender: TObject);
begin
end;

procedure TSpriteForm.SpriteImagePaint(Sender: TObject);
begin
end;

procedure TSpriteForm.NameEditChange(Sender: TObject);
begin
  if NameEdit.Text <> Sprite_Name(theindex) then
  begin
    Sprite_SetName(theindex, NameEdit.Text);
    ResourceTree_Repaint;
    Sprite_Changed := True;
    ischanged := True;
  end;
end;

procedure TSpriteForm.FileBtnClick(Sender: TObject);
begin
  if DirectoryExists(pref_spritedir) then
    OpenPictureDialog1.InitialDir := pref_spritedir
  else
    OpenPictureDialog1.InitialDir := '';
  if OpenPictureDialog1.Execute then
  begin
    pref_spritedir := ExtractFilePath(OpenPictureDialog1.FileName);
    if thesprite.LoadFromFile(OpenPictureDialog1.FileName) then
    begin
      Sprite_Changed := True;
      ischanged := True;
      FillInForm;
      Sprite_Icon_Changed(theindex);
    end
    else
      ShowMessage('Failed to load the file.');
  end;
end;

procedure TSpriteForm.TransparentCheckClick(Sender: TObject);
begin
  if TransparentCheck.Checked <> thesprite.transparent then
  begin
    thesprite.SetTransparent(TransparentCheck.Checked);
    Sprite_Changed := True;
    ischanged := True;
  end;
end;

procedure TSpriteForm.SmoothCheckClick(Sender: TObject);
begin
  if SmoothCheck.Checked <> thesprite.smooth then
  begin
    thesprite.smooth := SmoothCheck.Checked;
    Sprite_Changed := True;
    ischanged := True;
  end;
end;

procedure TSpriteForm.PreloadCheckClick(Sender: TObject);
begin
  if PreloadCheck.Checked <> thesprite.preload then
  begin
    thesprite.preload := PreloadCheck.Checked;
    Sprite_Changed := True;
    ischanged := True;
  end;
end;

procedure TSpriteForm.CollisionCheckClick(Sender: TObject);
begin
  if CollisionCheck.Checked <> thesprite.precise then
  begin
    thesprite.precise := CollisionCheck.Checked;
    Sprite_Changed := True;
    ischanged := True;
  end;
end;

procedure TSpriteForm.XOriginValueChange(Sender: TObject);
begin
  if XOriginValue.Value <> thesprite.xorigin then
  begin
    thesprite.xorigin := XOriginValue.Value;
    FillInPicture;
    Sprite_Changed := True;
    ischanged := True;
  end;
end;

procedure TSpriteForm.CenterOriginBtnClick(Sender: TObject);
begin
  XOriginValue.Value := thesprite.width div 2;
  YOriginValue.Value := thesprite.height div 2;
  thesprite.xorigin := XOriginValue.Value;
  thesprite.yorigin := YOriginValue.Value;
  Sprite_Changed := True;
  ischanged := True;
  FillInPicture;
end;

procedure TSpriteForm.YOriginValueChange(Sender: TObject);
begin
  if YOriginValue.Value <> thesprite.yorigin then
  begin
    thesprite.yorigin := YOriginValue.Value;
    FillInPicture;
    Sprite_Changed := True;
    ischanged := True;
  end;
end;

procedure TSpriteForm.SpriteImageMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  if (Button = mbLeft) and pref_advanced and pref_spriteorigin then
  begin
    if (thesprite.xorigin <> X) or (thesprite.yorigin <> Y) then
    begin
      thesprite.xorigin := X;
      thesprite.yorigin := Y;
      XOriginValue.Value := X;
      YOriginValue.Value := Y;
      FillInPicture;
      Sprite_Changed := True;
      ischanged := True;
    end;
  end;
end;

procedure TSpriteForm.SpriteImageMouseMove(Sender: TObject; Shift: TShiftState;
  X, Y: Integer);
begin
  if (ssLeft in Shift) and pref_advanced and pref_spriteorigin then
  begin
    if (thesprite.xorigin <> X) or (thesprite.yorigin <> Y) then
    begin
      thesprite.xorigin := X;
      thesprite.yorigin := Y;
      XOriginValue.Value := X;
      YOriginValue.Value := Y;
      FillInPicture;
      Sprite_Changed := True;
      ischanged := True;
    end;
  end;
end;

procedure TSpriteForm.BoundingBoxBtnClick(Sender: TObject);
begin
  if FormIsUpdating then
    Exit;
  if thesprite.bbmode <> TComponent(Sender).Tag then
  begin
    thesprite.bbmode := TComponent(Sender).Tag;
    if thesprite.bbmode <> 2 then
    begin
      thesprite.ComputeBoundingBox;
      LeftValue.Value := thesprite.bbox.Left;
      RightValue.Value := thesprite.bbox.Right;
      TopValue.Value := thesprite.bbox.Top;
      BottomValue.Value := thesprite.bbox.Bottom;
    end;
    LeftValue.Enabled := thesprite.bbmode = 2;
    RightValue.Enabled := thesprite.bbmode = 2;
    TopValue.Enabled := thesprite.bbmode = 2;
    BottomValue.Enabled := thesprite.bbmode = 2;
    FillInPicture;
    Sprite_Changed := True;
    ischanged := True;
  end;
end;

procedure TSpriteForm.SetBoundingBox;
begin
  thesprite.bbox := Rect(LeftValue.Value, TopValue.Value, RightValue.Value, BottomValue.Value);
  FillInPicture;
  Sprite_Changed := True;
  ischanged := True;
end;

procedure TSpriteForm.LeftValueChange(Sender: TObject);
begin
  if LeftValue.Value <> thesprite.bbox.Left then
    SetBoundingBox;
end;

procedure TSpriteForm.RightValueChange(Sender: TObject);
begin
  if RightValue.Value <> thesprite.bbox.Right then
    SetBoundingBox;
end;

procedure TSpriteForm.TopValueChange(Sender: TObject);
begin
  if TopValue.Value <> thesprite.bbox.Top then
    SetBoundingBox;
end;

procedure TSpriteForm.BottomValueChange(Sender: TObject);
begin
  if BottomValue.Value <> thesprite.bbox.Bottom then
    SetBoundingBox;
end;

procedure TSpriteForm.EditBtnClick(Sender: TObject);
begin
  if Sprite_Edit(thesprite) then
  begin
    Sprite_Changed := True;
    ischanged := True;
    FillInForm;
    Sprite_Icon_Changed(theindex);
  end;
end;

procedure TSpriteForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
var
  res: Integer;
begin
  if ischanged and Sprite_Changed and (ModalResult <> mrOK) then
  begin
    res := MessageDlg(
      StringReplace('Save the changes to sprite \1?', '\1', Sprite_Name(theindex), [rfReplaceAll]),
      mtWarning, [mbYes, mbNo, mbCancel], 0);
    if res = mrCancel then
    begin
      CloseAction := caNone;
      Exit;
    end;
    if res = mrNo then
    begin
      thesprite.Assign(backupsprite);
      Sprite_SetName(theindex, backupname);
    end;
  end;
  CloseAction := caFree;
  backupsprite.Free;
  Sprite_Properties_Closed(theindex);
end;

procedure TSpriteForm.PreviousBtnClick(Sender: TObject);
begin
  Dec(current);
  FillInPicture;
end;

procedure TSpriteForm.NextBtnClick(Sender: TObject);
begin
  Inc(current);
  FillInPicture;
end;

procedure TSpriteForm.OKBtnClick(Sender: TObject);
begin
  ModalResult := mrOK;
  Close;
end;

end.
