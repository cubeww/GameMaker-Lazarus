unit Animation_Form;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ComCtrls, ExtCtrls,
  StdCtrls, Menus, ExtDlgs, Spin, Clipbrd, Math,
  Animation_Class, Animation_Create, Animation_Placement, Animation_Strip,
  Image_HueDialog, Image_ResizeDialog, Image_ValueDialog, Image_EditForm,
  Maker_Preferences, Sprite_Class, Support_Bitmap24, Support_ValuesDialog;

type
  TEditSpriteForm = class(TForm)
    ImageView: TListView;
    OpenPictureDialog1: TOpenPictureDialog;
    MainMenu1: TMainMenu;
    File1: TMenuItem;
    Images1: TMenuItem;
    AddEmpty1: TMenuItem;
    InsertEmpty1: TMenuItem;
    DeleteImage1: TMenuItem;
    N2: TMenuItem;
    MoveLeftImage1: TMenuItem;
    MoveRightImage1: TMenuItem;
    Panel1: TPanel;
    SaveGifDialog1: TSaveDialog;
    SaveStripDialog1: TSaveDialog;
    SpeedValue: TSpinEdit;
    StatusBar1: TStatusBar;
    N7: TMenuItem;
    ClearImage1: TMenuItem;
    N8: TMenuItem;
    EditImage1: TMenuItem;
    PreviewTimer: TTimer;
    Transform1: TMenuItem;
    Create1: TMenuItem;
    Mirror1: TMenuItem;
    Flip1: TMenuItem;
    N10: TMenuItem;
    Rotate90clockwise1: TMenuItem;
    Rotate90counter1: TMenuItem;
    Rotate1801: TMenuItem;
    Rotate1: TMenuItem;
    N11: TMenuItem;
    Scale1: TMenuItem;
    SetHue1: TMenuItem;
    ChangeSaturation1: TMenuItem;
    BlackandWhite1: TMenuItem;
    New1: TMenuItem;
    CreateFromFile1: TMenuItem;
    N13: TMenuItem;
    N14: TMenuItem;
    AddFromStrip1: TMenuItem;
    SaveAsStrip1: TMenuItem;
    CloseSavingChanges1: TMenuItem;
    OpenStripDialog1: TOpenPictureDialog;
    CreateFromStrip1: TMenuItem;
    N16: TMenuItem;
    PreviewColorDialog: TColorDialog;
    N20: TMenuItem;
    Blur1: TMenuItem;
    ToolBar1: TToolBar;
    AddFromFile1: TMenuItem;
    Edit1: TMenuItem;
    Undo1: TMenuItem;
    N1: TMenuItem;
    Cut1: TMenuItem;
    Copy1: TMenuItem;
    Paste1: TMenuItem;
    ResizeCanvas1: TMenuItem;
    N3: TMenuItem;
    Transparency1: TMenuItem;
    Panel2: TPanel;
    PreviewCheck: TCheckBox;
    PreviewBox: TScrollBox;
    PreviewImage: TImage;
    PreviewPanel: TPanel;
    ColorBtn: TButton;
    Splitter1: TSplitter;
    SetLength1: TMenuItem;
    Stretch1: TMenuItem;
    N4: TMenuItem;
    Reverse1: TMenuItem;
    AddReverse1: TMenuItem;
    N5: TMenuItem;
    RotationSequence1: TMenuItem;
    TranslationSequence1: TMenuItem;
    N6: TMenuItem;
    Disappear1: TMenuItem;
    N9: TMenuItem;
    Crop1: TMenuItem;
    N12: TMenuItem;
    Colorize1: TMenuItem;
    FadetoColor1: TMenuItem;
    Shrink1: TMenuItem;
    Grow1: TMenuItem;
    Clockwise1: TMenuItem;
    CounterClockwise1: TMenuItem;
    Center1: TMenuItem;
    Left1: TMenuItem;
    Right1: TMenuItem;
    Top1: TMenuItem;
    Bottom1: TMenuItem;
    Center2: TMenuItem;
    Left2: TMenuItem;
    Right2: TMenuItem;
    Top2: TMenuItem;
    Bottom2: TMenuItem;
    N15: TMenuItem;
    Overlay1: TMenuItem;
    Morph1: TMenuItem;
    Flatten1: TMenuItem;
    Left3: TMenuItem;
    Right3: TMenuItem;
    Top3: TMenuItem;
    Bottom3: TMenuItem;
    Raise1: TMenuItem;
    Left4: TMenuItem;
    Right4: TMenuItem;
    Top4: TMenuItem;
    Bottom4: TMenuItem;
    N17: TMenuItem;
    Shift1: TMenuItem;
    ColorDialog1: TColorDialog;
    Fade1: TMenuItem;
    CycleLeft1: TMenuItem;
    CycleRight1: TMenuItem;
    N18: TMenuItem;
    ToolButton1: TToolButton;
    ToolButton2: TToolButton;
    ToolButton3: TToolButton;
    SaveBtn: TToolButton;
    ToolButton5: TToolButton;
    UndoBtn: TToolButton;
    CutBtn: TToolButton;
    CopyBtn: TToolButton;
    PasteBtn: TToolButton;
    ToolButton10: TToolButton;
    InterfaceTimer: TTimer;
    LeftBtn: TToolButton;
    RightBtn: TToolButton;
    ToolButton7: TToolButton;
    EditBtn: TToolButton;
    Stretch2: TMenuItem;
    ToolButton4: TToolButton;
    ToolButton6: TToolButton;
    Label1: TLabel;
    ShiftHue1: TMenuItem;
    ColorizePartial1: TMenuItem;
    Label2: TLabel;
    Boundary1: TMenuItem;
    Outline1: TMenuItem;
    Invert1: TMenuItem;
    procedure ImageViewClick(Sender: TObject);
    procedure DeleteImage1Click(Sender: TObject);
    procedure Images1Click(Sender: TObject);
    procedure AddEmpty1Click(Sender: TObject);
    procedure InsertEmpty1Click(Sender: TObject);
    procedure ClearImage1Click(Sender: TObject);
    procedure MoveLeftImage1Click(Sender: TObject);
    procedure MoveRightImage1Click(Sender: TObject);
    procedure EditImage1Click(Sender: TObject);
    procedure Mirror1Click(Sender: TObject);
    procedure Transform1Click(Sender: TObject);
    procedure Flip1Click(Sender: TObject);
    procedure AddFromStrip1Click(Sender: TObject);
    procedure SaveAsStrip1Click(Sender: TObject);
    procedure File1Click(Sender: TObject);
    procedure New1Click(Sender: TObject);
    procedure CreateFromFile1Click(Sender: TObject);
    procedure SaveAsGif1Click(Sender: TObject);
    procedure CloseSavingChanges1Click(Sender: TObject);
    procedure Rotate90clockwise1Click(Sender: TObject);
    procedure Rotate90counter1Click(Sender: TObject);
    procedure Rotate1801Click(Sender: TObject);
    procedure Rotate1Click(Sender: TObject);
    procedure Scale1Click(Sender: TObject);
    procedure BlackandWhite1Click(Sender: TObject);
    procedure SetHue1Click(Sender: TObject);
    procedure ChangeSaturation1Click(Sender: TObject);
    procedure Create1Click(Sender: TObject);
    procedure Addfromfile1Click(Sender: TObject);
    procedure CreateFromStrip1Click(Sender: TObject);
    procedure PreviewTimerTimer(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure ColorBtnClick(Sender: TObject);
    procedure Blur1Click(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure Undo1Click(Sender: TObject);
    procedure Cut1Click(Sender: TObject);
    procedure Copy1Click(Sender: TObject);
    procedure Paste1Click(Sender: TObject);
    procedure Edit1Click(Sender: TObject);
    procedure ResizeCanvas1Click(Sender: TObject);
    procedure Transparency1Click(Sender: TObject);
    procedure PreviewCheckClick(Sender: TObject);
    procedure SetLength1Click(Sender: TObject);
    procedure Stretch1Click(Sender: TObject);
    procedure Reverse1Click(Sender: TObject);
    procedure AddReverse1Click(Sender: TObject);
    procedure TranslationSequence1Click(Sender: TObject);
    procedure RotationSequence1Click(Sender: TObject);
    procedure Disappear1Click(Sender: TObject);
    procedure Crop1Click(Sender: TObject);
    procedure Colorize1Click(Sender: TObject);
    procedure FadetoColor1Click(Sender: TObject);
    procedure Shrink1Click(Sender: TObject);
    procedure Grow1Click(Sender: TObject);
    procedure Flatten1Click(Sender: TObject);
    procedure Raise1Click(Sender: TObject);
    procedure Overlay1Click(Sender: TObject);
    procedure Morph1Click(Sender: TObject);
    procedure Shift1Click(Sender: TObject);
    procedure Fade1Click(Sender: TObject);
    procedure CycleLeft1Click(Sender: TObject);
    procedure CycleRight1Click(Sender: TObject);
    procedure InterfaceTimerTimer(Sender: TObject);
    procedure SpeedValueChange(Sender: TObject);
    procedure Stretch2Click(Sender: TObject);
    procedure ImageViewDblClick(Sender: TObject);
    procedure ShiftHue1Click(Sender: TObject);
    procedure ColorizePartial1Click(Sender: TObject);
    procedure Boundary1Click(Sender: TObject);
    procedure Outline1Click(Sender: TObject);
    procedure Invert1Click(Sender: TObject);
  private
    procedure DrawButtons;
    procedure DrawStatus;
    procedure DrawImages;
    procedure AdaptIndices;
    procedure AdaptInterface(redraw: Boolean);
    function AddAFile(fname: string): Boolean;
    procedure CreateAnimation(kind, numb, val1, val2: Integer);
  public
    theani: TAnimation;
    undoani: TAnimation;
    current: Integer;
    ischanged: Boolean;
    savechanges: Boolean;
    previewcol: TColor;
    previewindex: Integer;
    placement: Integer;
    noexit: Boolean;
  end;

var
  EditSpriteForm: TEditSpriteForm;

function Sprite_Edit(sp: CSprite): Boolean;

implementation

{$R *.lfm}

function Sprite_Edit(sp: CSprite): Boolean;
var
  i: Integer;
  bmp: TBitmap;
begin
  EditSpriteForm.theani := TAnimation.Create(sp.width, sp.height);
  EditSpriteForm.theani.SetTransparent(sp.transparent);
  if sp.number = 0 then
    EditSpriteForm.theani.AddEmpty;
  for i := 0 to sp.number - 1 do
  begin
    bmp := sp.GetBitmapDI(i);
    EditSpriteForm.theani.Add(bmp);
    bmp.Free;
  end;
  EditSpriteForm.ischanged := False;
  EditSpriteForm.savechanges := False;
  EditSpriteForm.ShowModal;
  Result := False;
  if EditSpriteForm.ischanged and EditSpriteForm.savechanges then
  begin
    sp.ClearImages;
    for i := 0 to EditSpriteForm.theani.number - 1 do
      sp.AddBitmap(EditSpriteForm.theani.GetBitmap(i));
    Result := True;
  end;
  EditSpriteForm.theani.Free;
  EditSpriteForm.theani := nil;
end;

procedure TEditSpriteForm.DrawButtons;
begin
  SaveBtn.Enabled := theani.number > 0;
  UndoBtn.Enabled := theani <> nil;
  CutBtn.Enabled := (theani <> nil) and (current >= 0);
  CopyBtn.Enabled := (theani <> nil) and (current >= 0);
  PasteBtn.Enabled := (theani <> nil) and Clipboard.HasFormat(CF_Bitmap);
  LeftBtn.Enabled := (theani <> nil) and (current >= 1);
  RightBtn.Enabled := (theani <> nil) and (current >= 0) and (current < theani.number - 1);
  EditBtn.Enabled := (theani <> nil) and (current >= 0);
end;

procedure TEditSpriteForm.DrawStatus;
begin
  StatusBar1.Panels[0].Text := ' Frames: ' + IntToStr(theani.number);
  StatusBar1.Panels[1].Text := ' Size: ' + IntToStr(theani.width) + ' x ' + IntToStr(theani.height);
  if theani.transparent then
    StatusBar1.Panels[2].Text := ' Transparent'
  else
    StatusBar1.Panels[2].Text := ' Not transp.';
end;

procedure TEditSpriteForm.DrawImages;
var
  i: Integer;
  li: TListItem;
begin
  ImageView.Items.Clear;
  if theani = nil then Exit;
  try
    ImageView.LargeImages := nil;
    ImageView.SmallImages := nil;
    ImageView.LargeImages := theani.images;
    ImageView.SmallImages := theani.images;
    for i := 0 to theani.number - 1 do
    begin
      li := ImageView.Items.Add;
      li.ImageIndex := i;
      li.Caption := 'Image ' + IntToStr(i);
      if i = current then
        ImageView.Selected := li;
    end;
  except
    on e: Exception do
      ShowMessage(e.Message);
  end;
end;

procedure TEditSpriteForm.AdaptIndices;
begin
  if theani = nil then
    current := -1
  else if current >= theani.number then
    current := theani.number - 1
  else if current < -1 then
    current := -1;
end;

procedure TEditSpriteForm.AdaptInterface(redraw: Boolean);
begin
  AdaptIndices;
  DrawButtons;
  DrawStatus;
  if redraw then
    DrawImages;
end;

procedure TEditSpriteForm.FormShow(Sender: TObject);
begin
  if theani.number > 0 then
    current := 0
  else
    current := -1;
  AdaptInterface(True);
  undoani := TAnimation.Create(32, 32);
  undoani.Assign(theani);
  previewcol := clGray;
  previewindex := 0;
  PreviewTimer.Enabled := True;
  InterfaceTimer.Enabled := True;
end;

procedure TEditSpriteForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
var
  res: Integer;
begin
  if noexit then
  begin
    CloseAction := caNone;
    noexit := False;
    Exit;
  end;
  if ischanged and (not savechanges) then
  begin
    res := MessageDlg('Save the changes to the sprite?', mtWarning, [mbYes, mbNo, mbCancel], 0);
    if res = mrCancel then
    begin
      CloseAction := caNone;
      Exit;
    end;
    if res = mrYes then
      savechanges := True;
  end;
  PreviewTimer.Enabled := False;
  InterfaceTimer.Enabled := False;
  undoani.Free;
  undoani := nil;
end;

procedure TEditSpriteForm.ImageViewClick(Sender: TObject);
begin
  if ImageView.Selected <> nil then
    current := ImageView.Selected.Index
  else
    current := -1;
  AdaptInterface(False);
end;

procedure TEditSpriteForm.ImageViewDblClick(Sender: TObject);
begin
  if ImageView.Selected <> nil then
    current := ImageView.Selected.Index
  else
    current := -1;
  AdaptInterface(False);
  if current >= 0 then
    EditImage1Click(EditImage1);
end;

procedure TEditSpriteForm.InterfaceTimerTimer(Sender: TObject);
begin
  DrawButtons;
end;

procedure TEditSpriteForm.PreviewCheckClick(Sender: TObject);
begin
  PreviewBox.Visible := PreviewCheck.Checked;
  PreviewPanel.Visible := PreviewCheck.Checked;
end;

procedure TEditSpriteForm.PreviewTimerTimer(Sender: TObject);
var
  bmp, sbmp: TBitmap;
  oldtrans: Boolean;
begin
  if theani = nil then Exit;
  if not PreviewCheck.Checked then Exit;
  bmp := Bitmap24_CreateColor(theani.width, theani.height, previewcol);
  if theani.number > 0 then
  begin
    if previewindex >= theani.number then
      previewindex := 0;
    sbmp := theani.GetBitmap(previewindex);
    oldtrans := sbmp.Transparent;
    sbmp.Transparent := theani.transparent;
    sbmp.TransparentColor := Bitmap24_TransparentColor(sbmp) and $FFFFFF;
    sbmp.TransparentMode := tmFixed;
    bmp.Canvas.Draw(0, 0, sbmp);
    sbmp.Transparent := oldtrans;
    Inc(previewindex);
  end;
  PreviewBox.Color := previewcol;
  PreviewImage.Picture.Assign(bmp);
  PreviewImage.Width := bmp.Width;
  PreviewImage.Height := bmp.Height;
  PreviewImage.Transparent := theani.transparent;
  bmp.Free;
end;

procedure TEditSpriteForm.SpeedValueChange(Sender: TObject);
begin
  PreviewTimer.Enabled := PreviewCheck.Checked and (SpeedValue.Value <> 0);
  if PreviewTimer.Enabled then
    PreviewTimer.Interval := 1000 div SpeedValue.Value;
end;

procedure TEditSpriteForm.ColorBtnClick(Sender: TObject);
begin
  PreviewColorDialog.Color := previewcol;
  if PreviewColorDialog.Execute then
    previewcol := PreviewColorDialog.Color;
end;

procedure TEditSpriteForm.File1Click(Sender: TObject);
begin
  SaveAsStrip1.Enabled := theani.number > 0;
end;

procedure TEditSpriteForm.New1Click(Sender: TObject);
var
  w, h: Integer;
begin
  w := theani.width;
  h := theani.height;
  if Query2Values('Create a new sprite', 'Width:', w, 'Height:', h, 1, 9999, 1, 9999) then
  begin
    if (w > 0) and (h > 0) then
    begin
      undoani.Free;
      undoani := theani;
      theani := TAnimation.Create(w, h);
      theani.Assign(undoani);
      theani.SetTransparent(undoani.transparent);
      theani.AddEmpty;
      current := 0;
      ischanged := True;
      AdaptInterface(True);
    end;
  end;
end;

function TEditSpriteForm.AddAFile(fname: string): Boolean;
var
  ani: TAnimation;
  i, w, h: Integer;
begin
  Result := False;
  try
    ani := TAnimation.CreateFromFile(fname);
  except
    Exit;
  end;
  if (ani = nil) or (ani.number = 0) then Exit;
  undoani.Assign(theani);
  if (theani.width <> ani.width) or (theani.height <> ani.height) then
  begin
    if placement = -2 then
      placement := Animation_GetPlacement;
    w := Max(theani.width, ani.width);
    h := Max(theani.height, ani.height);
    case placement of
      -1:
        begin
          ani.Free;
          Exit;
        end;
      0: ani.Resize(theani.width, theani.height, 7);
      1: ani.Resize(theani.width, theani.height, 5);
      2: ani.Stretch(theani.width, theani.height, 3);
      3: theani.Resize(ani.width, ani.height, 7);
      4: theani.Resize(ani.width, ani.height, 5);
      5: theani.Stretch(ani.width, ani.height, 3);
      6:
        begin
          theani.Resize(w, h, 7);
          ani.Resize(w, h, 7);
        end;
      7:
        begin
          theani.Resize(w, h, 5);
          ani.Resize(w, h, 5);
        end;
      8:
        begin
          theani.Stretch(w, h, 3);
          ani.Stretch(w, h, 3);
        end;
    end;
  end;
  for i := 0 to ani.number - 1 do
    theani.Add(ani.GetBitmap(i));
  ani.Free;
  Result := True;
end;

procedure TEditSpriteForm.CreateFromFile1Click(Sender: TObject);
var
  ani: TAnimation;
  i: Integer;
begin
  if DirectoryExists(pref_spritedir) then
    OpenPictureDialog1.InitialDir := pref_spritedir
  else
    OpenPictureDialog1.InitialDir := '';
  if not OpenPictureDialog1.Execute then Exit;
  pref_spritedir := ExtractFilePath(OpenPictureDialog1.FileName);
  try
    ani := TAnimation.CreateFromFile(OpenPictureDialog1.Files[0]);
    if (ani = nil) or (ani.number = 0) then Exit;
    ani.SetTransparent(theani.transparent);
    undoani.Free;
    undoani := theani;
    theani := ani;
  except
    ShowMessage('Could not load the particular file.');
    Exit;
  end;
  placement := -2;
  for i := 1 to OpenPictureDialog1.Files.Count - 1 do
  begin
    if not AddAFile(OpenPictureDialog1.Files[i]) then
    begin
      ShowMessage('Could not load the particular file.');
      Exit;
    end;
  end;
  current := 0;
  ischanged := True;
  AdaptInterface(True);
end;

procedure TEditSpriteForm.Addfromfile1Click(Sender: TObject);
var
  i: Integer;
begin
  if DirectoryExists(pref_spritedir) then
    OpenPictureDialog1.InitialDir := pref_spritedir
  else
    OpenPictureDialog1.InitialDir := '';
  if not OpenPictureDialog1.Execute then Exit;
  pref_spritedir := ExtractFilePath(OpenPictureDialog1.FileName);
  placement := -2;
  undoani.Assign(theani);
  for i := 0 to OpenPictureDialog1.Files.Count - 1 do
  begin
    if not AddAFile(OpenPictureDialog1.Files[i]) then
    begin
      ShowMessage('Did not load the particular file.');
      Exit;
    end;
  end;
  current := 0;
  ischanged := True;
  AdaptInterface(True);
end;

procedure TEditSpriteForm.SaveAsGif1Click(Sender: TObject);
begin
  if DirectoryExists(pref_spritedir) then
    SaveGifDialog1.InitialDir := pref_spritedir
  else
    SaveGifDialog1.InitialDir := '';
  if not SaveGifDialog1.Execute then Exit;
  pref_spritedir := ExtractFilePath(SaveGifDialog1.FileName);
  theani.SaveAsGIF(SaveGifDialog1.FileName);
end;

procedure TEditSpriteForm.SaveAsStrip1Click(Sender: TObject);
begin
  if DirectoryExists(pref_stripdir) then
    SaveStripDialog1.InitialDir := pref_stripdir
  else
    SaveStripDialog1.InitialDir := '';
  if not SaveStripDialog1.Execute then Exit;
  pref_stripdir := ExtractFilePath(SaveStripDialog1.FileName);
  theani.SaveAsStrip(SaveStripDialog1.FileName);
end;

procedure TEditSpriteForm.CreateFromStrip1Click(Sender: TObject);
var
  ani: TAnimation;
begin
  if DirectoryExists(pref_stripdir) then
    OpenStripDialog1.InitialDir := pref_stripdir
  else
    OpenStripDialog1.InitialDir := '';
  if not OpenStripDialog1.Execute then Exit;
  pref_stripdir := ExtractFilePath(OpenStripDialog1.FileName);
  ani := CreateAnimationFromStrip(OpenStripDialog1.FileName);
  if (ani = nil) or (ani.number = 0) then Exit;
  ani.SetTransparent(theani.transparent);
  undoani.Free;
  undoani := theani;
  theani := ani;
  current := 0;
  ischanged := True;
  AdaptInterface(True);
end;

procedure TEditSpriteForm.AddFromStrip1Click(Sender: TObject);
var
  ani: TAnimation;
  i: Integer;
begin
  if DirectoryExists(pref_stripdir) then
    OpenStripDialog1.InitialDir := pref_stripdir
  else
    OpenStripDialog1.InitialDir := '';
  if not OpenStripDialog1.Execute then Exit;
  pref_stripdir := ExtractFilePath(OpenStripDialog1.FileName);
  ani := AddAnimationFromStrip(OpenStripDialog1.FileName, theani.width, theani.height);
  if (ani = nil) or (ani.number = 0) then Exit;
  undoani.Assign(theani);
  for i := 0 to ani.number - 1 do
    theani.Add(ani.GetBitmap(i));
  ani.Free;
  current := 0;
  ischanged := True;
  AdaptInterface(True);
end;

procedure TEditSpriteForm.CloseSavingChanges1Click(Sender: TObject);
begin
  savechanges := True;
  Close;
end;

procedure TEditSpriteForm.Edit1Click(Sender: TObject);
begin
  Undo1.Enabled := theani <> nil;
  Cut1.Enabled := (theani <> nil) and (current >= 0);
  Copy1.Enabled := (theani <> nil) and (current >= 0);
  Paste1.Enabled := (theani <> nil) and Clipboard.HasFormat(CF_Bitmap);
  AddEmpty1.Enabled := theani <> nil;
  InsertEmpty1.Enabled := theani <> nil;
  ClearImage1.Enabled := (theani <> nil) and (current >= 0);
  DeleteImage1.Enabled := (theani <> nil) and (current >= 0);
  MoveLeftImage1.Enabled := (theani <> nil) and (current >= 1);
  MoveRightImage1.Enabled := (theani <> nil) and (current >= 0) and (current < theani.number - 1);
  EditImage1.Enabled := (theani <> nil) and (current >= 0);
end;

procedure TEditSpriteForm.Undo1Click(Sender: TObject);
var
  tmp: TAnimation;
begin
  tmp := theani;
  theani := undoani;
  undoani := tmp;
  AdaptInterface(True);
end;

procedure TEditSpriteForm.Cut1Click(Sender: TObject);
begin
  Copy1Click(Copy1);
  DeleteImage1Click(Sender);
end;

procedure TEditSpriteForm.Copy1Click(Sender: TObject);
begin
  try
    theani.GetBitmap(current).SaveToClipboardFormat(CF_Bitmap);
  except
  end;
end;

procedure TEditSpriteForm.Paste1Click(Sender: TObject);
var
  bmp: TBitmap;
  ani: TAnimation;
  w, h, pl: Integer;
begin
  undoani.Assign(theani);
  bmp := TBitmap.Create;
  ani := nil;
  try
    bmp.LoadFromClipboardFormat(CF_Bitmap);
    ani := TAnimation.CreateFromGraphic(bmp);
    ani.SetTransparent(theani.transparent);
    if (theani.width <> ani.width) or (theani.height <> ani.height) then
    begin
      w := Max(theani.width, ani.width);
      h := Max(theani.height, ani.height);
      pl := Animation_GetPlacement;
      case pl of
        -1:
          begin
            bmp.Free;
            bmp := nil;
            ani.Free;
            ani := nil;
            Exit;
          end;
        0: ani.Resize(theani.width, theani.height, 7);
        1: ani.Resize(theani.width, theani.height, 5);
        2: ani.Stretch(theani.width, theani.height, 3);
        3: theani.Resize(ani.width, ani.height, 7);
        4: theani.Resize(ani.width, ani.height, 5);
        5: theani.Stretch(ani.width, ani.height, 3);
        6:
          begin
            theani.Resize(w, h, 7);
            ani.Resize(w, h, 7);
          end;
        7:
          begin
            theani.Resize(w, h, 5);
            ani.Resize(w, h, 5);
          end;
        8:
          begin
            theani.Stretch(w, h, 3);
            ani.Stretch(w, h, 3);
          end;
      end;
    end;
    theani.Insert(current, ani.GetBitmap(0));
    Inc(current);
  finally
    bmp.Free;
    ani.Free;
  end;
  ischanged := True;
  AdaptInterface(True);
end;

procedure TEditSpriteForm.ClearImage1Click(Sender: TObject);
begin
  undoani.Assign(theani);
  theani.Delete(current);
  theani.InsertEmpty(current);
  ischanged := True;
  AdaptInterface(True);
end;

procedure TEditSpriteForm.DeleteImage1Click(Sender: TObject);
begin
  undoani.Assign(theani);
  theani.Delete(current);
  ischanged := True;
  AdaptInterface(True);
end;

procedure TEditSpriteForm.MoveLeftImage1Click(Sender: TObject);
begin
  undoani.Assign(theani);
  theani.Move(current, current - 1);
  Dec(current);
  ischanged := True;
  AdaptInterface(True);
end;

procedure TEditSpriteForm.MoveRightImage1Click(Sender: TObject);
begin
  undoani.Assign(theani);
  theani.Move(current, current + 1);
  Inc(current);
  ischanged := True;
  AdaptInterface(True);
end;

procedure TEditSpriteForm.AddEmpty1Click(Sender: TObject);
begin
  undoani.Assign(theani);
  theani.AddEmpty;
  current := theani.number - 1;
  ischanged := True;
  AdaptInterface(True);
end;

procedure TEditSpriteForm.InsertEmpty1Click(Sender: TObject);
begin
  undoani.Assign(theani);
  theani.InsertEmpty(current);
  ischanged := True;
  AdaptInterface(True);
end;

procedure TEditSpriteForm.EditImage1Click(Sender: TObject);
var
  bmp: TBitmap;
  nextact: Integer;
begin
  noexit := True;
  EditSpriteForm.Hide;
  nextact := 0;
  repeat
    bmp := TBitmap.Create;
    try
      bmp.PixelFormat := pf24bit;
      bmp.Assign(theani.GetBitmap(current));
      if Image_Edit(bmp, theani.number = 1, theani.transparent,
        nextact = 0, current > 0, current < theani.number - 1, nextact) then
      begin
        undoani.Assign(theani);
        if theani.number = 1 then
          theani.Resize(bmp.Width, bmp.Height, 0);
        theani.Replace(current, bmp);
        ischanged := True;
        AdaptInterface(True);
      end;
      if nextact < 0 then
        Dec(current);
      if nextact > 0 then
        Inc(current);
    finally
      bmp.Free;
    end;
  until nextact = 0;
  EditSpriteForm.Show;
end;

procedure TEditSpriteForm.Transform1Click(Sender: TObject);
begin
  Mirror1.Enabled := (theani <> nil) and (theani.number > 0);
  Flip1.Enabled := (theani <> nil) and (theani.number > 0);
  Shift1.Enabled := (theani <> nil) and (theani.number > 0);
  Rotate90clockwise1.Enabled := (theani <> nil) and (theani.number > 0);
  Rotate90counter1.Enabled := (theani <> nil) and (theani.number > 0);
  Rotate1801.Enabled := (theani <> nil) and (theani.number > 0);
  Rotate1.Enabled := (theani <> nil) and (theani.number > 0);
  Stretch2.Enabled := (theani <> nil) and (theani.number > 0);
  Scale1.Enabled := (theani <> nil) and (theani.number > 0);
end;

procedure TEditSpriteForm.Mirror1Click(Sender: TObject);
begin
  Screen.Cursor := crHourGlass;
  undoani.Assign(theani);
  theani.Mirror;
  ischanged := True;
  AdaptInterface(True);
  Screen.Cursor := crDefault;
end;

procedure TEditSpriteForm.Flip1Click(Sender: TObject);
begin
  Screen.Cursor := crHourGlass;
  undoani.Assign(theani);
  theani.Flip;
  ischanged := True;
  AdaptInterface(True);
  Screen.Cursor := crDefault;
end;

procedure TEditSpriteForm.Shift1Click(Sender: TObject);
var
  dx, dy: Integer;
begin
  dx := 0;
  dy := 0;
  if Query2Values('Shift the images', 'horizontal:', dx, 'vertical:', dy) then
  begin
    Screen.Cursor := crHourGlass;
    undoani.Assign(theani);
    theani.Shift(dx, dy);
    ischanged := True;
    AdaptInterface(True);
    Screen.Cursor := crDefault;
  end;
end;

procedure TEditSpriteForm.Rotate90clockwise1Click(Sender: TObject);
begin
  Screen.Cursor := crHourGlass;
  undoani.Assign(theani);
  theani.Rotate(270, 1);
  ischanged := True;
  AdaptInterface(True);
  Screen.Cursor := crDefault;
end;

procedure TEditSpriteForm.Rotate90counter1Click(Sender: TObject);
begin
  Screen.Cursor := crHourGlass;
  undoani.Assign(theani);
  theani.Rotate(90, 1);
  ischanged := True;
  AdaptInterface(True);
  Screen.Cursor := crDefault;
end;

procedure TEditSpriteForm.Rotate1801Click(Sender: TObject);
begin
  Screen.Cursor := crHourGlass;
  undoani.Assign(theani);
  theani.Rotate(180, 1);
  ischanged := True;
  AdaptInterface(True);
  Screen.Cursor := crDefault;
end;

procedure TEditSpriteForm.Rotate1Click(Sender: TObject);
var
  ang, qual: Integer;
begin
  ang := 45;
  qual := 3;
  if Query2Values('Rotate the images', 'Angle in degrees (0-360):', ang,
    'Quality (1-9):', qual, 0, 360, 1, 9) then
  begin
    if qual < 1 then qual := 1;
    if qual > 9 then qual := 9;
    Screen.Cursor := crHourGlass;
    undoani.Assign(theani);
    theani.Rotate(ang, qual);
    ischanged := True;
    AdaptInterface(True);
    Screen.Cursor := crDefault;
  end;
end;

procedure TEditSpriteForm.ResizeCanvas1Click(Sender: TObject);
begin
  ResizeDialog.SetShowQuality(False);
  ResizeDialog.SetShowPosition(True);
  ResizeDialog.Caption := 'Resize';
  ResizeDialog.SetImageWidth(theani.width);
  ResizeDialog.SetImageHeight(theani.height);
  if ResizeDialog.Execute then
  begin
    Screen.Cursor := crHourGlass;
    undoani.Assign(theani);
    theani.Resize(ResizeDialog.GetImageWidth, ResizeDialog.GetImageHeight,
      ResizeDialog.GetCorner);
    ischanged := True;
    AdaptInterface(True);
    Screen.Cursor := crDefault;
  end;
end;

procedure TEditSpriteForm.Stretch2Click(Sender: TObject);
begin
  ResizeDialog.SetShowQuality(True);
  ResizeDialog.SetShowPosition(False);
  ResizeDialog.Caption := 'Stretch Images';
  ResizeDialog.SetImageWidth(theani.width);
  ResizeDialog.SetImageHeight(theani.height);
  if ResizeDialog.Execute then
  begin
    Screen.Cursor := crHourGlass;
    undoani.Assign(theani);
    theani.Stretch(ResizeDialog.GetImageWidth, ResizeDialog.GetImageHeight,
      ResizeDialog.GetQuality);
    ischanged := True;
    AdaptInterface(True);
    Screen.Cursor := crDefault;
  end;
end;

procedure TEditSpriteForm.Scale1Click(Sender: TObject);
begin
  ResizeDialog.SetShowQuality(True);
  ResizeDialog.SetShowPosition(True);
  ResizeDialog.Caption := 'Scale Images';
  ResizeDialog.SetImageWidth(theani.width);
  ResizeDialog.SetImageHeight(theani.height);
  if ResizeDialog.Execute then
  begin
    Screen.Cursor := crHourGlass;
    undoani.Assign(theani);
    theani.ScaleSize(ResizeDialog.GetImageWidth, ResizeDialog.GetImageHeight,
      ResizeDialog.GetQuality, ResizeDialog.GetCorner);
    ischanged := True;
    AdaptInterface(True);
    Screen.Cursor := crDefault;
  end;
end;

procedure TEditSpriteForm.Images1Click(Sender: TObject);
begin
  CycleLeft1.Enabled := (theani <> nil) and (theani.number > 0);
  CycleRight1.Enabled := (theani <> nil) and (theani.number > 0);
  BlackandWhite1.Enabled := (theani <> nil) and (theani.number > 0);
  SetHue1.Enabled := (theani <> nil) and (theani.number > 0);
  ChangeSaturation1.Enabled := (theani <> nil) and (theani.number > 0);
  Fade1.Enabled := (theani <> nil) and (theani.number > 0);
  Transparency1.Enabled := (theani <> nil) and (theani.number > 0);
  Blur1.Enabled := (theani <> nil) and (theani.number > 0);
  Crop1.Enabled := (theani <> nil) and (theani.number > 0);
end;

procedure TEditSpriteForm.CycleLeft1Click(Sender: TObject);
begin
  undoani.Assign(theani);
  theani.Move(0, theani.number - 1);
  ischanged := True;
  AdaptInterface(True);
end;

procedure TEditSpriteForm.CycleRight1Click(Sender: TObject);
begin
  undoani.Assign(theani);
  theani.Move(theani.number - 1, 0);
  ischanged := True;
  AdaptInterface(True);
end;

procedure TEditSpriteForm.BlackandWhite1Click(Sender: TObject);
begin
  Screen.Cursor := crHourGlass;
  undoani.Assign(theani);
  theani.BW;
  ischanged := True;
  AdaptInterface(True);
  Screen.Cursor := crDefault;
end;

procedure TEditSpriteForm.SetHue1Click(Sender: TObject);
begin
  HueDialog.SetTestBitmap(theani.GetBitmap(0));
  HueDialog.transparent := theani.transparent;
  if HueDialog.Execute(0) then
  begin
    Screen.Cursor := crHourGlass;
    undoani.Assign(theani);
    theani.SetHue(HueDialog.GetHue);
    ischanged := True;
    AdaptInterface(True);
    Screen.Cursor := crDefault;
  end;
end;

procedure TEditSpriteForm.ColorizePartial1Click(Sender: TObject);
begin
  HueDialog.SetTestBitmap(theani.GetBitmap(0));
  HueDialog.transparent := theani.transparent;
  if HueDialog.Execute(2) then
  begin
    Screen.Cursor := crHourGlass;
    undoani.Assign(theani);
    theani.SetHuePartial(HueDialog.GetOldHue - HueDialog.GetPrecision,
      HueDialog.GetOldHue + HueDialog.GetPrecision, HueDialog.GetHue);
    ischanged := True;
    AdaptInterface(True);
    Screen.Cursor := crDefault;
  end;
end;

procedure TEditSpriteForm.ShiftHue1Click(Sender: TObject);
begin
  HueDialog.SetTestBitmap(theani.GetBitmap(0));
  HueDialog.transparent := theani.transparent;
  if HueDialog.Execute(1) then
  begin
    Screen.Cursor := crHourGlass;
    undoani.Assign(theani);
    theani.ShiftHue(HueDialog.GetHue);
    ischanged := True;
    AdaptInterface(True);
    Screen.Cursor := crDefault;
  end;
end;

procedure TEditSpriteForm.ChangeSaturation1Click(Sender: TObject);
begin
  ValueDialog.SetTestBitmap(theani.GetBitmap(0));
  ValueDialog.transparent := theani.transparent;
  if ValueDialog.Execute then
  begin
    Screen.Cursor := crHourGlass;
    undoani.Assign(theani);
    theani.ChangeValue(ValueDialog.GetValue);
    theani.ChangeSaturation(ValueDialog.GetSaturation);
    ischanged := True;
    AdaptInterface(True);
    Screen.Cursor := crDefault;
  end;
end;

procedure TEditSpriteForm.Invert1Click(Sender: TObject);
begin
  Screen.Cursor := crHourGlass;
  undoani.Assign(theani);
  theani.Invert;
  ischanged := True;
  AdaptInterface(True);
  Screen.Cursor := crDefault;
end;

procedure TEditSpriteForm.Fade1Click(Sender: TObject);
var
  val: Integer;
begin
  val := 128;
  if Query1Value('Fade to a color', 'Amount (0-256):', val, 0, 256) then
  begin
    if val >= 0 then
    begin
      if val > 256 then val := 256;
      if ColorDialog1.Execute then
      begin
        Screen.Cursor := crHourGlass;
        undoani.Assign(theani);
        theani.Fade(ColorDialog1.Color, val);
        ischanged := True;
        AdaptInterface(True);
        Screen.Cursor := crDefault;
      end;
    end;
  end;
end;

procedure TEditSpriteForm.Transparency1Click(Sender: TObject);
var
  val: Integer;
begin
  val := 128;
  if Query1Value('Screen door transparency', 'Transparency (0-256):', val, 0, 256) then
  begin
    if val >= 0 then
    begin
      if val > 256 then val := 256;
      Screen.Cursor := crHourGlass;
      undoani.Assign(theani);
      theani.Transparency(val);
      ischanged := True;
      AdaptInterface(True);
      Screen.Cursor := crDefault;
    end;
  end;
end;

procedure TEditSpriteForm.Blur1Click(Sender: TObject);
var
  val: Integer;
begin
  val := 3;
  if Query1Value('Blurring the Images', 'Amount of blur (1-9):', val, 1, 9) then
  begin
    if val >= 1 then
    begin
      if val > 9 then val := 9;
      Screen.Cursor := crHourGlass;
      undoani.Assign(theani);
      theani.Blur(val);
      ischanged := True;
      AdaptInterface(True);
      Screen.Cursor := crDefault;
    end;
  end;
end;

procedure TEditSpriteForm.Boundary1Click(Sender: TObject);
var
  res: Integer;
begin
  if ColorDialog1.Execute then
  begin
    res := MessageDlg('Remove the current image?', mtConfirmation, [mbYes, mbNo, mbCancel], 0);
    if res = mrCancel then Exit;
    Screen.Cursor := crHourGlass;
    undoani.Assign(theani);
    theani.Outline(ColorDialog1.Color, True, res = mrYes);
    ischanged := True;
    AdaptInterface(True);
    Screen.Cursor := crDefault;
  end;
end;

procedure TEditSpriteForm.Outline1Click(Sender: TObject);
var
  res: Integer;
begin
  if ColorDialog1.Execute then
  begin
    res := MessageDlg('Remove the current image?', mtConfirmation, [mbYes, mbNo, mbCancel], 0);
    if res = mrCancel then Exit;
    Screen.Cursor := crHourGlass;
    undoani.Assign(theani);
    theani.Outline(ColorDialog1.Color, False, res = mrYes);
    ischanged := True;
    AdaptInterface(True);
    Screen.Cursor := crDefault;
  end;
end;

procedure TEditSpriteForm.Crop1Click(Sender: TObject);
var
  val: Integer;
begin
  val := 1;
  if Query1Value('Cropping the Images', 'Border:', val, 0, 9999) then
  begin
    if val < 0 then val := 0;
    Screen.Cursor := crHourGlass;
    undoani.Assign(theani);
    theani.Crop(val);
    ischanged := True;
    AdaptInterface(True);
    Screen.Cursor := crDefault;
  end;
end;

procedure TEditSpriteForm.Create1Click(Sender: TObject);
begin
  SetLength1.Enabled := (theani <> nil) and (theani.number > 0);
  Stretch1.Enabled := (theani <> nil) and (theani.number > 0);
  Reverse1.Enabled := (theani <> nil) and (theani.number > 0);
  AddReverse1.Enabled := (theani <> nil) and (theani.number > 0);
  TranslationSequence1.Enabled := (theani <> nil) and (theani.number > 0);
  RotationSequence1.Enabled := (theani <> nil) and (theani.number > 0);
  Colorize1.Enabled := (theani <> nil) and (theani.number > 0);
  FadetoColor1.Enabled := (theani <> nil) and (theani.number > 0);
  Disappear1.Enabled := (theani <> nil) and (theani.number > 0);
  Shrink1.Enabled := (theani <> nil) and (theani.number > 0);
  Grow1.Enabled := (theani <> nil) and (theani.number > 0);
  Flatten1.Enabled := (theani <> nil) and (theani.number > 0);
  Raise1.Enabled := (theani <> nil) and (theani.number > 0);
  Overlay1.Enabled := (theani <> nil) and (theani.number > 0);
  Morph1.Enabled := (theani <> nil) and (theani.number > 0);
end;

procedure TEditSpriteForm.CreateAnimation(kind, numb, val1, val2: Integer);
var
  ani: TAnimation;
begin
  if (theani = nil) or (theani.number = 0) then Exit;
  Screen.Cursor := crHourGlass;
  case kind of
    0: ani := Animation_SetLength(theani, numb);
    1: ani := Animation_Stretch(theani, numb);
    2: ani := Animation_Reverse(theani);
    3: ani := Animation_AddReverse(theani);
    4: ani := Animation_Translate(theani, numb, val1, val2);
    5: ani := Animation_Rotate(theani, numb, val1, val2);
    6: ani := Animation_Colorize(theani, numb, val1);
    7: ani := Animation_FadeToColor(theani, numb, val1);
    8: ani := Animation_Shrink(theani, numb, val1, val2);
    9: ani := Animation_Grow(theani, numb, val1, val2);
    10: ani := Animation_Disappear(theani, numb);
    11: ani := Animation_Flatten(theani, numb, val1, val2);
    12: ani := Animation_Raise(theani, numb, val1, val2);
  else
    ShowMessage('Not yet Implemented');
    Screen.Cursor := crDefault;
    Exit;
  end;
  ani.SetTransparent(theani.transparent);
  undoani.Free;
  undoani := theani;
  theani := ani;
  ischanged := True;
  AdaptInterface(True);
  Screen.Cursor := crDefault;
end;

procedure TEditSpriteForm.SetLength1Click(Sender: TObject);
var
  numb: Integer;
begin
  numb := theani.number;
  if Query1Value('Animation Length', 'Number of frames:', numb, 1, 9999) then
    if numb >= 1 then
      CreateAnimation(0, numb, 0, 0);
end;

procedure TEditSpriteForm.Stretch1Click(Sender: TObject);
var
  numb: Integer;
begin
  numb := theani.number;
  if Query1Value('Animation Stretch', 'Number of frames:', numb, 1, 9999) then
    if numb >= 1 then
      CreateAnimation(1, numb, 0, 0);
end;

procedure TEditSpriteForm.Reverse1Click(Sender: TObject);
begin
  CreateAnimation(2, 0, 0, 0);
end;

procedure TEditSpriteForm.AddReverse1Click(Sender: TObject);
begin
  CreateAnimation(3, 0, 0, 0);
end;

procedure TEditSpriteForm.TranslationSequence1Click(Sender: TObject);
var
  numb, dx, dy: Integer;
begin
  numb := theani.number;
  dx := 0;
  dy := 0;
  if Query3Values('Animation Translate', 'Number of frames:', numb,
    'horizontal:', dx, 'vertical:', dy, 1, 9999, 0, 9999, 0, 9999) then
    if numb > 1 then
      CreateAnimation(4, numb, dx, dy);
end;

procedure TEditSpriteForm.RotationSequence1Click(Sender: TObject);
var
  numb, ang: Integer;
begin
  numb := theani.number;
  ang := 360;
  if Query2Values('Animation Rotate', 'Number of frames:', numb,
    'Degrees (0-360):', ang, 1, 9999, 0, 360) then
  begin
    if numb > 1 then
    begin
      if TMenuItem(Sender).Tag = 1 then
        ang := -ang;
      CreateAnimation(5, numb, 3, ang);
    end;
  end;
end;

procedure TEditSpriteForm.Colorize1Click(Sender: TObject);
var
  numb: Integer;
begin
  numb := theani.number;
  if Query1Value('Animation Colorize', 'Number of frames:', numb, 1, 9999) then
  begin
    if numb > 1 then
    begin
      HueDialog.SetTestBitmap(theani.GetBitmap(0));
      HueDialog.transparent := theani.transparent;
      if HueDialog.Execute(0) then
        CreateAnimation(6, numb, HueDialog.GetHue, 0);
    end;
  end;
end;

procedure TEditSpriteForm.FadetoColor1Click(Sender: TObject);
var
  numb: Integer;
begin
  numb := theani.number;
  if Query1Value('Animation Fade', 'Number of frames:', numb, 1, 9999) then
    if numb > 1 then
      if ColorDialog1.Execute then
        CreateAnimation(7, numb, ColorDialog1.Color, 0);
end;

procedure TEditSpriteForm.Disappear1Click(Sender: TObject);
var
  numb: Integer;
begin
  numb := theani.number;
  if Query1Value('Animation Disappear', 'Number of frames:', numb, 1, 9999) then
    if numb > 1 then
      CreateAnimation(10, numb, 0, 0);
end;

procedure TEditSpriteForm.Shrink1Click(Sender: TObject);
var
  numb: Integer;
begin
  numb := theani.number;
  if Query1Value('Animation Shrink', 'Number of frames:', numb, 1, 9999) then
    if numb > 1 then
      CreateAnimation(8, numb, 3, TMenuItem(Sender).Tag);
end;

procedure TEditSpriteForm.Grow1Click(Sender: TObject);
var
  numb: Integer;
begin
  numb := theani.number;
  if Query1Value('Animation Grow', 'Number of frames:', numb, 1, 9999) then
    if numb > 1 then
      CreateAnimation(9, numb, 3, TMenuItem(Sender).Tag);
end;

procedure TEditSpriteForm.Flatten1Click(Sender: TObject);
var
  numb: Integer;
begin
  numb := theani.number;
  if Query1Value('Animation Flatten', 'Number of frames:', numb, 1, 9999) then
    if numb > 1 then
      CreateAnimation(11, numb, 3, TMenuItem(Sender).Tag);
end;

procedure TEditSpriteForm.Raise1Click(Sender: TObject);
var
  numb: Integer;
begin
  numb := theani.number;
  if Query1Value('Animation Raise', 'Number of frames:', numb, 1, 9999) then
    if numb > 1 then
      CreateAnimation(12, numb, 3, TMenuItem(Sender).Tag);
end;

procedure TEditSpriteForm.Overlay1Click(Sender: TObject);
var
  numb: Integer;
  ani, ani2: TAnimation;
begin
  numb := theani.number;
  if Query1Value('Animation Overlay', 'Number of frames:', numb, 1, 9999) then
  begin
    if numb >= 1 then
    begin
      if (theani = nil) or (theani.number = 0) then Exit;
      if not OpenPictureDialog1.Execute then Exit;
      Screen.Cursor := crHourGlass;
      ani2 := TAnimation.CreateFromFile(OpenPictureDialog1.FileName);
      if ani2 = nil then
      begin
        Screen.Cursor := crDefault;
        Exit;
      end;
      ani2.Stretch(theani.width, theani.height, 3);
      ani := Animation_Overlay(theani, ani2, numb);
      ani2.Free;
      ani.SetTransparent(theani.transparent);
      undoani.Free;
      undoani := theani;
      theani := ani;
      ischanged := True;
      AdaptInterface(True);
      Screen.Cursor := crDefault;
    end;
  end;
end;

procedure TEditSpriteForm.Morph1Click(Sender: TObject);
var
  numb: Integer;
  ani, ani2: TAnimation;
begin
  numb := theani.number;
  if Query1Value('Animation Morph', 'Number of frames:', numb, 1, 9999) then
  begin
    if numb > 1 then
    begin
      if (theani = nil) or (theani.number = 0) then Exit;
      if not OpenPictureDialog1.Execute then Exit;
      Screen.Cursor := crHourGlass;
      ani2 := TAnimation.CreateFromFile(OpenPictureDialog1.FileName);
      if ani2 = nil then
      begin
        Screen.Cursor := crDefault;
        Exit;
      end;
      ani2.Stretch(theani.width, theani.height, 3);
      ani := Animation_Morph(theani, ani2, numb);
      ani2.Free;
      ani.SetTransparent(theani.transparent);
      undoani.Free;
      undoani := theani;
      theani := ani;
      ischanged := True;
      AdaptInterface(True);
      Screen.Cursor := crDefault;
    end;
  end;
end;

end.
