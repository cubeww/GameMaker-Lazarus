unit Code_Check;

{$mode delphi}{$H+}

interface

var
  code_error_occured: Boolean = False;
  code_error_line: Integer = -1;
  code_error_position: Integer = 0;
  code_error_description: string;

procedure Code_Report_Error(str: string; pos: Integer; descr: string);
function Code_Syntax_Check_Program(str: string): Boolean;
function Code_Syntax_Check_Expression(str: string): Boolean;

implementation

uses
  Code_Phase1, Code_Phase2, Code_Phase3;

procedure Code_Report_Error(str: string; pos: Integer; descr: string);
var
  i: Integer;
begin
  if not code_error_occured then
  begin
    code_error_occured := True;
    code_error_position := 0;
    code_error_line := 1;
    if pos < 1 then
      pos := 1;
    if pos > Length(str) + 1 then
      pos := Length(str) + 1;
    for i := 1 to pos do
    begin
      if i > Length(str) then
        Inc(code_error_position)
      else if (str[i] = #13) or ((str[i] = #10) and ((i = 1) or (str[i - 1] <> #13))) then
      begin
        Inc(code_error_line);
        code_error_position := 0;
      end
      else
        Inc(code_error_position);
    end;
    code_error_description := descr;
  end;
end;

function Code_Syntax_Check_Program(str: string): Boolean;
var
  tl1: RTokenList1;
  tl2: RTokenList2;
begin
  Result := False;
  code_error_occured := False;
  if not Code_Check1(str, tl1) then
    Exit;
  if not Code_Check2(str, tl1, tl2) then
    Exit;
  Result := Code_Check3_Program(str, tl2);
end;

function Code_Syntax_Check_Expression(str: string): Boolean;
var
  tl1: RTokenList1;
  tl2: RTokenList2;
begin
  Result := False;
  code_error_occured := False;
  if not Code_Check1(str, tl1) then
    Exit;
  if not Code_Check2(str, tl1, tl2) then
    Exit;
  Result := Code_Check3_Expression(str, tl2);
end;

end.
