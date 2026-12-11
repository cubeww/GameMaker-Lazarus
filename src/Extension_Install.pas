unit Extension_Install;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,
  Buttons;

type
  TExtInstallForm = class(TForm)
    ExtList: TListBox;
    Label11: TLabel;
    OKBtn: TBitBtn;
    FindMoreBtn: TBitBtn;
    HelpBtn: TBitBtn;
    InstallBtn: TBitBtn;
    UninstallBtn: TBitBtn;
    OpenPackageDialog: TOpenDialog;
    Timer1: TTimer;
    procedure FindMoreBtnClick(Sender: TObject);
    procedure HelpBtnClick(Sender: TObject);
    procedure UninstallBtnClick(Sender: TObject);
    procedure InstallBtnClick(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);
  public
    changed: Boolean;
  end;

var
  ExtInstallForm: TExtInstallForm;

function ShowExtInstallForm: Boolean;

implementation

{$R *.lfm}

uses
  Extension_Main, Support_File, Maker_Form;

function ShowExtInstallForm: Boolean;
var
  i: Integer;
begin
  ExtInstallForm.ExtList.Items.Clear;
  for i := 0 to Extension_Number - 1 do
    ExtInstallForm.ExtList.Items.Add(Extension_Name(i));
  ExtInstallForm.changed := False;
  ExtInstallForm.ShowModal;
  Result := ExtInstallForm.changed;
  if MainForm <> nil then
    MainForm.CreateExtensionMenuItems;
end;

procedure TExtInstallForm.Timer1Timer(Sender: TObject);
var
  ind: Integer;
begin
  ind := ExtList.ItemIndex;
  UninstallBtn.Enabled := ind >= 0;
  HelpBtn.Enabled := (ind >= 0) and (Extension_HelpFile(Extension_Find(ExtList.Items[ind])) <> '');
end;

procedure TExtInstallForm.InstallBtnClick(Sender: TObject);
var
  i: Integer;
begin
  if OpenPackageDialog.Execute then
  begin
    Extension_Install_Package(OpenPackageDialog.FileName);
    changed := True;
    ExtList.Items.Clear;
    for i := 0 to Extension_Number - 1 do
      ExtList.Items.Add(Extension_Name(i));
  end;
end;

procedure TExtInstallForm.UninstallBtnClick(Sender: TObject);
var
  i, ind: Integer;
begin
  if ExtList.ItemIndex < 0 then Exit;
  ind := Extension_Find(ExtList.Items[ExtList.ItemIndex]);
  if Extension_Used(ind) then
    ShowMessage('Cannot uninstall a package that is used by the current game.')
  else
  begin
    if MessageDlg('Uninstalling extension package ' + ExtList.Items[ExtList.ItemIndex] +
      '. This cannot be undone. Do you want to continue?',
      mtConfirmation, [mbYes, mbNo], 0) = mrNo then Exit;
    Extension_Uninstall_Package(ind);
    changed := True;
    ExtList.Items.Clear;
    for i := 0 to Extension_Number - 1 do
      ExtList.Items.Add(Extension_Name(i));
  end;
end;

procedure TExtInstallForm.FindMoreBtnClick(Sender: TObject);
begin
  File_ShellOpen('http://gm.yoyogames.com/extensions.php', '', '');
end;

procedure TExtInstallForm.HelpBtnClick(Sender: TObject);
var
  ind: Integer;
  fn: string;
begin
  if ExtList.ItemIndex < 0 then Exit;
  ind := Extension_Find(ExtList.Items[ExtList.ItemIndex]);
  if not Extension_Exists(ind) then Exit;
  fn := Extension_Path(ind) + Extension_HelpFile(ind);
  if not FileExists(fn) then
    fn := ExtractFilePath(Application.ExeName) + 'extensions' + DirectorySeparator + Extension_HelpFile(ind);
  if (not FileExists(fn)) and (Extension_Directory <> '') then
    fn := IncludeTrailingPathDelimiter(Extension_Directory) + Extension_HelpFile(ind);
  if FileExists(fn) then
    File_ShellOpen(fn, '', '');
end;

end.
