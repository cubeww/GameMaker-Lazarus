unit MOcomponents;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Controls, StdCtrls, ExtCtrls, Graphics, ImgList;

type
  TValueEdit = class(TEdit)
  private
    FValue: Integer;
    FMinValue: Integer;
    FMaxValue: Integer;
    FError: Boolean;
    FNormalColor: TColor;
    FErrorColor: TColor;
    procedure CheckText;
    procedure SetValue(AValue: Integer);
    procedure SetMinValue(AValue: Integer);
    procedure SetMaxValue(AValue: Integer);
    procedure SetNormalColor(AValue: TColor);
    procedure SetErrorColor(AValue: TColor);
  protected
    procedure Change; override;
  public
    constructor Create(AOwner: TComponent); override;
    property IsError: Boolean read FError;
  published
    property Value: Integer read FValue write SetValue default 0;
    property MinValue: Integer read FMinValue write SetMinValue default 0;
    property MaxValue: Integer read FMaxValue write SetMaxValue default 0;
    property NormalColor: TColor read FNormalColor write SetNormalColor default clWhite;
    property ErrorColor: TColor read FErrorColor write SetErrorColor default clRed;
  end;

  TSimpleImage = class(TShape)
  private
    FImageList: TImageList;
    FImageIndex: Integer;
    procedure SetImageIndex(AValue: Integer);
  public
    constructor Create(AOwner: TComponent); override;
    procedure Paint; override;
  published
    property ImageList: TImageList read FImageList write FImageList;
    property ImageIndex: Integer read FImageIndex write SetImageIndex default -1;
  end;

procedure Register;

implementation

{ TValueEdit }

constructor TValueEdit.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Text := '0';
  FValue := 0;
  FMinValue := 0;
  FMaxValue := 0;
  FError := False;
  FNormalColor := clWhite;
  FErrorColor := clRed;
  CheckText;
end;

procedure TValueEdit.CheckText;
var
  S: string;
  I, Val, Sign: Integer;
begin
  FError := False;
  Val := 0;
  Sign := 1;
  S := Text;
  if S = '' then
    FError := True
  else
  begin
    for I := 1 to Length(S) do
    begin
      if (I = 1) and (S[I] = '-') then
        Sign := -1
      else if (S[I] >= '0') and (S[I] <= '9') then
        Val := Val * 10 + (Ord(S[I]) - Ord('0'))
      else
        FError := True;
    end;
  end;
  FValue := Val * Sign;
  if FMinValue < FMaxValue then
  begin
    if FValue < FMinValue then
    begin
      FValue := FMinValue;
      FError := True;
    end;
    if FValue > FMaxValue then
    begin
      FValue := FMaxValue;
      FError := True;
    end;
  end;
  if FError then
    Color := FErrorColor
  else
    Color := FNormalColor;
end;

procedure TValueEdit.SetValue(AValue: Integer);
begin
  FValue := AValue;
  Text := IntToStr(AValue);
  CheckText;
end;

procedure TValueEdit.SetMinValue(AValue: Integer);
begin
  FMinValue := AValue;
  CheckText;
end;

procedure TValueEdit.SetMaxValue(AValue: Integer);
begin
  FMaxValue := AValue;
  CheckText;
end;

procedure TValueEdit.SetNormalColor(AValue: TColor);
begin
  FNormalColor := AValue;
  CheckText;
end;

procedure TValueEdit.SetErrorColor(AValue: TColor);
begin
  FErrorColor := AValue;
  CheckText;
end;

procedure TValueEdit.Change;
begin
  CheckText;
  inherited Change;
end;

{ TSimpleImage }

constructor TSimpleImage.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FImageList := nil;
  FImageIndex := -1;
  Width := 32;
  Height := 32;
  Pen.Style := psClear;
  Brush.Style := bsClear;
end;

procedure TSimpleImage.SetImageIndex(AValue: Integer);
begin
  if FImageIndex <> AValue then
  begin
    FImageIndex := AValue;
    Repaint;
  end;
end;

procedure TSimpleImage.Paint;
begin
  inherited Paint;
  if (FImageList <> nil) and (FImageIndex >= 0) and (FImageIndex < FImageList.Count) then
    FImageList.Draw(Canvas, 0, 0, FImageIndex);
end;

procedure Register;
begin
  RegisterComponents('MO', [TValueEdit, TSimpleImage]);
end;

end.
