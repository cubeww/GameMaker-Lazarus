unit Sprite_Form;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Types, Math, Forms, Controls, Graphics, Dialogs, ExtCtrls,
  StdCtrls, Buttons, MOcomponents,
  Sprite_Class;

type
  TSpriteForm = class(TForm)
    Panel1: TPanel;
    ScrollBox1: TScrollBox;
    SpriteImage: TImage;
    OKBtn: TBitBtn;
    NameEdit: TEdit;
    NameLabel: TLabel;
    NumberLabel: TLabel;
    WidthLabel: TLabel;
    HeightLabel: TLabel;
    PreviousBtn: TSpeedButton;
    NextBtn: TSpeedButton;
    ShowLabel: TLabel;
    FileBtn: TBitBtn;
    ImageLabel: TStaticText;
    EditBtn: TBitBtn;
    Bevel1: TBevel;
    SaveBtn: TBitBtn;
    SaveSpriteDialog: TSaveDialog;
    OriginGroup: TGroupBox;
    Label2: TLabel;
    Label3: TLabel;
    XOriginValue: TValueEdit;
    YOriginValue: TValueEdit;
    CenterOriginBtn: TButton;
    CollisionGroup: TGroupBox;
    ModifiedLabel: TLabel;
    SepMasks2Check: TCheckBox;
    PreciseCheck: TCheckBox;
    MoreOptionsBtn: TBitBtn;
    procedure FileBtnClick(Sender: TObject);
    procedure PreviousBtnClick(Sender: TObject);
    procedure NextBtnClick(Sender: TObject);
    procedure EditBtnClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure OKBtnClick(Sender: TObject);
    procedure XOriginValueChange(Sender: TObject);
    procedure YOriginValueChange(Sender: TObject);
    procedure NameEditChange(Sender: TObject);
    procedure SpriteImageMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure SpriteImageMouseMove(Sender: TObject; Shift: TShiftState;
      X, Y: Integer);
    procedure CenterOriginBtnClick(Sender: TObject);
    procedure SepMasks2CheckClick(Sender: TObject);
    procedure PreciseCheckClick(Sender: TObject);
    procedure MoreOptionsBtnClick(Sender: TObject);
    procedure SpriteImageMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure SaveBtnClick(Sender: TObject);
  private
    thesprite: CSprite;
    backupsprite: CSprite;
    backupname: string;
    ischanged: Boolean;
    theindex: Integer;
    current: Integer;
    mousedown: Boolean;
    FPreviewSprite: CSprite;
    procedure FillInPicture;
    procedure FillInForm;
    procedure OnSpritePreviewLoad(Sender: TObject; const AFileName: string;
      AMakeOpaque, ARemoveBack, ASmoothEdges: Boolean;
      out AWidth, AHeight, ASubImages: Integer;
      ADestBitmap: TBitmap; var AHandled: Boolean);
    procedure OnSpritePreviewFrame(Sender: TObject; AFrameIndex: Integer;
      ADestBitmap: TBitmap; var AHandled: Boolean);
    function LoadSpriteFromDialog(sp: CSprite; var dir: string): Boolean;
  public
    { Public declarations }
  end;

function Sprite_ShowForm(ind: Integer): TSpriteForm;

implementation

uses
  Sprite_Main, Sprite_MaskForm, SpriteEditor_Form, Support_PictureDialog,
  Editor_TransparencyForm, BM32_Color, BM32_Bitmap, BM32_Effect,
  Resource_Tree, Maker_Preferences, Maker_Form;

{$R *.lfm}

function Sprite_ShowForm(ind: Integer): TSpriteForm;
begin
  Result := TSpriteForm.Create(nil);
  with Result do
  begin
    CollisionGroup.Visible := pref_advanced;
    OriginGroup.Visible := pref_advanced;
    if not pref_advanced then
    begin
      Panel1.Width := Bevel1.Left - Panel1.Left;
      Bevel1.Visible := False;
      SaveBtn.Visible := False;
    end;
    if MainForm <> nil then
      MainForm.CorrectMDIPosition(Result);
    thesprite := Sprite_Data(ind);
    theindex := ind;
    backupsprite := CSprite.Create;
    backupsprite.Assign(thesprite);
    backupname := Sprite_Name(ind);
    ischanged := False;
    mousedown := False;
    FPreviewSprite := nil;
    FillInForm;
    ModalResult := mrCancel;
  end;
end;

procedure TSpriteForm.OnSpritePreviewLoad(Sender: TObject;
  const AFileName: string; AMakeOpaque, ARemoveBack, ASmoothEdges: Boolean;
  out AWidth, AHeight, ASubImages: Integer;
  ADestBitmap: TBitmap; var AHandled: Boolean);
var
  i: Integer;
  bg: TBitmap32;
  bmp: TBitmap;
begin
  AHandled := False;
  AWidth := 0;
  AHeight := 0;
  ASubImages := 0;
  if FPreviewSprite = nil then
    FPreviewSprite := CSprite.Create;
  if FPreviewSprite.LoadFromFile(AFileName) and (FPreviewSprite.number > 0) then
  begin
    for i := 0 to FPreviewSprite.number - 1 do
    begin
      if FPreviewSprite.image[i] <> nil then
      begin
        if AMakeOpaque then
          BM32_RemoveTransparency(FPreviewSprite.image[i]);
        if ARemoveBack then
          BM32_RemoveBackground(FPreviewSprite.image[i], 0);
        if ASmoothEdges then
          BM32_SmoothEdges(FPreviewSprite.image[i]);
      end;
    end;
    AWidth := FPreviewSprite.width;
    AHeight := FPreviewSprite.height;
    ASubImages := FPreviewSprite.number;
    bg := CreateTransparencyBitmap32(AWidth, AHeight);
    try
      bg.Draw(0, 0, FPreviewSprite.image[0], bmBlend);
      bmp := bg.CreateBitmap;
      try
        ADestBitmap.Assign(bmp);
        AHandled := True;
      finally
        bmp.Free;
      end;
    finally
      bg.Free;
    end;
  end;
end;

procedure TSpriteForm.OnSpritePreviewFrame(Sender: TObject; AFrameIndex: Integer;
  ADestBitmap: TBitmap; var AHandled: Boolean);
var
  bg: TBitmap32;
  bmp: TBitmap;
  pw, ph, dw, dh, dx, dy: Integer;
  scale: Double;
begin
  AHandled := False;
  if (FPreviewSprite = nil) or (FPreviewSprite.number <= 0) then
    Exit;
  if (AFrameIndex < 0) or (AFrameIndex >= FPreviewSprite.number) then
    Exit;
  pw := FPreviewSprite.width;
  ph := FPreviewSprite.height;
  if (pw <= 0) or (ph <= 0) then
    Exit;
  bg := CreateTransparencyBitmap32(pw, ph);
  try
    bg.Draw(0, 0, FPreviewSprite.image[AFrameIndex], bmBlend);
    bmp := bg.CreateBitmap;
    try
      if (pw > 128) or (ph > 128) then
      begin
        scale := Min(128.0 / pw, 128.0 / ph);
        dw := Round(pw * scale);
        dh := Round(ph * scale);
        dx := Round(68.0 - dw / 2.0);
        dy := Round(68.0 - dh / 2.0);
        ADestBitmap.Canvas.StretchDraw(Rect(dx, dy, dx + dw, dy + dh), bmp);
      end
      else
      begin
        dx := 68 - pw div 2;
        dy := 68 - ph div 2;
        ADestBitmap.Canvas.Draw(dx, dy, bmp);
      end;
      AHandled := True;
    finally
      bmp.Free;
    end;
  finally
    bg.Free;
  end;
end;

function TSpriteForm.LoadSpriteFromDialog(sp: CSprite; var dir: string): Boolean;
var
  dlg: TMyOpenPictureDialog;
  tmp: CSprite;
  i, j, maxw, maxh: Integer;
  isGmspr: Boolean;
begin
  Result := False;
  if sp = nil then
    Exit;

  dlg := TMyOpenPictureDialog.CreateKind(pdSprite);
  try
    dlg.OnPreviewLoad := OnSpritePreviewLoad;
    dlg.OnPreviewFrame := OnSpritePreviewFrame;
    if (dir <> '') and DirectoryExists(dir) then
      dlg.InitialDir := dir;
    if dlg.Execute and (dlg.Files.Count > 0) then
    begin
      isGmspr := (dlg.Files.Count = 1) and
        (CompareText(ExtractFileExt(dlg.Files[0]), '.gmspr') = 0);
      if isGmspr then
      begin
        if not sp.LoadFromFile(dlg.Files[0]) then
          Exit;
      end
      else
      begin
        sp.Clear;
        tmp := CSprite.Create;
        try
          for i := 0 to dlg.Files.Count - 1 do
          begin
            if tmp.LoadFromFile(dlg.Files[i]) and (tmp.number > 0) then
            begin
              maxw := tmp.width;
              maxh := tmp.height;
              if sp.number > 0 then
              begin
                if sp.width > maxw then
                  maxw := sp.width;
                if sp.height > maxh then
                  maxh := sp.height;
              end;
              for j := 0 to sp.number - 1 do
                if sp.image[j] <> nil then
                  sp.image[j].Resize(maxw, maxh, 7, c32Transparent);
              for j := 0 to tmp.number - 1 do
                if tmp.image[j] <> nil then
                  tmp.image[j].Resize(maxw, maxh, 7, c32Transparent);
              for j := 0 to tmp.number - 1 do
                if tmp.image[j] <> nil then
                  sp.AddBitmap(tmp.image[j]);
            end;
          end;
        finally
          tmp.Free;
        end;
      end;

      for i := 0 to sp.number - 1 do
      begin
        if sp.image[i] <> nil then
        begin
          if dlg.MakeOpaque then
            BM32_RemoveTransparency(sp.image[i]);
          if dlg.RemoveBackground then
            BM32_RemoveBackground(sp.image[i], 0);
          if dlg.SmoothEdges then
            BM32_SmoothEdges(sp.image[i]);
        end;
      end;
      sp.ComputeBoundingBox;
      dir := ExtractFilePath(dlg.FileName);
      Result := True;
    end;
  finally
    FreeAndNil(FPreviewSprite);
    dlg.Free;
  end;
end;

procedure TSpriteForm.FillInPicture;
var
  bg: TBitmap32;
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

  bg := CreateTransparencyBitmap32(thesprite.width, thesprite.height);
  try
    bg.Draw(0, 0, thesprite.image[current], bmBlend);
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

  if pref_advanced and pref_spriteorigin then
  begin
    x := thesprite.xorigin;
    y := thesprite.yorigin;
    with SpriteImage.Picture.Bitmap.Canvas do
    begin
      Pen.Color := clWhite;
      Pen.Mode := pmXor;
      Pen.Width := 1;
      MoveTo(x - 32, y);
      LineTo(x + 32, y);
      MoveTo(x, y - 32);
      LineTo(x, y + 32);
    end;
  end;
  SpriteImage.Refresh;
end;

procedure TSpriteForm.FillInForm;
begin
  NameEdit.Text := Sprite_Name(theindex);
  Caption := 'Sprite Properties: ' + NameEdit.Text;
  WidthLabel.Caption := 'Width: ' + IntToStr(thesprite.width);
  HeightLabel.Caption := 'Height: ' + IntToStr(thesprite.height);
  NumberLabel.Caption := 'Number of subimages: ' + IntToStr(thesprite.number);
  current := 0;
  FillInPicture;
  XOriginValue.Value := thesprite.xorigin;
  YOriginValue.Value := thesprite.yorigin;
  SepMasks2Check.Checked := thesprite.sepmasks;
  PreciseCheck.Checked := (thesprite.shape = 0);
  ModifiedLabel.Visible := (thesprite.shape > 1) or
    (thesprite.alphatolerance <> 0) or (thesprite.bbmode <> 0);
end;

procedure TSpriteForm.NameEditChange(Sender: TObject);
begin
  if NameEdit.Text <> Sprite_Name(theindex) then
  begin
    Caption := 'Sprite Properties: ' + NameEdit.Text;
    Sprite_SetName(theindex, NameEdit.Text);
    ResourceTree_Repaint;
    Sprite_SetChanged(theindex);
    ischanged := True;
  end;
end;

procedure TSpriteForm.FileBtnClick(Sender: TObject);
begin
  if LoadSpriteFromDialog(thesprite, pref_spritedir) then
  begin
    Sprite_SetChanged(theindex);
    ischanged := True;
    FillInForm;
    Sprite_Icon_Changed(theindex);
  end;
end;

procedure TSpriteForm.SaveBtnClick(Sender: TObject);
begin
  if (pref_spritedir <> '') and DirectoryExists(pref_spritedir) then
    SaveSpriteDialog.InitialDir := pref_spritedir;
  if SaveSpriteDialog.Execute then
  begin
    pref_spritedir := ExtractFilePath(SaveSpriteDialog.FileName);
    if not thesprite.SaveToSpriteFile(SaveSpriteDialog.FileName) then
      ShowMessage('Failed to save the sprite.');
  end;
end;

procedure TSpriteForm.EditBtnClick(Sender: TObject);
begin
  if Sprite_Edit(thesprite, Sprite_Name(theindex)) then
  begin
    Sprite_SetChanged(theindex);
    ischanged := True;
    FillInForm;
    Sprite_Icon_Changed(theindex);
  end;
end;

procedure TSpriteForm.XOriginValueChange(Sender: TObject);
begin
  if XOriginValue.Value <> thesprite.xorigin then
  begin
    thesprite.xorigin := XOriginValue.Value;
    FillInPicture;
    Sprite_SetChanged(theindex);
    ischanged := True;
  end;
end;

procedure TSpriteForm.CenterOriginBtnClick(Sender: TObject);
begin
  XOriginValue.Value := thesprite.width div 2;
  YOriginValue.Value := thesprite.height div 2;
end;

procedure TSpriteForm.YOriginValueChange(Sender: TObject);
begin
  if YOriginValue.Value <> thesprite.yorigin then
  begin
    thesprite.yorigin := YOriginValue.Value;
    FillInPicture;
    Sprite_SetChanged(theindex);
    ischanged := True;
  end;
end;

procedure TSpriteForm.SpriteImageMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  if (Button = mbLeft) and pref_advanced and pref_spriteorigin then
  begin
    mousedown := True;
    if (thesprite.xorigin <> X) or (thesprite.yorigin <> Y) then
    begin
      thesprite.xorigin := X;
      thesprite.yorigin := Y;
      XOriginValue.Value := X;
      YOriginValue.Value := Y;
      FillInPicture;
      Sprite_SetChanged(theindex);
      ischanged := True;
    end;
  end;
end;

procedure TSpriteForm.SpriteImageMouseMove(Sender: TObject; Shift: TShiftState;
  X, Y: Integer);
begin
  if mousedown and (ssLeft in Shift) and pref_advanced and pref_spriteorigin then
  begin
    if (thesprite.xorigin <> X) or (thesprite.yorigin <> Y) then
    begin
      thesprite.xorigin := X;
      thesprite.yorigin := Y;
      XOriginValue.Value := X;
      YOriginValue.Value := Y;
      FillInPicture;
      Sprite_SetChanged(theindex);
      ischanged := True;
    end;
  end;
end;

procedure TSpriteForm.SpriteImageMouseUp(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  mousedown := False;
end;

procedure TSpriteForm.PreciseCheckClick(Sender: TObject);
begin
  if (PreciseCheck.Checked and (thesprite.shape <> 0)) or
     ((not PreciseCheck.Checked) and (thesprite.shape = 0)) then
  begin
    if PreciseCheck.Checked then
      thesprite.shape := 0
    else
      thesprite.shape := 1;
    Sprite_SetChanged(theindex);
    ischanged := True;
  end;
end;

procedure TSpriteForm.SepMasks2CheckClick(Sender: TObject);
begin
  if SepMasks2Check.Checked <> thesprite.sepmasks then
  begin
    thesprite.sepmasks := SepMasks2Check.Checked;
    Sprite_SetChanged(theindex);
    ischanged := True;
  end;
end;

procedure TSpriteForm.MoreOptionsBtnClick(Sender: TObject);
var
  ch: Boolean;
begin
  if thesprite.number > 0 then
  begin
    ch := Sprite_EditMask(thesprite, Sprite_Name(theindex));
    if ch then
    begin
      Sprite_SetChanged(theindex);
      FillInForm;
    end;
    ischanged := ischanged or ch;
  end;
end;

procedure TSpriteForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
var
  res: Integer;
begin
  if ischanged and pref_warning and (ModalResult <> mrOk) then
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
  ModalResult := mrOk;
  Close;
end;

end.
