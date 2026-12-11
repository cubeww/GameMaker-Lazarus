unit Code_Help;

{$mode delphi}{$H+}

interface

uses
  Classes;

function Code_Help_Functions(str: string; var lst: TStringList): Boolean;

implementation

uses
  SysUtils, Forms, Extension_Main;

var
  help_function_names: TStringList = nil;

procedure Code_Help_Init;
var
  fn: string;
  i: Integer;
begin
  help_function_names := TStringList.Create;
  fn := ExtractFilePath(ParamStr(0)) + 'fnames';
  if FileExists(fn) then
    help_function_names.LoadFromFile(fn);
  for i := help_function_names.Count - 1 downto 0 do
  begin
    help_function_names[i] := Trim(help_function_names[i]);
    if (help_function_names[i] = '') or
       (help_function_names[i][1] = '#') or
       (help_function_names[i][1] = '/') then
      help_function_names.Delete(i);
  end;
  help_function_names.Sort;
end;

function Code_Help_Functions(str: string; var lst: TStringList): Boolean;
var
  i: Integer;
begin
  lst.Clear;
  if help_function_names <> nil then
    for i := 0 to help_function_names.Count - 1 do
      if Pos(str, help_function_names[i]) = 1 then
        lst.Add(help_function_names[i]);
  Extension_HelpLines(str, lst);
  lst.Sort;
  Result := lst.Count > 0;
end;

initialization
  Code_Help_Init;

finalization
  FreeAndNil(help_function_names);

end.
