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
  sl.Free;
end;

function StringToFont(str: string): TFont;
var
  sl: TStringList;
begin
  sl := TStringList.Create;
  sl.CommaText := str;
  Result := TFont.Create;
  Result.Name := sl[0];
  Result.Size := StrToInt(sl[1]);
  Result.Color := StrToInt(sl[2]);
  if sl[3] = '1' then
    Result.Style := Result.Style + [fsBold];
  if sl[4] = '1' then
    Result.Style := Result.Style + [fsItalic];
  if sl[5] = '1' then
    Result.Style := Result.Style + [fsStrikeOut];
  if sl[6] = '1' then
    Result.Style := Result.Style + [fsUnderline];
  sl.Free;
end;

end.
