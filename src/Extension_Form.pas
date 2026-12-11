unit Extension_Form;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,
  Buttons;

type
  TExtensionForm = class(TForm)
    UpdateTimer: TTimer;
    Label10: TLabel;
    Label11: TLabel;
    ExtUsedList: TListBox;
    ExtRemoveBtn: TBitBtn;
    ExtAvailableList: TListBox;
    GroupBox1: TGroupBox;
    DescriptionLabel: TLabel;
    Label1: TLabel;
    AuthorLabel: TLabel;
    DateLabel: TLabel;
    Label3: TLabel;
    LicenseLabel: TLabel;
    Label5: TLabel;
    Label2: TLabel;
    VersionLabel: TLabel;
    Label6: TLabel;
    ExtAddBtn: TBitBtn;
    InstallBtn: TBitBtn;
    HelpBtn: TBitBtn;
    OKBtn: TBitBtn;
    procedure ExtAddBtnClick(Sender: TObject);
    procedure ExtRemoveBtnClick(Sender: TObject);
    procedure ExtUsedListClick(Sender: TObject);
    procedure ExtAvailableListClick(Sender: TObject);
    procedure HelpBtnClick(Sender: TObject);
    procedure UpdateTimerTimer(Sender: TObject);
    procedure InstallBtnClick(Sender: TObject);
  private
    current: string;
    procedure FillInInformation;
  end;

var
  ExtensionForm: TExtensionForm;

procedure Extension_ShowForm;

implementation

{$R *.lfm}

uses
  Extension_Main, Extension_Install, Support_File,
  Library_Main, Object_Main, TimeLine_Main;

procedure FillLists;
var
  i: Integer;
begin
  ExtensionForm.ExtUsedList.Items.Clear;
  ExtensionForm.ExtAvailableList.Items.Clear;
  for i := 0 to Extension_Number - 1 do
  begin
    if Extension_Used(i) and (not Extension_Hidden(i)) then
      ExtensionForm.ExtUsedList.Items.Add(Extension_Name(i))
    else if not Extension_Hidden(i) then
      ExtensionForm.ExtAvailableList.Items.Add(Extension_Name(i));
  end;
end;

procedure ReadLists;
var
  i: Integer;
begin
  for i := 0 to Extension_Number - 1 do
    Extension_Delete(i);
  for i := 0 to ExtensionForm.ExtUsedList.Items.Count - 1 do
    Extension_Add(Extension_Find(ExtensionForm.ExtUsedList.Items[i]));
end;

procedure Extension_ShowForm;
begin
  FillLists;
  ExtensionForm.ShowModal;
  ReadLists;
  Library_Init_Extension;
  Object_Adapt_Action_Panel;
  TimeLine_Adapt_Action_Panel;
end;

procedure TExtensionForm.ExtAddBtnClick(Sender: TObject);
begin
  if ExtAvailableList.ItemIndex < 0 then Exit;
  ExtUsedList.Items.Add(ExtAvailableList.Items[ExtAvailableList.ItemIndex]);
  ExtAvailableList.Items.Delete(ExtAvailableList.ItemIndex);
  ReadLists;
  extension_changed := True;
end;

procedure TExtensionForm.ExtRemoveBtnClick(Sender: TObject);
begin
  if ExtUsedList.ItemIndex < 0 then Exit;
  ExtAvailableList.Items.Add(ExtUsedList.Items[ExtUsedList.ItemIndex]);
  ExtUsedList.Items.Delete(ExtUsedList.ItemIndex);
  ReadLists;
  extension_changed := True;
end;

procedure TExtensionForm.FillInInformation;
var
  ind: Integer;
begin
  ind := Extension_Find(current);
  if ind < 0 then
  begin
    DescriptionLabel.Caption := '';
    AuthorLabel.Caption := '';
    VersionLabel.Caption := '';
    DateLabel.Caption := '';
    LicenseLabel.Caption := '';
  end
  else
  begin
    DescriptionLabel.Caption := Extension_Description(ind);
    AuthorLabel.Caption := Extension_Author(ind);
    VersionLabel.Caption := Extension_Version(ind);
    DateLabel.Caption := Extension_Date(ind);
    LicenseLabel.Caption := Extension_License(ind);
  end;
end;

procedure TExtensionForm.ExtUsedListClick(Sender: TObject);
begin
  ExtAvailableList.ItemIndex := -1;
end;

procedure TExtensionForm.ExtAvailableListClick(Sender: TObject);
begin
  ExtUsedList.ItemIndex := -1;
end;

procedure TExtensionForm.HelpBtnClick(Sender: TObject);
var
  ind: Integer;
  fn: string;
begin
  ind := Extension_Find(current);
  if not Extension_Exists(ind) then Exit;
  fn := Extension_Path(ind) + Extension_HelpFile(ind);
  if not FileExists(fn) then
    fn := ExtractFilePath(Application.ExeName) + 'extensions' + DirectorySeparator + Extension_HelpFile(ind);
  if (not FileExists(fn)) and (Extension_Directory <> '') then
    fn := IncludeTrailingPathDelimiter(Extension_Directory) + Extension_HelpFile(ind);
  if FileExists(fn) then
    File_ShellOpen(fn, '', '');
end;

procedure TExtensionForm.UpdateTimerTimer(Sender: TObject);
var
  nm: string;
  ind: Integer;
begin
  if ExtUsedList.ItemIndex >= 0 then
    nm := ExtUsedList.Items[ExtUsedList.ItemIndex]
  else if ExtAvailableList.ItemIndex >= 0 then
    nm := ExtAvailableList.Items[ExtAvailableList.ItemIndex]
  else
    nm := '';
  if nm <> current then
  begin
    current := nm;
    FillInInformation;
  end;
  ExtAddBtn.Visible := ExtAvailableList.ItemIndex >= 0;
  ExtRemoveBtn.Visible := ExtUsedList.ItemIndex >= 0;
  ind := Extension_Find(current);
  HelpBtn.Enabled := (ind >= 0) and (Extension_HelpFile(ind) <> '');
end;

procedure TExtensionForm.InstallBtnClick(Sender: TObject);
begin
  ReadLists;
  ShowExtInstallForm;
  FillLists;
end;

end.
