unit Support_Menu;

{$mode delphi}{$H+}

interface

uses
  Windows, Classes, SysUtils, Menus, Controls, Forms;

function Support_PopupMenu(str: string): Integer;
function Support_PopupMenu2(numb: Integer; strs: array of string): Integer;

implementation

type
  CCallBack = class
  public
    procedure Click(Sender: TObject);
  end;

var
  theitem: Integer;
  cb: CCallBack;
  popupmenu: TPopupMenu = nil;

procedure CCallBack.Click(Sender: TObject);
begin
  theitem := TMenuItem(Sender).Tag;
end;

function Support_PopupMenu(str: string): Integer;
var
  item: TMenuItem;
  i, cnt: Integer;
  s: string;
  msg: TMsg;
begin
  if cb = nil then
    cb := CCallBack.Create;
  if popupmenu = nil then
    popupmenu := TPopupMenu.Create(nil)
  else
    popupmenu.Items.Clear;
  try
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
      item := TMenuItem.Create(popupmenu.Items);
      item.Caption := s;
      if s <> '-' then
      begin
        item.Tag := cnt;
        item.OnClick := cb.Click;
        Inc(cnt);
      end;
      popupmenu.Items.Add(item);
      Inc(i);
    end;
    theitem := -100;
    popupmenu.PopUp(Mouse.CursorPos.X, Mouse.CursorPos.Y);
    while Windows.PeekMessageW(msg, 0, WM_COMMAND, WM_COMMAND, PM_REMOVE) do
    begin
      Windows.TranslateMessage(@msg);
      Windows.DispatchMessageW(@msg);
    end;
    Result := theitem;
  finally
    popupmenu.Items.Clear;
  end;
end;

function Support_PopupMenu2(numb: Integer; strs: array of string): Integer;
var
  s: string;
  i: Integer;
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

initialization
  cb := CCallBack.Create;

finalization
  FreeAndNil(popupmenu);
  FreeAndNil(cb);

end.
