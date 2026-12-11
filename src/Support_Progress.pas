unit Support_Progress;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, ComCtrls;

type
  TProgressForm = class(TForm)
    Panel1: TPanel;
    ProgressBar: TProgressBar;
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
  private
  public
  end;

var
  ProgressForm: TProgressForm;

procedure Progress_Show(str: string);
procedure Progress_SetPercentage(val: Integer);
procedure Progress_Hide;

implementation

uses
  Maker_Preferences;

{$R *.lfm}

procedure Progress_Show(str: string);
begin
  if ProgressForm = nil then
    ProgressForm := TProgressForm.Create(Application);
  if Application.MainForm <> nil then
    Application.MainForm.Enabled := False;
  ProgressForm.Caption := str;
  ProgressForm.ProgressBar.Position := 0;
  if pref_showprogress and (not ProgressForm.Visible) then
    ProgressForm.Show;
  Application.ProcessMessages;
end;

procedure Progress_SetPercentage(val: Integer);
begin
  if ProgressForm <> nil then
    ProgressForm.ProgressBar.Position := val;
  Application.ProcessMessages;
end;

procedure Progress_Hide;
begin
  if Application.MainForm <> nil then
    Application.MainForm.Enabled := True;
  Application.ProcessMessages;
  if ProgressForm <> nil then
    ProgressForm.Close;
end;

procedure TProgressForm.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
  if ProgressForm <> nil then
    ProgressForm.Show;
  CanClose := True;
end;

end.
