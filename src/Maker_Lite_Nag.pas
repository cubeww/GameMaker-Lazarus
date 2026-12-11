unit Maker_Lite_Nag;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls;

type
  TMakerLiteNag = class(TForm)
    LicenseEdit: TEdit;
    Button1: TButton;
    Button2: TButton;
    Image1: TImage;
    procedure FormCreate(Sender: TObject);
    procedure Button1Click(Sender: TObject);
    procedure Button2Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  MakerLiteNag: TMakerLiteNag;

implementation

uses
  {$IFDEF WINDOWS}
  Windows,
  {$ENDIF}
  Support_File, Maker_License, Maker_Registration;

{$R *.lfm}

const
  GM81_PURCHASE_URL = 'http://www.yoyogames.com/game_showcases/273/purchase/express';

procedure TMakerLiteNag.FormCreate(Sender: TObject);
begin
  if not Pro_Check then
  begin
    Visible := True;
    {$IFDEF WINDOWS}
    SetWindowPos(Handle, HWND_TOPMOST, Left, Top, Width, Height,
      SWP_NOSIZE or SWP_NOMOVE or SWP_NOACTIVATE);
    {$ENDIF}
  end;
end;

procedure TMakerLiteNag.Button1Click(Sender: TObject);
begin
  if not Pro_Check then
    File_ShellExecute('open', GM81_PURCHASE_URL, '', False);
end;

procedure TMakerLiteNag.Button2Click(Sender: TObject);
var
  KeyStr: string;
begin
  KeyStr := Trim(LicenseEdit.Text);
  if Length(KeyStr) <> 36 then
  begin
    if (Length(KeyStr) > 2) and (KeyStr[2] = '-') then
      ShowMessage('This License Key looks like a Softwrap code, please upgrade to GameMaker 8.1')
    else
      ShowMessage('License Key does not have enough digits, please check and try again');
    Exit;
  end;

  if not License_Check then
  begin
    if License_Activate(KeyStr, '') then
    begin
      ShowMessage('Licensed Successfully!');
      Close;
    end
    else
      ShowMessage('Unable to obtain a valid license, please check the License Key and retry!');
  end;
end;

end.
