unit Support_ButtonDialog;

{$mode delphi}{$H+}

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

function ShowButtonDialog(capt, mess: string; numb: Integer;
  but1: string; but2: string = ''; but3: string = ''): Integer;

implementation

{$R *.lfm}

var
  res: Integer;

procedure TButtonDialogForm.But3Click(Sender: TObject);
begin
  res := TComponent(Sender).Tag;
  Close;
end;

function ShowButtonDialog(capt, mess: string; numb: Integer;
  but1: string; but2: string = ''; but3: string = ''): Integer;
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
        ButtonDialogForm.But1.Visible := False;
        ButtonDialogForm.But2.Visible := True;
        ButtonDialogForm.But3.Visible := False;
      end;
    2:
      begin
        ButtonDialogForm.But1.Tag := 1;
        ButtonDialogForm.But1.Caption := but1;
        ButtonDialogForm.But3.Tag := 2;
        ButtonDialogForm.But3.Caption := but2;
        ButtonDialogForm.But1.Visible := True;
        ButtonDialogForm.But2.Visible := False;
        ButtonDialogForm.But3.Visible := True;
      end;
    3:
      begin
        ButtonDialogForm.But1.Tag := 1;
        ButtonDialogForm.But1.Caption := but1;
        ButtonDialogForm.But2.Tag := 2;
        ButtonDialogForm.But2.Caption := but2;
        ButtonDialogForm.But3.Tag := 3;
        ButtonDialogForm.But3.Caption := but3;
        ButtonDialogForm.But1.Visible := True;
        ButtonDialogForm.But2.Visible := True;
        ButtonDialogForm.But3.Visible := True;
      end;
  else
    Exit;
  end;
  res := 0;
  ButtonDialogForm.ShowModal;
  Result := res;
end;

end.
