unit Graphics_SimpleImage;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Controls, Graphics, ExtCtrls, ImgList;

type
  TSimpleImage = class(TShape)
  private
    FImageList: TImageList;
    FImageIndex: Integer;
    procedure SetImgIndex(val: Integer);
  public
    constructor Create(AOwner: TComponent); override;
    procedure Paint; override;
  published
    property ImageList: TImageList read FImageList write FImageList;
    property ImageIndex: Integer read FImageIndex write SetImgIndex;
  end;

procedure Register;

implementation

procedure Register;
begin
  RegisterComponents('YoYo', [TSimpleImage]);
end;

procedure TSimpleImage.SetImgIndex(val: Integer);
begin
  if FImageIndex <> val then
  begin
    FImageIndex := val;
    Repaint;
  end;
end;

procedure TSimpleImage.Paint;
begin
  inherited Paint;
  if (FImageList <> nil) and (FImageIndex >= 0) then
    FImageList.Draw(Canvas, 0, 0, FImageIndex);
end;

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

end.
