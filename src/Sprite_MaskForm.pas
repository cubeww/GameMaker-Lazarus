unit Sprite_MaskForm;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Types, Math, Forms, Controls, Graphics, Dialogs, ExtCtrls,
  StdCtrls, Buttons, ComCtrls, MOcomponents,
  BM32_Color, BM32_Bitmap, Sprite_Class;

type
  TMaskForm = class(TForm)
    Panel1: TPanel;
    ScrollBox1: TScrollBox;
    SpriteImage: TImage;
    OKBtn: TBitBtn;
    ImageGroup: TGroupBox;
    NumberLabel: TLabel;
    PreviousBtn: TSpeedButton;
    NextBtn: TSpeedButton;
    ShowLabel: TLabel;
    ImageLabel: TStaticText;
    WidthLabel: TLabel;
    HeightLabel: TLabel;
    ShowMaskCheck: TCheckBox;
    ShapeGroup: TGroupBox;
    ColBboxBtn: TRadioButton;
    ColDiskBtn: TRadioButton;
    ColPreciseBtn: TRadioButton;
    GeneralGroup: TGroupBox;
    Label14: TLabel;
    ToleranceBar: TTrackBar;
    ToleranceValue: TValueEdit;
    SepMasksCheck: TCheckBox;
    BoxGroup: TGroupBox;
    Label4: TLabel;
    Label5: TLabel;
    Label6: TLabel;
    Label7: TLabel;
    LeftValue: TValueEdit;
    RightValue: TValueEdit;
    TopValue: TValueEdit;
    BottomValue: TValueEdit;
    AutomaticBtn: TRadioButton;
    ManualBtn: TRadioButton;
    FullImageBtn: TRadioButton;
    ColDiamondBtn: TRadioButton;
    ZoomOutBtn: TBitBtn;
    NoZoomBtn: TBitBtn;
    ZoomInBtn: TBitBtn;
    procedure PreviousBtnClick(Sender: TObject);
    procedure NextBtnClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure OKBtnClick(Sender: TObject);
    procedure CollisionModeBtnClick(Sender: TObject);
    procedure SepMasksCheckClick(Sender: TObject);
    procedure ShowMaskCheckClick(Sender: TObject);
    procedure ToleranceBarChange(Sender: TObject);
    procedure ToleranceValueChange(Sender: TObject);
    procedure BoundingBoxBtnClick(Sender: TObject);
    procedure LeftValueChange(Sender: TObject);
    procedure RightValueChange(Sender: TObject);
    procedure TopValueChange(Sender: TObject);
    procedure BottomValueChange(Sender: TObject);
    procedure SpriteImageMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure SpriteImageMouseMove(Sender: TObject; Shift: TShiftState;
      X, Y: Integer);
    procedure ZoomOutBtnClick(Sender: TObject);
    procedure NoZoomBtnClick(Sender: TObject);
    procedure ZoomInBtnClick(Sender: TObject);
  private
    thesprite: CSprite;
    backupsprite: CSprite;
    spritename: string;
    ischanged: Boolean;
    isok: Boolean;
    current: Integer;
    inupdate: Boolean;
    startx: Integer;
    starty: Integer;
    zoom: Integer;
    procedure FillInPicture;
    procedure FillInForm;
    procedure UpdateBBoxEdits;
    procedure ApplyManualBBox;
  public
  end;

var
  MaskForm: TMaskForm;

function Sprite_EditMask(sp: CSprite; const sname: string = ''): Boolean;

implementation

uses
  Editor_TransparencyForm;

{$R *.lfm}

const
  ZOOM_COUNT = 12;
  ZOOM_LEVELS: array[0..ZOOM_COUNT - 1] of Integer = (
    20, 30, 40, 50, 60, 80, 100, 200, 300, 400, 500, 600
  );

function Sprite_EditMask(sp: CSprite; const sname: string): Boolean;
begin
  Result := False;
  if sp = nil then
    Exit;
  if MaskForm = nil then
    MaskForm := TMaskForm.Create(Application);

  MaskForm.thesprite := sp;
  MaskForm.spritename := sname;
  MaskForm.backupsprite := CSprite.Create;
  try
    MaskForm.backupsprite.Assign(sp);
    MaskForm.ischanged := False;
    MaskForm.isok := False;
    MaskForm.zoom := 100;
    MaskForm.ZoomInBtn.Visible := True;
    MaskForm.ZoomOutBtn.Visible := True;
    MaskForm.FillInForm;
    MaskForm.ShowModal;
    if not MaskForm.isok then
      sp.Assign(MaskForm.backupsprite);
    Result := MaskForm.isok and MaskForm.ischanged;
  finally
    FreeAndNil(MaskForm.backupsprite);
  end;
end;

{ TMaskForm }

procedure TMaskForm.FillInPicture;
var
  bg, mbm: TBitmap32;
  bmp: TBitmap;
  nw, nh: Integer;
begin
  if (thesprite = nil) or (thesprite.number <= 0) then
  begin
    SpriteImage.Visible := False;
    ShowLabel.Visible := False;
    ImageLabel.Visible := False;
    PreviousBtn.Visible := False;
    NextBtn.Visible := False;
    Exit;
  end;

  if current < 0 then current := 0;
  if current >= thesprite.number then current := thesprite.number - 1;

  bg := CreateTransparencyBitmap32(thesprite.width, thesprite.height);
  try
    bg.Draw(0, 0, thesprite.image[current], bmBlend);
    if ShowMaskCheck.Checked then
    begin
      mbm := thesprite.GetMaskBitmap(current);
      try
        if mbm <> nil then
          bg.Draw(0, 0, mbm, bmBlend);
      finally
        mbm.Free;
      end;
    end;
    nw := Max(1, (zoom * bg.Width) div 100);
    nh := Max(1, (zoom * bg.Height) div 100);
    bg.Stretch(nw, nh, 1);
    bmp := bg.CreateBitmap;
    try
      SpriteImage.Picture.Assign(bmp);
    finally
      bmp.Free;
    end;
  finally
    bg.Free;
  end;

  ImageLabel.Caption := IntToStr(current);
  SpriteImage.Visible := True;
  ShowLabel.Visible := thesprite.number > 1;
  ImageLabel.Visible := thesprite.number > 1;
  PreviousBtn.Visible := current > 0;
  NextBtn.Visible := current < thesprite.number - 1;
  SpriteImage.Refresh;
end;

procedure TMaskForm.UpdateBBoxEdits;
var
  prev: Boolean;
begin
  prev := inupdate;
  inupdate := True;
  try
    LeftValue.Value := thesprite.bbox.Left;
    RightValue.Value := thesprite.bbox.Right;
    TopValue.Value := thesprite.bbox.Top;
    BottomValue.Value := thesprite.bbox.Bottom;
  finally
    inupdate := prev;
  end;
end;

procedure TMaskForm.FillInForm;
begin
  inupdate := True;
  try
    Caption := 'Mask Properties: ' + spritename;
    WidthLabel.Caption := 'Width: ' + IntToStr(thesprite.width);
    HeightLabel.Caption := 'Height: ' + IntToStr(thesprite.height);
    NumberLabel.Caption := 'Number of subimages: ' + IntToStr(thesprite.number);

    ColPreciseBtn.Checked := (thesprite.shape = 0);
    ColBboxBtn.Checked := (thesprite.shape = 1);
    ColDiskBtn.Checked := (thesprite.shape = 2);
    ColDiamondBtn.Checked := (thesprite.shape = 3);

    SepMasksCheck.Checked := thesprite.sepmasks;
    ToleranceBar.Position := thesprite.alphatolerance;
    ToleranceValue.Value := thesprite.alphatolerance;

    AutomaticBtn.Checked := (thesprite.bbmode = 0);
    FullImageBtn.Checked := (thesprite.bbmode = 1);
    ManualBtn.Checked := (thesprite.bbmode = 2);

    UpdateBBoxEdits;
    LeftValue.Enabled := ManualBtn.Checked;
    RightValue.Enabled := ManualBtn.Checked;
    TopValue.Enabled := ManualBtn.Checked;
    BottomValue.Enabled := ManualBtn.Checked;

    current := 0;
    FillInPicture;
  finally
    inupdate := False;
  end;
end;

procedure TMaskForm.CollisionModeBtnClick(Sender: TObject);
var
  newShape: Integer;
begin
  if inupdate or (thesprite = nil) then
    Exit;
  newShape := TComponent(Sender).Tag;
  if newShape <> thesprite.shape then
  begin
    thesprite.shape := newShape;
    if ShowMaskCheck.Checked then
      FillInPicture;
    ischanged := True;
  end;
end;

procedure TMaskForm.ToleranceBarChange(Sender: TObject);
begin
  if inupdate or (thesprite = nil) then
    Exit;
  if ToleranceBar.Position <> thesprite.alphatolerance then
  begin
    inupdate := True;
    try
      thesprite.alphatolerance := ToleranceBar.Position;
      ToleranceValue.Value := ToleranceBar.Position;
      if thesprite.bbmode <> 2 then
        UpdateBBoxEdits;
    finally
      inupdate := False;
    end;
    if ShowMaskCheck.Checked then
      FillInPicture;
    ischanged := True;
  end;
end;

procedure TMaskForm.ToleranceValueChange(Sender: TObject);
begin
  if inupdate then
    Exit;
  ToleranceBar.Position := ToleranceValue.Value;
end;

procedure TMaskForm.SepMasksCheckClick(Sender: TObject);
begin
  if inupdate or (thesprite = nil) then
    Exit;
  if SepMasksCheck.Checked <> thesprite.sepmasks then
  begin
    thesprite.sepmasks := SepMasksCheck.Checked;
    if ShowMaskCheck.Checked then
      FillInPicture;
    ischanged := True;
  end;
end;

procedure TMaskForm.ShowMaskCheckClick(Sender: TObject);
begin
  FillInPicture;
end;

procedure TMaskForm.ZoomInBtnClick(Sender: TObject);
var
  i: Integer;
begin
  for i := 0 to ZOOM_COUNT - 2 do
  begin
    if zoom = ZOOM_LEVELS[i] then
    begin
      zoom := ZOOM_LEVELS[i + 1];
      Break;
    end;
  end;
  ZoomInBtn.Visible := zoom < ZOOM_LEVELS[ZOOM_COUNT - 1];
  ZoomOutBtn.Visible := True;
  FillInPicture;
end;

procedure TMaskForm.ZoomOutBtnClick(Sender: TObject);
var
  i: Integer;
begin
  for i := 1 to ZOOM_COUNT - 1 do
  begin
    if zoom = ZOOM_LEVELS[i] then
    begin
      zoom := ZOOM_LEVELS[i - 1];
      Break;
    end;
  end;
  ZoomInBtn.Visible := True;
  ZoomOutBtn.Visible := zoom > ZOOM_LEVELS[0];
  FillInPicture;
end;

procedure TMaskForm.NoZoomBtnClick(Sender: TObject);
begin
  zoom := 100;
  ZoomInBtn.Visible := True;
  ZoomOutBtn.Visible := True;
  FillInPicture;
end;

procedure TMaskForm.SpriteImageMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  mx, my, bw, bh, nl, nt: Integer;
  r: TRect;
begin
  if (thesprite = nil) or (thesprite.bbmode <> 2) then
    Exit;
  if (not (ssLeft in Shift)) and (not (ssRight in Shift)) then
    Exit;

  mx := (100 * X) div zoom;
  my := (100 * Y) div zoom;
  r := Rect(mx, my, mx, my);
  startx := mx;
  starty := my;

  if ssRight in Shift then
  begin
    r := thesprite.bbox;
    bw := r.Right - r.Left;
    bh := r.Bottom - r.Top;
    nl := Max(0, mx - bw div 2);
    nl := Min(nl, thesprite.width - bw - 1);
    if nl < 0 then nl := 0;
    nt := Max(0, my - bh div 2);
    nt := Min(nt, thesprite.height - bh - 1);
    if nt < 0 then nt := 0;
    r := Rect(nl, nt, nl + bw, nt + bh);
  end;

  thesprite.bbox := r;
  UpdateBBoxEdits;
  if ShowMaskCheck.Checked then
    FillInPicture;
  ischanged := True;
end;

procedure TMaskForm.SpriteImageMouseMove(Sender: TObject; Shift: TShiftState;
  X, Y: Integer);
var
  mx, my, bw, bh, nl, nt, nr, nb: Integer;
  r: TRect;
begin
  if (thesprite = nil) or (thesprite.bbmode <> 2) then
    Exit;
  if (not (ssLeft in Shift)) and (not (ssRight in Shift)) then
    Exit;

  mx := (100 * X) div zoom;
  my := (100 * Y) div zoom;

  if ssLeft in Shift then
  begin
    if mx <= startx then
    begin
      nl := Max(0, mx);
      nr := startx;
    end
    else
    begin
      nl := startx;
      nr := Min(mx, thesprite.width - 1);
    end;
    if my <= starty then
    begin
      nt := Max(0, my);
      nb := starty;
    end
    else
    begin
      nt := starty;
      nb := Min(my, thesprite.height - 1);
    end;
    r := Rect(nl, nt, nr, nb);
  end
  else
  begin
    bw := thesprite.bbox.Right - thesprite.bbox.Left;
    bh := thesprite.bbox.Bottom - thesprite.bbox.Top;
    nl := Max(0, mx - bw div 2);
    nl := Min(nl, thesprite.width - bw - 1);
    if nl < 0 then nl := 0;
    nt := Max(0, my - bh div 2);
    nt := Min(nt, thesprite.height - bh - 1);
    if nt < 0 then nt := 0;
    r := Rect(nl, nt, nl + bw, nt + bh);
  end;

  thesprite.bbox := r;
  UpdateBBoxEdits;
  if ShowMaskCheck.Checked then
    FillInPicture;
  ischanged := True;
end;

procedure TMaskForm.BoundingBoxBtnClick(Sender: TObject);
var
  newMode: Integer;
begin
  if inupdate or (thesprite = nil) then
    Exit;
  newMode := TComponent(Sender).Tag;
  if newMode <> thesprite.bbmode then
  begin
    thesprite.bbmode := newMode;
    UpdateBBoxEdits;
    LeftValue.Enabled := (newMode = 2);
    RightValue.Enabled := (newMode = 2);
    TopValue.Enabled := (newMode = 2);
    BottomValue.Enabled := (newMode = 2);
    FillInPicture;
    ischanged := True;
  end;
end;

procedure TMaskForm.ApplyManualBBox;
begin
  if thesprite = nil then
    Exit;
  thesprite.bbox := Rect(LeftValue.Value, TopValue.Value,
    RightValue.Value, BottomValue.Value);
  FillInPicture;
  ischanged := True;
end;

procedure TMaskForm.LeftValueChange(Sender: TObject);
begin
  if inupdate or (thesprite = nil) then
    Exit;
  if LeftValue.Value <> thesprite.bbox.Left then
    ApplyManualBBox;
end;

procedure TMaskForm.RightValueChange(Sender: TObject);
begin
  if inupdate or (thesprite = nil) then
    Exit;
  if RightValue.Value <> thesprite.bbox.Right then
    ApplyManualBBox;
end;

procedure TMaskForm.TopValueChange(Sender: TObject);
begin
  if inupdate or (thesprite = nil) then
    Exit;
  if TopValue.Value <> thesprite.bbox.Top then
    ApplyManualBBox;
end;

procedure TMaskForm.BottomValueChange(Sender: TObject);
begin
  if inupdate or (thesprite = nil) then
    Exit;
  if BottomValue.Value <> thesprite.bbox.Bottom then
    ApplyManualBBox;
end;

procedure TMaskForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
var
  res: Integer;
begin
  if ischanged and (not isok) then
  begin
    res := MessageDlg('Save the changes to the mask of sprite: ' + spritename + '?',
      mtWarning, [mbYes, mbNo, mbCancel], 0);
    if res = mrCancel then
      CloseAction := caNone
    else if res = mrYes then
      isok := True;
  end;
end;

procedure TMaskForm.PreviousBtnClick(Sender: TObject);
begin
  Dec(current);
  FillInPicture;
end;

procedure TMaskForm.NextBtnClick(Sender: TObject);
begin
  Inc(current);
  FillInPicture;
end;

procedure TMaskForm.OKBtnClick(Sender: TObject);
begin
  isok := True;
  Close;
end;

end.
