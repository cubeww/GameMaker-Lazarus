unit Image_ResizeDialog;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Buttons,
  Spin;

type
  TResizeDialog = class(TForm)
    GroupBox1: TGroupBox;
    Label1: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    Label5: TLabel;
    Label6: TLabel;
    AspectCheck: TCheckBox;
    PositionPanel: TGroupBox;
    Corner7: TSpeedButton;
    Corner8: TSpeedButton;
    Corner9: TSpeedButton;
    Corner4: TSpeedButton;
    Corner5: TSpeedButton;
    Corner6: TSpeedButton;
    Corner1: TSpeedButton;
    Corner2: TSpeedButton;
    Corner3: TSpeedButton;
    OKBtn: TButton;
    CancelBtn: TButton;
    WidthPercEdit: TSpinEdit;
    WidthPixEdit: TSpinEdit;
    HeightPercEdit: TSpinEdit;
    HeightPixEdit: TSpinEdit;
    QualityPanel: TGroupBox;
    Quality3: TRadioButton;
    Quality1: TRadioButton;
    Quality2: TRadioButton;
    Quality4: TRadioButton;
    Quality5: TRadioButton;
    procedure WidthPercEditChange(Sender: TObject);
    procedure HeightPercEditChange(Sender: TObject);
    procedure WidthPixEditChange(Sender: TObject);
    procedure HeightPixEditChange(Sender: TObject);
    procedure AspectCheckClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure CornerClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure QualityClick(Sender: TObject);
    procedure FormCanResize(Sender: TObject; var NewWidth, NewHeight: Integer;
      var Resize: Boolean);
  private
    h, w: Integer;
    corner: Integer;
    newh, neww: Integer;
    newcorner: Integer;
    wscale, hscale: Double;
    qual, newqual: Integer;
    changing: Boolean;
    procedure FillInData;
  public
    function GetCorner: Integer;
    procedure SetImageWidth(val: Integer);
    function GetImageWidth: Integer;
    procedure SetImageHeight(val: Integer);
    function GetImageHeight: Integer;
    function GetQuality: Integer;
    procedure SetShowPosition(val: Boolean);
    procedure SetShowQuality(val: Boolean);
    function Execute: Boolean;
  end;

var
  ResizeDialog: TResizeDialog;

implementation

{$R *.lfm}

procedure TResizeDialog.FormCreate(Sender: TObject);
begin
  w := 32;
  h := 32;
  corner := 5;
  qual := 2;
  wscale := 1.0;
  hscale := 1.0;
  changing := False;
end;

procedure TResizeDialog.FormShow(Sender: TObject);
begin
  TSpeedButton(FindComponent('Corner' + IntToStr(newcorner))).Down := True;
  TRadioButton(FindComponent('Quality' + IntToStr(newqual))).Checked := True;
  FillInData;
  WidthPercEdit.SetFocus;
end;

procedure TResizeDialog.CornerClick(Sender: TObject);
begin
  newcorner := TSpeedButton(Sender).Tag;
end;

procedure TResizeDialog.QualityClick(Sender: TObject);
begin
  newqual := TRadioButton(Sender).Tag;
end;

procedure TResizeDialog.WidthPercEditChange(Sender: TObject);
begin
  if changing then Exit;
  wscale := WidthPercEdit.Value / 100.0;
  if AspectCheck.Checked then
    hscale := wscale;
  FillInData;
end;

procedure TResizeDialog.HeightPercEditChange(Sender: TObject);
begin
  if changing then Exit;
  hscale := HeightPercEdit.Value / 100.0;
  if AspectCheck.Checked then
    wscale := hscale;
  FillInData;
end;

procedure TResizeDialog.WidthPixEditChange(Sender: TObject);
begin
  if changing then Exit;
  wscale := WidthPixEdit.Value / w;
  if AspectCheck.Checked then
    hscale := wscale;
  FillInData;
end;

procedure TResizeDialog.HeightPixEditChange(Sender: TObject);
begin
  if changing then Exit;
  hscale := HeightPixEdit.Value / h;
  if AspectCheck.Checked then
    wscale := hscale;
  FillInData;
end;

procedure TResizeDialog.AspectCheckClick(Sender: TObject);
begin
  if AspectCheck.Checked then
    hscale := wscale;
  FillInData;
end;

procedure TResizeDialog.FillInData;
begin
  changing := True;
  neww := Round(w * wscale);
  newh := Round(h * hscale);
  WidthPercEdit.Value := Round(100.0 * wscale);
  WidthPixEdit.Value := neww;
  HeightPercEdit.Value := Round(100.0 * hscale);
  HeightPixEdit.Value := newh;
  changing := False;
end;

function TResizeDialog.GetCorner: Integer;
begin
  Result := corner;
end;

procedure TResizeDialog.SetImageWidth(val: Integer);
begin
  w := val;
  if w <= 0 then
    w := 1;
end;

function TResizeDialog.GetImageWidth: Integer;
begin
  Result := w;
end;

procedure TResizeDialog.SetImageHeight(val: Integer);
begin
  h := val;
  if h <= 0 then
    h := 1;
end;

function TResizeDialog.GetImageHeight: Integer;
begin
  Result := h;
end;

function TResizeDialog.GetQuality: Integer;
begin
  Result := qual;
end;

procedure TResizeDialog.SetShowPosition(val: Boolean);
begin
  PositionPanel.Visible := val;
end;

procedure TResizeDialog.SetShowQuality(val: Boolean);
begin
  QualityPanel.Visible := val;
end;

function TResizeDialog.Execute: Boolean;
begin
  neww := w;
  newh := h;
  newcorner := corner;
  newqual := qual;
  wscale := 1.0;
  hscale := 1.0;
  Result := ShowModal = mrOK;
  if Result then
  begin
    w := neww;
    h := newh;
    corner := newcorner;
    qual := newqual;
  end;
end;

procedure TResizeDialog.FormCanResize(Sender: TObject; var NewWidth,
  NewHeight: Integer; var Resize: Boolean);
begin
  Resize := False;
end;

end.
