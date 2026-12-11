unit Editor_GridForm;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Buttons,
  ExtCtrls, MOcomponents;

type
  TGridForm = class(TForm)
    OkBtn: TBitBtn;
    CancelBtn: TBitBtn;
    ColorDialog1: TColorDialog;
    ColorValue: TShape;
    ColorLabel: TLabel;
    HSizeValue: TValueEdit;
    Label1: TLabel;
    VSizeValue: TValueEdit;
    Label2: TLabel;
    ExOrCheck: TCheckBox;
    Label3: TLabel;
    SnapCheck: TCheckBox;
    procedure ColorValueMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
  private
  public
  end;

var
  GridForm: TGridForm;
  grid_hsize: Integer = 1;
  grid_vsize: Integer = 1;
  grid_color: TColor = clGray;
  grid_exor: Boolean = False;
  grid_snap: Boolean = False;

function ShowGridForm: Boolean;

implementation

{$R *.lfm}

function ShowGridForm: Boolean;
begin
  if GridForm = nil then
    GridForm := TGridForm.Create(Application);
  GridForm.HSizeValue.Value := grid_hsize;
  GridForm.VSizeValue.Value := grid_vsize;
  GridForm.ColorValue.Brush.Color := grid_color;
  GridForm.ExOrCheck.Checked := grid_exor;
  GridForm.SnapCheck.Checked := grid_snap;
  Result := (GridForm.ShowModal = mrOk);
  if Result then
  begin
    grid_hsize := GridForm.HSizeValue.Value;
    grid_vsize := GridForm.VSizeValue.Value;
    grid_color := GridForm.ColorValue.Brush.Color;
    grid_exor := GridForm.ExOrCheck.Checked;
    grid_snap := GridForm.SnapCheck.Checked;
  end;
end;

procedure TGridForm.ColorValueMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  ColorDialog1.Color := ColorValue.Brush.Color;
  if ColorDialog1.Execute then
    ColorValue.Brush.Color := ColorDialog1.Color;
end;

end.
