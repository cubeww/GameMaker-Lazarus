unit SpriteEditor_Form;

{$mode delphi}{$H+}

interface

uses
  Windows, Classes, SysUtils, Types, Math, Forms, Controls, Graphics, Dialogs, Menus,
  ComCtrls, ExtCtrls, StdCtrls, Buttons,
  MOcomponents, ThdTimer, Maker_Images,
  BM32_Color, BM32_Bitmap, Sprite_Class, SpriteEditor_Class;

type
  TSpriteEditorForm = class(TForm)
    ImageView: TListView;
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
    StatusBar1: TStatusBar;
    N7: TMenuItem;
    ClearImage1: TMenuItem;
    N8: TMenuItem;
    EditImage1: TMenuItem;
    Transform1: TMenuItem;
    Create1: TMenuItem;
    Mirror1: TMenuItem;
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
    Save1: TMenuItem;
    CloseSavingChanges1: TMenuItem;
    CreateFromStrip1: TMenuItem;
    N16: TMenuItem;
    PreviewColorDialog: TColorDialog;
    PreviewTimer: TThreadedTimer;
    N20: TMenuItem;
    Blur1: TMenuItem;
    ToolBar1: TToolBar;
    AddFromFile1: TMenuItem;
    Edit1: TMenuItem;
    Redo1: TMenuItem;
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
    SpeedValue: TValueEdit;
    Stretch2: TMenuItem;
    ToolButton4: TToolButton;
    ToolButton6: TToolButton;
    Label1: TLabel;
    ColorizePartial1: TMenuItem;
    Label2: TLabel;
    Outline1: TMenuItem;
    Invert1: TMenuItem;
    TheImages: TImageList;
    EraseBackground1: TMenuItem;
    MakeSolid1: TMenuItem;
    SmoothEdges1: TMenuItem;
    Glow1: TMenuItem;
    Shadow1: TMenuItem;
    N9: TMenuItem;
    N10: TMenuItem;
    SetTransparencyBackground1: TMenuItem;
    Skew1: TMenuItem;
    Buttonize1: TMenuItem;
    SaveDialog1: TSaveDialog;
    Sharpen1: TMenuItem;
    RedoBtn: TToolButton;
    ToolButton9: TToolButton;
    Undo1: TMenuItem;
    AlphafromImage1: TMenuItem;
    BackgroundName: TPanel;
    BackgroundMenu: TSpeedButton;
    Label3: TLabel;
    PreviewStretchCheck: TCheckBox;
    Gradient1: TMenuItem;
    ToolButton8: TToolButton;
    InsertBtn: TToolButton;
    AddImageBtn: TToolButton;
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
    procedure AddFromStrip1Click(Sender: TObject);
    procedure Save1Click(Sender: TObject);
    procedure File1Click(Sender: TObject);
    procedure New1Click(Sender: TObject);
    procedure CreateFromFile1Click(Sender: TObject);
    procedure CloseSavingChanges1Click(Sender: TObject);
    procedure Rotate1Click(Sender: TObject);
    procedure Scale1Click(Sender: TObject);
    procedure BlackandWhite1Click(Sender: TObject);
    procedure SetHue1Click(Sender: TObject);
    procedure ChangeSaturation1Click(Sender: TObject);
    procedure Create1Click(Sender: TObject);
    procedure Addfromfile1Click(Sender: TObject);
    procedure CreateFromStrip1Click(Sender: TObject);
    procedure PreviewTimerTimer(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure ColorBtnClick(Sender: TObject);
    procedure Blur1Click(Sender: TObject);
    procedure Redo1Click(Sender: TObject);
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
    procedure ColorizePartial1Click(Sender: TObject);
    procedure Outline1Click(Sender: TObject);
    procedure Invert1Click(Sender: TObject);
    procedure EraseBackground1Click(Sender: TObject);
    procedure MakeSolid1Click(Sender: TObject);
    procedure SmoothEdges1Click(Sender: TObject);
    procedure Glow1Click(Sender: TObject);
    procedure Shadow1Click(Sender: TObject);
    procedure SetTransparencyBackground1Click(Sender: TObject);
    procedure Skew1Click(Sender: TObject);
    procedure Buttonize1Click(Sender: TObject);
    procedure Sharpen1Click(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure Undo1Click(Sender: TObject);
    procedure AlphafromImage1Click(Sender: TObject);
    procedure BackgroundMenuClick(Sender: TObject);
    procedure PreviewStretchCheckClick(Sender: TObject);
    procedure Gradient1Click(Sender: TObject);
    procedure ImageViewSelectItem(Sender: TObject; Item: TListItem;
      Selected: Boolean);
    procedure DoMaintainOrigin;
  private
    procedure Backup_Init;
    procedure Backup_Clear;
    procedure Backup_Save;
    procedure Backup_Undo;
    procedure Backup_Redo;
    procedure DrawButtons;
    procedure DrawStatus;
    procedure DrawImages;
    procedure AdaptIndices;
    procedure AdaptInterface(drawimgs: Boolean);
    procedure AddASprite(sp: TEditSprite; pos: Integer);
    procedure ChangeSprite(kind, p1: Integer; p4, p3, p2: Integer;
      col: TColor32; doall: Boolean);
    procedure CreateSprite(kind, numb, p3, p2: Integer; col: TColor32);
    function CurrentOrFirstBitmap: TBitmap32;
  public
    thesprite: TEditSprite;
    spritename: string;
    current: Integer;
    canundo: Boolean;
    canredo: Boolean;
    ischanged: Boolean;
    savechanges: Boolean;
    backcolor: TColor;
    previndex: Integer;
    backindex: Integer;
    backstretch: Boolean;
    placement: Integer;
    croprect: TRect;
  end;

var
  SpriteEditorForm: TSpriteEditorForm;

function Sprite_Edit(sp: CSprite; const sname: string = ''): Boolean;

implementation

uses
  BM32_Effect, BM32_Misc,
  SpriteEditor_Create, SpriteEditor_Placement, SpriteEditor_Strip,
  Editor_TransparencyForm, Editor_ResizeForm, Editor_ChangeForm,
  ImageEditor_Form,
  Support_PictureDialog, Support_ValuesDialog,
  Maker_Preferences, Maker_Registration,
  Background_Class, Background_Main, Resource_Tree;

{$R *.lfm}

const
  PRO_ONLY_MSG = 'This feature is only available in the Standard Edition.';
  BACKUP_COUNT = 16;

var
  backups: array[0..BACKUP_COUNT - 1] of TEditSprite;
  backuppos: Integer = 0;
  backupmax: Integer = -1;

{ Helper routines matching GM 8.1 picture dialog loaders }

function OpenSpriteFromDialog(sp: CSprite; var dir: string): Boolean;
var
  files: TStringList;
  makeOpaque, removeBack, smoothEdges: Boolean;
  i, j, maxw, maxh: Integer;
  tmp: CSprite;
  bm: TBitmap32;
  isGmspr: Boolean;
begin
  Result := False;
  if sp = nil then
    Exit;

  files := TStringList.Create;
  try
    if not OpenPictureDialogFiles(pdSprite, files, dir,
      makeOpaque, removeBack, smoothEdges) then
      Exit;

    if files.Count = 0 then
      Exit;

    if files.Count = 1 then
    begin
      if not sp.LoadFromFile(files[0]) then
        Exit;
      isGmspr := UpperCase(ExtractFileExt(files[0])) = '.GMSPR';
      if not isGmspr then
      begin
        for i := 0 to sp.number - 1 do
        begin
          bm := sp.GetBitmap(i);
          if bm <> nil then
          begin
            if makeOpaque then
              BM32_RemoveTransparency(bm);
            if removeBack then
              BM32_RemoveBackground(bm, 0);
            if smoothEdges then
              BM32_SmoothEdges(bm);
          end;
        end;
      end;
      Result := sp.number > 0;
    end
    else
    begin
      sp.Clear;
      maxw := 0;
      maxh := 0;
      for i := 0 to files.Count - 1 do
      begin
        tmp := CSprite.Create;
        try
          if tmp.LoadFromFile(files[i]) then
          begin
            isGmspr := UpperCase(ExtractFileExt(files[i])) = '.GMSPR';
            for j := 0 to tmp.number - 1 do
            begin
              bm := tmp.GetBitmap(j);
              if bm <> nil then
              begin
                if not isGmspr then
                begin
                  if makeOpaque then
                    BM32_RemoveTransparency(bm);
                  if removeBack then
                    BM32_RemoveBackground(bm, 0);
                  if smoothEdges then
                    BM32_SmoothEdges(bm);
                end;
                if bm.Width > maxw then
                  maxw := bm.Width;
                if bm.Height > maxh then
                  maxh := bm.Height;
                sp.AddBitmap(bm);
              end;
            end;
          end;
        finally
          tmp.Free;
        end;
      end;

      if (sp.number > 0) and (maxw > 0) and (maxh > 0) then
      begin
        for i := 0 to sp.number - 1 do
        begin
          bm := sp.GetBitmap(i);
          if (bm <> nil) and ((bm.Width <> maxw) or (bm.Height <> maxh)) then
            bm.Resize(maxw, maxh, 7, c32Transparent);
        end;
        Result := True;
      end;
    end;
  finally
    files.Free;
  end;
end;

function OpenImageFromDialog(bm: TBitmap32; var dir: string): Boolean;
var
  fn: string;
  makeOpaque, removeBack, smoothEdges: Boolean;
begin
  Result := False;
  if bm = nil then
    Exit;
  fn := '';
  if OpenPictureDialogFile(pdImage, fn, dir, makeOpaque, removeBack, smoothEdges) then
  begin
    if bm.LoadFromImageFile(fn) then
    begin
      if makeOpaque then
        BM32_RemoveTransparency(bm);
      if removeBack then
        BM32_RemoveBackground(bm, 0);
      if smoothEdges then
        BM32_SmoothEdges(bm);
      Result := True;
    end;
  end;
end;

{ Entry point }

function Sprite_Edit(sp: CSprite; const sname: string): Boolean;
var
  i: Integer;
begin
  Result := False;
  if sp = nil then
    Exit;

  if SpriteEditorForm = nil then
    SpriteEditorForm := TSpriteEditorForm.Create(Application);

  with SpriteEditorForm do
  begin
    thesprite := TEditSprite.Create(sp);
    try
      spritename := sname;
      ischanged := False;
      savechanges := False;
      Caption := 'Sprite Editor: ' + spritename;
      if thesprite.number <= 0 then
        current := -1
      else
        current := 0;

      AdaptInterface(True);
      Backup_Clear;

      backcolor := $808080;
      previndex := 0;
      backindex := -1;
      backstretch := False;
      PreviewStretchCheck.Checked := False;
      BackgroundName.Caption := 'No Background';

      PreviewTimer.Enabled := True;
      InterfaceTimer.Enabled := True;
      try
        ShowModal;
      finally
        PreviewTimer.Enabled := False;
        InterfaceTimer.Enabled := False;
        Backup_Clear;
      end;

      Result := ischanged and savechanges;
      if Result then
      begin
        sp.xorigin := thesprite.xorigin;
        sp.yorigin := thesprite.yorigin;
        sp.ClearImages;
        for i := 0 to thesprite.number - 1 do
          sp.AddBitmap(thesprite.image[i]);
      end;
    finally
      FreeAndNil(thesprite);
    end;
  end;
end;

{ TSpriteEditorForm }

procedure TSpriteEditorForm.Backup_Init;
var
  i: Integer;
begin
  for i := 0 to BACKUP_COUNT - 1 do
    backups[i] := nil;
  backuppos := 0;
  backupmax := -1;
  canundo := False;
  canredo := False;
end;

procedure TSpriteEditorForm.Backup_Clear;
var
  i: Integer;
begin
  for i := 0 to BACKUP_COUNT - 1 do
    FreeAndNil(backups[i]);
  backuppos := 0;
  backupmax := -1;
  canundo := False;
  canredo := False;
end;

procedure TSpriteEditorForm.Backup_Save;
var
  i: Integer;
  tmp: TEditSprite;
begin
  if backuppos > 0 then
  begin
    for i := 0 to backuppos - 1 do
      FreeAndNil(backups[i]);
    for i := backuppos to BACKUP_COUNT - 1 do
      backups[i - backuppos] := backups[i];
    for i := BACKUP_COUNT - backuppos to BACKUP_COUNT - 1 do
      backups[i] := nil;
    Dec(backupmax, backuppos);
    backuppos := 0;
  end;

  tmp := backups[BACKUP_COUNT - 1];
  for i := BACKUP_COUNT - 1 downto 1 do
    backups[i] := backups[i - 1];
  if tmp = nil then
    tmp := TEditSprite.Create;
  backups[0] := tmp;
  backups[0].Assign(thesprite);
  if backupmax < BACKUP_COUNT - 1 then
    Inc(backupmax);
  canundo := True;
  canredo := False;
end;

procedure TSpriteEditorForm.Backup_Undo;
begin
  if canundo then
  begin
    if not canredo then
    begin
      Backup_Save;
      Inc(backuppos);
    end;
    thesprite.Assign(backups[backuppos]);
    Inc(backuppos);
    canundo := backuppos <= backupmax;
    canredo := True;
  end;
end;

procedure TSpriteEditorForm.Backup_Redo;
begin
  if canredo then
  begin
    thesprite.Assign(backups[backuppos - 2]);
    Dec(backuppos);
    canundo := True;
    canredo := backuppos > 1;
  end;
end;

function TSpriteEditorForm.CurrentOrFirstBitmap: TBitmap32;
var
  idx: Integer;
begin
  if current >= 0 then
    idx := current
  else
    idx := 0;
  if thesprite <> nil then
    Result := thesprite.image[idx]
  else
    Result := nil;
end;

procedure TSpriteEditorForm.DrawButtons;
begin
  SaveBtn.Enabled := (thesprite <> nil) and (thesprite.number > 0);
  UndoBtn.Enabled := (thesprite <> nil) and canundo;
  RedoBtn.Enabled := (thesprite <> nil) and canredo;
  CutBtn.Enabled := (thesprite <> nil) and (current >= 0);
  CopyBtn.Enabled := (thesprite <> nil) and (current >= 0);
  PasteBtn.Enabled := (thesprite <> nil) and BM32_ClipboardHasImage;
  LeftBtn.Enabled := (thesprite <> nil) and (current >= 1);
  RightBtn.Enabled := (thesprite <> nil) and (current >= 0) and
    (current < thesprite.number - 1);
  EditBtn.Enabled := (thesprite <> nil) and (current >= 0);
end;

procedure TSpriteEditorForm.DrawStatus;
var
  mem: Int64;
  mb10: Int64;
begin
  if thesprite <> nil then
  begin
    StatusBar1.Panels[0].Text := ' Frames: ' + IntToStr(thesprite.number);
    StatusBar1.Panels[1].Text := ' Size: ' + IntToStr(thesprite.width) +
      ' x ' + IntToStr(thesprite.height);
    mem := Int64(4) * Int64(thesprite.number) * Int64(thesprite.width) *
      Int64(thesprite.height);
    if mem < 1000000 then
      StatusBar1.Panels[2].Text := ' Memory: ' + IntToStr(Round(mem / 1000.0)) + ' KB'
    else
    begin
      mb10 := Round(mem / 100000.0);
      StatusBar1.Panels[2].Text := ' Memory: ' + IntToStr(mb10 div 10) + '.' +
        IntToStr(mb10 mod 10) + ' MB';
    end;
  end;
end;

procedure TSpriteEditorForm.DrawImages;
var
  oldcur, i, iw, ih: Integer;
  bgbm: TBitmap32;
  bmp, bmp24: TBitmap;
  item: TListItem;
begin
  oldcur := current;
  ImageView.ViewStyle := vsIcon;
  ImageView.Items.BeginUpdate;
  try
    ImageView.Items.Clear;
    if thesprite <> nil then
    begin
      ImageView.LargeImages := nil;
      TheImages.Clear;
      iw := thesprite.width;
      ih := thesprite.height;
      if iw < 1 then
        iw := 32;
      if ih < 1 then
        ih := 32;
      TheImages.Width := iw;
      TheImages.Height := ih;
      TheImages.Masked := False;

      for i := 0 to thesprite.number - 1 do
      begin
        bgbm := CreateTransparencyBitmap32(iw, ih);
        try
          bgbm.Draw(0, 0, thesprite.image[i], bmBlend);
          bmp := bgbm.CreateBitmap;
          try
            bmp24 := TBitmap.Create;
            try
              bmp24.PixelFormat := pf24bit;
              bmp24.SetSize(iw, ih);
              bmp24.Canvas.Changing;
              Windows.BitBlt(bmp24.Canvas.Handle, 0, 0, iw, ih,
                bmp.Canvas.Handle, 0, 0, SRCCOPY);
              bmp24.Canvas.Changed;
              TheImages.Add(bmp24, nil);
            finally
              bmp24.Free;
            end;
          finally
            bmp.Free;
          end;
        finally
          bgbm.Free;
        end;
      end;

      ImageView.LargeImages := TheImages;

      for i := 0 to thesprite.number - 1 do
      begin
        item := ImageView.Items.Add;
        item.ImageIndex := i;
        item.Caption := 'image ' + IntToStr(i);
        if i = current then
          ImageView.Selected := item;
      end;

      current := oldcur;
      AdaptIndices;
      if (current >= 0) and (current < ImageView.Items.Count) then
      begin
        ImageView.ItemFocused := ImageView.Items[current];
        ImageView.Selected := ImageView.Items[current];
      end;
    end;
  finally
    ImageView.Items.EndUpdate;
  end;
  ImageView.Invalidate;
end;

procedure TSpriteEditorForm.AdaptIndices;
begin
  if thesprite <> nil then
  begin
    if current >= thesprite.number then
      current := thesprite.number - 1
    else if current < -1 then
      current := -1;
  end
  else
    current := -1;
end;

procedure TSpriteEditorForm.AdaptInterface(drawimgs: Boolean);
begin
  AdaptIndices;
  DrawButtons;
  DrawStatus;
  if drawimgs then
    DrawImages;
end;

procedure TSpriteEditorForm.FormCreate(Sender: TObject);
begin
  ImageView.ViewStyle := vsIcon;
  Backup_Init;
end;

procedure TSpriteEditorForm.FormClose(Sender: TObject;
  var Action: TCloseAction);
var
  res: Integer;
begin
  if ischanged and (not savechanges) then
  begin
    res := MessageDlg('Save the changes to the sprite?', mtConfirmation,
      [mbYes, mbNo, mbCancel], 0);
    if res = mrCancel then
      Action := caNone
    else if res = mrYes then
      savechanges := True;
  end;
end;

procedure TSpriteEditorForm.ImageViewSelectItem(Sender: TObject;
  Item: TListItem; Selected: Boolean);
begin
  if ImageView.Selected <> nil then
    current := ImageView.Selected.Index
  else
    current := -1;
  if Visible then
    AdaptInterface(False);
end;

procedure TSpriteEditorForm.ImageViewDblClick(Sender: TObject);
begin
  if ImageView.Selected <> nil then
    current := ImageView.Selected.Index
  else
    current := -1;
  AdaptInterface(False);
  if current >= 0 then
    EditImage1Click(Sender);
end;

procedure TSpriteEditorForm.InterfaceTimerTimer(Sender: TObject);
begin
  DrawButtons;
end;

procedure TSpriteEditorForm.PreviewCheckClick(Sender: TObject);
begin
  PreviewBox.Visible := PreviewCheck.Checked;
  PreviewPanel.Visible := PreviewCheck.Checked;
end;

procedure TSpriteEditorForm.PreviewTimerTimer(Sender: TObject);
var
  bm32: TBitmap32;
  bmp: TBitmap;
  bg: CBackground;
  sx, sy: Double;
begin
  if (thesprite <> nil) and PreviewCheck.Checked then
  begin
    if (thesprite.width <= 0) or (thesprite.height <= 0) then
      Exit;
    bm32 := TBitmap32.Create(thesprite.width, thesprite.height,
      ColorToColor32(backcolor, 255));
    try
      bmp := bm32.CreateBitmap;
      try
        if Background_Exists(backindex) then
        begin
          bg := Background_Data(backindex);
          if bg <> nil then
          begin
            if backstretch and (bg.width > 0) and (bg.height > 0) then
            begin
              sx := bmp.Width / bg.width;
              sy := bmp.Height / bg.height;
            end
            else
            begin
              sx := 1.0;
              sy := 1.0;
            end;
            bg.DrawTiled(bmp, 0, 0, bmp.Width, bmp.Height, 0, 0,
              True, True, sx, sy, 1.0);
          end;
        end;

        if thesprite.number > 0 then
        begin
          if previndex >= thesprite.number then
            previndex := 0;
          thesprite.image[previndex].Paint(bmp, 0, 0, True);
          Inc(previndex);
        end;

        if (PreviewImage.Picture.Bitmap.PixelFormat <> pf24bit) or
           (PreviewImage.Picture.Bitmap.Width <> bmp.Width) or
           (PreviewImage.Picture.Bitmap.Height <> bmp.Height) then
        begin
          PreviewImage.Picture.Bitmap.PixelFormat := pf24bit;
          PreviewImage.Picture.Bitmap.SetSize(bmp.Width, bmp.Height);
        end;
        PreviewImage.Picture.Bitmap.Canvas.Changing;
        Windows.BitBlt(PreviewImage.Picture.Bitmap.Canvas.Handle, 0, 0, bmp.Width, bmp.Height,
          bmp.Canvas.Handle, 0, 0, SRCCOPY);
        PreviewImage.Picture.Bitmap.Canvas.Changed;
        PreviewImage.Refresh;
      finally
        bmp.Free;
      end;
    finally
      bm32.Free;
    end;
  end;
end;

procedure TSpriteEditorForm.SpeedValueChange(Sender: TObject);
begin
  if SpeedValue.Value > 0 then
    PreviewTimer.Interval := 1000 div SpeedValue.Value;
  PreviewTimer.Enabled := True;
end;

procedure TSpriteEditorForm.ColorBtnClick(Sender: TObject);
begin
  PreviewColorDialog.Color := backcolor;
  if PreviewColorDialog.Execute then
    backcolor := PreviewColorDialog.Color;
end;

procedure TSpriteEditorForm.BackgroundMenuClick(Sender: TObject);
var
  idx: Integer;
begin
  idx := ResourceTree_ShowPopupMenu(6, 'No background');
  if (idx >= -1) and (idx <> backindex) then
  begin
    backindex := idx;
    if idx >= 0 then
      BackgroundName.Caption := Background_Name(idx)
    else
      BackgroundName.Caption := '<no background>';
  end;
end;

procedure TSpriteEditorForm.PreviewStretchCheckClick(Sender: TObject);
begin
  backstretch := PreviewStretchCheck.Checked;
end;

procedure TSpriteEditorForm.ChangeSprite(kind, p1: Integer;
  p4, p3, p2: Integer; col: TColor32; doall: Boolean);
var
  ind: Integer;
begin
  Screen.Cursor := crHourGlass;
  try
    Backup_Save;
    if doall then
      ind := -1
    else if current >= 0 then
      ind := current
    else
      ind := 0;

    case kind of
      0:
        thesprite.Move(p1, p4);
      1:
        thesprite.BW(ind);
      2:
        thesprite.Invert(ind);
      3:
        thesprite.Fade(col, p1, ind);
      4:
        thesprite.AddEmpty;
      5:
        thesprite.InsertEmpty(p1);
      6:
        thesprite.Erase(col, ind);
      7:
        thesprite.Delete(p1);
      8:
        begin
          thesprite.ChangeValue(p1, ind);
          thesprite.ChangeSaturation(p4, ind);
        end;
      9:
        thesprite.Transparency(p1, p4 > 0, ind);
      10:
        begin
          if p1 > 0 then
            thesprite.Mirror(ind);
          if p4 > 0 then
            thesprite.Flip(ind);
        end;
      12:
        if p4 <= 0 then
          thesprite.SetHue(Byte(p1), ind)
        else
          thesprite.ShiftHue(Byte(p1), ind);
      13:
        if p2 <= 0 then
          thesprite.SetHuePartial(p4 - p3, p4 + p3, Byte(p1), ind)
        else
          thesprite.ShiftHuePartial(p4 - p3, p4 + p3, Byte(p1), ind);
      14:
        thesprite.Shift(p1, p4, p3 > 0, p2 > 0, ind);
      15:
        thesprite.RemoveBackground(col, p1, ind);
      16:
        thesprite.Blur(p1, p3 > 0, p4 > 0, ind);
      17:
        thesprite.Rotate(p1, ind);
      18:
        thesprite.Scale(p1 / 100.0, p4 / 100.0, ind);
      19:
        thesprite.Resize(p1, p4, p3);
      20:
        thesprite.Stretch(p1, p4, p3);
      21:
        croprect := thesprite.Crop(p1);
      22:
        thesprite.Outline(col, p2, p1 > 0, p4 > 0, p3 > 0, ind);
      23:
        thesprite.SmoothEdges(ind);
      24:
        thesprite.Solid(ind);
      25:
        thesprite.Glow(col, p1, p4 > 0, ind);
      26:
        thesprite.Shadow(col, p1, p4, p3 > 0, ind);
      27:
        thesprite.Skew(p1 / 100.0, p4 / 100.0, ind);
      28:
        thesprite.Buttonize(col, p1, p4 > 0, ind);
      29:
        thesprite.Sharpen(p1, p3 > 0, p4 > 0, ind);
      else
        begin
          ShowMessage('Not yet Implemented');
          Exit;
        end;
    end;

    ischanged := True;
    AdaptInterface(True);
  finally
    Screen.Cursor := crDefault;
  end;
end;

procedure TSpriteEditorForm.File1Click(Sender: TObject);
begin
  Save1.Enabled := (thesprite <> nil) and (thesprite.number > 0);
end;

procedure TSpriteEditorForm.New1Click(Sender: TObject);
var
  w, h: Integer;
  sp: TEditSprite;
begin
  w := thesprite.width;
  h := thesprite.height;
  if Query2Values('Create a new sprite', 'Width:', w, 'Height:', h,
    1, 10000, 1, 10000) and (w > 0) and (h > 0) then
  begin
    try
      sp := TEditSprite.Create(w, h);
    except
      ShowMessage('Sprite is too large to create.');
      Exit;
    end;
    Backup_Save;
    thesprite.Free;
    thesprite := sp;
    current := 0;
    ischanged := True;
    AdaptInterface(True);
  end;
end;

procedure TSpriteEditorForm.AddASprite(sp: TEditSprite; pos: Integer);
var
  maxw, maxh, i: Integer;
begin
  if sp = nil then
    Exit;

  if thesprite.number = 0 then
  begin
    thesprite.Assign(sp);
    Exit;
  end;

  if (sp.width <> thesprite.width) or (sp.height <> thesprite.height) then
  begin
    if placement = -2 then
      placement := GetPlacement;

    maxw := Max(thesprite.width, sp.width);
    maxh := Max(thesprite.height, sp.height);

    case placement of
      -1:
        Exit;
      0:
        sp.Resize(thesprite.width, thesprite.height, 7);
      1:
        sp.Resize(thesprite.width, thesprite.height, 5);
      2:
        sp.Stretch(thesprite.width, thesprite.height, 3);
      3:
        thesprite.Resize(sp.width, sp.height, 7);
      4:
        thesprite.Resize(sp.width, sp.height, 5);
      5:
        thesprite.Stretch(sp.width, sp.height, 3);
      6:
        begin
          thesprite.Resize(maxw, maxh, 7);
          sp.Resize(maxw, maxh, 7);
        end;
      7:
        begin
          thesprite.Resize(maxw, maxh, 5);
          sp.Resize(maxw, maxh, 5);
        end;
      8:
        begin
          thesprite.Stretch(maxw, maxh, 3);
          sp.Stretch(maxw, maxh, 3);
        end;
    end;
  end;

  if pos < 0 then
    pos := 0;
  if pos < thesprite.number then
  begin
    for i := 0 to sp.number - 1 do
    begin
      thesprite.Insert(pos, sp.image[i]);
      Inc(pos);
    end;
  end
  else
  begin
    for i := 0 to sp.number - 1 do
      thesprite.Add(sp.image[i]);
  end;
end;

procedure TSpriteEditorForm.CreateFromFile1Click(Sender: TObject);
var
  sp: CSprite;
  esp: TEditSprite;
begin
  sp := CSprite.Create;
  try
    if not OpenSpriteFromDialog(sp, pref_spritedir) then
      Exit;
    Backup_Save;
    thesprite.Clear;
    esp := TEditSprite.Create(sp);
    try
      AddASprite(esp, 0);
    finally
      esp.Free;
    end;
    current := 0;
    ischanged := True;
    AdaptInterface(True);
  finally
    sp.Free;
  end;
end;

procedure TSpriteEditorForm.Addfromfile1Click(Sender: TObject);
var
  sp: CSprite;
  esp: TEditSprite;
begin
  sp := CSprite.Create;
  try
    if not OpenSpriteFromDialog(sp, pref_spritedir) then
      Exit;
    Backup_Save;
    placement := -2;
    esp := TEditSprite.Create(sp);
    try
      AddASprite(esp, thesprite.number);
    finally
      esp.Free;
    end;
    current := 0;
    ischanged := True;
    AdaptInterface(True);
  finally
    sp.Free;
  end;
end;

procedure TSpriteEditorForm.Save1Click(Sender: TObject);
var
  fn: string;
begin
  if (pref_spritedir <> '') and DirectoryExists(pref_spritedir) then
    SaveDialog1.InitialDir := pref_spritedir;

  if thesprite.number = 1 then
    SaveDialog1.FileName := spritename + '.png'
  else
    SaveDialog1.FileName := spritename + '_strip' +
      IntToStr(thesprite.number) + '.png';

  if SaveDialog1.Execute then
  begin
    pref_spritedir := ExtractFilePath(SaveDialog1.FileName);
    fn := SaveDialog1.FileName;
    if thesprite.number > 1 then
    begin
      if Pos('_STRIP', UpperCase(fn)) = 0 then
        fn := ChangeFileExt(fn, '') + '_strip' +
          IntToStr(thesprite.number) + '.png';
    end;
    thesprite.SaveAsPNG(fn);
  end;
end;

procedure TSpriteEditorForm.CreateFromStrip1Click(Sender: TObject);
var
  bm: TBitmap32;
  esp: TEditSprite;
begin
  bm := TBitmap32.Create;
  try
    if not OpenImageFromDialog(bm, pref_stripdir) then
      Exit;
    esp := GetStrip(bm, 32, 32);
  finally
    bm.Free;
  end;

  if (esp <> nil) and (esp.number > 0) then
  begin
    Backup_Save;
    thesprite.Free;
    thesprite := esp;
    current := 0;
    ischanged := True;
    AdaptInterface(True);
  end
  else
    esp.Free;
end;

procedure TSpriteEditorForm.AddFromStrip1Click(Sender: TObject);
var
  bm: TBitmap32;
  esp: TEditSprite;
begin
  bm := TBitmap32.Create;
  try
    if not OpenImageFromDialog(bm, pref_stripdir) then
      Exit;
    esp := GetStrip(bm, thesprite.width, thesprite.height);
  finally
    bm.Free;
  end;

  if (esp <> nil) and (esp.number > 0) then
  begin
    try
      Backup_Save;
      placement := -2;
      AddASprite(esp, thesprite.number);
    finally
      esp.Free;
    end;
    current := 0;
    ischanged := True;
    AdaptInterface(True);
  end
  else
    esp.Free;
end;

procedure TSpriteEditorForm.CloseSavingChanges1Click(Sender: TObject);
begin
  savechanges := True;
  Close;
end;

procedure TSpriteEditorForm.Edit1Click(Sender: TObject);
begin
  Undo1.Enabled := (thesprite <> nil) and canundo;
  Redo1.Enabled := (thesprite <> nil) and canredo;
  Cut1.Enabled := (thesprite <> nil) and (current >= 0);
  Copy1.Enabled := (thesprite <> nil) and (current >= 0);
  Paste1.Enabled := (thesprite <> nil) and BM32_ClipboardHasImage;
  AddEmpty1.Enabled := (thesprite <> nil);
  InsertEmpty1.Enabled := (thesprite <> nil);
  ClearImage1.Enabled := (thesprite <> nil) and (thesprite.number > 0);
  DeleteImage1.Enabled := (thesprite <> nil) and (current >= 0);
  MoveLeftImage1.Enabled := (thesprite <> nil) and (current >= 1);
  MoveRightImage1.Enabled := (thesprite <> nil) and (current >= 0) and
    (current < thesprite.number - 1);
  EditImage1.Enabled := (thesprite <> nil) and (current >= 0);
end;

procedure TSpriteEditorForm.Undo1Click(Sender: TObject);
begin
  Backup_Undo;
  AdaptInterface(True);
end;

procedure TSpriteEditorForm.Redo1Click(Sender: TObject);
begin
  Backup_Redo;
  AdaptInterface(True);
end;

procedure TSpriteEditorForm.Cut1Click(Sender: TObject);
begin
  Copy1Click(Sender);
  DeleteImage1Click(Sender);
end;

procedure TSpriteEditorForm.Copy1Click(Sender: TObject);
var
  bm: TBitmap32;
begin
  if (thesprite = nil) or (current < 0) or (current >= thesprite.number) then
    Exit;
  bm := thesprite.image[current];
  if (bm <> nil) and ((bm.Width > 0) or (bm.Height > 0)) then
    BM32_CopyToClipboard(bm);
end;

procedure TSpriteEditorForm.Paste1Click(Sender: TObject);
var
  bm: TBitmap32;
  esp: TEditSprite;
begin
  if not BM32_ClipboardHasImage then
    Exit;
  bm := BM32_PasteFromClipboard;
  if bm = nil then
    Exit;
  try
    Backup_Save;
    esp := TEditSprite.Create;
    try
      esp.Add(bm);
      placement := -2;
      if current >= 0 then
        AddASprite(esp, current)
      else
        AddASprite(esp, thesprite.number);
      Inc(current, esp.number);
    finally
      esp.Free;
    end;
    ischanged := True;
    AdaptInterface(True);
  finally
    bm.Free;
  end;
end;

procedure TSpriteEditorForm.ClearImage1Click(Sender: TObject);
var
  col: TColor32;
  doall: Boolean;
begin
  col := c32Transparent;
  doall := False;
  if Change_Erase(CurrentOrFirstBitmap, True, col, doall) then
    ChangeSprite(6, 0, 0, 0, 0, col, doall);
end;

procedure TSpriteEditorForm.DeleteImage1Click(Sender: TObject);
begin
  ChangeSprite(7, current, 0, 0, 0, c32White, False);
end;

procedure TSpriteEditorForm.MoveLeftImage1Click(Sender: TObject);
begin
  Dec(current);
  ChangeSprite(0, current, current + 1, 0, 0, c32White, False);
end;

procedure TSpriteEditorForm.MoveRightImage1Click(Sender: TObject);
begin
  Inc(current);
  ChangeSprite(0, current, current - 1, 0, 0, c32White, False);
end;

procedure TSpriteEditorForm.AddEmpty1Click(Sender: TObject);
begin
  current := thesprite.number;
  ChangeSprite(4, 0, 0, 0, 0, c32White, False);
end;

procedure TSpriteEditorForm.InsertEmpty1Click(Sender: TObject);
begin
  ChangeSprite(5, current, 0, 0, 0, c32White, False);
end;

procedure TSpriteEditorForm.EditImage1Click(Sender: TObject);
var
  bm: TBitmap32;
  movdir: Integer;
begin
  if (thesprite = nil) or (current < 0) or (current >= thesprite.number) then
    Exit;

  Hide;
  try
    movdir := 0;
    repeat
      bm := TBitmap32.Create(thesprite.image[current]);
      try
        if Image_Edit(bm, spritename, thesprite.number = 1, movdir = 0,
          current > 0, current < thesprite.number - 1, movdir) then
        begin
          Backup_Save;
          thesprite.Replace(current, bm);
          ischanged := True;
          AdaptInterface(True);
        end;
        if movdir < 0 then
          Dec(current);
        if movdir > 0 then
          Inc(current);
      finally
        bm.Free;
      end;
    until movdir = 0;
  finally
    Show;
  end;
end;

procedure TSpriteEditorForm.SetTransparencyBackground1Click(Sender: TObject);
begin
  if ShowTranspForm then
    AdaptInterface(True);
end;

procedure TSpriteEditorForm.Transform1Click(Sender: TObject);
var
  ok: Boolean;
begin
  ok := (thesprite <> nil) and (thesprite.number > 0);
  Shift1.Enabled := ok;
  Mirror1.Enabled := ok;
  Rotate1.Enabled := ok;
  Scale1.Enabled := ok;
  Skew1.Enabled := ok;
  ResizeCanvas1.Enabled := ok;
  Stretch2.Enabled := ok;
  Crop1.Enabled := ok;
end;

procedure TSpriteEditorForm.Mirror1Click(Sender: TObject);
var
  mirror, flip, doall: Boolean;
begin
  mirror := False;
  flip := False;
  doall := False;
  if Change_Mirror(CurrentOrFirstBitmap, True, mirror, flip, doall) then
    ChangeSprite(10, Ord(mirror), Ord(flip), 0, 0, c32White, doall);
end;

procedure TSpriteEditorForm.Shift1Click(Sender: TObject);
var
  dx, dy: Integer;
  wraph, wrapv, doall: Boolean;
begin
  dx := 0;
  dy := 0;
  wraph := False;
  wrapv := False;
  doall := False;
  if Change_Shift(CurrentOrFirstBitmap, True, dx, dy, wraph, wrapv, doall) then
    ChangeSprite(14, dx, dy, Ord(wraph), Ord(wrapv), c32White, doall);
end;

procedure TSpriteEditorForm.Rotate1Click(Sender: TObject);
var
  angle: Integer;
  doall: Boolean;
begin
  angle := 0;
  doall := False;
  if Change_Rotate(CurrentOrFirstBitmap, True, angle, doall) then
    ChangeSprite(17, angle, 0, 0, 0, c32White, doall);
end;

procedure TSpriteEditorForm.Scale1Click(Sender: TObject);
var
  xscale, yscale: Integer;
  doall: Boolean;
begin
  xscale := 100;
  yscale := 100;
  doall := False;
  if Change_Scale(CurrentOrFirstBitmap, True, xscale, yscale, doall) then
    ChangeSprite(18, xscale, yscale, 0, 0, c32White, doall);
end;

procedure TSpriteEditorForm.Skew1Click(Sender: TObject);
var
  skewx, skewy: Integer;
  doall: Boolean;
begin
  skewx := 0;
  skewy := 0;
  doall := False;
  if Change_Skew(CurrentOrFirstBitmap, True, skewx, skewy, doall) then
    ChangeSprite(27, skewx, skewy, 0, 0, c32White, doall);
end;

procedure TSpriteEditorForm.DoMaintainOrigin;
var
  sx, sy: Double;
  dw, dh: Integer;
begin
  if (ResizeDialog <> nil) and ResizeDialog.MaintainOrigin and
     (thesprite <> nil) and (thesprite.width > 0) and (thesprite.height > 0) then
  begin
    sx := ResizeDialog.ImageWidth / thesprite.width;
    sy := ResizeDialog.ImageHeight / thesprite.height;
    dw := ResizeDialog.ImageWidth - thesprite.width;
    dh := ResizeDialog.ImageHeight - thesprite.height;
    case ResizeDialog.Corner of
      1:
        thesprite.yorigin := thesprite.yorigin + dh;
      2:
        begin
          thesprite.xorigin := Round(thesprite.xorigin * sx);
          thesprite.yorigin := thesprite.yorigin + dh;
        end;
      3:
        begin
          thesprite.xorigin := thesprite.xorigin + dw;
          thesprite.yorigin := thesprite.yorigin + dh;
        end;
      4:
        thesprite.yorigin := Round(thesprite.yorigin * sy);
      6:
        begin
          thesprite.xorigin := thesprite.xorigin + dw;
          thesprite.yorigin := Round(thesprite.yorigin * sy);
        end;
      7:
        ;
      8:
        thesprite.xorigin := Round(thesprite.xorigin * sx);
      9:
        thesprite.xorigin := thesprite.xorigin + dw;
      else
        begin
          thesprite.xorigin := Round(thesprite.xorigin * sx);
          thesprite.yorigin := Round(thesprite.yorigin * sy);
        end;
    end;
  end;
end;

procedure TSpriteEditorForm.ResizeCanvas1Click(Sender: TObject);
begin
  if ResizeDialog = nil then
    ResizeDialog := TResizeDialog.Create(Application);
  ResizeDialog.ShowQuality := False;
  ResizeDialog.ShowMaintainOrigin := True;
  ResizeDialog.ShowPosition := True;
  ResizeDialog.Caption := 'Resize';
  ResizeDialog.ImageWidth := thesprite.width;
  ResizeDialog.ImageHeight := thesprite.height;
  if ResizeDialog.Execute then
  begin
    DoMaintainOrigin;
    ChangeSprite(19, ResizeDialog.ImageWidth, ResizeDialog.ImageHeight,
      ResizeDialog.Corner, 0, c32White, True);
  end;
end;

procedure TSpriteEditorForm.Stretch2Click(Sender: TObject);
begin
  if ResizeDialog = nil then
    ResizeDialog := TResizeDialog.Create(Application);
  ResizeDialog.ShowQuality := True;
  ResizeDialog.ShowMaintainOrigin := True;
  ResizeDialog.ShowPosition := False;
  ResizeDialog.Caption := 'Stretch Images';
  ResizeDialog.ImageWidth := thesprite.width;
  ResizeDialog.ImageHeight := thesprite.height;
  if ResizeDialog.Execute then
  begin
    DoMaintainOrigin;
    ChangeSprite(20, ResizeDialog.ImageWidth, ResizeDialog.ImageHeight,
      ResizeDialog.Quality, 0, c32White, True);
  end;
end;

procedure TSpriteEditorForm.Crop1Click(Sender: TObject);
var
  border: Integer;
begin
  border := 0;
  if Query1Value('Cropping the Images', 'Border size:', border, 0, 1000) then
  begin
    croprect := Bounds(0, 0, thesprite.width, thesprite.height);
    ChangeSprite(21, border, 0, 0, 0, c32White, True);
    thesprite.xorigin := border + thesprite.xorigin - croprect.Left;
    thesprite.yorigin := border + thesprite.yorigin - croprect.Top;
  end;
end;

procedure TSpriteEditorForm.Images1Click(Sender: TObject);
var
  ok: Boolean;
begin
  ok := (thesprite <> nil) and (thesprite.number > 0);
  CycleLeft1.Enabled := ok;
  CycleRight1.Enabled := ok;
  BlackandWhite1.Enabled := ok;
  SetHue1.Enabled := ok;
  ColorizePartial1.Enabled := ok;
  ChangeSaturation1.Enabled := ok;
  Invert1.Enabled := ok;
  MakeSolid1.Enabled := ok;
  EraseBackground1.Enabled := ok;
  SmoothEdges1.Enabled := ok;
  Transparency1.Enabled := ok;
  AlphafromImage1.Enabled := ok;
  Fade1.Enabled := ok;
  Blur1.Enabled := ok;
  Sharpen1.Enabled := ok;
  Outline1.Enabled := ok;
  Shadow1.Enabled := ok;
  Glow1.Enabled := ok;
  Buttonize1.Enabled := ok;
  Gradient1.Enabled := ok;
end;

procedure TSpriteEditorForm.CycleLeft1Click(Sender: TObject);
begin
  ChangeSprite(0, 0, thesprite.number - 1, 0, 0, c32White, False);
end;

procedure TSpriteEditorForm.CycleRight1Click(Sender: TObject);
begin
  ChangeSprite(0, thesprite.number - 1, 0, 0, 0, c32White, False);
end;

procedure TSpriteEditorForm.BlackandWhite1Click(Sender: TObject);
var
  doall: Boolean;
begin
  doall := False;
  if Change_BlackAndWhite(CurrentOrFirstBitmap, True, doall) then
    ChangeSprite(1, 0, 0, 0, 0, c32White, doall);
end;

procedure TSpriteEditorForm.SetHue1Click(Sender: TObject);
var
  hue: Integer;
  shift, doall: Boolean;
begin
  hue := 0;
  shift := False;
  doall := False;
  if Change_Colorize(CurrentOrFirstBitmap, True, hue, shift, doall) then
    ChangeSprite(12, hue, Ord(shift), 0, 0, c32White, doall);
end;

procedure TSpriteEditorForm.ColorizePartial1Click(Sender: TObject);
var
  newhue, oldhue, tol: Integer;
  shift, doall: Boolean;
begin
  newhue := 0;
  oldhue := 0;
  tol := 0;
  shift := False;
  doall := False;
  if Change_ColorizePartial(CurrentOrFirstBitmap, True,
    newhue, oldhue, tol, shift, doall) then
    ChangeSprite(13, newhue, oldhue, tol, Ord(shift), c32White, doall);
end;

procedure TSpriteEditorForm.ChangeSaturation1Click(Sender: TObject);
var
  val, sat: Integer;
  doall: Boolean;
begin
  val := 0;
  sat := 0;
  doall := False;
  if Change_Intensity(CurrentOrFirstBitmap, True, val, sat, doall) then
    ChangeSprite(8, val, sat, 0, 0, c32White, doall);
end;

procedure TSpriteEditorForm.Invert1Click(Sender: TObject);
var
  doall: Boolean;
begin
  doall := False;
  if Change_Invert(CurrentOrFirstBitmap, True, doall) then
    ChangeSprite(2, 0, 0, 0, 0, c32White, doall);
end;

procedure TSpriteEditorForm.EraseBackground1Click(Sender: TObject);
var
  col: TColor32;
  tol: Integer;
  doall: Boolean;
begin
  col := c32Transparent;
  tol := 0;
  doall := False;
  if Change_EraseBackground(CurrentOrFirstBitmap, True, col, tol, doall) then
    ChangeSprite(15, tol, 0, 0, 0, col, doall);
end;

procedure TSpriteEditorForm.Fade1Click(Sender: TObject);
var
  col: TColor32;
  amount: Integer;
  doall: Boolean;
begin
  col := c32White;
  amount := 0;
  doall := False;
  if Change_Fade(CurrentOrFirstBitmap, True, col, amount, doall) then
    ChangeSprite(3, amount, 0, 0, 0, col, doall);
end;

procedure TSpriteEditorForm.Transparency1Click(Sender: TObject);
var
  val: Integer;
  rel, doall: Boolean;
begin
  val := 255;
  rel := False;
  doall := False;
  if Change_Opacity(CurrentOrFirstBitmap, True, val, rel, doall) then
    ChangeSprite(9, val, Ord(rel), 0, 0, c32White, doall);
end;

procedure TSpriteEditorForm.AlphafromImage1Click(Sender: TObject);
var
  bm: TBitmap32;
  dir: string;
  i: Integer;
begin
  if not Pro_Check then
  begin
    ShowMessage(PRO_ONLY_MSG);
    Exit;
  end;

  bm := TBitmap32.Create;
  try
    dir := '';
    if OpenImageFromDialog(bm, dir) then
    begin
      Screen.Cursor := crHourGlass;
      try
        Backup_Save;
        bm.Stretch(thesprite.width, thesprite.height, 3);
        for i := 0 to thesprite.number - 1 do
          BM32_AlphaFromBitmap(thesprite.image[i], bm);
        ischanged := True;
        AdaptInterface(True);
      finally
        Screen.Cursor := crDefault;
      end;
    end;
  finally
    bm.Free;
  end;
end;

procedure TSpriteEditorForm.MakeSolid1Click(Sender: TObject);
var
  doall: Boolean;
begin
  doall := False;
  if Change_Solid(CurrentOrFirstBitmap, True, doall) then
    ChangeSprite(24, 0, 0, 0, 0, c32White, doall);
end;

procedure TSpriteEditorForm.SmoothEdges1Click(Sender: TObject);
var
  doall: Boolean;
begin
  doall := False;
  if Change_Smooth(CurrentOrFirstBitmap, True, doall) then
    ChangeSprite(23, 0, 0, 0, 0, c32White, doall);
end;

procedure TSpriteEditorForm.Blur1Click(Sender: TObject);
var
  amount: Integer;
  docolor, doalpha, doall: Boolean;
begin
  amount := 1;
  docolor := True;
  doalpha := True;
  doall := False;
  if Change_Blur(CurrentOrFirstBitmap, True, amount, docolor, doalpha, doall) then
    ChangeSprite(16, amount, Ord(doalpha), Ord(docolor), 0, c32White, doall);
end;

procedure TSpriteEditorForm.Sharpen1Click(Sender: TObject);
var
  amount: Integer;
  docolor, doalpha, doall: Boolean;
begin
  amount := 1;
  docolor := True;
  doalpha := True;
  doall := False;
  if Change_Sharpen(CurrentOrFirstBitmap, True, amount, docolor, doalpha, doall) then
    ChangeSprite(29, amount, Ord(doalpha), Ord(docolor), 0, c32White, doall);
end;

procedure TSpriteEditorForm.Outline1Click(Sender: TObject);
var
  col: TColor32;
  inside, remove, smooth, doall: Boolean;
  thick: Integer;
begin
  if not Pro_Check then
  begin
    ShowMessage(PRO_ONLY_MSG);
    Exit;
  end;
  col := c32Black;
  inside := False;
  remove := False;
  smooth := False;
  thick := 1;
  doall := False;
  if Change_Outline(CurrentOrFirstBitmap, True, col, inside, remove, smooth,
    thick, doall) then
    ChangeSprite(22, Ord(inside), Ord(remove), Ord(smooth), thick, col, doall);
end;

procedure TSpriteEditorForm.Glow1Click(Sender: TObject);
var
  col: TColor32;
  size: Integer;
  inside, doall: Boolean;
begin
  if not Pro_Check then
  begin
    ShowMessage(PRO_ONLY_MSG);
    Exit;
  end;
  col := c32White;
  size := 1;
  inside := False;
  doall := False;
  if Change_Glow(CurrentOrFirstBitmap, True, col, size, inside, doall) then
    ChangeSprite(25, size, Ord(inside), 0, 0, col, doall);
end;

procedure TSpriteEditorForm.Shadow1Click(Sender: TObject);
var
  col: TColor32;
  dx, dy: Integer;
  smooth, doall: Boolean;
begin
  if not Pro_Check then
  begin
    ShowMessage(PRO_ONLY_MSG);
    Exit;
  end;
  col := c32Black;
  dx := 0;
  dy := 0;
  smooth := False;
  doall := False;
  if Change_Shadow(CurrentOrFirstBitmap, True, col, dx, dy, smooth, doall) then
    ChangeSprite(26, dx, dy, Ord(smooth), 0, col, doall);
end;

procedure TSpriteEditorForm.Buttonize1Click(Sender: TObject);
var
  col: TColor32;
  size: Integer;
  smooth, doall: Boolean;
begin
  if not Pro_Check then
  begin
    ShowMessage(PRO_ONLY_MSG);
    Exit;
  end;
  col := c32White;
  size := 1;
  smooth := False;
  doall := False;
  if Change_Buttonize(CurrentOrFirstBitmap, True, col, size, smooth, doall) then
    ChangeSprite(28, size, Ord(smooth), 0, 0, col, doall);
end;

procedure TSpriteEditorForm.Gradient1Click(Sender: TObject);
var
  col1, col2: TColor32;
  kind, ind: Integer;
  replace, changealpha, doall: Boolean;
begin
  if not Pro_Check then
  begin
    ShowMessage(PRO_ONLY_MSG);
    Exit;
  end;
  col1 := c32Black;
  col2 := c32White;
  kind := 0;
  replace := False;
  changealpha := False;
  doall := False;
  if Change_Gradient(CurrentOrFirstBitmap, True, col1, col2, kind,
    replace, changealpha, doall) then
  begin
    Screen.Cursor := crHourGlass;
    try
      Backup_Save;
      if doall then
        ind := -1
      else if current >= 0 then
        ind := current
      else
        ind := 0;
      thesprite.Gradient(col1, col2, kind, replace, changealpha, ind);
      ischanged := True;
      AdaptInterface(True);
    finally
      Screen.Cursor := crDefault;
    end;
  end;
end;

procedure TSpriteEditorForm.Create1Click(Sender: TObject);
var
  ok: Boolean;
begin
  ok := (thesprite <> nil) and (thesprite.number > 0);
  SetLength1.Enabled := ok;
  Stretch1.Enabled := ok;
  Reverse1.Enabled := ok;
  AddReverse1.Enabled := ok;
  TranslationSequence1.Enabled := ok;
  RotationSequence1.Enabled := ok;
  Colorize1.Enabled := ok;
  FadetoColor1.Enabled := ok;
  Disappear1.Enabled := ok;
  Shrink1.Enabled := ok;
  Grow1.Enabled := ok;
  Flatten1.Enabled := ok;
  Raise1.Enabled := ok;
  Overlay1.Enabled := ok;
  Morph1.Enabled := ok;
end;

procedure TSpriteEditorForm.CreateSprite(kind, numb, p3, p2: Integer;
  col: TColor32);
var
  newsp: TEditSprite;
begin
  if (thesprite = nil) or (thesprite.number = 0) then
    Exit;

  Screen.Cursor := crHourGlass;
  try
    case kind of
      0:
        newsp := Create_SetLength(thesprite, numb);
      1:
        newsp := Create_Stretch(thesprite, numb);
      2:
        newsp := Create_Reverse(thesprite);
      3:
        newsp := Create_AddReverse(thesprite);
      4:
        newsp := Create_Translate(thesprite, numb, p3, p2);
      5:
        newsp := Create_Rotate(thesprite, numb, p2, p3);
      6:
        newsp := Create_Colorize(thesprite, numb, Byte(p3), p2 > 0);
      7:
        newsp := Create_FadeToColor(thesprite, numb, col);
      8:
        newsp := Create_Shrink(thesprite, numb, p2, p3);
      9:
        newsp := Create_Grow(thesprite, numb, p2, p3);
      10:
        newsp := Create_Disappear(thesprite, numb);
      11:
        newsp := Create_Flatten(thesprite, numb, p2, p3);
      12:
        newsp := Create_Raise(thesprite, numb, p2, p3);
      else
        begin
          ShowMessage('Not yet Implemented');
          Exit;
        end;
    end;

    Backup_Save;
    thesprite.Free;
    thesprite := newsp;
    ischanged := True;
    AdaptInterface(True);
  finally
    Screen.Cursor := crDefault;
  end;
end;

procedure TSpriteEditorForm.SetLength1Click(Sender: TObject);
var
  numb: Integer;
begin
  numb := thesprite.number;
  if Query1Value('Animation Length', 'Number of frames:', numb, 1, 1000) and
     (numb >= 1) then
    CreateSprite(0, numb, 0, 0, c32White);
end;

procedure TSpriteEditorForm.Stretch1Click(Sender: TObject);
var
  numb: Integer;
begin
  numb := thesprite.number;
  if Query1Value('Animation Stretch', 'Number of frames:', numb, 1, 1000) and
     (numb >= 1) then
    CreateSprite(1, numb, 0, 0, c32White);
end;

procedure TSpriteEditorForm.Reverse1Click(Sender: TObject);
begin
  CreateSprite(2, 0, 0, 0, c32White);
end;

procedure TSpriteEditorForm.AddReverse1Click(Sender: TObject);
begin
  CreateSprite(3, 0, 0, 0, c32White);
end;

procedure TSpriteEditorForm.TranslationSequence1Click(Sender: TObject);
var
  numb, dx, dy: Integer;
begin
  numb := thesprite.number;
  dx := 0;
  dy := 0;
  if Query3Values('Animation Translate',
    'Number of frames:', numb,
    'horizontal:', dx,
    'vertical:', dy,
    2, 1000, -1000, 1000, -1000, 1000) and (numb > 1) then
    CreateSprite(4, numb, dx, dy, c32White);
end;

procedure TSpriteEditorForm.RotationSequence1Click(Sender: TObject);
var
  numb, angle: Integer;
begin
  numb := thesprite.number;
  angle := 360;
  if Query2Values('Animation Rotate',
    'Number of frames:', numb,
    'Degrees (0-360):', angle,
    2, 1000, 0, 360) and (numb > 1) then
  begin
    if (Sender is TComponent) and (TComponent(Sender).Tag = 1) then
      angle := -angle;
    CreateSprite(5, numb, 3, angle, c32White);
  end;
end;

procedure TSpriteEditorForm.Colorize1Click(Sender: TObject);
var
  hue, numb: Integer;
  shift, doall: Boolean;
begin
  hue := 0;
  shift := False;
  doall := False;
  if Change_Colorize(CurrentOrFirstBitmap, False, hue, shift, doall) then
  begin
    numb := thesprite.number;
    if Query1Value('Animation Colorize', 'Number of frames:', numb, 2, 1000) and
       (numb > 1) then
      CreateSprite(6, numb, hue, Ord(shift), c32White);
  end;
end;

procedure TSpriteEditorForm.FadetoColor1Click(Sender: TObject);
var
  numb: Integer;
begin
  if ColorDialog1.Execute then
  begin
    numb := thesprite.number;
    if Query1Value('Animation Fade', 'Number of frames:', numb, 2, 1000) and
       (numb > 1) then
      CreateSprite(7, numb, 0, 0, ColorToColor32(ColorDialog1.Color, 255));
  end;
end;

procedure TSpriteEditorForm.Disappear1Click(Sender: TObject);
var
  numb: Integer;
begin
  numb := thesprite.number;
  if Query1Value('Animation Disappear', 'Number of frames:', numb, 2, 1000) and
     (numb > 1) then
    CreateSprite(10, numb, 0, 0, c32White);
end;

procedure TSpriteEditorForm.Shrink1Click(Sender: TObject);
var
  numb: Integer;
begin
  numb := thesprite.number;
  if Query1Value('Animation Shrink', 'Number of frames:', numb, 2, 1000) and
     (numb > 1) then
    CreateSprite(8, numb, 3, TComponent(Sender).Tag, c32White);
end;

procedure TSpriteEditorForm.Grow1Click(Sender: TObject);
var
  numb: Integer;
begin
  numb := thesprite.number;
  if Query1Value('Animation Grow', 'Number of frames:', numb, 2, 1000) and
     (numb > 1) then
    CreateSprite(9, numb, 3, TComponent(Sender).Tag, c32White);
end;

procedure TSpriteEditorForm.Flatten1Click(Sender: TObject);
var
  numb: Integer;
begin
  numb := thesprite.number;
  if Query1Value('Animation Flatten', 'Number of frames:', numb, 2, 1000) and
     (numb > 1) then
    CreateSprite(11, numb, 3, TComponent(Sender).Tag, c32White);
end;

procedure TSpriteEditorForm.Raise1Click(Sender: TObject);
var
  numb: Integer;
begin
  numb := thesprite.number;
  if Query1Value('Animation Raise', 'Number of frames:', numb, 2, 1000) and
     (numb > 1) then
    CreateSprite(12, numb, 3, TComponent(Sender).Tag, c32White);
end;

procedure TSpriteEditorForm.Overlay1Click(Sender: TObject);
var
  sp: CSprite;
  esp, newsp: TEditSprite;
  dir: string;
  numb: Integer;
begin
  sp := CSprite.Create;
  try
    dir := '';
    if OpenSpriteFromDialog(sp, dir) then
    begin
      numb := thesprite.number;
      if Query1Value('Animation Overlay', 'Number of frames:', numb, 1, 1000) and
         (numb >= 1) then
      begin
        esp := TEditSprite.Create(sp);
        try
          Screen.Cursor := crHourGlass;
          try
            esp.Stretch(thesprite.width, thesprite.height, 3);
            newsp := Create_Overlay(thesprite, esp, numb);
            Backup_Save;
            thesprite.Free;
            thesprite := newsp;
            ischanged := True;
            AdaptInterface(True);
          finally
            Screen.Cursor := crDefault;
          end;
        finally
          esp.Free;
        end;
      end;
    end;
  finally
    sp.Free;
  end;
end;

procedure TSpriteEditorForm.Morph1Click(Sender: TObject);
var
  sp: CSprite;
  esp, newsp: TEditSprite;
  dir: string;
  numb: Integer;
begin
  sp := CSprite.Create;
  try
    dir := '';
    if OpenSpriteFromDialog(sp, dir) then
    begin
      numb := thesprite.number;
      if Query1Value('Animation Morph', 'Number of frames:', numb, 1, 1000) and
         (numb >= 1) then
      begin
        esp := TEditSprite.Create(sp);
        try
          Screen.Cursor := crHourGlass;
          try
            esp.Stretch(thesprite.width, thesprite.height, 3);
            newsp := Create_Morph(thesprite, esp, numb);
            Backup_Save;
            thesprite.Free;
            thesprite := newsp;
            ischanged := True;
            AdaptInterface(True);
          finally
            Screen.Cursor := crDefault;
          end;
        finally
          esp.Free;
        end;
      end;
    end;
  finally
    sp.Free;
  end;
end;

end.
