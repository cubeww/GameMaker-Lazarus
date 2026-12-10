unit Code_Phase2;

{$mode delphi}{$H+}

interface

uses
  Code_Phase1;

type
  RToken2 = record
    kind: Integer;
    numb: Integer;
    pos: Integer;
  end;

  RTokenList2 = record
    numb: Integer;
    tok: array of RToken2;
  end;

function Code_Check2(str: string; var tl1: RTokenList1; var tl2: RTokenList2): Boolean;

implementation

uses
  Code_Check, Code_Constant, Code_Function;

function CreateNormalToken(str: string; t: RToken1): RToken2;
begin
  Result.kind := t.kind;
  Result.pos := t.pos;
end;

function CreateFunctionToken(str: string; t: RToken1): RToken2;
var
  id: Integer;
begin
  if Code_Function_Find(t.str, id) then
  begin
    Result.kind := 6;
    Result.numb := id;
  end
  else
  begin
    Code_Report_Error(str, t.pos, 'Unknown function or script: ' + t.str);
    Result.kind := -1;
  end;
  Result.pos := t.pos;
end;

function CreateNameToken(str: string; t: RToken1): RToken2;
begin
  if Code_Constant_Find(t.str) then
    Result.kind := 5
  else
    Result.kind := 7;
  Result.numb := 0;
  Result.pos := t.pos;
end;

function CreateValueToken(str: string; t: RToken1): RToken2;
begin
  Result.kind := 5;
  Result.pos := t.pos;
end;

function CreateStringToken(str: string; t: RToken1): RToken2;
begin
  Result.kind := 5;
  Result.pos := t.pos;
end;

function Code_Check2(str: string; var tl1: RTokenList1; var tl2: RTokenList2): Boolean;
var
  i: Integer;
begin
  code_error_occured := False;
  Result := False;
  tl2.numb := tl1.numb;
  SetLength(tl2.tok, Length(tl1.tok));
  for i := 0 to tl1.numb - 1 do
  begin
    if (tl1.tok[i].kind = 0) and (tl1.tok[i + 1].kind = 106) then
      tl2.tok[i] := CreateFunctionToken(str, tl1.tok[i])
    else if tl1.tok[i].kind = 0 then
      tl2.tok[i] := CreateNameToken(str, tl1.tok[i])
    else if tl1.tok[i].kind = 1 then
      tl2.tok[i] := CreateValueToken(str, tl1.tok[i])
    else if tl1.tok[i].kind = 2 then
      tl2.tok[i] := CreateStringToken(str, tl1.tok[i])
    else
      tl2.tok[i] := CreateNormalToken(str, tl1.tok[i]);
    if code_error_occured then
      Exit;
  end;
  Result := True;
end;

end.
