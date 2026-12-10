unit Code_ColorCode;

{$mode delphi}{$H+}

interface

const
  GML_KEYWORD_COUNT = 32;
  GML_KEYWORDS: array[0..GML_KEYWORD_COUNT - 1] of string = (
    'begin',
    'end',
    'if',
    'then',
    'else',
    'while',
    'do',
    'for',
    'break',
    'continue',
    'with',
    'until',
    'repeat',
    'exit',
    'and',
    'or',
    'xor',
    'not',
    'return',
    'mod',
    'div',
    'self',
    'other',
    'all',
    'noone',
    'global',
    'local',
    'switch',
    'case',
    'default',
    'var',
    'globalvar'
  );

function IsGMLKeyword(const s: string): Boolean;

implementation

function IsGMLKeyword(const s: string): Boolean;
var
  i: Integer;
begin
  for i := 0 to GML_KEYWORD_COUNT - 1 do
    if s = GML_KEYWORDS[i] then
    begin
      Result := True;
      Exit;
    end;
  Result := False;
end;

end.
