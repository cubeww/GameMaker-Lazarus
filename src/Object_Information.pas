unit Object_Information;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ComCtrls, StdCtrls,
  ExtCtrls, PrintersDlgs;

type
  TObjectInformationForm = class(TForm)
    TextObj: TMemo;
    ToolBar: TToolBar;
    OKBtn: TToolButton;
    ToolButton2: TToolButton;
    PrintBtn: TToolButton;
    PrintDialog1: TPrintDialog;
    SaveBtn: TToolButton;
    ToolButton3: TToolButton;
    SaveDialog1: TSaveDialog;
    RefreshTimer: TTimer;
    procedure OKBtnClick(Sender: TObject);
    procedure PrintBtnClick(Sender: TObject);
    procedure SaveBtnClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure RefreshTimerTimer(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  ObjectInformationForm: TObjectInformationForm;

procedure Object_ShowInformation(ind: Integer);
procedure Object_ShowAllInformation;

implementation

uses
  Maker_Form, Maker_Images,
  Object_Class, Object_Main, Sprite_Main,
  Event_Class, Event_Name,
  Action_Class, Action_Main, Library_Actions;

{$R *.lfm}

var
  theindex: Integer = -1;

function BoolToStr(b: Boolean): string;
begin
  if b then
    Result := 'true'
  else
    Result := 'false';
end;

procedure AddEventInformation(obj: CObject; evtype, evnumb: Integer);
var
  indent, i, j: Integer;
  prevq: Boolean;
  ev: CEvent;
  str: string;
begin
  indent := 0;
  prevq := False;
  ev := obj.GetEventDirect(evtype, evnumb);
  if ev = nil then
    Exit;
  for i := 0 to ev.numb - 1 do
  begin
    if ev.actions[i].kind = ACT_BEGIN then
      Inc(indent)
    else if ev.actions[i].kind = ACT_END then
      Dec(indent)
    else
    begin
      str := Action_HintText(ev.actions[i]);
      for j := 1 to indent do
        str := '      ' + str;
      if prevq then
        str := '      ' + str;
      ObjectInformationForm.TextObj.Lines.Add(str);
    end;
    prevq := False;
    if (ev.actions[i].kind = ACT_ELSE) or
       (ev.actions[i].kind = ACT_REPEAT) or
       ev.actions[i].isquestion then
      prevq := True;
  end;
end;

procedure CreateInformation(ind: Integer);
var
  obj: CObject;
  i, j: Integer;
begin
  obj := Object_Data(ind);
  if obj = nil then
    Exit;
  with ObjectInformationForm.TextObj do
  begin
    Lines.Add('');
    if obj.sprite_index >= 0 then
      Lines.Add('Sprite: ' + Sprite_Name(obj.sprite_index))
    else
      Lines.Add('Sprite: <no sprite>');
    Lines.Add('Solid: ' + BoolToStr(obj.solid));
    Lines.Add('Visible: ' + BoolToStr(obj.visible));
    Lines.Add('Depth: ' + IntToStr(obj.depth));
    Lines.Add('Persistent: ' + BoolToStr(obj.persistent));
    if obj.parent >= 0 then
      Lines.Add('Parent: ' + Object_Name(obj.parent))
    else
      Lines.Add('Parent: <no parent>');
    if obj.mask >= 0 then
      Lines.Add('Mask: ' + Sprite_Name(obj.mask))
    else
      Lines.Add('Mask: <same as sprite>');
    for i := 0 to 10 do
    begin
      for j := 0 to 5000 do
      begin
        if obj.EventExistsDirect(i, j) then
        begin
          Lines.Add('');
          Lines.Add(Get_Event_Name(i, j) + ':');
          AddEventInformation(obj, i, j);
        end;
      end;
    end;
    theindex := ind;
  end;
end;

procedure Object_ShowInformation(ind: Integer);
begin
  if ObjectInformationForm = nil then
    ObjectInformationForm := TObjectInformationForm.Create(nil);
  MainForm.CorrectMDIPosition(ObjectInformationForm);
  ObjectInformationForm.ActiveControl := nil;
  ObjectInformationForm.TextObj.Lines.Clear;
  CreateInformation(ind);
  ObjectInformationForm.Caption := 'Information about: ' + Object_Name(ind);
  ObjectInformationForm.BringToFront;
  ObjectInformationForm.Show;
end;

procedure Object_ShowAllInformation;
var
  i: Integer;
begin
  if ObjectInformationForm = nil then
    ObjectInformationForm := TObjectInformationForm.Create(nil);
  ObjectInformationForm.ActiveControl := nil;
  ObjectInformationForm.TextObj.Lines.Clear;
  for i := 0 to Object_Number - 1 do
  begin
    if Object_Exists(i) then
    begin
      CreateInformation(i);
      ObjectInformationForm.TextObj.Lines.Append('______________________________________________________');
      ObjectInformationForm.TextObj.Lines.Append('');
    end;
  end;
  theindex := -1;
  ObjectInformationForm.Caption := 'Information about all Objects';
  ObjectInformationForm.BringToFront;
  ObjectInformationForm.Show;
end;

procedure TObjectInformationForm.OKBtnClick(Sender: TObject);
begin
  Close;
end;

procedure TObjectInformationForm.PrintBtnClick(Sender: TObject);
begin
  PrintDialog1.Execute;
end;

procedure TObjectInformationForm.SaveBtnClick(Sender: TObject);
begin
  if SaveDialog1.Execute then
    TextObj.Lines.SaveToFile(SaveDialog1.FileName);
end;

procedure TObjectInformationForm.FormActivate(Sender: TObject);
begin
  if ObjectInformationForm <> nil then
    RefreshTimer.Enabled := True;
end;

procedure TObjectInformationForm.RefreshTimerTimer(Sender: TObject);
begin
  RefreshTimer.Enabled := False;
  if ObjectInformationForm <> nil then
  begin
    if theindex >= 0 then
      Object_ShowInformation(theindex)
    else
      Object_ShowAllInformation;
  end;
end;

procedure TObjectInformationForm.FormClose(Sender: TObject;
  var CloseAction: TCloseAction);
begin
  ObjectInformationForm := nil;
  CloseAction := caFree;
end;

end.
