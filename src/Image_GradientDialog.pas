unit Image_GradientDialog;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,
  Buttons;

type
  TGradientDialog = class(TForm)
    OKBtn: TButton;
    CancelBtn: TButton;
    TwoColorPanel: TPanel;
    ColorDialog1: TColorDialog;
    Kind0Btn: TSpeedButton;
    Kind1Btn: TSpeedButton;
    Kind2Btn: TSpeedButton;
    Kind3Btn: TSpeedButton;
    Kind4Btn: TSpeedButton;
    Kind5Btn: TSpeedButton;
    Label1: TLabel;
    Label2: TLabel;
    Color1Shape: TShape;
    Color2Shape: TShape;
    procedure FormCreate(Sender: TObject);
    procedure Kind0BtnClick(Sender: TObject);
    procedure Color1ShapeMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure Color2ShapeMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
  private
    { Private declarations }
  public
    { Public declarations }
    Color1: TColor;
    Color2: TColor;
    Kind: Integer;
    function Execute: Boolean;
  end;

var
  GradientDialog: TGradientDialog;

implementation

{$R *.lfm}

procedure TGradientDialog.FormCreate(Sender: TObject);
begin
  Color1 := clWhite;
  Color2 := clBlack;
  Kind := 0;
end;

procedure TGradientDialog.Color1ShapeMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  ColorDialog1.Color := Color1;
  if ColorDialog1.Execute then
  begin
    Color1 := ColorDialog1.Color;
    Color1Shape.Brush.Color := Color1;
    Color1Shape.Repaint;
  end;
end;

procedure TGradientDialog.Color2ShapeMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  ColorDialog1.Color := Color2;
  if ColorDialog1.Execute then
  begin
    Color2 := ColorDialog1.Color;
    Color2Shape.Brush.Color := Color2;
    Color2Shape.Repaint;
  end;
end;

procedure TGradientDialog.Kind0BtnClick(Sender: TObject);
begin
  Kind := TComponent(Sender).Tag;
end;

function TGradientDialog.Execute: Boolean;
var
  c1, c2: TColor;
  k: Integer;
begin
  c1 := Color1;
  c2 := Color2;
  k := Kind;
  Color1Shape.Brush.Color := Color1;
  Color2Shape.Brush.Color := Color2;
  Kind0Btn.Down := (Kind = 0);
  Kind1Btn.Down := (Kind = 1);
  Kind2Btn.Down := (Kind = 2);
  Kind3Btn.Down := (Kind = 3);
  Kind4Btn.Down := (Kind = 4);
  Kind5Btn.Down := (Kind = 5);
  Result := (ShowModal = mrOk);
  if not Result then
  begin
    Color1 := c1;
    Color2 := c2;
    Kind := k;
  end;
end;

end.
