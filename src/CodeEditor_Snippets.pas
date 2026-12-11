unit CodeEditor_Snippets;

{$mode delphi}{$H+}

interface

uses
  Classes, Menus;

function Snippet_Available: Boolean;
procedure Snippet_Get(numb: Integer; var list: TStringList; indent: Integer;
  var selend, selstart, selline: Integer);
function Snippet_CreateMenu(owner: TComponent; clickEvent: TNotifyEvent): TPopupMenu;

implementation

uses
  SysUtils, Forms;

var
  snippets: TStringList = nil;
  snippet_names: TStringList = nil;

procedure Snippet_Init;
var
  fn, s: string;
  i, p: Integer;
begin
  snippets := TStringList.Create;
  snippet_names := TStringList.Create;
  fn := ExtractFilePath(ParamStr(0)) + 'snippets.txt';
  if FileExists(fn) then
    snippets.LoadFromFile(fn);
  for i := 0 to snippets.Count - 1 do
  begin
    s := snippets[i];
    p := Pos(':', s);
    if p > 0 then
    begin
      snippet_names.Add(Copy(s, 1, p - 1));
      snippets[i] := Copy(s, p + 1, Length(s));
    end
    else
      snippet_names.Add(s);
  end;
end;

function Snippet_Available: Boolean;
begin
  Result := (snippets <> nil) and (snippets.Count > 0);
end;

procedure Snippet_Get(numb: Integer; var list: TStringList; indent: Integer;
  var selend, selstart, selline: Integer);
var
  i, ln: Integer;
  src, s: string;
  foundstart: Boolean;
begin
  list.Clear;
  selline := 0;
  selstart := 0;
  selend := 0;
  if (snippets = nil) or (numb < 0) or (numb >= snippets.Count) then
    Exit;

  src := snippets[numb];
  s := '';
  ln := 0;
  foundstart := False;
  for i := 1 to Length(src) do
  begin
    if src[i] = '#' then
    begin
      list.Add(s);
      s := StringOfChar(' ', indent);
      Inc(ln);
    end
    else if src[i] = '|' then
    begin
      selline := ln;
      if foundstart then
        selend := Length(s)
      else
      begin
        selstart := Length(s);
        foundstart := True;
      end;
    end
    else
      s := s + src[i];
  end;
  list.Add(s);
  if selend < selstart then
    selend := selstart;
end;

function Snippet_CreateMenu(owner: TComponent; clickEvent: TNotifyEvent): TPopupMenu;
var
  i: Integer;
  cap: string;
  item: TMenuItem;
begin
  Result := TPopupMenu.Create(owner);
  if snippets = nil then
    Exit;
  for i := 0 to snippets.Count - 1 do
  begin
    cap := StringReplace(snippet_names[i], '&', '&&', [rfReplaceAll]);
    if Length(cap) > 40 then
      cap := Copy(cap, 1, 40) + ' ...';
    item := TMenuItem.Create(owner);
    item.Caption := cap;
    item.OnClick := clickEvent;
    item.Tag := i;
    Result.Items.Add(item);
  end;
end;

initialization
  Snippet_Init;

finalization
  FreeAndNil(snippets);
  FreeAndNil(snippet_names);

end.
