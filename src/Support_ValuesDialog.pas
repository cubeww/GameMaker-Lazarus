unit Support_ValuesDialog;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Buttons,
  MOcomponents;

type
  TValuesDialog = class(TForm)
    CaptionLabel1: TLabel;
    ValueEdit1: TValueEdit;
    CaptionLabel2: TLabel;
    ValueEdit2: TValueEdit;
    CaptionLabel3: TLabel;
    ValueEdit3: TValueEdit;
    BitBtn1: TBitBtn;
    BitBtn2: TBitBtn;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormCanResize(Sender: TObject; var NewWidth, NewHeight: Integer;
      var Resize: Boolean);
  private
  public
    number: Integer;
    val1, val2, val3: Integer;
    min1, min2, min3: Integer;
    max1, max2, max3: Integer;
    cap1, cap2, cap3: string;
    procedure ResetMinMax;
    function Execute: Boolean;
  end;

var
  ValuesDialog: TValuesDialog;

function Query1Value(capt, cap1: string; var val1: Integer;
  min1: Integer = 0; max1: Integer = 0): Boolean;
function Query2Values(capt, cap1: string; var val1: Integer;
  cap2: string; var val2: Integer;
  min1: Integer = 0; max1: Integer = 0;
  min2: Integer = 0; max2: Integer = 0): Boolean;
function Query3Values(capt, cap1: string; var val1: Integer;
  cap2: string; var val2: Integer;
  cap3: string; var val3: Integer;
  min1: Integer = 0; max1: Integer = 0;
  min2: Integer = 0; max2: Integer = 0;
  min3: Integer = 0; max3: Integer = 0): Boolean;

implementation

{$R *.lfm}

procedure TValuesDialog.FormCreate(Sender: TObject);
begin
  Caption := 'Provide Values';
  cap1 := 'Value 1:';
  cap2 := 'Value 2:';
  cap3 := 'Value 3:';
  val1 := 0;
  val2 := 0;
  val3 := 0;
  ResetMinMax;
  number := 3;
end;

procedure TValuesDialog.FormShow(Sender: TObject);
begin
  ValueEdit1.SetFocus;
end;

procedure TValuesDialog.FormCanResize(Sender: TObject;
  var NewWidth, NewHeight: Integer; var Resize: Boolean);
begin
  Resize := False;
end;

procedure TValuesDialog.ResetMinMax;
begin
  min1 := 0;
  min2 := 0;
  min3 := 0;
  max1 := 0;
  max2 := 0;
  max3 := 0;
end;

function TValuesDialog.Execute: Boolean;
begin
  if number < 1 then number := 1;
  if number > 3 then number := 3;

  CaptionLabel1.Caption := cap1;
  CaptionLabel1.Visible := number >= 1;
  ValueEdit1.MinValue := min1;
  ValueEdit1.MaxValue := max1;
  ValueEdit1.Value := val1;
  ValueEdit1.Visible := number >= 1;

  CaptionLabel2.Caption := cap2;
  CaptionLabel2.Visible := number >= 2;
  ValueEdit2.MinValue := min2;
  ValueEdit2.MaxValue := max2;
  ValueEdit2.Value := val2;
  ValueEdit2.Visible := number >= 2;

  CaptionLabel3.Caption := cap3;
  CaptionLabel3.Visible := number >= 3;
  ValueEdit3.MinValue := min3;
  ValueEdit3.MaxValue := max3;
  ValueEdit3.Value := val3;
  ValueEdit3.Visible := number >= 3;

  Result := (ShowModal = mrOk);
  if Result then
  begin
    val1 := ValueEdit1.Value;
    val2 := ValueEdit2.Value;
    val3 := ValueEdit3.Value;
  end;
end;

function Query1Value(capt, cap1: string; var val1: Integer;
  min1: Integer = 0; max1: Integer = 0): Boolean;
begin
  if ValuesDialog = nil then
    ValuesDialog := TValuesDialog.Create(Application);
  ValuesDialog.ResetMinMax;
  ValuesDialog.number := 1;
  ValuesDialog.Caption := capt;
  ValuesDialog.cap1 := cap1;
  ValuesDialog.val1 := val1;
  ValuesDialog.min1 := min1;
  ValuesDialog.max1 := max1;
  Result := ValuesDialog.Execute;
  if Result then
    val1 := ValuesDialog.val1;
end;

function Query2Values(capt, cap1: string; var val1: Integer;
  cap2: string; var val2: Integer;
  min1: Integer = 0; max1: Integer = 0;
  min2: Integer = 0; max2: Integer = 0): Boolean;
begin
  if ValuesDialog = nil then
    ValuesDialog := TValuesDialog.Create(Application);
  ValuesDialog.ResetMinMax;
  ValuesDialog.number := 2;
  ValuesDialog.Caption := capt;
  ValuesDialog.cap1 := cap1;
  ValuesDialog.val1 := val1;
  ValuesDialog.min1 := min1;
  ValuesDialog.max1 := max1;
  ValuesDialog.cap2 := cap2;
  ValuesDialog.val2 := val2;
  ValuesDialog.min2 := min2;
  ValuesDialog.max2 := max2;
  Result := ValuesDialog.Execute;
  if Result then
  begin
    val1 := ValuesDialog.val1;
    val2 := ValuesDialog.val2;
  end;
end;

function Query3Values(capt, cap1: string; var val1: Integer;
  cap2: string; var val2: Integer;
  cap3: string; var val3: Integer;
  min1: Integer = 0; max1: Integer = 0;
  min2: Integer = 0; max2: Integer = 0;
  min3: Integer = 0; max3: Integer = 0): Boolean;
begin
  if ValuesDialog = nil then
    ValuesDialog := TValuesDialog.Create(Application);
  ValuesDialog.ResetMinMax;
  ValuesDialog.number := 3;
  ValuesDialog.Caption := capt;
  ValuesDialog.cap1 := cap1;
  ValuesDialog.val1 := val1;
  ValuesDialog.min1 := min1;
  ValuesDialog.max1 := max1;
  ValuesDialog.cap2 := cap2;
  ValuesDialog.val2 := val2;
  ValuesDialog.min2 := min2;
  ValuesDialog.max2 := max2;
  ValuesDialog.cap3 := cap3;
  ValuesDialog.val3 := val3;
  ValuesDialog.min3 := min3;
  ValuesDialog.max3 := max3;
  Result := ValuesDialog.Execute;
  if Result then
  begin
    val1 := ValuesDialog.val1;
    val2 := ValuesDialog.val2;
    val3 := ValuesDialog.val3;
  end;
end;

end.
