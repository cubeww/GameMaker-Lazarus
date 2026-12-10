{$mode delphi}{$H+}

unit Support_ValuesDialog;

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Spin;

type
  TValuesDialog = class(TForm)
    CaptionLabel1: TLabel;
    ValueEdit1: TSpinEdit;
    CaptionLabel2: TLabel;
    ValueEdit2: TSpinEdit;
    CaptionLabel3: TLabel;
    ValueEdit3: TSpinEdit;
    OKBtn: TButton;
    CancelBtn: TButton;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormCanResize(Sender: TObject; var NewWidth, NewHeight: Integer;
      var Resize: Boolean);
  private
  public
    number: integer;
    val1, val2, val3: integer;
    max1, max2, max3: integer;
    min1, min2, min3: integer;
    cap1, cap2, cap3: string;
    procedure ResetMinMax;
    function Execute: boolean;
  end;

var
  ValuesDialog: TValuesDialog;

function Query1Value(capt, cap1: string; var val1: integer;
  min1: integer = 0; max1: integer = 9999): boolean;
function Query2Values(capt, cap1: string; var val1: integer;
  cap2: string; var val2: integer;
  min1: integer = 0; max1: integer = 9999;
  min2: integer = 0; max2: integer = 9999): boolean;
function Query3Values(capt, cap1: string; var val1: integer;
  cap2: string; var val2: integer;
  cap3: string; var val3: integer;
  min1: integer = 0; max1: integer = 9999;
  min2: integer = 0; max2: integer = 9999;
  min3: integer = 0; max3: integer = 9999): boolean;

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
  max1 := ValueEdit1.MaxValue;
  max2 := ValueEdit1.MaxValue;
  max3 := ValueEdit1.MaxValue;
  number := 3;
end;

procedure TValuesDialog.FormShow(Sender: TObject);
begin
  ValueEdit1.SetFocus;
end;

procedure TValuesDialog.FormCanResize(Sender: TObject;
  var NewWidth, NewHeight: Integer; var Resize: Boolean);
begin
  Resize := false;
end;

procedure TValuesDialog.ResetMinMax;
begin
  min1 := 0;
  min2 := 0;
  min3 := 0;
  max1 := 9999;
  max2 := 9999;
  max3 := 9999;
end;

function TValuesDialog.Execute: boolean;
begin
  if number < 1 then number := 1;
  if number > 3 then number := 3;

  CaptionLabel1.Caption := cap1;
  CaptionLabel1.Visible := number >= 1;
  ValueEdit1.Value := val1;
  ValueEdit1.Visible := number >= 1;
  ValueEdit1.MinValue := min1;
  ValueEdit1.MaxValue := max1;

  CaptionLabel2.Caption := cap2;
  CaptionLabel2.Visible := number >= 2;
  ValueEdit2.Value := val2;
  ValueEdit2.Visible := number >= 2;
  ValueEdit2.MinValue := min2;
  ValueEdit2.MaxValue := max2;

  CaptionLabel3.Caption := cap3;
  CaptionLabel3.Visible := number >= 3;
  ValueEdit3.Value := val3;
  ValueEdit3.Visible := number >= 3;
  ValueEdit3.MinValue := min3;
  ValueEdit3.MaxValue := max3;

  Result := (ShowModal = mrOK);
  if Result then
  begin
    val1 := ValueEdit1.Value;
    val2 := ValueEdit2.Value;
    val3 := ValueEdit3.Value;
  end;
end;

function Query1Value(capt, cap1: string; var val1: integer;
  min1: integer = 0; max1: integer = 9999): boolean;
begin
  ValuesDialog.ResetMinMax;
  ValuesDialog.number := 1;
  ValuesDialog.Caption := capt;
  ValuesDialog.cap1 := cap1;
  ValuesDialog.val1 := val1;
  ValuesDialog.max1 := max1;
  ValuesDialog.min1 := min1;
  Result := ValuesDialog.Execute;
  if Result then
    val1 := ValuesDialog.val1;
end;

function Query2Values(capt, cap1: string; var val1: integer;
  cap2: string; var val2: integer;
  min1: integer = 0; max1: integer = 9999;
  min2: integer = 0; max2: integer = 9999): boolean;
begin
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

function Query3Values(capt, cap1: string; var val1: integer;
  cap2: string; var val2: integer;
  cap3: string; var val3: integer;
  min1: integer = 0; max1: integer = 9999;
  min2: integer = 0; max2: integer = 9999;
  min3: integer = 0; max3: integer = 9999): boolean;
begin
  ValuesDialog.number := 3;
  ValuesDialog.Caption := capt;
  ValuesDialog.cap1 := cap1;
  ValuesDialog.val1 := val1;
  ValuesDialog.max1 := 9999;
  ValuesDialog.min1 := 0;
  ValuesDialog.cap2 := cap2;
  ValuesDialog.val2 := val2;
  ValuesDialog.cap3 := cap3;
  ValuesDialog.val3 := val3;
  ValuesDialog.max1 := max1;
  ValuesDialog.min1 := min1;
  ValuesDialog.max2 := max2;
  ValuesDialog.min2 := min2;
  ValuesDialog.max3 := max3;
  ValuesDialog.min3 := min3;
  Result := ValuesDialog.Execute;
  if Result then
  begin
    val1 := ValuesDialog.val1;
    val2 := ValuesDialog.val2;
    val3 := ValuesDialog.val3;
  end;
end;

end.
