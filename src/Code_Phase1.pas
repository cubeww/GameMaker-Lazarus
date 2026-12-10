unit Code_Phase1;

{$mode delphi}{$H+}

interface

type
  RToken1 = record
    kind: Integer;
    str: string;
    pos: Integer;
  end;

  RTokenList1 = record
    numb: Integer;
    tok: array of RToken1;
  end;

function Code_Check1(str: string; var tl: RTokenList1): Boolean;

implementation

uses
  Code_Check;

function Token_Empty: RToken1;
begin
  Result.kind := -1;
  Result.str := '';
  Result.pos := 0;
end;

function Token_Create(kind: Integer; str: string; pos: Integer): RToken1;
begin
  Result.kind := kind;
  Result.str := str;
  Result.pos := pos;
end;

function Next_Value(var str: string; var pos: Integer): RToken1;
var
  p: Integer;
  s: string;
  hasdot, ishex, done: Boolean;
begin
  p := pos;
  hasdot := False;
  s := '';
  ishex := str[pos] = '$';
  if str[pos] = '$' then
  begin
    s := s + '$';
    Inc(pos);
    hasdot := True;
  end;
  while pos <= Length(str) do
  begin
    done := True;
    if (not hasdot) and (str[pos] = '.') then
      done := False;
    if ishex and (str[pos] >= 'A') and (str[pos] <= 'F') then
      done := False;
    if ishex and (str[pos] >= 'a') and (str[pos] <= 'f') then
      done := False;
    if (str[pos] >= '0') and (str[pos] <= '9') then
      done := False;
    if done then
      Break;
    s := s + str[pos];
    Inc(pos);
  end;
  Result := Token_Create(1, s, p);
end;

function Next_String(var str: string; var pos: Integer): RToken1;
var
  p: Integer;
  ch: Char;
  s: string;
begin
  p := pos;
  ch := str[pos];
  s := '';
  Inc(pos);
  while (pos <= Length(str)) and (str[pos] <> ch) do
  begin
    s := s + str[pos];
    Inc(pos);
  end;
  if pos <= Length(str) then
    Inc(pos);
  Result := Token_Create(2, s, p);
end;

function Next_Name(var str: string; var pos: Integer): RToken1;
var
  p: Integer;
  s: string;
begin
  Result := Token_Empty;
  s := '';
  p := pos;
  repeat
    s := s + str[pos];
    Inc(pos);
  until (pos > Length(str)) or not (
    ((str[pos] >= 'a') and (str[pos] <= 'z')) or
    ((str[pos] >= 'A') and (str[pos] <= 'Z')) or
    ((str[pos] >= '0') and (str[pos] <= '9')) or
    (str[pos] = '_')
  );
  if s = 'begin' then Result := Token_Create(11, s, p)
  else if s = 'end' then Result := Token_Create(12, s, p)
  else if s = 'if' then Result := Token_Create(13, s, p)
  else if s = 'then' then Result := Token_Create(14, s, p)
  else if s = 'else' then Result := Token_Create(15, s, p)
  else if s = 'while' then Result := Token_Create(16, s, p)
  else if s = 'do' then Result := Token_Create(17, s, p)
  else if s = 'for' then Result := Token_Create(18, s, p)
  else if s = 'with' then Result := Token_Create(24, s, p)
  else if s = 'until' then Result := Token_Create(19, s, p)
  else if s = 'repeat' then Result := Token_Create(20, s, p)
  else if s = 'exit' then Result := Token_Create(21, s, p)
  else if s = 'return' then Result := Token_Create(25, s, p)
  else if s = 'break' then Result := Token_Create(22, s, p)
  else if s = 'continue' then Result := Token_Create(23, s, p)
  else if s = 'switch' then Result := Token_Create(26, s, p)
  else if s = 'case' then Result := Token_Create(27, s, p)
  else if s = 'default' then Result := Token_Create(28, s, p)
  else if s = 'and' then Result := Token_Create(201, s, p)
  else if s = 'or' then Result := Token_Create(202, s, p)
  else if s = 'not' then Result := Token_Create(203, s, p)
  else if s = 'div' then Result := Token_Create(214, s, p)
  else if s = 'mod' then Result := Token_Create(215, s, p)
  else if s = 'xor' then Result := Token_Create(216, s, p)
  else if s = 'var' then Result := Token_Create(29, s, p)
  else if s = 'globalvar' then Result := Token_Create(30, s, p)
  else Result := Token_Create(0, s, p);
end;

function Next_Double(var str: string; var pos: Integer): RToken1;
var
  s: string;
begin
  Result := Token_Empty;
  if pos < Length(str) then
  begin
    s := str[pos] + str[pos + 1];
    if s = ':=' then Result := Token_Create(101, s, pos)
    else if s = '+=' then Result := Token_Create(102, s, pos)
    else if s = '-=' then Result := Token_Create(103, s, pos)
    else if s = '*=' then Result := Token_Create(104, s, pos)
    else if s = '/=' then Result := Token_Create(105, s, pos)
    else if s = '&&' then Result := Token_Create(201, s, pos)
    else if s = '||' then Result := Token_Create(202, s, pos)
    else if s = '<=' then Result := Token_Create(205, s, pos)
    else if s = '==' then Result := Token_Create(206, s, pos)
    else if (s = '!=') or (s = '<>') then Result := Token_Create(207, s, pos)
    else if s = '>=' then Result := Token_Create(208, s, pos)
    else if s = '|=' then Result := Token_Create(114, s, pos)
    else if s = '&=' then Result := Token_Create(115, s, pos)
    else if s = '^=' then Result := Token_Create(116, s, pos)
    else if s = '<<' then Result := Token_Create(221, s, pos)
    else if s = '>>' then Result := Token_Create(222, s, pos)
    else if s = '^^' then Result := Token_Create(216, s, pos);
  end;
end;

function Next_Single(var str: string; var pos: Integer): RToken1;
begin
  Result := Token_Empty;
  case str[pos] of
    '{': Result := Token_Create(11, '{', pos);
    '}': Result := Token_Create(12, '}', pos);
    '=': Result := Token_Create(101, '=', pos);
    '(': Result := Token_Create(106, '(', pos);
    ')': Result := Token_Create(107, ')', pos);
    '[': Result := Token_Create(110, '[', pos);
    ']': Result := Token_Create(111, ']', pos);
    ';': Result := Token_Create(108, ';', pos);
    ':': Result := Token_Create(113, ':', pos);
    ',': Result := Token_Create(109, ',', pos);
    '<': Result := Token_Create(204, '<', pos);
    '>': Result := Token_Create(209, '>', pos);
    '+': Result := Token_Create(210, '+', pos);
    '-': Result := Token_Create(211, '-', pos);
    '*': Result := Token_Create(212, '*', pos);
    '/': Result := Token_Create(213, '/', pos);
    '!': Result := Token_Create(203, '!', pos);
    '.': Result := Token_Create(112, '.', pos);
    '|': Result := Token_Create(217, '|', pos);
    '&': Result := Token_Create(218, '&', pos);
    '^': Result := Token_Create(219, '^', pos);
    '~': Result := Token_Create(220, '~', pos);
  end;
end;

function Next_Token(var str: string; var pos: Integer): RToken1;
begin
  while (pos <= Length(str)) and (str[pos] <= ' ') do
    Inc(pos);
  if pos > Length(str) then
  begin
    Result := Token_Create(-2, '', pos);
    Exit;
  end;
  if (pos < Length(str)) and (str[pos] = '/') and (str[pos + 1] = '/') then
  begin
    while (pos <= Length(str)) and (str[pos] <> #13) and (str[pos] <> #10) do
      Inc(pos);
    Inc(pos);
    Result := Next_Token(str, pos);
  end
  else if (pos < Length(str)) and (str[pos] = '/') and (str[pos + 1] = '*') then
  begin
    while (pos < Length(str)) and not ((str[pos] = '*') and (str[pos + 1] = '/')) do
      Inc(pos);
    Inc(pos, 2);
    Result := Next_Token(str, pos);
  end
  else if (str[pos] = '_') or
          ((str[pos] >= 'a') and (str[pos] <= 'z')) or
          ((str[pos] >= 'A') and (str[pos] <= 'Z')) then
    Result := Next_Name(str, pos)
  else if ((str[pos] >= '0') and (str[pos] <= '9')) or (str[pos] = '$') then
    Result := Next_Value(str, pos)
  else if (pos < Length(str)) and (str[pos] = '.') and (str[pos + 1] >= '0') and (str[pos + 1] <= '9') then
    Result := Next_Value(str, pos)
  else if (str[pos] = '''') or (str[pos] = '"') then
    Result := Next_String(str, pos)
  else
  begin
    Result := Next_Double(str, pos);
    if Result.kind = -1 then
    begin
      Result := Next_Single(str, pos);
      if Result.kind = -1 then
        Result := Token_Create(-1, '', pos);
      Inc(pos);
    end
    else
      Inc(pos, 2);
  end;
end;

function Code_Check1(str: string; var tl: RTokenList1): Boolean;
var
  str2: string;
  pos: Integer;
begin
  Result := False;
  code_error_occured := False;
  tl.numb := 0;
  SetLength(tl.tok, 1);
  pos := 1;
  str2 := str + '   ';
  repeat
    if Length(tl.tok) <= tl.numb then
      SetLength(tl.tok, tl.numb + 3);
    Inc(tl.numb);
    tl.tok[tl.numb - 1] := Next_Token(str2, pos);
    if tl.tok[tl.numb - 1].kind = -1 then
    begin
      Code_Report_Error(str, tl.tok[tl.numb - 1].pos, 'Unexpected symbol.');
      Exit;
    end;
  until tl.tok[tl.numb - 1].kind = -2;
  Result := True;
end;

end.
