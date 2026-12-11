unit Editor_ResizeForm;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Buttons,
  MOcomponents;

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
    BitBtn1: TBitBtn;
    BitBtn2: TBitBtn;
    WidthPercEdit: TValueEdit;
    HeightPercEdit: TValueEdit;
    WidthPixEdit: TValueEdit;
    HeightPixEdit: TValueEdit;
    QualityPanel: TGroupBox;
    Quality3: TRadioButton;
    Quality1: TRadioButton;
    Quality2: TRadioButton;
    Quality4: TRadioButton;
    Quality5: TRadioButton;
    MaintainOriginCheckBox: TCheckBox;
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
    FHeight: Integer;
    FWidth: Integer;
    FCorner: Integer;
    FNewHeight: Integer;
    FNewWidth: Integer;
    FNewCorner: Integer;
    FScaleX: Double;
    FScaleY: Double;
    FQuality: Integer;
    FNewQuality: Integer;
    FUpdating: Boolean;
    procedure UpdateValues;
    procedure SetCorner(val: Integer);
    function GetCorner: Integer;
    procedure SetNewWidth(val: Integer);
    function GetNewWidth: Integer;
    procedure SetNewHeight(val: Integer);
    function GetNewHeight: Integer;
    procedure SetQuality(val: Integer);
    function GetQuality: Integer;
    procedure SetShowPosition(val: Boolean);
    function GetShowPosition: Boolean;
    procedure SetShowQuality(val: Boolean);
    function GetShowQuality: Boolean;
    function GetMaintainOrigin: Boolean;
    procedure SetShowMaintainOrigin(val: Boolean);
  public
    function Execute: Boolean;
    property ImageWidth: Integer read GetNewWidth write SetNewWidth;
    property ImageHeight: Integer read GetNewHeight write SetNewHeight;
    property Corner: Integer read GetCorner write SetCorner;
    property Quality: Integer read GetQuality write SetQuality;
    property ShowPosition: Boolean read GetShowPosition write SetShowPosition;
    property ShowQuality: Boolean read GetShowQuality write SetShowQuality;
    property ShowMaintainOrigin: Boolean write SetShowMaintainOrigin;
    property MaintainOrigin: Boolean read GetMaintainOrigin;
  end;

var
  ResizeDialog: TResizeDialog;

implementation

{$R *.lfm}

procedure TResizeDialog.FormCreate(Sender: TObject);
begin
  FWidth := 32;
  FHeight := 32;
  FCorner := 5;
  FQuality := 2;
  FScaleX := 1.0;
  FScaleY := 1.0;
  FUpdating := False;
end;

procedure TResizeDialog.FormShow(Sender: TObject);
var
  comp: TComponent;
begin
  comp := FindComponent('Corner' + IntToStr(FNewCorner));
  if comp is TSpeedButton then
    TSpeedButton(comp).Down := True;

  comp := FindComponent('Quality' + IntToStr(FNewQuality));
  if comp is TRadioButton then
    TRadioButton(comp).Checked := True;

  UpdateValues;
  WidthPercEdit.SetFocus;
end;

procedure TResizeDialog.CornerClick(Sender: TObject);
begin
  if Sender is TComponent then
    FNewCorner := TComponent(Sender).Tag;
end;

procedure TResizeDialog.QualityClick(Sender: TObject);
begin
  if Sender is TComponent then
    FNewQuality := TComponent(Sender).Tag;
end;

procedure TResizeDialog.WidthPercEditChange(Sender: TObject);
begin
  if not FUpdating then
  begin
    FScaleX := WidthPercEdit.Value / 100.0;
    if AspectCheck.Checked then
      FScaleY := FScaleX;
    UpdateValues;
  end;
end;

procedure TResizeDialog.HeightPercEditChange(Sender: TObject);
begin
  if not FUpdating then
  begin
    FScaleY := HeightPercEdit.Value / 100.0;
    if AspectCheck.Checked then
      FScaleX := FScaleY;
    UpdateValues;
  end;
end;

procedure TResizeDialog.WidthPixEditChange(Sender: TObject);
begin
  if not FUpdating then
  begin
    FScaleX := WidthPixEdit.Value / FWidth;
    if AspectCheck.Checked then
      FScaleY := FScaleX;
    UpdateValues;
  end;
end;

procedure TResizeDialog.HeightPixEditChange(Sender: TObject);
begin
  if not FUpdating then
  begin
    FScaleY := HeightPixEdit.Value / FHeight;
    if AspectCheck.Checked then
      FScaleX := FScaleY;
    UpdateValues;
  end;
end;

procedure TResizeDialog.AspectCheckClick(Sender: TObject);
begin
  if AspectCheck.Checked then
    FScaleY := FScaleX;
  UpdateValues;
end;

procedure TResizeDialog.FormCanResize(Sender: TObject;
  var NewWidth, NewHeight: Integer; var Resize: Boolean);
begin
  Resize := False;
end;

procedure TResizeDialog.UpdateValues;
begin
  FUpdating := True;
  FNewWidth := Round(FWidth * FScaleX);
  FNewHeight := Round(FHeight * FScaleY);
  WidthPercEdit.Value := Round(100.0 * FScaleX);
  WidthPixEdit.Value := FNewWidth;
  HeightPercEdit.Value := Round(100.0 * FScaleY);
  HeightPixEdit.Value := FNewHeight;
  FUpdating := False;
end;

procedure TResizeDialog.SetCorner(val: Integer);
begin
  FCorner := val;
  if (val < 1) or (val > 9) then
    FCorner := 5;
end;

function TResizeDialog.GetCorner: Integer;
begin
  Result := FCorner;
end;

procedure TResizeDialog.SetNewWidth(val: Integer);
begin
  FWidth := val;
  if val <= 0 then
    FWidth := 1;
end;

function TResizeDialog.GetNewWidth: Integer;
begin
  Result := FWidth;
end;

procedure TResizeDialog.SetNewHeight(val: Integer);
begin
  FHeight := val;
  if val <= 0 then
    FHeight := 1;
end;

function TResizeDialog.GetNewHeight: Integer;
begin
  Result := FHeight;
end;

procedure TResizeDialog.SetQuality(val: Integer);
begin
  FQuality := val;
  if (val <= 0) or (val > 5) then
    FQuality := 2;
end;

function TResizeDialog.GetQuality: Integer;
begin
  Result := FQuality;
end;

procedure TResizeDialog.SetShowPosition(val: Boolean);
begin
  PositionPanel.Visible := val;
end;

function TResizeDialog.GetShowPosition: Boolean;
begin
  Result := PositionPanel.Visible;
end;

procedure TResizeDialog.SetShowQuality(val: Boolean);
begin
  QualityPanel.Visible := val;
end;

function TResizeDialog.GetShowQuality: Boolean;
begin
  Result := QualityPanel.Visible;
end;

function TResizeDialog.GetMaintainOrigin: Boolean;
begin
  Result := MaintainOriginCheckBox.Checked;
end;

procedure TResizeDialog.SetShowMaintainOrigin(val: Boolean);
begin
  MaintainOriginCheckBox.Visible := val;
end;

function TResizeDialog.Execute: Boolean;
begin
  FNewWidth := FWidth;
  FNewHeight := FHeight;
  FNewCorner := FCorner;
  FNewQuality := FQuality;
  FScaleX := 1.0;
  FScaleY := 1.0;
  Result := (ShowModal = mrOk);
  if Result then
  begin
    FWidth := FNewWidth;
    FHeight := FNewHeight;
    FCorner := FNewCorner;
    FQuality := FNewQuality;
  end;
end;

end.
