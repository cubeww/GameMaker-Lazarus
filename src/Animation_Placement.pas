unit Animation_Placement;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls;

type
  TPlacementForm = class(TForm)
    Label1: TLabel;
    SizeGroup: TRadioGroup;
    PlacementGroup: TRadioGroup;
    OKBtn: TButton;
    CancelBtn: TButton;
    procedure FormCanResize(Sender: TObject; var NewWidth, NewHeight: Integer;
      var Resize: Boolean);
    procedure OKBtnClick(Sender: TObject);
    procedure CancelBtnClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  PlacementForm: TPlacementForm;
  place: Integer;

function Animation_GetPlacement: Integer;

implementation

{$R *.lfm}

function Animation_GetPlacement: Integer;
begin
  place := 0;
  PlacementForm.ShowModal;
  Result := place;
end;

procedure TPlacementForm.FormCanResize(Sender: TObject; var NewWidth,
  NewHeight: Integer; var Resize: Boolean);
begin
  Resize := False;
end;

procedure TPlacementForm.OKBtnClick(Sender: TObject);
begin
  place := 3 * SizeGroup.ItemIndex + PlacementGroup.ItemIndex;
  Close;
end;

procedure TPlacementForm.CancelBtnClick(Sender: TObject);
begin
  place := -1;
  Close;
end;

end.
