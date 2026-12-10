unit Maker_About;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls;

type
  TAboutDialog = class(TForm)
    Comments: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Label5: TLabel;
    Label6: TLabel;
    EditionLabel: TLabel;
    VersionLabel: TLabel;
    Label8: TLabel;
    UrlLabel: TLabel;
    Label1: TLabel;
    Back_Image: TImage;
    Label4: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure UrlLabelClick(Sender: TObject);
    procedure Panel1Click(Sender: TObject);
    procedure FormKeyPress(Sender: TObject; var Key: Char);
    procedure FormShow(Sender: TObject);
    procedure FormCanResize(Sender: TObject; var NewWidth, NewHeight: Integer;
      var Resize: Boolean);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  AboutDialog: TAboutDialog;

implementation

{$R *.lfm}

uses
  Support_File, Support_CmdLineCheck, Maker_Pro;

procedure TAboutDialog.FormCreate(Sender: TObject);
begin
end;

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
    EditionLabel.Caption := 'Game Maker Pro '
  else
    EditionLabel.Caption := 'Game Maker Lite ';
  VersionLabel.Caption := 'v' + g_VersionNumber;
end;

procedure TAboutDialog.FormCanResize(Sender: TObject; var NewWidth,
  NewHeight: Integer; var Resize: Boolean);
begin
  Resize := False;
end;

end.
