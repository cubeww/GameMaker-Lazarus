unit Image_HueDialog;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ComCtrls, ExtCtrls,
  Spin, StdCtrls, Math,
  Support_Color, Support_Bitmap24;

type
  THueDialog = class(TForm)
    HueBar: TTrackBar;
    ScrollBox1: TScrollBox;
    HueValue: TSpinEdit;
    OldHueValue: TSpinEdit;
    PrecisionEdit: TSpinEdit;
    TheImage: TImage;
    OKBtn: TButton;
    CancelBtn: TButton;
    NewLabel: TLabel;
    NewShape: TShape;
    OldPanel: TPanel;
    OldHueBar: TTrackBar;
    OldLabel: TLabel;
    OldShape: TShape;
    PrecisionPanel: TPanel;
    Label1: TLabel;
    procedure HueBarChange(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure HueValueChange(Sender: TObject);
    procedure OldHueBarChange(Sender: TObject);
    procedure OldHueValueChange(Sender: TObject);
    procedure PrecisionEditChange(Sender: TObject);
    procedure FormCanResize(Sender: TObject; var NewWidth, NewHeight: Integer;
      var Resize: Boolean);
  private
    testbmp: TBitmap;
    mode: Integer;
    procedure DrawPreview;
  public
    transparent: Boolean;
    procedure SetTestBitmap(bmp: TBitmap);
    procedure SetHue(val: Integer);
    function GetHue: Integer;
    function GetOldHue: Integer;
    function GetPrecision: Integer;
    function Execute(amode: Integer): Boolean;
  end;

var
  HueDialog: THueDialog;

implementation

{$R *.lfm}

procedure THueDialog.HueBarChange(Sender: TObject);
begin
  HueValue.Value := HueBar.Position;
  NewShape.Brush.Color := Color_HSVToColor(Color_HSV(HueValue.Value, 255, 255));
  DrawPreview;
end;

procedure THueDialog.HueValueChange(Sender: TObject);
begin
  HueBar.Position := HueValue.Value;
end;

procedure THueDialog.OldHueBarChange(Sender: TObject);
begin
  OldHueValue.Value := OldHueBar.Position;
  OldShape.Brush.Color := Color_HSVToColor(Color_HSV(OldHueValue.Value, 255, 255));
  DrawPreview;
end;

procedure THueDialog.OldHueValueChange(Sender: TObject);
begin
  OldHueBar.Position := OldHueValue.Value;
end;

procedure THueDialog.PrecisionEditChange(Sender: TObject);
begin
  DrawPreview;
end;

procedure THueDialog.FormShow(Sender: TObject);
begin
  case mode of
    0:
      begin
        Caption := 'Set the Hue';
        NewLabel.Caption := 'New:';
        NewShape.Visible := True;
        OldPanel.Visible := False;
        PrecisionPanel.Visible := False;
      end;
    1:
      begin
        Caption := 'Shift the Hue';
        NewLabel.Caption := 'Add:';
        NewShape.Visible := False;
        OldPanel.Visible := False;
        PrecisionPanel.Visible := False;
      end;
    2:
      begin
        Caption := 'Set the Hue Partially';
        NewLabel.Caption := 'New:';
        NewShape.Visible := True;
        OldPanel.Visible := True;
        PrecisionPanel.Visible := True;
      end;
  end;
  NewShape.Brush.Color := Color_HSVToColor(Color_HSV(HueValue.Value, 255, 255));
  OldShape.Brush.Color := Color_HSVToColor(Color_HSV(OldHueValue.Value, 255, 255));
  DrawPreview;
end;

procedure THueDialog.FormCreate(Sender: TObject);
begin
  TheImage.Picture.Bitmap.Width := 128;
  TheImage.Picture.Bitmap.Height := 128;
end;

procedure THueDialog.DrawPreview;
var
  bmp: TBitmap;
begin
  if testbmp = nil then Exit;
  case mode of
    0: bmp := Bitmap24_SetHue(testbmp, HueBar.Position, transparent);
    1: bmp := Bitmap24_ShiftHue(testbmp, HueBar.Position, transparent);
    2: bmp := Bitmap24_SetHuePartial(testbmp,
                OldHueBar.Position - PrecisionEdit.Value,
                OldHueBar.Position + PrecisionEdit.Value,
                HueBar.Position, transparent);
  else
    Exit;
  end;
  with TheImage.Picture.Bitmap do
  begin
    Canvas.Brush.Color := clGray;
    Canvas.FillRect(Canvas.ClipRect);
    Canvas.Draw(0, 0, bmp);
  end;
  bmp.Free;
end;

procedure THueDialog.SetTestBitmap(bmp: TBitmap);
var
  w, h: Integer;
  sc: Double;
begin
  if testbmp <> nil then
  begin
    testbmp.Free;
    testbmp := nil;
  end;
  if bmp = nil then Exit;
  w := Min(128, bmp.Width);
  h := Min(128, bmp.Height);
  sc := Min(w / bmp.Width, h / bmp.Height);
  testbmp := Bitmap24_CreateColor(w, h, bmp.TransparentColor);
  if sc = 1 then
    testbmp.Canvas.Draw(0, 0, bmp)
  else
    testbmp.Canvas.StretchDraw(Rect(0, 0, Round(sc * bmp.Width), Round(sc * bmp.Height)), bmp);
end;

procedure THueDialog.SetHue(val: Integer);
begin
  if val < 0 then val := 0;
  if val > 255 then val := 255;
  HueBar.Position := val;
end;

function THueDialog.GetHue: Integer;
begin
  Result := HueBar.Position;
end;

function THueDialog.GetOldHue: Integer;
begin
  Result := OldHueBar.Position;
end;

function THueDialog.GetPrecision: Integer;
begin
  Result := PrecisionEdit.Value;
end;

function THueDialog.Execute(amode: Integer): Boolean;
var
  old: Integer;
begin
  old := GetHue;
  mode := amode;
  Result := ShowModal = mrOK;
  if not Result then
    SetHue(old);
end;

procedure THueDialog.FormCanResize(Sender: TObject; var NewWidth,
  NewHeight: Integer; var Resize: Boolean);
begin
  Resize := False;
end;

end.
