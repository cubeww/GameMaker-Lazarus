unit Support_TextProcessing;

{$mode delphi}{$H+}

interface

function IsNameChar(ch: Char): Boolean;

implementation

function IsNameChar(ch: Char): Boolean;
begin
  Result := ((ch >= 'a') and (ch <= 'z')) or
            ((ch >= 'A') and (ch <= 'Z')) or
            ((ch >= '0') and (ch <= '9')) or
            (ch = '_');
end;

end.
