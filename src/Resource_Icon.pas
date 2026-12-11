unit Resource_Icon;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs,
  Maker_Images;

type
  TResourceIconForm = class(TForm)
    TheIcons: TImageList;
    procedure FormCreate(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  ResourceIconForm: TResourceIconForm;
  Resource_Icons: TImageList;

procedure Resource_Icon_Init;
function Resource_Icon_Add(bmp: TBitmap): Integer;
procedure Resource_Icon_Replace(ind: Integer; bmp: TBitmap);

implementation

{$R *.lfm}

function PrepareMaskedBitmap(bmp: TBitmap; out maskColor: TColor): TBitmap;
begin
  maskColor := bmp.Canvas.Pixels[0, bmp.Height - 1];
  Result := TBitmap.Create;
  Result.PixelFormat := pf24bit;
  Result.Width := bmp.Width;
  Result.Height := bmp.Height;
  Result.Canvas.Brush.Color := maskColor;
  Result.Canvas.FillRect(Rect(0, 0, Result.Width, Result.Height));
  Result.Canvas.Draw(0, 0, bmp);
end;

procedure Resource_Icon_Init;
begin
  if (Resource_Icons <> nil) and (ImagesForm <> nil) then
    Resource_Icons.Assign(ImagesForm.ResourceImages);
end;

function Resource_Icon_Add(bmp: TBitmap): Integer;
var
  tmp: TBitmap;
  maskCol: TColor;
begin
  Result := -1;
  if (Resource_Icons = nil) or (bmp = nil) or (bmp.Width <= 0) or (bmp.Height <= 0) then
    Exit;
  tmp := PrepareMaskedBitmap(bmp, maskCol);
  try
    Result := Resource_Icons.AddMasked(tmp, maskCol);
  finally
    tmp.Free;
  end;
end;

procedure Resource_Icon_Replace(ind: Integer; bmp: TBitmap);
var
  tmp: TBitmap;
  maskCol: TColor;
begin
  if (Resource_Icons = nil) or (ind < 0) or (ind >= Resource_Icons.Count) then
    Exit;
  if (bmp = nil) or (bmp.Width <= 0) or (bmp.Height <= 0) then
    Exit;
  tmp := PrepareMaskedBitmap(bmp, maskCol);
  try
    Resource_Icons.ReplaceMasked(ind, tmp, maskCol);
  finally
    tmp.Free;
  end;
end;

procedure TResourceIconForm.FormCreate(Sender: TObject);
begin
  if ImagesForm <> nil then
    TheIcons.Assign(ImagesForm.ResourceImages);
  Resource_Icons := TheIcons;
end;

end.
