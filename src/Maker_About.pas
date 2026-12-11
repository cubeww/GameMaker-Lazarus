unit Maker_About;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls;

const
  GM81_BUILD_NUMBER = 141;
  GM81_REVISION = '11549';

type
  TAboutDialog = class(TForm)
    UrlLabel: TLabel;
    VersionLabel: TLabel;
    CopyrightLabel: TLabel;
    EditionLabel: TLabel;
    Image1: TImage;
    CopyrightLabel_white: TLabel;
    Label5: TLabel;
    VersionLabel_white: TLabel;
    EditionLabel_white: TLabel;
    RegisteredTo_White: TLabel;
    RegisteredTo_Black: TLabel;
    Key_Black: TLabel;
    Key_White: TLabel;
    BuyButton: TButton;
    procedure UrlLabelClick(Sender: TObject);
    procedure Panel1Click(Sender: TObject);
    procedure FormKeyPress(Sender: TObject; var Key: Char);
    procedure FormShow(Sender: TObject);
    procedure FormCanResize(Sender: TObject; var NewWidth, NewHeight: Integer;
      var Resize: Boolean);
    procedure BuyButtonClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  AboutDialog: TAboutDialog;

implementation

uses
  Support_File, Maker_License, Maker_Registration;

{$R *.lfm}

const
  GM81_WEBSITE_URL = 'http://www.yoyogames.com';
  GM81_PURCHASE_URL = 'http://www.yoyogames.com/game_showcases/273/purchase/express';

procedure TAboutDialog.UrlLabelClick(Sender: TObject);
begin
  File_ShellExecute('open', TLabel(Sender).Caption, '', False);
end;

procedure TAboutDialog.Panel1Click(Sender: TObject);
begin
  Close;
end;

procedure TAboutDialog.FormKeyPress(Sender: TObject; var Key: Char);
begin
  Close;
end;

procedure TAboutDialog.FormShow(Sender: TObject);
begin
  if Pro_Check then
  begin
    EditionLabel.Caption := 'Standard';
    EditionLabel_white.Caption := EditionLabel.Caption;
    RegisteredTo_Black.Caption := 'Registered To : ' + License_GetValue('Name');
    RegisteredTo_White.Caption := RegisteredTo_Black.Caption;
    Key_Black.Caption := 'Key : ' + License_GetValue('Pass Phrase');
    Key_White.Caption := Key_Black.Caption;
    BuyButton.Visible := False;
  end
  else
  begin
    EditionLabel.Caption := 'Lite';
    EditionLabel_white.Caption := EditionLabel.Caption;
    BuyButton.Visible := True;
  end;
  VersionLabel.Caption := 'Version 8.1.' + IntToStr(GM81_BUILD_NUMBER) + '   (r' + GM81_REVISION + ')';
  VersionLabel_white.Caption := VersionLabel.Caption;
  UrlLabel.Caption := GM81_WEBSITE_URL;
end;

procedure TAboutDialog.BuyButtonClick(Sender: TObject);
begin
  if not Pro_Check then
  begin
    File_ShellExecute('open', GM81_PURCHASE_URL, '', False);
    Close;
  end;
end;

procedure TAboutDialog.FormCanResize(Sender: TObject; var NewWidth,
  NewHeight: Integer; var Resize: Boolean);
begin
  Resize := False;
end;

end.
