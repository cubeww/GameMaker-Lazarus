unit Code_Phase3;

{$mode delphi}{$H+}

interface

uses
  Code_Phase2;

function Code_Check3_Program(str: string; var tl: RTokenList2): Boolean;
function Code_Check3_Expression(str: string; var tl: RTokenList2): Boolean;

implementation

uses
  Code_Check, Code_Function;

function Interpret_Expression1(str: string; var tl: RTokenList2; pos: Integer): Integer; forward;
function Interpret_Variable2(str: string; var tl: RTokenList2; pos: Integer): Integer; forward;
function Interpret_Statement(str: string; var tl: RTokenList2; pos: Integer): Integer; forward;
function Interpret_Block(str: string; var tl: RTokenList2; pos: Integer): Integer; forward;

function Interpret_Function(str: string; var tl: RTokenList2; pos: Integer): Integer;
var
  id, numb: Integer;
begin
  Result := pos;
  if tl.tok[Result].kind <> 6 then
  begin
    Code_Report_Error(str, tl.tok[Result].pos, 'Function name expected.');
    Exit;
  end;
  id := tl.tok[Result].numb;
  Inc(Result);
  if tl.tok[Result].kind <> 106 then
  begin
    Code_Report_Error(str, tl.tok[Result].pos, 'Symbol ( expected.');
    Exit;
  end;
  Inc(Result);
  numb := 0;
  while (tl.tok[Result].kind <> -2) and (tl.tok[Result].kind <> 107) do
  begin
    Inc(numb);
    Result := Interpret_Expression1(str, tl, Result);
    if code_error_occured then
      Exit;
    if tl.tok[Result].kind = 109 then
      Inc(Result)
    else if tl.tok[Result].kind <> 107 then
    begin
      Code_Report_Error(str, tl.tok[Result].pos, 'Symbol , or ) expected.');
      Exit;
    end;
  end;
  if tl.tok[Result].kind = -2 then
    Code_Report_Error(str, tl.tok[Result].pos, 'Symbol ) expected.')
  else if (numb <= 16) and
          ((Code_Function_GetArguments(id) < 0) or (Code_Function_GetArguments(id) = numb)) then
    Inc(Result)
  else
    Code_Report_Error(str, tl.tok[Result].pos, 'Wrong number of arguments to function or script.');
end;

function Interpret_Variable(str: string; var tl: RTokenList2; pos: Integer): Integer;
begin
  Result := pos;
  if tl.tok[Result].kind <> 7 then
  begin
    Code_Report_Error(str, tl.tok[Result].pos, 'Variable name expected.');
    Exit;
  end;
  Inc(Result);
  if tl.tok[Result].kind = 110 then
  begin
    Inc(Result);
    while (tl.tok[Result].kind <> -2) and (tl.tok[Result].kind <> 111) do
    begin
      Result := Interpret_Expression1(str, tl, Result);
      if code_error_occured then
        Exit;
      if tl.tok[Result].kind = 109 then
        Inc(Result)
      else if tl.tok[Result].kind <> 111 then
      begin
        Code_Report_Error(str, tl.tok[Result].pos, 'Symbol , or ] expected.');
        Exit;
      end;
    end;
    if tl.tok[Result].kind = -2 then
      Code_Report_Error(str, tl.tok[Result].pos, 'Symbol ] expected.')
    else
      Inc(Result);
  end;
end;

function Interpret_Term(str: string; var tl: RTokenList2; pos: Integer): Integer;
begin
  Result := pos;
  case tl.tok[pos].kind of
    5:
      Result := pos + 1;
    6:
      Result := Interpret_Function(str, tl, pos);
    7:
      Result := Interpret_Variable(str, tl, pos);
    106:
      begin
        Result := Interpret_Expression1(str, tl, pos + 1);
        if not code_error_occured then
        begin
          if tl.tok[Result].kind <> 107 then
            Code_Report_Error(str, tl.tok[Result].pos, 'Symbol ) expected.');
          Inc(Result);
        end;
      end;
    203, 210, 211, 220:
      Result := Interpret_Variable2(str, tl, pos + 1);
  else
    Code_Report_Error(str, tl.tok[pos].pos, 'Unexpected symbol in expression.');
  end;
end;

function Interpret_Variable2(str: string; var tl: RTokenList2; pos: Integer): Integer;
begin
  Result := Interpret_Term(str, tl, pos);
  while (not code_error_occured) and (tl.tok[Result].kind = 112) do
    Result := Interpret_Variable(str, tl, Result + 1);
end;

function Interpret_Expression1(str: string; var tl: RTokenList2; pos: Integer): Integer;
begin
  Result := Interpret_Variable2(str, tl, pos);
  while (not code_error_occured) and
        (tl.tok[Result].kind in [101, 201, 202, 204..219, 221, 222]) do
    Result := Interpret_Variable2(str, tl, Result + 1);
end;

function Interpret_Assignment(str: string; var tl: RTokenList2; pos: Integer): Integer;
begin
  Result := Interpret_Variable2(str, tl, pos);
  if tl.tok[Result].kind in [101..105, 114..116] then
    Result := Interpret_Expression1(str, tl, Result + 1)
  else
    Code_Report_Error(str, tl.tok[Result].pos, 'Assignment operator expected.');
end;

function Interpret_Var(str: string; var tl: RTokenList2; pos: Integer): Integer;
begin
  Result := pos + 1;
  while tl.tok[Result].kind = 7 do
  begin
    Inc(Result);
    if tl.tok[Result].kind = 109 then
      Inc(Result);
  end;
end;

function Interpret_GlobalVar(str: string; var tl: RTokenList2; pos: Integer): Integer;
begin
  Result := pos + 1;
  while tl.tok[Result].kind = 7 do
  begin
    Inc(Result);
    if tl.tok[Result].kind = 109 then
      Inc(Result);
  end;
end;

function Interpret_Return(str: string; var tl: RTokenList2; pos: Integer): Integer;
begin
  Result := Interpret_Expression1(str, tl, pos + 1);
end;

function Interpret_If(str: string; var tl: RTokenList2; pos: Integer): Integer;
begin
  Result := Interpret_Expression1(str, tl, pos + 1);
  if not code_error_occured then
  begin
    if tl.tok[Result].kind = 14 then
      Inc(Result);
    Result := Interpret_Statement(str, tl, Result);
    if (not code_error_occured) and (tl.tok[Result].kind = 15) then
      Result := Interpret_Statement(str, tl, Result + 1);
  end;
end;

function Interpret_Case(str: string; var tl: RTokenList2; pos: Integer): Integer;
begin
  Result := Interpret_Expression1(str, tl, pos + 1);
  if tl.tok[Result].kind = 113 then
    Inc(Result)
  else
    Code_Report_Error(str, tl.tok[Result].pos, 'Symbol : expected.');
end;

function Interpret_Default(str: string; var tl: RTokenList2; pos: Integer): Integer;
begin
  Result := pos + 1;
  if tl.tok[Result].kind = 113 then
    Inc(Result)
  else
    Code_Report_Error(str, tl.tok[Result].pos, 'Symbol : expected.');
end;

function Interpret_Switch(str: string; var tl: RTokenList2; pos: Integer): Integer;
begin
  Result := Interpret_Expression1(str, tl, pos + 1);
  if not code_error_occured then
  begin
    if tl.tok[Result].kind = 11 then
    begin
      Inc(Result);
      while (tl.tok[Result].kind <> -2) and (tl.tok[Result].kind <> 12) do
      begin
        Result := Interpret_Statement(str, tl, Result);
        if code_error_occured then
          Exit;
      end;
      if tl.tok[Result].kind = 12 then
        Inc(Result)
      else
        Code_Report_Error(str, tl.tok[Result].pos, 'Symbol } expected.');
    end
    else
      Code_Report_Error(str, tl.tok[Result].pos, 'Symbol { expected.');
  end;
end;

function Interpret_With(str: string; var tl: RTokenList2; pos: Integer): Integer;
begin
  Result := Interpret_Expression1(str, tl, pos + 1);
  if not code_error_occured then
  begin
    if tl.tok[Result].kind = 17 then
      Inc(Result);
    Result := Interpret_Statement(str, tl, Result);
  end;
end;

function Interpret_For(str: string; var tl: RTokenList2; pos: Integer): Integer;
begin
  Result := pos + 1;
  if tl.tok[Result].kind = 106 then
  begin
    Result := Interpret_Statement(str, tl, Result + 1);
    if not code_error_occured then
    begin
      if tl.tok[Result].kind = 108 then
        Inc(Result);
      Result := Interpret_Expression1(str, tl, Result);
      if not code_error_occured then
      begin
        if tl.tok[Result].kind = 108 then
          Inc(Result);
        Result := Interpret_Statement(str, tl, Result);
        if not code_error_occured then
        begin
          if tl.tok[Result].kind = 107 then
            Result := Interpret_Statement(str, tl, Result + 1)
          else
            Code_Report_Error(str, tl.tok[Result].pos, 'Symbol ) expected.');
        end;
      end;
    end;
  end
  else
    Code_Report_Error(str, tl.tok[Result].pos, 'Symbol ( expected.');
end;

function Interpret_While(str: string; var tl: RTokenList2; pos: Integer): Integer;
begin
  Result := Interpret_Expression1(str, tl, pos + 1);
  if not code_error_occured then
  begin
    if tl.tok[Result].kind = 17 then
      Inc(Result);
    Result := Interpret_Statement(str, tl, Result);
  end;
end;

function Interpret_Do(str: string; var tl: RTokenList2; pos: Integer): Integer;
begin
  Result := Interpret_Statement(str, tl, pos + 1);
  if not code_error_occured then
  begin
    if tl.tok[Result].kind = 19 then
      Result := Interpret_Expression1(str, tl, Result + 1)
    else
      Code_Report_Error(str, tl.tok[Result].pos, 'Keyword until expected.');
  end;
end;

function Interpret_Repeat(str: string; var tl: RTokenList2; pos: Integer): Integer;
begin
  Result := Interpret_Expression1(str, tl, pos + 1);
  if not code_error_occured then
    Result := Interpret_Statement(str, tl, Result);
end;

function Interpret_Block(str: string; var tl: RTokenList2; pos: Integer): Integer;
begin
  Result := pos + 1;
  while (tl.tok[Result].kind <> -2) and (tl.tok[Result].kind <> 12) do
  begin
    Result := Interpret_Statement(str, tl, Result);
    if code_error_occured then
      Exit;
  end;
  if tl.tok[Result].kind = 12 then
    Inc(Result)
  else
    Code_Report_Error(str, tl.tok[Result].pos, 'Symbol } expected.');
end;

function Interpret_Statement(str: string; var tl: RTokenList2; pos: Integer): Integer;
begin
  Result := pos;
  case tl.tok[pos].kind of
    -2: Code_Report_Error(str, tl.tok[pos].pos, 'Unexpected end of code reached.');
    6:  Result := Interpret_Function(str, tl, pos);
    11: Result := Interpret_Block(str, tl, pos);
    13: Result := Interpret_If(str, tl, pos);
    16: Result := Interpret_While(str, tl, pos);
    17: Result := Interpret_Do(str, tl, pos);
    18: Result := Interpret_For(str, tl, pos);
    20: Result := Interpret_Repeat(str, tl, pos);
    21, 22, 23: Result := pos + 1;
    24: Result := Interpret_With(str, tl, pos);
    25: Result := Interpret_Return(str, tl, pos);
    26: Result := Interpret_Switch(str, tl, pos);
    27: Result := Interpret_Case(str, tl, pos);
    28: Result := Interpret_Default(str, tl, pos);
    29: Result := Interpret_Var(str, tl, pos);
    30: Result := Interpret_GlobalVar(str, tl, pos);
    108: ;
  else
    Result := Interpret_Assignment(str, tl, pos);
  end;
  while tl.tok[Result].kind = 108 do
    Inc(Result);
end;

function Interpret_Program(str: string; var tl: RTokenList2; pos: Integer): Integer;
begin
  Result := pos;
  if tl.tok[Result].kind <> -2 then
  begin
    if tl.tok[Result].kind = 11 then
    begin
      Result := Interpret_Block(str, tl, Result);
      if (not code_error_occured) and (tl.tok[Result].kind <> -2) then
        Code_Report_Error(str, tl.tok[Result].pos, 'Program ends before end of the code.');
    end
    else
    begin
      while (tl.tok[Result].kind <> -2) and (not code_error_occured) do
        Result := Interpret_Statement(str, tl, Result);
    end;
  end;
end;

function Code_Check3_Program(str: string; var tl: RTokenList2): Boolean;
begin
  code_error_occured := False;
  Interpret_Program(str, tl, 0);
  Result := not code_error_occured;
end;

function Code_Check3_Expression(str: string; var tl: RTokenList2): Boolean;
begin
  code_error_occured := False;
  if tl.tok[0].kind = -2 then
    Result := True
  else
  begin
    Interpret_Expression1(str, tl, 0);
    Result := not code_error_occured;
  end;
end;

end.
