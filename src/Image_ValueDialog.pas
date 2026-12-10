unit Image_ValueDialog;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ComCtrls, ExtCtrls,
  Spin, StdCtrls, Math,
  Support_Bitmap24;

type
  TValueDialog = class(TForm)
    CancelBtn: TButton;
    OKBtn: TButton;
    ValueValue: TSpinEdit;
    SaturationValue: TSpinEdit;
    ValueBar: TTrackBar;
    ScrollBox1: TScrollBox;
    TheImage: TImage;
    SaturationBar: TTrackBar;
    procedure ValueBarChange(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure SaturationBarChange(Sender: TObject);
    procedure SaturationValueChange(Sender: TObject);
    procedure ValueValueChange(Sender: TObject);
    procedure FormCanResize(Sender: TObject; var NewWidth, NewHeight: Integer;
      var Resize: Boolean);
  private
    testbmp: TBitmap;
    procedure DrawPreview;
  public
    transparent: Boolean;
    procedure SetTestBitmap(bmp: TBitmap);
    procedure SetValue(val: Integer);
    function GetValue: Integer;
    procedure SetSaturation(val: Integer);
    function GetSaturation: Integer;
    function Execute: Boolean;
  end;

var
  ValueDialog: TValueDialog;

implementation

{$R *.lfm}

procedure TValueDialog.ValueBarChange(Sender: TObject);
begin
  ValueValue.Value := ValueBar.Position;
  DrawPreview;
end;

procedure TValueDialog.SaturationBarChange(Sender: TObject);
begin
  SaturationValue.Value := SaturationBar.Position;
  DrawPreview;
end;

procedure TValueDialog.ValueValueChange(Sender: TObject);
begin
  ValueBar.Position := ValueValue.Value;
end;

procedure TValueDialog.SaturationValueChange(Sender: TObject);
begin
  SaturationBar.Position := SaturationValue.Value;
end;

procedure TValueDialog.FormShow(Sender: TObject);
begin
  DrawPreview;
end;

procedure TValueDialog.FormCreate(Sender: TObject);
begin
  TheImage.Picture.Bitmap.Width := 128;
  TheImage.Picture.Bitmap.Height := 128;
end;

procedure TValueDialog.DrawPreview;
var
  bmp1, bmp2: TBitmap;
begin
  if testbmp = nil then Exit;
  bmp1 := Bitmap24_ChangeValue(testbmp, ValueBar.Position, transparent);
  bmp2 := Bitmap24_ChangeSaturation(bmp1, SaturationBar.Position, transparent);
  with TheImage.Picture.Bitmap do
  begin
    Canvas.Brush.Color := clGray;
    Canvas.FillRect(Canvas.ClipRect);
    Canvas.Draw(0, 0, bmp2);
  end;
  bmp1.Free;
  bmp2.Free;
end;

procedure TValueDialog.SetTestBitmap(bmp: TBitmap);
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

procedure TValueDialog.SetValue(val: Integer);
begin
  if val < 0 then val := 0;
  if val > 255 then val := 255;
  ValueBar.Position := val;
end;

function TValueDialog.GetValue: Integer;
begin
  Result := ValueBar.Position;
end;

procedure TValueDialog.SetSaturation(val: Integer);
begin
  if val < 0 then val := 0;
  if val > 255 then val := 255;
  SaturationBar.Position := val;
end;

function TValueDialog.GetSaturation: Integer;
begin
  Result := SaturationBar.Position;
end;

function TValueDialog.Execute: Boolean;
begin
  SetValue(127);
  SetSaturation(127);
  Result := ShowModal = mrOK;
end;

procedure TValueDialog.FormCanResize(Sender: TObject; var NewWidth,
  NewHeight: Integer; var Resize: Boolean);
begin
  Resize := False;
end;

end.
