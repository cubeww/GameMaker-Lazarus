unit Object_Information;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ComCtrls, StdCtrls,
  ExtCtrls, PrintersDlgs, RichMemo;

type
  TObjectInformationForm = class(TForm)
    ToolBar: TToolBar;
    OKBtn: TToolButton;
    ToolButton2: TToolButton;
    PrintBtn: TToolButton;
    PrintDialog1: TPrintDialog;
    SaveBtn: TToolButton;
    ToolButton3: TToolButton;
    SaveDialog1: TSaveDialog;
    RefreshTimer: TTimer;
    TextObj: TRichMemo;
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
  ObjectInformationForm: TObjectInformationForm = nil;

procedure Object_ShowInformation(ind: Integer);
procedure Object_ShowAllInformation;

implementation

uses
  Printers,
  Maker_Form, Maker_Images,
  Object_Class, Object_Main, Sprite_Main,
  Event_Class, Event_Name,
  Action_Class, Action_Main, Library_Actions;

{$R *.lfm}

var
  theindex: Integer = -1;
  htmltext: string = '';

function BoolToStrLower(b: Boolean): string;
begin
  if b then
    Result := 'true'
  else
    Result := 'false';
end;

function EscapeHtml(const s: string): string;
begin
  Result := StringReplace(s, '&', '&amp;', [rfReplaceAll]);
  Result := StringReplace(Result, '<', '&lt;', [rfReplaceAll]);
  Result := StringReplace(Result, '>', '&gt;', [rfReplaceAll]);
end;

procedure AddEventInformation(obj: CObject; evtype, evnumb: Integer);
var
  indent, i, j: Integer;
  prevq: Boolean;
  ev: CEvent;
  str, prefix: string;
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
      str := Action_HintTextFull(ev.actions[i]);
      prefix := '';
      for j := 1 to indent do
        prefix := prefix + '      ';
      if prevq then
        prefix := prefix + '      ';
      ObjectInformationForm.TextObj.Lines.Add(prefix + str);
      htmltext := htmltext + '<pre>' + EscapeHtml(prefix + str) + '</pre>';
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
  sprName, parName, maskName, evName: string;
begin
  obj := Object_Data(ind);
  if obj = nil then
    Exit;
  with ObjectInformationForm.TextObj do
  begin
    Lines.Add('Information about object: ' + Object_Name(ind));
    htmltext := htmltext + '<b>Information about object: ' +
      EscapeHtml(Object_Name(ind)) + '</b><br>';

    if obj.sprite_index >= 0 then
      sprName := Sprite_Name(obj.sprite_index)
    else
      sprName := '<no sprite>';
    Lines.Add('Sprite: ' + sprName);
    htmltext := htmltext + 'Sprite: ' + EscapeHtml(sprName) + '<br>';

    Lines.Add('Solid: ' + BoolToStrLower(obj.solid));
    htmltext := htmltext + 'Solid: ' + BoolToStrLower(obj.solid) + '<br>';

    Lines.Add('Visible: ' + BoolToStrLower(obj.visible));
    htmltext := htmltext + 'Visible: ' + BoolToStrLower(obj.visible) + '<br>';

    Lines.Add('Depth: ' + IntToStr(obj.depth));
    htmltext := htmltext + 'Depth: ' + IntToStr(obj.depth) + '<br>';

    Lines.Add('Persistent: ' + BoolToStrLower(obj.persistent));
    htmltext := htmltext + 'Persistent: ' + BoolToStrLower(obj.persistent) + '<br>';

    if obj.parent >= 0 then
      parName := Object_Name(obj.parent)
    else
      parName := '<no parent>';
    Lines.Add('Parent: ' + parName);
    htmltext := htmltext + 'Parent: ' + EscapeHtml(parName) + '<br>';

    if obj.mask >= 0 then
      maskName := Sprite_Name(obj.mask)
    else
      maskName := '<same as sprite>';
    Lines.Add('Mask: ' + maskName);
    htmltext := htmltext + 'Mask: ' + EscapeHtml(maskName) + '<br><br>';

    for i := 0 to EV_NUMBER - 1 do
    begin
      for j := 0 to 5000 do
      begin
        if obj.EventExistsDirect(i, j) then
        begin
          evName := Get_Event_Name(i, j);
          Lines.Add('');
          Lines.Add(evName + ':');
          htmltext := htmltext + '<br>' + EscapeHtml(evName) + ':<br>';
          AddEventInformation(obj, i, j);
          htmltext := htmltext + '<br>';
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
  if MainForm <> nil then
    MainForm.CorrectMDIPosition(ObjectInformationForm);
  ObjectInformationForm.ActiveControl := nil;
  ObjectInformationForm.TextObj.Lines.BeginUpdate;
  try
    ObjectInformationForm.TextObj.Lines.Clear;
    htmltext := '<html><body>';
    CreateInformation(ind);
    htmltext := htmltext + '</body></html>';
  finally
    ObjectInformationForm.TextObj.Lines.EndUpdate;
  end;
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
  if MainForm <> nil then
    MainForm.CorrectMDIPosition(ObjectInformationForm);
  ObjectInformationForm.ActiveControl := nil;
  ObjectInformationForm.TextObj.Lines.BeginUpdate;
  try
    ObjectInformationForm.TextObj.Lines.Clear;
    htmltext := '<html><body>';
    if Object_Number = 0 then
    begin
      ObjectInformationForm.TextObj.Lines.Add('No objects defined.');
      htmltext := htmltext + 'No objects defined.<br>';
    end;
    for i := 0 to Object_Number - 1 do
    begin
      if Object_Exists(i) then
      begin
        CreateInformation(i);
        ObjectInformationForm.TextObj.Lines.Add('______________________________________________________');
        ObjectInformationForm.TextObj.Lines.Add('');
        htmltext := htmltext + '<hr><br>';
      end;
    end;
    htmltext := htmltext + '</body></html>';
  finally
    ObjectInformationForm.TextObj.Lines.EndUpdate;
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
var
  i, y, lineH, margin: Integer;
begin
  if PrintDialog1.Execute then
  begin
    Printer.Title := Caption;
    Printer.BeginDoc;
    try
      Printer.Canvas.Font.Assign(TextObj.Font);
      lineH := Printer.Canvas.TextHeight('Ag') + 4;
      if lineH <= 0 then
        lineH := 20;
      margin := 100;
      y := margin;
      for i := 0 to TextObj.Lines.Count - 1 do
      begin
        if y + lineH > Printer.PageHeight - margin then
        begin
          Printer.NewPage;
          y := margin;
        end;
        Printer.Canvas.TextOut(margin, y, TextObj.Lines[i]);
        Inc(y, lineH);
      end;
    finally
      Printer.EndDoc;
    end;
  end;
end;

procedure TObjectInformationForm.SaveBtnClick(Sender: TObject);
var
  fs: TFileStream;
  ext: string;
begin
  if SaveDialog1.Execute then
  begin
    ext := LowerCase(ExtractFileExt(SaveDialog1.FileName));
    if (ext = '.html') or (ext = '.htm') then
    begin
      fs := TFileStream.Create(SaveDialog1.FileName, fmCreate);
      try
        if Length(htmltext) > 0 then
          fs.WriteBuffer(htmltext[1], Length(htmltext));
      finally
        fs.Free;
      end;
    end
    else
      TextObj.Lines.SaveToFile(SaveDialog1.FileName);
  end;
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
