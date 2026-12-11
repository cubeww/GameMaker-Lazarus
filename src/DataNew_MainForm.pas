unit DataNew_MainForm;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Buttons;

type
  TDataForm = class(TForm)
    GroupBox9: TGroupBox;
    Label7: TLabel;
    IncludeFileList: TListBox;
    IncludeAddBtn: TBitBtn;
    IncludeDeleteBtn: TBitBtn;
    IncludeClearBtn: TBitBtn;
    IncludeChangeBtn: TBitBtn;
    OKBtn: TBitBtn;
    procedure IncludeAddBtnClick(Sender: TObject);
    procedure IncludeDeleteBtnClick(Sender: TObject);
    procedure IncludeClearBtnClick(Sender: TObject);
    procedure IncludeChangeBtnClick(Sender: TObject);
    procedure OKBtnClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  DataForm: TDataForm;

function DataFile_ShowForm: TDataForm;

implementation

uses
  DataNew_Main, Maker_Form;

{$R *.lfm}

function DataFile_ShowForm: TDataForm;
var
  i: Integer;
begin
  Result := TDataForm.Create(nil);
  if MainForm <> nil then
    MainForm.CorrectMDIPosition(Result);
  Result.IncludeFileList.Items.Clear;
  for i := 0 to DataFile_Number - 1 do
    Result.IncludeFileList.Items.Add(DataFile_Name(i));
end;

procedure TDataForm.IncludeAddBtnClick(Sender: TObject);
var
  ind: Integer;
begin
  ind := DataFile_Add;
  DataFile_EditProperties(ind);
  if (DataFile_Name(ind) = '') and (DataFile_Data(ind).size = 0) then
  begin
    DataFile_Delete(ind);
  end
  else
  begin
    if DataFile_Name(ind) = '' then
      DataFile_Data(ind).fname := 'no_name';
    IncludeFileList.Items.Add(DataFile_Name(ind));
    IncludeFileList.ItemIndex := ind;
  end;
end;

procedure TDataForm.IncludeChangeBtnClick(Sender: TObject);
begin
  if IncludeFileList.ItemIndex >= 0 then
  begin
    DataFile_EditProperties(IncludeFileList.ItemIndex);
    if DataFile_Name(IncludeFileList.ItemIndex) = '' then
      DataFile_Data(IncludeFileList.ItemIndex).fname := 'no_name';
    IncludeFileList.Items[IncludeFileList.ItemIndex] :=
      DataFile_Name(IncludeFileList.ItemIndex);
  end;
end;

procedure TDataForm.IncludeDeleteBtnClick(Sender: TObject);
begin
  if IncludeFileList.ItemIndex >= 0 then
  begin
    DataFile_Delete(IncludeFileList.ItemIndex);
    IncludeFileList.Items.Delete(IncludeFileList.ItemIndex);
  end;
end;

procedure TDataForm.IncludeClearBtnClick(Sender: TObject);
begin
  if IncludeFileList.Items.Count > 0 then
  begin
    if MessageDlg('Are you sure you want to delete all included files?',
      mtWarning, [mbYes, mbNo], 0) <> mrNo then
    begin
      DataFile_Init;
      IncludeFileList.Items.Clear;
    end;
  end;
end;

procedure TDataForm.OKBtnClick(Sender: TObject);
begin
  Close;
end;

procedure TDataForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  CloseAction := caFree;
  DataFile_Properties_Closed;
end;

end.
