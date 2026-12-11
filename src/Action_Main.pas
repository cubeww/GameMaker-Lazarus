unit Action_Main;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Graphics, Action_Class;

function Action_Description(act: CAction): string;
function Action_HintText(act: CAction): string;
function Action_HintTextFull(act: CAction): string;
procedure Action_DrawListText(act: CAction; canv: TCanvas; x, y: Integer);
procedure Action_DrawImage(act: CAction; canv: TCanvas; x, y: Integer);

implementation

uses
  StrUtils, Library_Actions, Library_Main,
  Object_Main, Sprite_Main, Sound_Main, Background_Main,
  Path_Main, Script_Main, Room_Main, Font_Main, TimeLine_Main;

function MyStrToInt(str: string): Integer;
begin
  try
    Result := StrToInt(str);
  except
    Result := 0;
  end;
end;

function Action_FinishDescription(act: CAction; str: string; var bold, italic: Boolean): string;
var
  def: CActionDefinition;
  i, j, k, val: Integer;
  s, mstr: string;
  items: array[0..64] of string;
begin
  Result := str;
  bold := False;
  if Pos('@FB', Result) > 0 then
  begin
    bold := True;
    Result := StringReplace(Result, '@FB', '', [rfReplaceAll]);
  end;
  italic := False;
  if Pos('@FI', Result) > 0 then
  begin
    italic := True;
    Result := StringReplace(Result, '@FI', '', [rfReplaceAll]);
  end;
  Result := StringReplace(Result, '#', #13, [rfReplaceAll]);
  if act.relative then
    Result := StringReplace(Result, '@r', 'relative ', [rfReplaceAll])
  else
    Result := StringReplace(Result, '@r', '', [rfReplaceAll]);
  if act.appliesto = -1 then
    Result := StringReplace(Result, '@w', '', [rfReplaceAll])
  else if act.appliesto = -2 then
    Result := StringReplace(Result, '@w', 'for other object: ', [rfReplaceAll])
  else
    Result := StringReplace(Result, '@w', 'for all ' + Object_Name(act.appliesto) + ': ', [rfReplaceAll]);
  if Pos('@N', Result) > 0 then
  begin
    if act.isnot then
      Result := StringReplace(Result, '@N', 'not ', [rfReplaceAll])
    else
      Result := StringReplace(Result, '@N', '', [rfReplaceAll]);
  end;
  def := Library_FindAction(act.libid, act.actid);
  if def = nil then
    Exit;
  for i := 0 to 7 do
  begin
    if Pos('@' + IntToStr(i), Result) > 0 then
    begin
      val := 0;
      if (def.ArgumentKind[i] <> ARG_EXPR) and
         (def.ArgumentKind[i] <> ARG_STRING) and
         (def.ArgumentKind[i] <> ARG_BOTH) and
         (def.ArgumentKind[i] <> ARG_FONTSTR) then
        val := MyStrToInt(act.value[i]);
      s := '';
      case def.ArgumentKind[i] of
        ARG_EXPR,
        ARG_STRING,
        ARG_BOTH,
        ARG_COLOR,
        ARG_FONTSTR:
          s := act.value[i];
        ARG_BOOL:
          if val > 0 then
            s := 'true'
          else
            s := 'false';
        ARG_MENU:
          begin
            mstr := def.ArgumentMenu[i];
            for j := 0 to 64 do
              items[j] := '';
            j := 0;
            for k := 1 to Length(mstr) do
            begin
              if mstr[k] = '|' then
              begin
                if j < 64 then
                  Inc(j);
              end
              else
                items[j] := items[j] + mstr[k];
            end;
            if (val >= 0) and (val <= 64) then
              s := items[val]
            else
              s := '';
          end;
        ARG_SPRITE:
          s := Sprite_Name(val);
        ARG_SOUND:
          s := Sound_Name(val);
        ARG_BACKGROUND:
          s := Background_Name(val);
        ARG_PATH:
          s := Path_Name(val);
        ARG_SCRIPT:
          s := Script_Name(val);
        ARG_OBJECT:
          s := Object_Name(val);
        ARG_ROOM:
          s := Room_Name(val);
        ARG_FONT:
          s := Font_Name(val);
        ARG_TIMELINE:
          s := TimeLine_Name(val);
      end;
      Result := StringReplace(Result, '@' + IntToStr(i), s, [rfReplaceAll]);
    end;
  end;
  Result := StringReplace(Result, #9, '    ', [rfReplaceAll]);
end;

function Action_Description(act: CAction): string;
var
  def: CActionDefinition;
begin
  def := Library_FindAction(act.libid, act.actid);
  if def <> nil then
    Result := def.description
  else
    Result := 'Unknown Action';
end;

procedure SplitString(sl: TStrings; const str, delim: string);
var
  s: string;
  p: Integer;
begin
  s := str + delim;
  sl.BeginUpdate;
  try
    sl.Clear;
    while Length(s) > 0 do
    begin
      p := Pos(delim, s);
      if p <= 0 then
        Break;
      sl.Add(Copy(s, 1, p - 1));
      s := Copy(s, p + Length(delim), Length(s));
    end;
  finally
    sl.EndUpdate;
  end;
end;

function Action_HintText(act: CAction): string;
var
  def: CActionDefinition;
  b, it: Boolean;
  sl: TStringList;
begin
  def := Library_FindAction(act.libid, act.actid);
  if def = nil then
    Result := 'Unknown Action'
  else
  begin
    Result := Action_FinishDescription(act, def.hinttext, b, it);
    sl := TStringList.Create;
    try
      SplitString(sl, Result, #13#10);
      while sl.Count > 15 do
        sl.Delete(15);
      Result := sl.Text;
    finally
      sl.Free;
    end;
  end;
end;

function Action_HintTextFull(act: CAction): string;
var
  def: CActionDefinition;
  b, it: Boolean;
begin
  def := Library_FindAction(act.libid, act.actid);
  if def = nil then
    Result := 'Unknown Action'
  else
    Result := Action_FinishDescription(act, def.hinttext, b, it);
end;

procedure Action_DrawImage(act: CAction; canv: TCanvas; x, y: Integer);
var
  def: CActionDefinition;
begin
  def := Library_FindAction(act.libid, act.actid);
  if (def <> nil) and (def.imagelist <> nil) then
    def.imagelist.Draw(canv, x, y, def.imageindex);
end;

procedure Action_DrawListText(act: CAction; canv: TCanvas; x, y: Integer);
var
  def: CActionDefinition;
  str, codeStr: string;
  b, it: Boolean;
  p: Integer;
begin
  b := False;
  it := False;
  def := Library_FindAction(act.libid, act.actid);
  if def = nil then
    str := 'Unknown Action'
  else
  begin
    str := Action_FinishDescription(act, def.listtext, b, it);
    // GM 8.1: display first-line /// doc-comment for Execute Code actions
    if def.name = 'Code' then
    begin
      codeStr := act.value[0];
      if LeftStr(codeStr, 3) = '///' then
      begin
        p := Pos(#13, codeStr);
        if p <= 0 then
          p := Pos(#10, codeStr);
        if p > 0 then
          str := LeftStr(codeStr, p - 1)
        else
          str := codeStr;
        str := Trim(RightStr(str, Length(str) - 3));
      end;
    end;
  end;
  canv.Font.Style := [];
  if b then
    canv.Font.Style := canv.Font.Style + [fsBold];
  if it then
    canv.Font.Style := canv.Font.Style + [fsItalic];
  canv.TextOut(x, y, str);
end;

end.
