unit Image_NewDialog;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Spin,
  Buttons;

type
  TNewDialog = class(TForm)
    GroupBox1: TGroupBox;
    Label1: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    Label6: TLabel;
    AspectCheck: TCheckBox;
    WidthPixEdit: TSpinEdit;
    HeightPixEdit: TSpinEdit;
    CancelBtn: TBitBtn;
    OKBtn: TBitBtn;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure AspectCheckClick(Sender: TObject);
    procedure WidthPixEditChange(Sender: TObject);
    procedure HeightPixEditChange(Sender: TObject);
  private
    FImageWidth: Integer;
    FImageHeight: Integer;
    FNewWidth: Integer;
    FNewHeight: Integer;
    FWidthScale: Double;
    FHeightScale: Double;
    FUpdating: Boolean;
    procedure FillInData;
  public
    procedure SetImageWidth(w: Integer);
    function GetImageWidth: Integer;
    procedure SetImageHeight(h: Integer);
    function GetImageHeight: Integer;
    function Execute: Boolean;
  end;

var
  NewDialog: TNewDialog;

implementation

{$R *.lfm}

procedure TNewDialog.FormCreate(Sender: TObject);
begin
  FImageWidth := 32;
  FImageHeight := 32;
  FWidthScale := 1.0;
  FHeightScale := 1.0;
  FUpdating := False;
end;

procedure TNewDialog.FormShow(Sender: TObject);
begin
  FillInData;
  WidthPixEdit.SetFocus;
end;

procedure TNewDialog.AspectCheckClick(Sender: TObject);
begin
  if AspectCheck.Checked then
    FHeightScale := FWidthScale;
  FillInData;
end;

procedure TNewDialog.WidthPixEditChange(Sender: TObject);
begin
  if not FUpdating then
  begin
    if FImageWidth > 0 then
      FWidthScale := WidthPixEdit.Value / FImageWidth
    else
      FWidthScale := 1.0;
    if AspectCheck.Checked then
      FHeightScale := FWidthScale;
    FillInData;
  end;
end;

procedure TNewDialog.HeightPixEditChange(Sender: TObject);
begin
  if not FUpdating then
  begin
    if FImageHeight > 0 then
      FHeightScale := HeightPixEdit.Value / FImageHeight
    else
      FHeightScale := 1.0;
    if AspectCheck.Checked then
      FWidthScale := FHeightScale;
    FillInData;
  end;
end;

procedure TNewDialog.FillInData;
begin
  FUpdating := True;
  FNewWidth := Trunc(FImageWidth * FWidthScale);
  FNewHeight := Trunc(FImageHeight * FHeightScale);
  WidthPixEdit.Value := FNewWidth;
  HeightPixEdit.Value := FNewHeight;
  FUpdating := False;
end;

procedure TNewDialog.SetImageWidth(w: Integer);
begin
  FImageWidth := w;
  if FImageWidth <= 0 then
    FImageWidth := 1;
end;

function TNewDialog.GetImageWidth: Integer;
begin
  Result := FImageWidth;
end;

procedure TNewDialog.SetImageHeight(h: Integer);
begin
  FImageHeight := h;
  if FImageHeight <= 0 then
    FImageHeight := 1;
end;

function TNewDialog.GetImageHeight: Integer;
begin
  Result := FImageHeight;
end;

function TNewDialog.Execute: Boolean;
begin
  FNewWidth := FImageWidth;
  FNewHeight := FImageHeight;
  FWidthScale := 1.0;
  FHeightScale := 1.0;
  Result := (ShowModal = mrOk);
  if Result then
  begin
    FImageWidth := FNewWidth;
    FImageHeight := FNewHeight;
  end;
end;

end.
