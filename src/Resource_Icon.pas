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

procedure Resource_Icon_Init;
var
  i: Integer;
begin
  for i := Resource_Icons.Count - 1 downto 21 do
    Resource_Icons.Delete(i);
end;

function Resource_Icon_Add(bmp: TBitmap): Integer;
begin
  if bmp.Transparent then
    Result := Resource_Icons.AddMasked(bmp, bmp.TransparentColor)
  else
    Result := Resource_Icons.Add(bmp, nil);
  Resource_Icons.Masked := bmp.Transparent;
end;

procedure Resource_Icon_Replace(ind: Integer; bmp: TBitmap);
begin
  if not bmp.Transparent then
    Resource_Icons.Replace(ind, bmp, nil)
  else
    Resource_Icons.ReplaceMasked(ind, bmp, bmp.Canvas.Pixels[0, bmp.Height - 1]);
end;

procedure TResourceIconForm.FormCreate(Sender: TObject);
begin
  TheIcons.Assign(ImagesForm.ResourceImages);
  Resource_Icons := TheIcons;
end;

end.
