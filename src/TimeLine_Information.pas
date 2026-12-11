unit TimeLine_Information;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ComCtrls, StdCtrls,
  ExtCtrls, PrintersDlgs, RichMemo;

type
  TTimeLineInformationForm = class(TForm)
    ToolBar: TToolBar;
    OKBtn: TToolButton;
    ToolButton2: TToolButton;
    PrintBtn: TToolButton;
    TextObj: TRichMemo;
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
  TimeLineInformationForm: TTimeLineInformationForm = nil;

procedure TimeLine_ShowInformation(ind: Integer);
procedure TimeLine_ShowAllInformation;

implementation

uses
  Printers,
  Maker_Form, Maker_Images,
  TimeLine_Class, TimeLine_Main,
  Event_Class, Action_Class, Action_Main, Library_Actions;

{$R *.lfm}

var
  theindex: Integer = -1;

procedure AddEventInformation(ev: CEvent);
var
  indent, i, j: Integer;
  prevq: Boolean;
  str: string;
begin
  indent := 0;
  prevq := False;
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
      str := Action_HintTextFull(ev.actions[i]);
      for j := 1 to indent do
        str := '      ' + str;
      if prevq then
        str := '      ' + str;
      TimeLineInformationForm.TextObj.Lines.Add(str);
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
  tl: CTimeLine;
  i: Integer;
begin
  tl := TimeLine_Data(ind);
  if tl = nil then
    Exit;
  with TimeLineInformationForm.TextObj do
  begin
    Lines.Add('Information about time line: ' + TimeLine_Name(ind));
    Lines.Add('');
    for i := 0 to tl.numb - 1 do
    begin
      Lines.Add('');
      Lines.Add('Step ' + Format('%4d', [tl.steps[i]]) + ':');
      AddEventInformation(tl.events[i]);
    end;
    theindex := ind;
  end;
end;

procedure TimeLine_ShowInformation(ind: Integer);
begin
  if TimeLineInformationForm = nil then
    TimeLineInformationForm := TTimeLineInformationForm.Create(nil);
  if MainForm <> nil then
    MainForm.CorrectMDIPosition(TimeLineInformationForm);
  TimeLineInformationForm.ActiveControl := nil;
  TimeLineInformationForm.TextObj.Lines.Clear;
  CreateInformation(ind);
  TimeLineInformationForm.Caption := 'Information about: ' + TimeLine_Name(ind);
  TimeLineInformationForm.BringToFront;
end;

procedure TimeLine_ShowAllInformation;
var
  i: Integer;
begin
  if TimeLineInformationForm = nil then
    TimeLineInformationForm := TTimeLineInformationForm.Create(nil);
  TimeLineInformationForm.ActiveControl := nil;
  TimeLineInformationForm.TextObj.Lines.Clear;
  for i := 0 to TimeLine_Number - 1 do
  begin
    if TimeLine_Exists(i) then
    begin
      CreateInformation(i);
      TimeLineInformationForm.TextObj.Lines.Append('______________________________________________________');
      TimeLineInformationForm.TextObj.Lines.Append('');
    end;
  end;
  theindex := -1;
  TimeLineInformationForm.Caption := 'Information about all Time Lines';
  TimeLineInformationForm.BringToFront;
end;

procedure TTimeLineInformationForm.OKBtnClick(Sender: TObject);
begin
  Close;
end;

procedure TTimeLineInformationForm.PrintBtnClick(Sender: TObject);
var
  i, y, lineH, topMargin, bottomMargin, leftMargin: Integer;
begin
  if PrintDialog1.Execute then
  begin
    Printer.Title := 'Game Maker Time Line';
    Printer.BeginDoc;
    try
      Printer.Canvas.Font.Assign(TextObj.Font);
      lineH := Printer.Canvas.TextHeight('Ag');
      if lineH <= 0 then
        lineH := 16;
      leftMargin := 100;
      topMargin := 100;
      bottomMargin := Printer.PageHeight - 100;
      y := topMargin;
      for i := 0 to TextObj.Lines.Count - 1 do
      begin
        if y + lineH > bottomMargin then
        begin
          Printer.NewPage;
          y := topMargin;
        end;
        Printer.Canvas.TextOut(leftMargin, y, TextObj.Lines[i]);
        Inc(y, lineH);
      end;
    finally
      Printer.EndDoc;
    end;
  end;
end;

procedure TTimeLineInformationForm.SaveBtnClick(Sender: TObject);
var
  fs: TFileStream;
begin
  if SaveDialog1.Execute then
  begin
    if CompareText(ExtractFileExt(SaveDialog1.FileName), '.txt') = 0 then
      TextObj.Lines.SaveToFile(SaveDialog1.FileName)
    else
    begin
      fs := TFileStream.Create(SaveDialog1.FileName, fmCreate);
      try
        TextObj.SaveRichText(fs);
      finally
        fs.Free;
      end;
    end;
  end;
end;

procedure TTimeLineInformationForm.FormActivate(Sender: TObject);
begin
  if TimeLineInformationForm <> nil then
    RefreshTimer.Enabled := True;
end;

procedure TTimeLineInformationForm.RefreshTimerTimer(Sender: TObject);
begin
  RefreshTimer.Enabled := False;
  if TimeLineInformationForm <> nil then
  begin
    if theindex >= 0 then
      TimeLine_ShowInformation(theindex)
    else
      TimeLine_ShowAllInformation;
  end;
end;

procedure TTimeLineInformationForm.FormClose(Sender: TObject;
  var CloseAction: TCloseAction);
begin
  TimeLineInformationForm := nil;
  CloseAction := caFree;
end;

end.
