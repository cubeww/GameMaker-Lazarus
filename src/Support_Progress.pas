unit Support_Progress;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, ComCtrls;

type
  TProgressForm = class(TForm)
    Panel1: TPanel;
    ProgressBar: TProgressBar;
    procedure FormCloseQuery(Sender: TObject; var CanClose: boolean);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  ProgressForm: TProgressForm;

procedure Progress_Show(str: string);
procedure Progress_SetPercentage(val: Integer);
procedure Progress_Hide;

implementation

uses
  Maker_Form, Maker_Preferences;

{$R *.lfm}

procedure Progress_Show(str: string);
begin
  MainForm.Enabled := False;
  ProgressForm.Caption := str;
  ProgressForm.ProgressBar.Position := 0;
  if pref_showprogress and (not ProgressForm.Visible) then
    ProgressForm.Show;
  Application.ProcessMessages;
end;

procedure Progress_SetPercentage(val: Integer);
begin
  ProgressForm.ProgressBar.Position := val;
  Application.ProcessMessages;
end;

procedure Progress_Hide;
begin
  MainForm.Enabled := True;
  Application.ProcessMessages;
  ProgressForm.Close;
end;

procedure TProgressForm.FormCloseQuery(Sender: TObject; var CanClose: boolean);
begin
  ProgressForm.Show;
  CanClose := True;
end;

end.
