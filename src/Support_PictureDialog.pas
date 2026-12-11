unit Support_PictureDialog;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Controls, StdCtrls, ExtCtrls, Forms, Graphics, Dialogs,
  ExtDlgs, Math;

const
  pdSprite     = 0;
  pdBackground = 1;
  pdImage      = 2;

type
  TPreviewLoadEvent = procedure(Sender: TObject; const AFileName: string;
    AMakeOpaque, ARemoveBack, ASmoothEdges: Boolean;
    out AWidth, AHeight, ASubImages: Integer;
    ADestBitmap: TBitmap; var AHandled: Boolean) of object;

  TPreviewFrameEvent = procedure(Sender: TObject; AFrameIndex: Integer;
    ADestBitmap: TBitmap; var AHandled: Boolean) of object;

  TMyOpenPictureDialog = class(TPreviewFileDialog)
  private
    FLastFileName: string;
    FDialogKind: Integer;
    FFrameIndex: Integer;
    FSubImageCount: Integer;
    FPreviewPanel: TPanel;
    FGroupBox: TGroupBox;
    FShowPreviewCheck: TCheckBox;
    FPreviewImage: TImage;
    FSizeLabel: TLabel;
    FSubImageLabel: TLabel;
    FOpaqueCheck: TCheckBox;
    FRemoveBackCheck: TCheckBox;
    FSmoothCheck: TCheckBox;
    FTimer: TTimer;
    FPreviewPicture: TPicture;
    FHasPicture: Boolean;
    FPictureWidth: Integer;
    FPictureHeight: Integer;
    FOnPreviewLoad: TPreviewLoadEvent;
    FOnPreviewFrame: TPreviewFrameEvent;
    procedure ConfigureForKind(AKind: Integer);
    procedure OnOptionClick(Sender: TObject);
    procedure OnShowPreviewClick(Sender: TObject);
    procedure OnAnimTimer(Sender: TObject);
    procedure RenderPreview;
    function GetShowPreview: Boolean;
    procedure SetShowPreview(AValue: Boolean);
    function GetMakeOpaque: Boolean;
    procedure SetMakeOpaque(AValue: Boolean);
    function GetRemoveBackground: Boolean;
    procedure SetRemoveBackground(AValue: Boolean);
    function GetSmoothEdges: Boolean;
    procedure SetSmoothEdges(AValue: Boolean);
  protected
    procedure InitPreviewControl; override;
  public
    constructor Create(AOwner: TComponent); override;
    constructor CreateKind(AKind: Integer);
    destructor Destroy; override;
    procedure DoSelectionChange; override;
    procedure DoShow; override;
    procedure DoClose; override;
    procedure ClearPreview;
    procedure UpdatePreview;
    property DialogKind: Integer read FDialogKind write ConfigureForKind;
    property ShowPreview: Boolean read GetShowPreview write SetShowPreview;
    property MakeOpaque: Boolean read GetMakeOpaque write SetMakeOpaque;
    property RemoveBackground: Boolean read GetRemoveBackground write SetRemoveBackground;
    property SmoothEdges: Boolean read GetSmoothEdges write SetSmoothEdges;
    property SubImageCount: Integer read FSubImageCount;
    property FrameIndex: Integer read FFrameIndex;
    property OnPreviewLoad: TPreviewLoadEvent read FOnPreviewLoad write FOnPreviewLoad;
    property OnPreviewFrame: TPreviewFrameEvent read FOnPreviewFrame write FOnPreviewFrame;
  end;

function OpenPictureDialogFile(AKind: Integer; var AFileName, AInitialDir: string;
  out AMakeOpaque, ARemoveBackground, ASmoothEdges: Boolean): Boolean;
function OpenPictureDialogFiles(AKind: Integer; AFiles: TStrings;
  var AInitialDir: string;
  out AMakeOpaque, ARemoveBackground, ASmoothEdges: Boolean): Boolean;

implementation

const
  BASE_IMAGE_FILTER =
    'All Supported File Types|*.png;*.psp;*.cut;*.gif;*.pcd;*.pic;*.cel;' +
    '*.pbm;*.pgm;*.ppm;*.pdd;*.psd;*.bw;*.rgb;*.rgba;*.sgi;*.rla;*.rpf;' +
    '*.scr;*.pcc;*.pcx;*.eps;*.fax;*.tif;*.tiff;*.icb;*.tga;*.vda;*.vst;' +
    '*.win;*.dib;*.rle;*.jpeg;*.jpe;*.jpg;*.jfif;*.emf;*.wmf;*.ico;*.bmp';
  SPRITE_FILTER_EXTRA = ';*.gmspr|Game Maker Sprite Files|*.gmspr';
  BACK_FILTER_EXTRA   = ';*.gmbck|Game Maker Background Files|*.gmbck';
  TAIL_IMAGE_FILTER   = '|BMP Images|*.bmp|GIF Images|*.gif|JPG Images|*.jpg|PNG Images|*.png';

{ TMyOpenPictureDialog }

constructor TMyOpenPictureDialog.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  FDialogKind := pdImage;
  FLastFileName := '';
  FFrameIndex := 0;
  FSubImageCount := 0;
  FHasPicture := False;
  FPictureWidth := 0;
  FPictureHeight := 0;
  FPreviewPicture := TPicture.Create;

  FPreviewPanel := TPanel.Create(Self);
  FPreviewPanel.SetBounds(1, 4, 169, 314);
  FPreviewPanel.BevelOuter := bvNone;
  FPreviewPanel.BorderWidth := 6;

  FGroupBox := TGroupBox.Create(Self);
  FGroupBox.Caption := 'Image Information';
  FGroupBox.Align := alClient;
  FGroupBox.Parent := FPreviewPanel;

  FShowPreviewCheck := TCheckBox.Create(Self);
  FShowPreviewCheck.Caption := 'Show Preview';
  FShowPreviewCheck.SetBounds(10, 25, 136, 17);
  FShowPreviewCheck.Checked := True;
  FShowPreviewCheck.Parent := FGroupBox;
  FShowPreviewCheck.OnClick := OnShowPreviewClick;

  FPreviewImage := TImage.Create(Self);
  FPreviewImage.SetBounds(10, 48, 136, 136);
  FPreviewImage.Parent := FGroupBox;

  FSizeLabel := TLabel.Create(Self);
  FSizeLabel.SetBounds(10, 190, 136, 13);
  FSizeLabel.Caption := '(no picture)';
  FSizeLabel.Parent := FGroupBox;

  FSubImageLabel := TLabel.Create(Self);
  FSubImageLabel.SetBounds(10, 211, 136, 13);
  FSubImageLabel.Caption := '';
  FSubImageLabel.Parent := FGroupBox;

  FOpaqueCheck := TCheckBox.Create(Self);
  FOpaqueCheck.Caption := 'Make Opaque';
  FOpaqueCheck.SetBounds(10, 232, 136, 17);
  FOpaqueCheck.Parent := FGroupBox;
  FOpaqueCheck.OnClick := OnOptionClick;

  FRemoveBackCheck := TCheckBox.Create(Self);
  FRemoveBackCheck.Caption := 'Remove Background';
  FRemoveBackCheck.SetBounds(10, 255, 136, 17);
  FRemoveBackCheck.Parent := FGroupBox;
  FRemoveBackCheck.OnClick := OnOptionClick;

  FSmoothCheck := TCheckBox.Create(Self);
  FSmoothCheck.Caption := 'Smooth Edges';
  FSmoothCheck.SetBounds(10, 278, 136, 17);
  FSmoothCheck.Parent := FGroupBox;
  FSmoothCheck.OnClick := OnOptionClick;

  FTimer := TTimer.Create(Self);
  FTimer.Enabled := False;
  FTimer.Interval := 50;
  FTimer.OnTimer := OnAnimTimer;

  ConfigureForKind(pdImage);
end;

constructor TMyOpenPictureDialog.CreateKind(AKind: Integer);
begin
  Create(nil);
  ConfigureForKind(AKind);
end;

destructor TMyOpenPictureDialog.Destroy;
begin
  FreeAndNil(FPreviewPicture);
  inherited Destroy;
end;

procedure TMyOpenPictureDialog.ConfigureForKind(AKind: Integer);
var
  flt: string;
begin
  FDialogKind := AKind;
  if FDialogKind = pdSprite then
  begin
    Options := [ofHideReadOnly, ofAllowMultiSelect, ofFileMustExist, ofEnableSizing, ofAutoPreview];
    Title := 'Open a Sprite Image';
    FRemoveBackCheck.Checked := True;
  end
  else
  begin
    Options := [ofHideReadOnly, ofFileMustExist, ofEnableSizing, ofAutoPreview];
    if FDialogKind = pdBackground then
      Title := 'Open a Background Image'
    else
      Title := 'Open an Image';
    FRemoveBackCheck.Checked := False;
  end;

  flt := BASE_IMAGE_FILTER;
  if FDialogKind = pdSprite then
    flt := flt + SPRITE_FILTER_EXTRA
  else if FDialogKind = pdBackground then
    flt := flt + BACK_FILTER_EXTRA;
  flt := flt + TAIL_IMAGE_FILTER;
  Filter := flt;
end;

procedure TMyOpenPictureDialog.InitPreviewControl;
begin
  inherited InitPreviewControl;
  PreviewFileControl.Width := 169;
  PreviewFileControl.Height := 314;
  FPreviewPanel.Align := alClient;
  FPreviewPanel.Parent := PreviewFileControl;
end;

function TMyOpenPictureDialog.GetShowPreview: Boolean;
begin
  Result := FShowPreviewCheck.Checked;
end;

procedure TMyOpenPictureDialog.SetShowPreview(AValue: Boolean);
begin
  FShowPreviewCheck.Checked := AValue;
end;

function TMyOpenPictureDialog.GetMakeOpaque: Boolean;
begin
  Result := FOpaqueCheck.Checked;
end;

procedure TMyOpenPictureDialog.SetMakeOpaque(AValue: Boolean);
begin
  FOpaqueCheck.Checked := AValue;
end;

function TMyOpenPictureDialog.GetRemoveBackground: Boolean;
begin
  Result := FRemoveBackCheck.Checked;
end;

procedure TMyOpenPictureDialog.SetRemoveBackground(AValue: Boolean);
begin
  FRemoveBackCheck.Checked := AValue;
end;

function TMyOpenPictureDialog.GetSmoothEdges: Boolean;
begin
  Result := FSmoothCheck.Checked;
end;

procedure TMyOpenPictureDialog.SetSmoothEdges(AValue: Boolean);
begin
  FSmoothCheck.Checked := AValue;
end;

procedure TMyOpenPictureDialog.OnShowPreviewClick(Sender: TObject);
begin
  RenderPreview;
end;

procedure TMyOpenPictureDialog.OnOptionClick(Sender: TObject);
begin
  UpdatePreview;
end;

procedure TMyOpenPictureDialog.OnAnimTimer(Sender: TObject);
begin
  Inc(FFrameIndex);
  if (FDialogKind = pdSprite) and (FSubImageCount > 1) and FShowPreviewCheck.Checked then
    RenderPreview;
end;

procedure TMyOpenPictureDialog.ClearPreview;
begin
  FLastFileName := '';
  FHasPicture := False;
  FPictureWidth := 0;
  FPictureHeight := 0;
  FSubImageCount := 0;
  FFrameIndex := 0;
  FPreviewPicture.Clear;
  RenderPreview;
end;

procedure TMyOpenPictureDialog.RenderPreview;
var
  bmp: TBitmap;
  scale: Double;
  dw, dh, dx, dy: Integer;
  handled: Boolean;
begin
  bmp := TBitmap.Create;
  try
    bmp.PixelFormat := pf24bit;
    bmp.Width := 136;
    bmp.Height := 136;
    bmp.Canvas.Pen.Color := clBlack;
    bmp.Canvas.Brush.Color := clBtnFace;
    bmp.Canvas.Rectangle(0, 0, 136, 136);

    if FShowPreviewCheck.Checked and FHasPicture and (FPictureWidth > 0) and (FPictureHeight > 0) then
    begin
      handled := False;
      if Assigned(FOnPreviewFrame) and (FSubImageCount > 1) then
        FOnPreviewFrame(Self, FFrameIndex mod FSubImageCount, bmp, handled);

      if (not handled) and (FPreviewPicture.Graphic <> nil) and (not FPreviewPicture.Graphic.Empty) then
      begin
        if (FPictureWidth > 128) or (FPictureHeight > 128) then
        begin
          scale := Min(128.0 / FPictureWidth, 128.0 / FPictureHeight);
          dw := Round(FPictureWidth * scale);
          dh := Round(FPictureHeight * scale);
          dx := Round(68.0 - dw / 2.0);
          dy := Round(68.0 - dh / 2.0);
          bmp.Canvas.StretchDraw(Rect(dx, dy, dx + dw, dy + dh), FPreviewPicture.Graphic);
        end
        else
        begin
          dx := 68 - FPictureWidth div 2;
          dy := 68 - FPictureHeight div 2;
          bmp.Canvas.Draw(dx, dy, FPreviewPicture.Graphic);
        end;
      end;
    end;

    FPreviewImage.Picture.Assign(bmp);
  finally
    bmp.Free;
  end;

  if FHasPicture and (FPictureWidth > 0) and (FPictureHeight > 0) then
    FSizeLabel.Caption := Format('Size: %d x %d', [FPictureWidth, FPictureHeight])
  else
    FSizeLabel.Caption := '(no picture)';

  if (FDialogKind = pdSprite) and (FSubImageCount > 1) then
    FSubImageLabel.Caption := Format('Subimages: %d', [FSubImageCount])
  else
    FSubImageLabel.Caption := '';
end;

procedure TMyOpenPictureDialog.UpdatePreview;
var
  fn: string;
  handled: Boolean;
  w, h, subcnt: Integer;
  tmpBmp: TBitmap;
begin
  fn := FileName;
  FHasPicture := False;
  FPictureWidth := 0;
  FPictureHeight := 0;
  FSubImageCount := 0;
  FPreviewPicture.Clear;

  if (fn <> '') and FileExists(fn) and (not DirectoryExists(fn)) then
  begin
    handled := False;
    if Assigned(FOnPreviewLoad) then
    begin
      tmpBmp := TBitmap.Create;
      try
        w := 0;
        h := 0;
        subcnt := 1;
        FOnPreviewLoad(Self, fn, FOpaqueCheck.Checked, FRemoveBackCheck.Checked,
          FSmoothCheck.Checked, w, h, subcnt, tmpBmp, handled);
        if handled and (w > 0) and (h > 0) then
        begin
          FHasPicture := True;
          FPictureWidth := w;
          FPictureHeight := h;
          FSubImageCount := subcnt;
          FPreviewPicture.Assign(tmpBmp);
        end;
      finally
        tmpBmp.Free;
      end;
    end;

    if not handled then
    begin
      try
        FPreviewPicture.LoadFromFile(fn);
        if (FPreviewPicture.Width > 0) and (FPreviewPicture.Height > 0) then
        begin
          FHasPicture := True;
          FPictureWidth := FPreviewPicture.Width;
          FPictureHeight := FPreviewPicture.Height;
          FSubImageCount := 1;
        end;
      except
        FHasPicture := False;
        FPreviewPicture.Clear;
      end;
    end;
  end;

  FFrameIndex := 0;
  RenderPreview;
end;

procedure TMyOpenPictureDialog.DoSelectionChange;
var
  fn, ext: string;
  oldCursor: TCursor;
begin
  fn := FileName;
  if fn <> FLastFileName then
  begin
    oldCursor := Screen.Cursor;
    Screen.Cursor := crHourGlass;
    try
      FLastFileName := fn;
      ext := UpperCase(ExtractFileExt(fn));
      if (ext = '.PNG') or (ext = '.GMSPR') or (ext = '.GMBCK') then
      begin
        FRemoveBackCheck.Checked := False;
        FOpaqueCheck.Checked := False;
        FSmoothCheck.Checked := False;
      end;
      UpdatePreview;
    finally
      Screen.Cursor := oldCursor;
    end;
  end;
  inherited DoSelectionChange;
end;

procedure TMyOpenPictureDialog.DoShow;
begin
  ClearPreview;
  FTimer.Enabled := True;
  inherited DoShow;
end;

procedure TMyOpenPictureDialog.DoClose;
begin
  FTimer.Enabled := False;
  inherited DoClose;
  if Application <> nil then
    Application.HideHint;
end;

function OpenPictureDialogFile(AKind: Integer; var AFileName, AInitialDir: string;
  out AMakeOpaque, ARemoveBackground, ASmoothEdges: Boolean): Boolean;
var
  dlg: TMyOpenPictureDialog;
begin
  Result := False;
  AMakeOpaque := False;
  ARemoveBackground := False;
  ASmoothEdges := False;
  dlg := TMyOpenPictureDialog.CreateKind(AKind);
  try
    if (AInitialDir <> '') and DirectoryExists(AInitialDir) then
      dlg.InitialDir := AInitialDir;
    if dlg.Execute then
    begin
      AFileName := dlg.FileName;
      AInitialDir := ExtractFilePath(dlg.FileName);
      AMakeOpaque := dlg.MakeOpaque;
      ARemoveBackground := dlg.RemoveBackground;
      ASmoothEdges := dlg.SmoothEdges;
      Result := True;
    end;
  finally
    dlg.Free;
  end;
end;

function OpenPictureDialogFiles(AKind: Integer; AFiles: TStrings;
  var AInitialDir: string;
  out AMakeOpaque, ARemoveBackground, ASmoothEdges: Boolean): Boolean;
var
  dlg: TMyOpenPictureDialog;
begin
  Result := False;
  AMakeOpaque := False;
  ARemoveBackground := False;
  ASmoothEdges := False;
  dlg := TMyOpenPictureDialog.CreateKind(AKind);
  try
    if (AInitialDir <> '') and DirectoryExists(AInitialDir) then
      dlg.InitialDir := AInitialDir;
    if dlg.Execute and (dlg.Files.Count > 0) then
    begin
      if AFiles <> nil then
        AFiles.Assign(dlg.Files);
      AInitialDir := ExtractFilePath(dlg.FileName);
      AMakeOpaque := dlg.MakeOpaque;
      ARemoveBackground := dlg.RemoveBackground;
      ASmoothEdges := dlg.SmoothEdges;
      Result := True;
    end;
  finally
    dlg.Free;
  end;
end;

end.
