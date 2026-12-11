unit Help_Main;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Graphics,
  Support_Stream;

var
  helpopt_backcolor: TColor = $00E1FFFF;
  helpopt_mimic: Boolean = True;
  helpopt_caption: string = 'Game Information';
  helpopt_left: Integer = -1;
  helpopt_top: Integer = -1;
  helpopt_width: Integer = 600;
  helpopt_height: Integer = 400;
  helpopt_border: Boolean = True;
  helpopt_sizeable: Boolean = True;
  helpopt_ontop: Boolean = False;
  helpopt_modal: Boolean = True;
  helpopt_data: TMemoryStream = nil;
  helpopt_lastchanged: TDateTime = 0;
  help_changed: Boolean = False;

procedure Help_Init;
function Help_Load(str: CStream): Boolean;
function Help_Skip(str: CStream): Boolean;
function Help_Save(str: CStream; forexe: Boolean): Boolean;
function Help_LastChanged: TDateTime;
procedure Help_SetChanged;
procedure Help_EditProperties;

implementation

uses
  Help_Form;

function ReadCompressedCStream(str: CStream): CStream;
var
  mem: TMemoryStream;
begin
  mem := str.ReadStreamC;
  try
    Result := CStream.Create;
    if mem.Size > 0 then
    begin
      mem.Position := 0;
      Result.CopyFrom(mem, mem.Size);
      Result.Position := 0;
    end;
  finally
    mem.Free;
  end;
end;

procedure Help_Init;
begin
  helpopt_backcolor := $00E1FFFF;
  if HelpForm <> nil then
  begin
    HelpForm.Editor.Lines.Clear;
    HelpForm.Editor.Color := helpopt_backcolor;
  end;
  helpopt_mimic := True;
  helpopt_caption := 'Game Information';
  helpopt_left := -1;
  helpopt_top := -1;
  helpopt_width := 600;
  helpopt_height := 400;
  helpopt_border := True;
  helpopt_sizeable := True;
  helpopt_ontop := False;
  helpopt_modal := True;
  FreeAndNil(helpopt_data);
  helpopt_data := TMemoryStream.Create;
  help_changed := False;
  helpopt_lastchanged := Now;
end;

function Help_Load(str: CStream): Boolean;
var
  ver: Integer;
  cstr: CStream;
begin
  Result := False;
  Help_Init;
  ver := str.ReadInteger;
  if (ver <> 430) and (ver <> 600) and (ver <> 800) then
    Exit;

  if ver >= 800 then
    cstr := ReadCompressedCStream(str)
  else
    cstr := str;
  try
    helpopt_backcolor := TColor(cstr.ReadInteger);
    if HelpForm <> nil then
      HelpForm.Editor.Color := helpopt_backcolor;
    helpopt_mimic := cstr.ReadBoolean;
    if ver >= 600 then
    begin
      helpopt_caption := cstr.ReadString;
      helpopt_left := cstr.ReadInteger;
      helpopt_top := cstr.ReadInteger;
      helpopt_width := cstr.ReadInteger;
      helpopt_height := cstr.ReadInteger;
      helpopt_border := cstr.ReadBoolean;
      helpopt_sizeable := cstr.ReadBoolean;
      helpopt_ontop := cstr.ReadBoolean;
      helpopt_modal := cstr.ReadBoolean;
    end;
    if ver >= 800 then
      helpopt_lastchanged := cstr.ReadReal;

    FreeAndNil(helpopt_data);
    helpopt_data := cstr.ReadStream;
    if HelpForm <> nil then
    begin
      helpopt_data.Position := 0;
      HelpForm.Editor.LoadRichText(helpopt_data);
      helpopt_data.Position := 0;
    end;

    help_changed := False;
    Result := True;
  finally
    if ver >= 800 then
      cstr.Free;
  end;
end;

function Help_Skip(str: CStream): Boolean;
var
  ver: Integer;
  mstr: TMemoryStream;
begin
  Result := False;
  ver := str.ReadInteger;
  if (ver <> 430) and (ver <> 600) and (ver <> 800) then
    Exit;

  if ver >= 800 then
  begin
    mstr := str.ReadStreamC;
    mstr.Free;
    Result := True;
    Exit;
  end;

  str.ReadInteger;
  str.ReadBoolean;
  if ver >= 600 then
  begin
    str.ReadString;
    str.ReadInteger;
    str.ReadInteger;
    str.ReadInteger;
    str.ReadInteger;
    str.ReadBoolean;
    str.ReadBoolean;
    str.ReadBoolean;
    str.ReadBoolean;
  end;
  mstr := str.ReadStream;
  mstr.Free;
  Result := True;
end;

function Help_Save(str: CStream; forexe: Boolean): Boolean;
var
  cstr: CStream;
  mstr: TMemoryStream;
begin
  str.WriteInteger(800);
  cstr := CStream.Create;
  try
    if HelpForm <> nil then
      helpopt_backcolor := HelpForm.Editor.Color;
    cstr.WriteInteger(Integer(helpopt_backcolor));
    cstr.WriteBoolean(helpopt_mimic);
    cstr.WriteString(helpopt_caption);
    cstr.WriteInteger(helpopt_left);
    cstr.WriteInteger(helpopt_top);
    cstr.WriteInteger(helpopt_width);
    cstr.WriteInteger(helpopt_height);
    cstr.WriteBoolean(helpopt_border);
    cstr.WriteBoolean(helpopt_sizeable);
    cstr.WriteBoolean(helpopt_ontop);
    cstr.WriteBoolean(helpopt_modal);
    if not forexe then
      cstr.WriteReal(helpopt_lastchanged);

    mstr := TMemoryStream.Create;
    try
      if HelpForm <> nil then
        HelpForm.Editor.SaveRichText(mstr)
      else if helpopt_data <> nil then
      begin
        helpopt_data.Position := 0;
        mstr.CopyFrom(helpopt_data, helpopt_data.Size);
      end;
      mstr.Position := 0;
      cstr.WriteStream(mstr);
    finally
      mstr.Free;
    end;

    str.WriteStreamC(cstr);
  finally
    cstr.Free;
  end;
  Result := True;
end;

function Help_LastChanged: TDateTime;
begin
  Result := helpopt_lastchanged;
end;

procedure Help_SetChanged;
begin
  helpopt_lastchanged := Now;
  help_changed := True;
end;

procedure Help_EditProperties;
begin
  Help_ShowForm(helpopt_data);
end;

finalization
  FreeAndNil(helpopt_data);

end.
