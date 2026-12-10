{$mode delphi}{$H+}

unit Support_Menu;

interface

uses
  Classes, SysUtils, Menus, Controls, Forms;

function Support_PopupMenu(str: string): integer;
function Support_PopupMenu2(numb: integer; strs: array of string): integer;

implementation

type
  CCallBack = class
  public
    procedure Click(Sender: TObject);
  end;

var
  theitem: integer;
  cb: CCallBack;

procedure CCallBack.Click(Sender: TObject);
begin
  theitem := TMenuItem(Sender).Tag;
end;

function Support_PopupMenu(str: string): integer;
var
  menu: TPopupMenu;
  item: TMenuItem;
  i, cnt: integer;
  s: string;
begin
  menu := TPopupMenu.Create(nil);
  i := 1;
  cnt := 0;
  while i <= Length(str) do
  begin
    s := '';
    while (i <= Length(str)) and (str[i] <> '|') do
    begin
      s := s + str[i];
      Inc(i);
    end;
    item := TMenuItem.Create(menu.Items);
    item.Caption := s;
    if s <> '-' then
    begin
      item.Tag := cnt;
      item.OnClick := cb.Click;
      Inc(cnt);
    end;
    menu.Items.Add(item);
    Inc(i);
  end;
  theitem := -100;
  menu.PopUp(Mouse.CursorPos.X, Mouse.CursorPos.Y);
  Application.ProcessMessages;
  menu.Free;
  Result := theitem;
end;

function Support_PopupMenu2(numb: integer; strs: array of string): integer;
var
  s: string;
  i: integer;
begin
  if numb <= 0 then
  begin
    Result := -100;
    Exit;
  end;
  s := strs[0];
  for i := 1 to numb - 1 do
    s := s + '|' + strs[i];
  Result := Support_PopupMenu(s);
end;

end.
