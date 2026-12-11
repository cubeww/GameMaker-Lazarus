unit Editor_TransparencyForm;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Buttons,
  ExtCtrls, MOcomponents, BM32_Color, BM32_Bitmap, BM32_Misc;

type
  TTranspForm = class(TForm)
    OkBtn: TBitBtn;
    CancelBtn: TBitBtn;
    BlockBtn: TRadioButton;
    ColorBtn: TRadioButton;
    BlockLabel: TLabel;
    ColorValue: TShape;
    ColorLabel: TLabel;
    BlockValue: TValueEdit;
    ColorDialog1: TColorDialog;
    Label1: TLabel;
    Label2: TLabel;
    BlockColourShape1: TShape;
    BlockColourShape2: TShape;
    procedure BlockBtnClick(Sender: TObject);
    procedure ColorBtnClick(Sender: TObject);
    procedure OkBtnClick(Sender: TObject);
    procedure CancelBtnClick(Sender: TObject);
    procedure ColorValueMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure BlockColourShape1MouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure BlockColourShape2MouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
  private
  public
  end;

var
  TranspForm: TTranspForm;
  transp_block: Boolean = True;
  transp_blocksize: Integer = 16;
  transp_color: TColor = clGray;
  transp_blockcolor1: TColor = clSilver;
  transp_blockcolor2: TColor = clWhite;

function ShowTranspForm: Boolean;
function CreateTransparencyBitmap32(w, h: Integer): TBitmap32;
function CreateTransparencyBitmap(w, h: Integer): TBitmap;

implementation

{$R *.lfm}

function ShowTranspForm: Boolean;
begin
  if TranspForm = nil then
    TranspForm := TTranspForm.Create(Application);
  TranspForm.BlockValue.Value := transp_blocksize;
  TranspForm.BlockBtn.Checked := transp_block;
  TranspForm.BlockColourShape1.Brush.Color := transp_blockcolor1;
  TranspForm.BlockColourShape2.Brush.Color := transp_blockcolor2;
  TranspForm.ColorBtn.Checked := not transp_block;
  transp_blocksize := TranspForm.BlockValue.Value;
  TranspForm.ColorValue.Brush.Color := transp_color;
  if transp_block then
    TranspForm.BlockBtnClick(nil)
  else
    TranspForm.ColorBtnClick(nil);
  Result := (TranspForm.ShowModal = mrOk);
end;

function CreateTransparencyBitmap32(w, h: Integer): TBitmap32;
begin
  if transp_block then
    Result := BM32_CreateCheckerboard(w, h, transp_blocksize,
      ColorToColor32(transp_blockcolor2, 255),
      ColorToColor32(transp_blockcolor1, 255))
  else
    Result := TBitmap32.Create(w, h, ColorToColor32(transp_color, 255));
end;

function CreateTransparencyBitmap(w, h: Integer): TBitmap;
var
  bm: TBitmap32;
begin
  bm := CreateTransparencyBitmap32(w, h);
  try
    Result := bm.CreateBitmap;
  finally
    bm.Free;
  end;
end;

{ TTranspForm }

procedure TTranspForm.BlockBtnClick(Sender: TObject);
begin
  ColorLabel.Enabled := False;
  ColorValue.Enabled := False;
  BlockLabel.Enabled := True;
  BlockValue.Enabled := True;
end;

procedure TTranspForm.ColorBtnClick(Sender: TObject);
begin
  ColorLabel.Enabled := True;
  ColorValue.Enabled := True;
  BlockLabel.Enabled := False;
  BlockValue.Enabled := False;
end;

procedure TTranspForm.BlockColourShape1MouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if BlockBtn.Checked then
  begin
    ColorDialog1.Color := BlockColourShape1.Brush.Color;
    if ColorDialog1.Execute then
    begin
      BlockColourShape1.Brush.Color := ColorDialog1.Color;
      transp_blockcolor1 := ColorDialog1.Color;
    end;
  end;
end;

procedure TTranspForm.BlockColourShape2MouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if BlockBtn.Checked then
  begin
    ColorDialog1.Color := BlockColourShape2.Brush.Color;
    if ColorDialog1.Execute then
    begin
      BlockColourShape2.Brush.Color := ColorDialog1.Color;
      transp_blockcolor2 := ColorDialog1.Color;
    end;
  end;
end;

procedure TTranspForm.ColorValueMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  if ColorBtn.Checked then
  begin
    ColorDialog1.Color := ColorValue.Brush.Color;
    if ColorDialog1.Execute then
      ColorValue.Brush.Color := ColorDialog1.Color;
  end;
end;

procedure TTranspForm.OkBtnClick(Sender: TObject);
begin
  transp_block := BlockBtn.Checked;
  transp_blocksize := BlockValue.Value;
  transp_color := ColorValue.Brush.Color;
end;

procedure TTranspForm.CancelBtnClick(Sender: TObject);
begin
end;

end.
