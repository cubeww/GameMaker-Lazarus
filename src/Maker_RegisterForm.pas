unit Maker_RegisterForm;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls;

type
  TRegisterForm = class(TForm)
    LicenseKeyLabel: TLabel;
    EmailLabel: TLabel;
    LicenseEdit: TEdit;
    EmailEdit: TEdit;
    OKButton: TButton;
    CancelButton: TButton;
    Label1: TLabel;
    procedure CancelButtonClick(Sender: TObject);
    procedure OKButtonClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  RegisterForm: TRegisterForm;

implementation

uses
  Maker_License;

{$R *.lfm}

procedure TRegisterForm.CancelButtonClick(Sender: TObject);
begin
  Close;
end;

procedure TRegisterForm.OKButtonClick(Sender: TObject);
var
  EmailStr, KeyStr: string;
begin
  if not License_Check then
  begin
    EmailStr := LowerCase(Trim(EmailEdit.Text));
    KeyStr := Trim(LicenseEdit.Text);
    if License_Activate(KeyStr, EmailStr) then
    begin
      ShowMessage('Licensed Successfully!');
      Close;
    end
    else
      ShowMessage('Unable to obtain a valid license, please check the License Key and Email Address and retry!');
  end;
end;

end.
