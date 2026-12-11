unit SpriteEditor_Placement;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,
  Buttons;

type
  TPlacementForm = class(TForm)
    Label1: TLabel;
    SizeGroup: TRadioGroup;
    PlacementGroup: TRadioGroup;
    OKBtn: TBitBtn;
    CancelBtn: TBitBtn;
    procedure FormCanResize(Sender: TObject; var NewWidth, NewHeight: Integer;
      var Resize: Boolean);
    procedure OKBtnClick(Sender: TObject);
    procedure CancelBtnClick(Sender: TObject);
  private
  public
  end;

var
  PlacementForm: TPlacementForm;

function GetPlacement: Integer;

implementation

{$R *.lfm}

var
  PlacementResult: Integer = 0;

function GetPlacement: Integer;
begin
  if PlacementForm = nil then
    PlacementForm := TPlacementForm.Create(Application);
  PlacementResult := -1;
  PlacementForm.ShowModal;
  Result := PlacementResult;
end;

procedure TPlacementForm.FormCanResize(Sender: TObject;
  var NewWidth, NewHeight: Integer; var Resize: Boolean);
begin
  Resize := False;
end;

procedure TPlacementForm.OKBtnClick(Sender: TObject);
begin
  PlacementResult := PlacementGroup.ItemIndex + 3 * SizeGroup.ItemIndex;
  Close;
end;

procedure TPlacementForm.CancelBtnClick(Sender: TObject);
begin
  PlacementResult := -1;
  Close;
end;

end.
