unit Support_Various;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Graphics;

function FontToString(fnt: TFont): string;
function StringToFont(str: string): TFont;

implementation

function FontToString(fnt: TFont): string;
var
  sl: TStringList;
begin
  sl := TStringList.Create;
  try
    sl.Add(fnt.Name);
    sl.Add(IntToStr(fnt.Size));
    sl.Add(IntToStr(fnt.Color));
    if fsBold in fnt.Style then
      sl.Add('1')
    else
      sl.Add('0');
    if fsItalic in fnt.Style then
      sl.Add('1')
    else
      sl.Add('0');
    if fsStrikeOut in fnt.Style then
      sl.Add('1')
    else
      sl.Add('0');
    if fsUnderline in fnt.Style then
      sl.Add('1')
    else
      sl.Add('0');
    Result := sl.CommaText;
  finally
    sl.Free;
  end;
end;

function StringToFont(str: string): TFont;
var
  sl: TStringList;
begin
  Result := TFont.Create;
  sl := TStringList.Create;
  try
    sl.CommaText := str;
    if sl.Count >= 1 then
      Result.Name := sl[0];
    if sl.Count >= 2 then
      Result.Size := StrToIntDef(sl[1], Result.Size);
    if sl.Count >= 3 then
      Result.Color := TColor(StrToIntDef(sl[2], Integer(Result.Color)));
    if (sl.Count >= 4) and (sl[3] = '1') then
      Result.Style := Result.Style + [fsBold];
    if (sl.Count >= 5) and (sl[4] = '1') then
      Result.Style := Result.Style + [fsItalic];
    if (sl.Count >= 6) and (sl[5] = '1') then
      Result.Style := Result.Style + [fsStrikeOut];
    if (sl.Count >= 7) and (sl[6] = '1') then
      Result.Style := Result.Style + [fsUnderline];
  finally
    sl.Free;
  end;
end;

end.
