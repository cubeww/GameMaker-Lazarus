unit Help_Main;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Graphics,
  Support_Stream;

var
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
  helpopt_data: TMemoryStream;
  help_changed: Boolean;

procedure Help_Init;
function Help_Load(str: CStream): Boolean;
function Help_Skip(str: CStream): Boolean;
function Help_Save(str: CStream; forexe: Boolean): Boolean;
procedure Help_EditProperties;

implementation

uses
  Help_Form;

procedure Help_Init;
begin
  HelpForm.Editor.Color := $00E1FFFF;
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
  if helpopt_data <> nil then
    helpopt_data.Free;
  helpopt_data := TMemoryStream.Create;
  help_changed := False;
end;

function Help_Load(str: CStream): Boolean;
var
  ver: Integer;
begin
  Result := False;
  Help_Init;
  ver := str.ReadInteger;
  if (ver <> 430) and (ver <> 600) then Exit;
  HelpForm.Editor.Color := TColor(str.ReadInteger);
  helpopt_mimic := str.ReadBoolean;
  if ver >= 600 then
  begin
    helpopt_caption := str.ReadString;
    helpopt_left := str.ReadInteger;
    helpopt_top := str.ReadInteger;
    helpopt_width := str.ReadInteger;
    helpopt_height := str.ReadInteger;
    helpopt_border := str.ReadBoolean;
    helpopt_sizeable := str.ReadBoolean;
    helpopt_ontop := str.ReadBoolean;
    helpopt_modal := str.ReadBoolean;
  end;
  if helpopt_data <> nil then
    helpopt_data.Free;
  helpopt_data := str.ReadStream;
  help_changed := False;
  Result := True;
end;

function Help_Skip(str: CStream): Boolean;
var
  ver: Integer;
  mstr: TMemoryStream;
begin
  Result := False;
  ver := str.ReadInteger;
  if (ver <> 430) and (ver <> 600) then Exit;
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
begin
  str.WriteInteger(600);
  str.WriteInteger(Integer(HelpForm.Editor.Color));
  str.WriteBoolean(helpopt_mimic);
  str.WriteString(helpopt_caption);
  str.WriteInteger(helpopt_left);
  str.WriteInteger(helpopt_top);
  str.WriteInteger(helpopt_width);
  str.WriteInteger(helpopt_height);
  str.WriteBoolean(helpopt_border);
  str.WriteBoolean(helpopt_sizeable);
  str.WriteBoolean(helpopt_ontop);
  str.WriteBoolean(helpopt_modal);
  if helpopt_data = nil then
    helpopt_data := TMemoryStream.Create;
  if helpopt_data.Size = 0 then
    helpopt_data.WriteAnsiString('Default Help Text');
  if forexe then
    str.WriteStreamC(helpopt_data)
  else
    str.WriteStream(helpopt_data);
  Result := True;
end;

procedure Help_EditProperties;
begin
  Help_ShowForm(helpopt_data);
end;

end.
