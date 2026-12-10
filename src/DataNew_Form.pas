unit DataNew_Form;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls,
  DataNew_Class;

type
  TDataFileForm = class(TForm)
    OKBtn: TButton;
    RemoveEndCheck: TCheckBox;
    FileNameEdit: TEdit;
    Label1: TLabel;
    OverWriteCheck: TCheckBox;
    FreeMemoryCheck: TCheckBox;
    LoadFileBtn: TButton;
    OpenDialog1: TOpenDialog;
    SizeLabel: TLabel;
    OrigNameLabel: TLabel;
    StoreCheck: TCheckBox;
    GroupBox1: TGroupBox;
    ExpBut0: TRadioButton;
    ExpBut1: TRadioButton;
    ExpBut2: TRadioButton;
    ExpBut3: TRadioButton;
    ExportFolderEdit: TEdit;
    CancelBtn: TButton;
    procedure RemoveEndCheckClick(Sender: TObject);
    procedure FreeMemoryCheckClick(Sender: TObject);
    procedure OverWriteCheckClick(Sender: TObject);
    procedure FileNameEditChange(Sender: TObject);
    procedure LoadFileBtnClick(Sender: TObject);
    procedure ExpBut3Click(Sender: TObject);
    procedure StoreCheckClick(Sender: TObject);
    procedure ExportFolderEditChange(Sender: TObject);
  public
    thefile: CDataFile;
  end;

var
  DataFileForm: TDataFileForm;

function DataNew_ShowForm(var df: CDataFile): Boolean;

implementation

{$R *.lfm}

function DataNew_ShowForm(var df: CDataFile): Boolean;
var
  backup: CDataFile;
begin
  backup := CDataFile.Create;
  backup.Assign(df);
  DataFileForm.thefile := df;
  DataFileForm.SizeLabel.Caption := 'Size: ' + IntToStr(df.size);
  DataFileForm.FileNameEdit.Text := df.fname;
  DataFileForm.OrigNameLabel.Caption := 'Original File: ' + df.origname;
  DataFileForm.StoreCheck.Checked := df.store;
  DataFileForm.ExpBut0.Checked := df.export_kind = 0;
  DataFileForm.ExpBut1.Checked := df.export_kind = 1;
  DataFileForm.ExpBut2.Checked := df.export_kind = 2;
  DataFileForm.ExpBut3.Checked := df.export_kind = 3;
  DataFileForm.ExportFolderEdit.Text := df.export_folder;
  DataFileForm.ExportFolderEdit.Enabled := df.export_kind = 3;
  DataFileForm.RemoveEndCheck.Checked := df.remove_end;
  DataFileForm.FreeMemoryCheck.Checked := df.free_memory;
  DataFileForm.OverWriteCheck.Checked := df.overwrite;
  if DataFileForm.ShowModal = mrOK then
  begin
    Result := True;
  end
  else
  begin
    df.Assign(backup);
    Result := False;
  end;
  backup.Free;
end;

procedure TDataFileForm.LoadFileBtnClick(Sender: TObject);
begin
  if thefile = nil then
    Exit;
  if OpenDialog1.Execute then
  begin
    if thefile.ChangeFile(OpenDialog1.FileName, thefile.store) then
    begin
      thefile.fname := ExtractFileName(thefile.origname);
      SizeLabel.Caption := 'Size: ' + IntToStr(thefile.size);
      FileNameEdit.Text := thefile.fname;
      OrigNameLabel.Caption := 'Original File: ' + thefile.origname;
    end
    else
    begin
      ShowMessage('File ' + OpenDialog1.FileName + ' does not exist.');
    end;
  end;
end;

procedure TDataFileForm.FileNameEditChange(Sender: TObject);
begin
  if thefile = nil then
    Exit;
  if thefile.fname <> FileNameEdit.Text then
    thefile.fname := FileNameEdit.Text;
end;

procedure TDataFileForm.StoreCheckClick(Sender: TObject);
begin
  if thefile = nil then
    Exit;
  if StoreCheck.Checked <> thefile.store then
  begin
    if not thefile.ChangeFile(thefile.origname, StoreCheck.Checked) then
      ShowMessage('Cannot change setting because original file could not be found.');
    StoreCheck.Checked := thefile.store;
  end;
end;

procedure TDataFileForm.FreeMemoryCheckClick(Sender: TObject);
begin
  if thefile = nil then
    Exit;
  if FreeMemoryCheck.Checked <> thefile.free_memory then
    thefile.free_memory := FreeMemoryCheck.Checked;
end;

procedure TDataFileForm.OverWriteCheckClick(Sender: TObject);
begin
  if thefile = nil then
    Exit;
  if OverWriteCheck.Checked <> thefile.overwrite then
    thefile.overwrite := OverWriteCheck.Checked;
end;

procedure TDataFileForm.RemoveEndCheckClick(Sender: TObject);
begin
  if thefile = nil then
    Exit;
  if RemoveEndCheck.Checked <> thefile.remove_end then
    thefile.remove_end := RemoveEndCheck.Checked;
end;

procedure TDataFileForm.ExpBut3Click(Sender: TObject);
begin
  if thefile = nil then
    Exit;
  if thefile.export_kind <> TComponent(Sender).Tag then
  begin
    thefile.export_kind := TComponent(Sender).Tag;
    ExportFolderEdit.Enabled := thefile.export_kind = 3;
  end;
end;

procedure TDataFileForm.ExportFolderEditChange(Sender: TObject);
begin
  if thefile = nil then
    Exit;
  if thefile.export_folder <> ExportFolderEdit.Text then
    thefile.export_folder := ExportFolderEdit.Text;
end;

end.
