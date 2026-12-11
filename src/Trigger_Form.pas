unit Trigger_Form;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Buttons;

type
  TTriggerForm = class(TForm)
    TriggerList: TListBox;
    TriggerGroup: TGroupBox;
    Label1: TLabel;
    NameEdit: TEdit;
    Label2: TLabel;
    ConditionMemo: TMemo;
    Label3: TLabel;
    MomentBtn0: TRadioButton;
    MomentBtn1: TRadioButton;
    MomentBtn2: TRadioButton;
    Label4: TLabel;
    ConstNameEdit: TEdit;
    AddBtn: TBitBtn;
    DeleteBtn: TBitBtn;
    OKBtn: TBitBtn;
    LoadBtn: TBitBtn;
    SaveBtn: TBitBtn;
    ClearBtn: TBitBtn;
    SaveDialog1: TSaveDialog;
    OpenDialog1: TOpenDialog;
    CodeEditorBtn: TBitBtn;
    procedure OKBtnClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure AddBtnClick(Sender: TObject);
    procedure NameEditChange(Sender: TObject);
    procedure ConditionMemoChange(Sender: TObject);
    procedure ConstNameEditChange(Sender: TObject);
    procedure MomentBtn0Click(Sender: TObject);
    procedure TriggerListClick(Sender: TObject);
    procedure DeleteBtnClick(Sender: TObject);
    procedure LoadBtnClick(Sender: TObject);
    procedure SaveBtnClick(Sender: TObject);
    procedure ClearBtnClick(Sender: TObject);
    procedure CodeEditorBtnClick(Sender: TObject);
  private
    ids: array[0..10000] of Integer;
    num: Integer;
    inchange: Boolean;
    savechanges: Boolean;
    changed: Boolean;
    procedure FillList;
    procedure ShowTrigger(ind: Integer);
    procedure ReadTrigger(ind: Integer);
  public
    procedure ShowTriggerId(id: Integer);
  end;

var
  TriggerForm: TTriggerForm;

function Trigger_ShowForm: TTriggerForm;

implementation

uses
  Support_Stream, Trigger_Class, Trigger_Main, Action_Code, Maker_Form;

{$R *.lfm}

function Trigger_ShowForm: TTriggerForm;
begin
  Trigger_StoreBackup;
  Result := TTriggerForm.Create(nil);
  if MainForm <> nil then
    MainForm.CorrectMDIPosition(Result);
  Result.inchange := False;
  Result.savechanges := False;
  Result.changed := False;
  Result.FillList;
end;

procedure TTriggerForm.ShowTriggerId(id: Integer);
var
  i: Integer;
begin
  for i := 0 to num - 1 do
    if ids[i] = id then
      ShowTrigger(i);
end;

procedure TTriggerForm.FillList;
var
  i: Integer;
begin
  num := 0;
  for i := 0 to Trigger_Number - 1 do
    if Trigger_Exists(i) then
    begin
      ids[num] := i;
      Inc(num);
    end;
  TriggerList.Items.Clear;
  for i := 0 to num - 1 do
    TriggerList.Items.Add(Trigger_Data(ids[i]).name);
  if num > 0 then
    ShowTrigger(0)
  else
    ShowTrigger(-1);
end;

procedure TTriggerForm.ShowTrigger(ind: Integer);
var
  tr: CTrigger;
begin
  if (ind < 0) or (ind >= num) then
  begin
    TriggerGroup.Visible := False;
    Exit;
  end;
  inchange := True;
  TriggerGroup.Visible := True;
  TriggerList.ItemIndex := ind;
  tr := Trigger_Data(ids[ind]);
  NameEdit.Text := tr.name;
  ConditionMemo.Text := tr.condition;
  if tr.kind = 1 then
    MomentBtn0.Checked := True;
  if tr.kind = 0 then
    MomentBtn1.Checked := True;
  if tr.kind = 2 then
    MomentBtn2.Checked := True;
  ConstNameEdit.Text := tr.constant;
  inchange := False;
end;

procedure TTriggerForm.ReadTrigger(ind: Integer);
var
  tr: CTrigger;
begin
  if (ind >= 0) and (ind < num) and (not inchange) then
  begin
    tr := Trigger_Data(ids[ind]);
    tr.name := NameEdit.Text;
    tr.condition := ConditionMemo.Text;
    if MomentBtn0.Checked then
      tr.kind := 1;
    if MomentBtn1.Checked then
      tr.kind := 0;
    if MomentBtn2.Checked then
      tr.kind := 2;
    tr.constant := ConstNameEdit.Text;
    TriggerList.Items[ind] := tr.name;
    changed := True;
    Trigger_SetChanged;
  end;
end;

procedure TTriggerForm.AddBtnClick(Sender: TObject);
var
  tr: CTrigger;
begin
  ids[num] := Trigger_Add;
  tr := Trigger_Data(ids[num]);
  Inc(num);
  TriggerList.Items.Add(tr.name);
  ShowTrigger(num - 1);
  changed := True;
  Trigger_SetChanged;
end;

procedure TTriggerForm.DeleteBtnClick(Sender: TObject);
var
  ind: Integer;
begin
  ind := TriggerList.ItemIndex;
  if ind >= 0 then
  begin
    Trigger_Delete(ids[ind]);
    FillList;
    if ind >= num then
      ind := num - 1;
    ShowTrigger(ind);
    changed := True;
    Trigger_SetChanged;
  end;
end;

procedure TTriggerForm.LoadBtnClick(Sender: TObject);
var
  str: CStream;
  i, n, id, ind: Integer;
begin
  if OpenDialog1.Execute then
  begin
    str := CStream.Create;
    try
      str.LoadFromFile(OpenDialog1.FileName);
      if str.ReadInteger <> 800 then
      begin
        ShowMessage('File is not created with the correct version of Game Maker.');
        Exit;
      end;
      n := str.ReadInteger;
      for i := 0 to n - 1 do
      begin
        id := Trigger_Add;
        Trigger_Data(id).LoadFromStream(str);
      end;
    finally
      str.Free;
    end;
    ind := TriggerList.ItemIndex;
    if ind < 0 then
      ind := 0;
    FillList;
    if ind >= num then
      ind := num - 1;
    ShowTrigger(ind);
    changed := True;
    Trigger_SetChanged;
  end;
end;

procedure TTriggerForm.SaveBtnClick(Sender: TObject);
var
  str: CStream;
  i: Integer;
begin
  if SaveDialog1.Execute then
  begin
    str := CStream.Create;
    try
      str.WriteInteger(800);
      str.WriteInteger(num);
      for i := 0 to Trigger_Number - 1 do
        if Trigger_Exists(i) then
          Trigger_Data(i).SaveToStream(str);
      str.SaveToFile(SaveDialog1.FileName);
    finally
      str.Free;
    end;
  end;
end;

procedure TTriggerForm.ClearBtnClick(Sender: TObject);
begin
  if Trigger_Number > 0 then
  begin
    if MessageDlg('Are you sure you want to delete all triggers?',
      mtWarning, [mbYes, mbNo], 0) = mrNo then
      Exit;
    Trigger_Init;
    FillList;
    ShowTrigger(-1);
    changed := True;
    Trigger_SetChanged;
  end;
end;

procedure TTriggerForm.OKBtnClick(Sender: TObject);
begin
  savechanges := True;
  Close;
end;

procedure TTriggerForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
var
  res: Integer;
begin
  if (not savechanges) and changed and Trigger_Changed then
  begin
    res := MessageDlg('Save the changes to the triggers?',
      mtWarning, [mbYes, mbNo, mbCancel], 0);
    if res = mrCancel then
    begin
      CloseAction := caNone;
      Exit;
    end;
    if res = mrNo then
      Trigger_RestoreBackup;
  end;
  CloseAction := caFree;
  Trigger_Properties_Closed;
end;

procedure TTriggerForm.TriggerListClick(Sender: TObject);
begin
  ShowTrigger(TriggerList.ItemIndex);
end;

procedure TTriggerForm.NameEditChange(Sender: TObject);
begin
  ReadTrigger(TriggerList.ItemIndex);
end;

procedure TTriggerForm.ConditionMemoChange(Sender: TObject);
begin
  ReadTrigger(TriggerList.ItemIndex);
end;

procedure TTriggerForm.CodeEditorBtnClick(Sender: TObject);
var
  ind, who: Integer;
  tr: CTrigger;
  s: string;
begin
  ind := TriggerList.ItemIndex;
  if (ind >= 0) and (ind < num) then
  begin
    tr := Trigger_Data(ids[ind]);
    s := tr.condition;
    who := 0;
    if Action_ShowCodeForm(s, who, 'Trigger condition: ' + tr.name, True, False) then
    begin
      tr.condition := s;
      changed := True;
      Trigger_SetChanged;
      ShowTrigger(ind);
    end;
  end;
end;

procedure TTriggerForm.MomentBtn0Click(Sender: TObject);
begin
  ReadTrigger(TriggerList.ItemIndex);
end;

procedure TTriggerForm.ConstNameEditChange(Sender: TObject);
begin
  ReadTrigger(TriggerList.ItemIndex);
end;

end.
