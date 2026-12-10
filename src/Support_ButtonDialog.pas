{$mode delphi}{$H+}

unit Support_ButtonDialog;

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls;

type
  TButtonDialogForm = class(TForm)
    But1: TButton;
    But2: TButton;
    But3: TButton;
    MessLabel: TLabel;
    procedure But3Click(Sender: TObject);
  private
  public
  end;

var
  ButtonDialogForm: TButtonDialogForm;

function ShowButtonDialog(capt, mess: string; numb: integer;
  but1: string; but2: string = ''; but3: string = ''): integer;

implementation

{$R *.lfm}

var
  res: integer;

procedure TButtonDialogForm.But3Click(Sender: TObject);
begin
  res := (Sender as TButton).Tag;
end;

function ShowButtonDialog(capt, mess: string; numb: integer;
  but1: string; but2: string = ''; but3: string = ''): integer;
begin
  Result := 0;
  if ButtonDialogForm = nil then
    ButtonDialogForm := TButtonDialogForm.Create(Application);

  ButtonDialogForm.Caption := capt;
  ButtonDialogForm.MessLabel.Caption := mess;
  case numb of
    1:
      begin
        ButtonDialogForm.But2.Tag := 1;
        ButtonDialogForm.But2.Caption := but1;
        ButtonDialogForm.But1.Visible := false;
        ButtonDialogForm.But2.Visible := true;
        ButtonDialogForm.But3.Visible := false;
      end;
    2:
      begin
        ButtonDialogForm.But1.Tag := 1;
        ButtonDialogForm.But1.Caption := but1;
        ButtonDialogForm.But3.Tag := 2;
        ButtonDialogForm.But3.Caption := but2;
        ButtonDialogForm.But1.Visible := true;
        ButtonDialogForm.But2.Visible := false;
        ButtonDialogForm.But3.Visible := true;
      end;
    3:
      begin
        ButtonDialogForm.But1.Tag := 1;
        ButtonDialogForm.But1.Caption := but1;
        ButtonDialogForm.But2.Tag := 2;
        ButtonDialogForm.But2.Caption := but2;
        ButtonDialogForm.But3.Tag := 3;
        ButtonDialogForm.But3.Caption := but3;
        ButtonDialogForm.But1.Visible := true;
        ButtonDialogForm.But2.Visible := true;
        ButtonDialogForm.But3.Visible := true;
      end;
  else
    Exit;
  end;
  res := 0;
  ButtonDialogForm.ShowModal;
  Result := res;
end;

end.
