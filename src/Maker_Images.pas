unit Maker_Images;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls;

type
  TImagesForm = class(TForm)
    EventImages: TImageList;
    ToolbarImages: TImageList;
    ResourceImages: TImageList;
    RegOnlyImg: TImage;
    procedure FormCreate(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  ImagesForm: TImagesForm;

implementation

{$R *.lfm}

procedure TImagesForm.FormCreate(Sender: TObject);
begin
end;

end.
