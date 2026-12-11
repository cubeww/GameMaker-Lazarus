unit Constant_Form;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Buttons,
  Grids, ValEdit;

type
  TConstantForm = class(TForm)
    GroupBox7: TGroupBox;
    ConstantList: TValueListEditor;
    AddConstantBtn: TBitBtn;
    DeleteConstantBtn: TBitBtn;
    ClearConstantBtn: TBitBtn;
    SortConstantBtn: TBitBtn;
    InsertConstantBtn: TBitBtn;
    UpConstantBtn: TBitBtn;
    DownConstantBtn: TBitBtn;
    OKBtn: TBitBtn;
    LoadBtn: TBitBtn;
    SaveBtn: TBitBtn;
    OpenDialog1: TOpenDialog;
    SaveDialog1: TSaveDialog;
    procedure AddConstantBtnClick(Sender: TObject);
    procedure DeleteConstantBtnClick(Sender: TObject);
    procedure ClearConstantBtnClick(Sender: TObject);
    procedure SortConstantBtnClick(Sender: TObject);
    procedure InsertConstantBtnClick(Sender: TObject);
    procedure UpConstantBtnClick(Sender: TObject);
    procedure DownConstantBtnClick(Sender: TObject);
    procedure ConstantListStringsChange(Sender: TObject);
    procedure OKBtnClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure LoadBtnClick(Sender: TObject);
    procedure SaveBtnClick(Sender: TObject);
    procedure ConstantListKeyPress(Sender: TObject; var Key: Char);
  private
    inchange: Boolean;
    savechanges: Boolean;
    changed: Boolean;
    procedure FillInData;
    procedure ReadOutData;
  public
    { Public declarations }
  end;

var
  ConstantForm: TConstantForm;

function Constant_ShowForm: TConstantForm;

implementation

uses
  Constant_Main, Maker_Form;

{$R *.lfm}

function Constant_ShowForm: TConstantForm;
begin
  Constant_StoreBackup;
  Result := TConstantForm.Create(nil);
  if MainForm <> nil then
    MainForm.CorrectMDIPosition(Result);
  Result.FillInData;
end;

procedure TConstantForm.FillInData;
var
  i: Integer;
begin
  inchange := True;
  ConstantList.Strings.Clear;
  for i := 0 to const_numb - 1 do
    ConstantList.InsertRow(const_name[i], const_val[i], True);
  ConstantList.Col := 0;
  savechanges := False;
  changed := False;
  inchange := False;
end;

procedure TConstantForm.ReadOutData;
var
  i, n, cnt: Integer;
  nm: string;
begin
  if inchange then
    Exit;
  cnt := ConstantList.Strings.Count;
  SetLength(const_name, cnt);
  SetLength(const_val, cnt);
  n := 0;
  for i := 0 to cnt - 1 do
  begin
    nm := ConstantList.Strings.Names[i];
    if nm <> '' then
    begin
      const_name[n] := nm;
      const_val[n] := ConstantList.Strings.ValueFromIndex[i];
      Inc(n);
    end;
  end;
  const_numb := n;
  Constant_SetChanged;
  changed := True;
end;

procedure TConstantForm.InsertConstantBtnClick(Sender: TObject);
begin
  ConstantList.Row := ConstantList.InsertRow('', '', False);
  ConstantList.Col := 0;
  ActiveControl := ConstantList;
  ReadOutData;
end;

procedure TConstantForm.AddConstantBtnClick(Sender: TObject);
begin
  ConstantList.Row := ConstantList.InsertRow('', '', True);
  ConstantList.Col := 0;
  ActiveControl := ConstantList;
  ReadOutData;
end;

procedure TConstantForm.DeleteConstantBtnClick(Sender: TObject);
begin
  if ConstantList.Strings.Count > 0 then
  begin
    if (ConstantList.Row >= 1) and (ConstantList.Row < ConstantList.RowCount) then
      ConstantList.DeleteRow(ConstantList.Row);
    ActiveControl := ConstantList;
    ReadOutData;
  end;
end;

procedure TConstantForm.ClearConstantBtnClick(Sender: TObject);
begin
  if ConstantList.Strings.Count > 0 then
  begin
    if MessageDlg('Are you sure you want to delete all constants?',
      mtWarning, [mbYes, mbNo], 0) = mrNo then
      Exit;
    ConstantList.Strings.Clear;
    ConstantList.Refresh;
    ActiveControl := ConstantList;
    ReadOutData;
  end;
end;

procedure TConstantForm.ConstantListKeyPress(Sender: TObject; var Key: Char);
begin
  if Key = #13 then
  begin
    AddConstantBtnClick(Sender);
    Key := #0;
  end;
end;

procedure TConstantForm.ConstantListStringsChange(Sender: TObject);
begin
  ReadOutData;
end;

procedure TConstantForm.UpConstantBtnClick(Sender: TObject);
begin
  if (ConstantList.Strings.Count > 0) and (ConstantList.Row > 1) then
  begin
    ConstantList.Strings.Exchange(ConstantList.Row - 1, ConstantList.Row - 2);
    ConstantList.Row := ConstantList.Row - 1;
    ConstantList.Refresh;
    ActiveControl := ConstantList;
  end;
end;

procedure TConstantForm.DownConstantBtnClick(Sender: TObject);
begin
  if (ConstantList.Strings.Count > 0) and (ConstantList.Row < ConstantList.Strings.Count) then
  begin
    ConstantList.Strings.Exchange(ConstantList.Row - 1, ConstantList.Row);
    ConstantList.Row := ConstantList.Row + 1;
    ConstantList.Refresh;
    ActiveControl := ConstantList;
  end;
end;

procedure TConstantForm.SortConstantBtnClick(Sender: TObject);
var
  sl: TStringList;
begin
  sl := TStringList.Create;
  try
    sl.Assign(ConstantList.Strings);
    sl.Sort;
    ConstantList.Strings.Assign(sl);
    ConstantList.Refresh;
    ActiveControl := ConstantList;
  finally
    sl.Free;
  end;
  ReadOutData;
end;

procedure TConstantForm.LoadBtnClick(Sender: TObject);
var
  sl: TStringList;
begin
  if OpenDialog1.Execute then
  begin
    sl := TStringList.Create;
    try
      try
        sl.LoadFromFile(OpenDialog1.FileName);
      except
        Exit;
      end;
      ConstantList.Strings.AddStrings(sl);
    finally
      sl.Free;
    end;
    ReadOutData;
  end;
end;

procedure TConstantForm.SaveBtnClick(Sender: TObject);
begin
  if SaveDialog1.Execute then
    ConstantList.Strings.SaveToFile(SaveDialog1.FileName);
end;

procedure TConstantForm.OKBtnClick(Sender: TObject);
begin
  savechanges := True;
  Close;
end;

procedure TConstantForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
var
  res: Integer;
begin
  if (not savechanges) and changed and Constant_Changed then
  begin
    res := MessageDlg('Save the changes to the constants?',
      mtWarning, [mbYes, mbNo, mbCancel], 0);
    if res = mrCancel then
    begin
      CloseAction := caNone;
      Exit;
    end;
    if res = mrNo then
      Constant_RestoreBackup;
  end;
  CloseAction := caFree;
  Constant_Properties_Closed;
end;

end.
