unit Resource_Tree;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, ComCtrls, Menus,
  Support_Stream;

type
  CResource = class(TObject)
  public
    rtype: Integer;
    rkind: Integer;
    rindex: Integer;
  end;

var
  ResourceTree_Changed: Boolean = False;
  ObjectRoot: TTreeNode;
  SpriteRoot: TTreeNode;
  SoundRoot: TTreeNode;
  RoomRoot: TTreeNode;
  BackgroundRoot: TTreeNode;
  PathRoot: TTreeNode;
  ScriptRoot: TTreeNode;
  FontRoot: TTreeNode;
  TimeLineRoot: TTreeNode;
  HelpNode: TTreeNode;
  OptionsNode: TTreeNode;
  ExtensionsNode: TTreeNode;

procedure ResourceTree_Repaint;
function ResourceTree_ShowPopupMenuSpecial(kind: Integer; noname: string;
  ev: TNotifyEvent; draw: TMenuDrawItemEvent = nil;
  meas: TMenuMeasureItemEvent = nil): Integer;
function ResourceTree_ShowPopupMenu(kind: Integer; noname: string): Integer;
function ResourceTree_ImageIndex(node: TTreeNode): Integer;
function ResourceTree_Type(node: TTreeNode): Integer;
function ResourceTree_Kind(node: TTreeNode): Integer;
function ResourceTree_Index(node: TTreeNode): Integer;
function ResourceTree_AddGroup(parent: TTreeNode; name: string): TTreeNode;
function ResourceTree_Add(node: TTreeNode; rtype, rkind: Integer): TTreeNode;
function ResourceTree_Duplicate(node: TTreeNode): TTreeNode;
procedure ResourceTree_Delete(node: TTreeNode);
procedure ResourceTree_Properties(node: TTreeNode);
procedure ResourceTree_ChangeName(node: TTreeNode; name: string);
procedure ResourceTree_Init;
function ResourceTree_Load(str: CStream): Boolean;
function ResourceTree_Merge(name: string; str: CStream;
  dsound, dsprite, dback, dpath, dscript, dobj, droom, dfont, dtime: Integer): Boolean;
function ResourceTree_Save(str: CStream; exe: Boolean): Boolean;
procedure ResourceTree_Collapse;
procedure ResourceTree_Expand;
function ResourceTree_SavePaths(str: CStream; kind: Integer): Boolean;
function ResourceTree_AddPath(path: string; kind: Integer): TTreeNode;

implementation

uses
  Windows, Forms, Controls, Dialogs,
  Maker_Form, Maker_Preferences, Resource_Icon,
  Object_Main, Sprite_Main, Sound_Main, Room_Main, Background_Main,
  Path_Main, Script_Main, Font_Main, TimeLine_Main,
  Help_Main, Option_Main, Extension_Main;

type
  CCallBack = class(TObject)
  public
    procedure Click(Sender: TObject);
  end;

var
  thetree: TTreeView;
  hiddentree: TTreeView;
  theitem: Integer;
  cb: CCallBack;
  popupmenu: TPopupMenu = nil;
  savelist: array[0..10000] of Integer;
  savenumb: Integer;

procedure ResourceTree_Repaint;
begin
  if thetree <> nil then
    thetree.Repaint;
end;

procedure CCallBack.Click(Sender: TObject);
begin
  theitem := TMenuItem(Sender).Tag;
end;

procedure AddToMenuItems(items: TMenuItem; node: TTreeNode; spec: Boolean;
  ev: TNotifyEvent; draw: TMenuDrawItemEvent; meas: TMenuMeasureItemEvent);
var
  mi: TMenuItem;
  i: Integer;
begin
  mi := TMenuItem.Create(items);
  mi.Caption := node.Text;
  mi.ImageIndex := ResourceTree_ImageIndex(node);
  if mi.ImageIndex = 2 then
    mi.ImageIndex := 1
  else if mi.ImageIndex = 0 then
    mi.ImageIndex := -1;
  mi.Tag := CResource(node.Data).rindex;
  if CResource(node.Data).rtype <> 2 then
    mi.OnClick := cb.Click;
  if spec then
  begin
    if CResource(node.Data).rtype <> 2 then
      mi.OnClick := ev;
    if Assigned(draw) then
      mi.OnDrawItem := draw;
    if Assigned(meas) then
      mi.OnMeasureItem := meas;
  end;
  items.Add(mi);
  if CResource(node.Data).rtype = 2 then
  begin
    mi.Tag := -1;
    for i := 0 to node.Count - 1 do
      AddToMenuItems(mi, node.Items[i], spec, ev, draw, meas);
  end;
end;

function CreateMenu(kind: Integer; noname: string; spec: Boolean;
  ev: TNotifyEvent; draw: TMenuDrawItemEvent;
  meas: TMenuMeasureItemEvent): TPopupMenu;
var
  mi: TMenuItem;
  root: TTreeNode;
  i: Integer;
begin
  if popupmenu = nil then
    popupmenu := TPopupMenu.Create(nil)
  else
    popupmenu.Items.Clear;
  Result := popupmenu;
  Result.Images := Resource_Icons;
  if noname <> '' then
  begin
    mi := TMenuItem.Create(Result.Items);
    mi.Caption := noname;
    mi.ImageIndex := -1;
    mi.Tag := -1;
    mi.OnClick := cb.Click;
    if spec then
    begin
      mi.OnClick := ev;
      if Assigned(draw) then
        mi.OnDrawItem := draw;
      if Assigned(meas) then
        mi.OnMeasureItem := meas;
    end;
    Result.Items.Add(mi);
  end;
  root := nil;
  case kind of
    1: root := ObjectRoot;
    2: root := SpriteRoot;
    3: root := SoundRoot;
    4: root := RoomRoot;
    6: root := BackgroundRoot;
    7: root := ScriptRoot;
    8: root := PathRoot;
    9: root := FontRoot;
    12: root := TimeLineRoot;
  end;
  if root <> nil then
    for i := 0 to root.Count - 1 do
      AddToMenuItems(Result.Items, root.Items[i], spec, ev, draw, meas);
end;

procedure DrainPopupCommand;
var
  msg: TMsg;
begin
  while Windows.PeekMessageW(msg, 0, WM_COMMAND, WM_COMMAND, PM_REMOVE) do
  begin
    Windows.TranslateMessage(@msg);
    Windows.DispatchMessageW(@msg);
  end;
end;

function ResourceTree_ShowPopupMenuSpecial(kind: Integer; noname: string;
  ev: TNotifyEvent; draw: TMenuDrawItemEvent;
  meas: TMenuMeasureItemEvent): Integer;
var
  pm: TPopupMenu;
begin
  theitem := -100;
  pm := CreateMenu(kind, noname, True, ev, draw, meas);
  pm.Popup(Mouse.CursorPos.X, Mouse.CursorPos.Y);
  DrainPopupCommand;
  pm.Items.Clear;
  Result := theitem;
end;

function ResourceTree_ShowPopupMenu(kind: Integer; noname: string): Integer;
var
  pm: TPopupMenu;
begin
  theitem := -100;
  pm := CreateMenu(kind, noname, False, nil, nil, nil);
  pm.Popup(Mouse.CursorPos.X, Mouse.CursorPos.Y);
  DrainPopupCommand;
  pm.Items.Clear;
  Result := theitem;
end;

procedure CreateSaveList(node: TTreeNode);
var
  i: Integer;
begin
  if CResource(node.Data).rtype = 3 then
  begin
    if savenumb <= High(savelist) then
    begin
      savelist[savenumb] := CResource(node.Data).rindex;
      Inc(savenumb);
    end;
  end
  else
  begin
    for i := 0 to node.Count - 1 do
      CreateSaveList(node.Items[i]);
  end;
end;

procedure SaveAsList(str: CStream; node: TTreeNode);
var
  i: Integer;
begin
  savenumb := 0;
  if node <> nil then
    CreateSaveList(node);
  str.WriteInteger(savenumb);
  for i := 0 to savenumb - 1 do
    str.WriteInteger(savelist[i]);
end;

procedure LoadAsList(str: CStream);
var
  n, i: Integer;
begin
  n := str.ReadInteger;
  for i := 0 to n - 1 do
    str.ReadInteger;
end;

procedure SaveResourceTree(str: CStream; node: TTreeNode);
var
  i: Integer;
begin
  str.WriteInteger(CResource(node.Data).rtype);
  str.WriteInteger(CResource(node.Data).rkind);
  str.WriteInteger(CResource(node.Data).rindex);
  str.WriteString(node.Text);
  str.WriteInteger(node.Count);
  for i := 0 to node.Count - 1 do
    SaveResourceTree(str, node.Items[i]);
end;

function LoadResourceTree(str: CStream; parent: TTreeNode): TTreeNode;
var
  res: CResource;
  n, i: Integer;
  s: string;
begin
  res := CResource.Create;
  res.rtype := str.ReadInteger;
  res.rkind := str.ReadInteger;
  res.rindex := str.ReadInteger;
  s := str.ReadString;
  Result := thetree.Items.AddChild(parent, s);
  Result.Data := res;
  Result.ImageIndex := 0;
  Result.SelectedIndex := 0;
  n := str.ReadInteger;
  for i := 0 to n - 1 do
    LoadResourceTree(str, Result);
end;

function LoadRootResourceTree(str: CStream; vis: Boolean): TTreeNode;
var
  res: CResource;
  n, i: Integer;
  s: string;
begin
  res := CResource.Create;
  res.rtype := str.ReadInteger;
  res.rkind := str.ReadInteger;
  res.rindex := str.ReadInteger;
  s := str.ReadString;
  if vis then
    Result := thetree.Items.AddChild(nil, s)
  else
    Result := hiddentree.Items.AddChild(nil, s);
  Result.Data := res;
  Result.ImageIndex := 1;
  n := str.ReadInteger;
  for i := 0 to n - 1 do
    LoadResourceTree(str, Result);
end;

function MergeResourceTree(str: CStream; parent: TTreeNode;
  delta: Integer): TTreeNode;
var
  res: CResource;
  n, i: Integer;
  s: string;
begin
  res := CResource.Create;
  res.rtype := str.ReadInteger;
  if res.rtype = 1 then
    res.rtype := 2;
  res.rkind := str.ReadInteger;
  res.rindex := str.ReadInteger + delta;
  s := str.ReadString;
  Result := thetree.Items.AddChild(parent, s);
  Result.Data := res;
  Result.ImageIndex := 0;
  Result.SelectedIndex := 0;
  n := str.ReadInteger;
  for i := 0 to n - 1 do
    MergeResourceTree(str, Result, delta);
end;

function CreateResource(str: string; rtype, rkind, rindex: Integer): TTreeNode;
var
  res: CResource;
begin
  res := CResource.Create;
  res.rtype := rtype;
  res.rkind := rkind;
  res.rindex := rindex;
  Result := thetree.Items.Add(nil, str);
  Result.Data := res;
  Result.ImageIndex := 0;
  Result.SelectedIndex := 0;
end;

function CreateRootResource(str: string; rtype, rkind, rindex: Integer;
  vis: Boolean): TTreeNode;
var
  res: CResource;
begin
  res := CResource.Create;
  res.rtype := rtype;
  res.rkind := rkind;
  res.rindex := rindex;
  if vis then
    Result := thetree.Items.Add(nil, str)
  else
    Result := hiddentree.Items.Add(nil, str);
  Result.Data := res;
  Result.ImageIndex := 1;
end;

procedure CollapseNode(node: TTreeNode);
var
  i: Integer;
begin
  if node = nil then
    Exit;
  for i := 0 to node.Count - 1 do
    CollapseNode(node.Items[i]);
  node.Collapse(False);
end;

function ResourceTree_ImageIndex(node: TTreeNode): Integer;
var
  rt, rk, ri: Integer;
begin
  rt := ResourceTree_Type(node);
  rk := ResourceTree_Kind(node);
  ri := ResourceTree_Index(node);
  Result := -1;
  case rt of
    1, 2:
      if node.Expanded and node.HasChildren then
        Result := 2
      else
        Result := 1;
    3:
      case rk of
        1: Result := Object_ImageIndex(ri);
        2: Result := Sprite_ImageIndex(ri);
        3: Result := Sound_ImageIndex(ri);
        4: Result := Room_ImageIndex(ri);
        6: Result := Background_ImageIndex(ri);
        7: Result := Script_ImageIndex(ri);
        8: Result := Path_ImageIndex(ri);
        9: Result := Font_ImageIndex(ri);
        10: Result := 12;
        11: Result := 13;
        12: Result := TimeLine_ImageIndex(ri);
        13: Result := 20;
      end;
  end;
end;

function ResourceTree_Type(node: TTreeNode): Integer;
begin
  if (node <> nil) and (node.Data <> nil) then
    Result := CResource(node.Data).rtype
  else
    Result := -1;
end;

function ResourceTree_Kind(node: TTreeNode): Integer;
begin
  if (node <> nil) and (node.Data <> nil) then
    Result := CResource(node.Data).rkind
  else
    Result := -1;
end;

function ResourceTree_Index(node: TTreeNode): Integer;
begin
  if (node <> nil) and (node.Data <> nil) then
    Result := CResource(node.Data).rindex
  else
    Result := -1;
end;

function ResourceTree_AddGroup(parent: TTreeNode; name: string): TTreeNode;
var
  rk, rt: Integer;
begin
  rk := ResourceTree_Kind(parent);
  Result := CreateResource(name, 2, rk, 0);
  rt := ResourceTree_Type(parent);
  if (rt = 1) or (rt = 2) then
    Result.MoveTo(parent, naAddChild)
  else
    Result.MoveTo(parent, naInsert);
  Result.MakeVisible;
  thetree.Selected := Result;
  ResourceTree_Changed := True;
end;

function ResourceTree_Add(node: TTreeNode; rtype, rkind: Integer): TTreeNode;
var
  str: string;
  ind, rt: Integer;
begin
  Result := nil;
  case rtype of
    1:
      begin
        ShowMessage('Internal Error: Cannot add root resources.');
        Exit;
      end;
    2:
      begin
        str := 'group';
        if not InputQuery('Creating a group', 'Provide a name for the group:', str) then
          Exit;
        Result := CreateResource(str, rtype, rkind, 0);
      end;
    3:
      case rkind of
        1:
          begin
            ind := Object_Add;
            Result := CreateResource(Object_Name(ind), rtype, rkind, ind);
          end;
        2:
          begin
            ind := Sprite_Add;
            Result := CreateResource(Sprite_Name(ind), rtype, rkind, ind);
          end;
        3:
          begin
            ind := Sound_Add;
            Result := CreateResource(Sound_Name(ind), rtype, rkind, ind);
          end;
        4:
          begin
            ind := Room_Add;
            Result := CreateResource(Room_Name(ind), rtype, rkind, ind);
          end;
        6:
          begin
            ind := Background_Add;
            Result := CreateResource(Background_Name(ind), rtype, rkind, ind);
          end;
        7:
          begin
            ind := Script_Add;
            Result := CreateResource(Script_Name(ind), rtype, rkind, ind);
          end;
        8:
          begin
            ind := Path_Add;
            Result := CreateResource(Path_Name(ind), rtype, rkind, ind);
          end;
        9:
          begin
            ind := Font_Add;
            Result := CreateResource(Font_Name(ind), rtype, rkind, ind);
          end;
        12:
          begin
            ind := TimeLine_Add;
            Result := CreateResource(TimeLine_Name(ind), rtype, rkind, ind);
          end;
      end;
  end;
  if Result = nil then
    Exit;
  rt := ResourceTree_Type(node);
  if (rt = 1) or (rt = 2) then
    Result.MoveTo(node, naAddChild)
  else
    Result.MoveTo(node, naInsert);
  Result.MakeVisible;
  thetree.Selected := Result;
  ResourceTree_Changed := True;
end;

function ResourceTree_Duplicate(node: TTreeNode): TTreeNode;
var
  rt, rk, ri, ind: Integer;
begin
  Result := nil;
  if node = nil then
    Exit;
  rt := ResourceTree_Type(node);
  rk := ResourceTree_Kind(node);
  ri := ResourceTree_Index(node);
  if (rt = 1) or (rt = 2) or (rk = 10) or (rk = 11) or (rk = 13) then
    Exit;
  case rk of
    1:
      begin
        ind := Object_Duplicate(ri);
        Result := CreateResource(Object_Name(ind), rt, rk, ind);
      end;
    2:
      begin
        ind := Sprite_Duplicate(ri);
        Result := CreateResource(Sprite_Name(ind), rt, rk, ind);
      end;
    3:
      begin
        ind := Sound_Duplicate(ri);
        Result := CreateResource(Sound_Name(ind), rt, rk, ind);
      end;
    4:
      begin
        ind := Room_Duplicate(ri);
        Result := CreateResource(Room_Name(ind), rt, rk, ind);
      end;
    6:
      begin
        ind := Background_Duplicate(ri);
        Result := CreateResource(Background_Name(ind), rt, rk, ind);
      end;
    7:
      begin
        ind := Script_Duplicate(ri);
        Result := CreateResource(Script_Name(ind), rt, rk, ind);
      end;
    8:
      begin
        ind := Path_Duplicate(ri);
        Result := CreateResource(Path_Name(ind), rt, rk, ind);
      end;
    9:
      begin
        ind := Font_Duplicate(ri);
        Result := CreateResource(Font_Name(ind), rt, rk, ind);
      end;
    12:
      begin
        ind := TimeLine_Duplicate(ri);
        Result := CreateResource(TimeLine_Name(ind), rt, rk, ind);
      end;
  end;
  if Result = nil then
    Exit;
  if node.GetNextSibling <> nil then
    Result.MoveTo(node.GetNextSibling, naInsert)
  else
    Result.MoveTo(node, naAdd);
  Result.MakeVisible;
  thetree.Selected := Result;
  ResourceTree_Changed := True;
end;

procedure ResourceTree_Delete(node: TTreeNode);
var
  rt, rk, i: Integer;
begin
  if node = nil then
    Exit;
  rt := ResourceTree_Type(node);
  rk := ResourceTree_Kind(node);
  case rt of
    1: Exit;
    2:
      begin
        for i := 0 to node.Count - 1 do
          ResourceTree_Delete(node.Items[0]);
        node.Delete;
      end;
    3:
      begin
        case rk of
          1: Object_Delete(CResource(node.Data).rindex);
          2: Sprite_Delete(CResource(node.Data).rindex);
          3: Sound_Delete(CResource(node.Data).rindex);
          4: Room_Delete(CResource(node.Data).rindex);
          6: Background_Delete(CResource(node.Data).rindex);
          7: Script_Delete(CResource(node.Data).rindex);
          8: Path_Delete(CResource(node.Data).rindex);
          9: Font_Delete(CResource(node.Data).rindex);
          12: TimeLine_Delete(CResource(node.Data).rindex);
        end;
        node.Delete;
      end;
  end;
  ResourceTree_Changed := True;
end;

procedure ResourceTree_Properties(node: TTreeNode);
var
  rt, rk: Integer;
begin
  if node = nil then
    Exit;
  rt := ResourceTree_Type(node);
  rk := ResourceTree_Kind(node);
  if rt <> 3 then
    Exit;
  case rk of
    1: Object_EditProperties(CResource(node.Data).rindex);
    2: Sprite_EditProperties(CResource(node.Data).rindex);
    3: Sound_EditProperties(CResource(node.Data).rindex);
    4: Room_EditProperties(CResource(node.Data).rindex);
    6: Background_EditProperties(CResource(node.Data).rindex);
    7: Script_EditProperties(CResource(node.Data).rindex);
    8: Path_EditProperties(CResource(node.Data).rindex);
    9: Font_EditProperties(CResource(node.Data).rindex);
    10: Help_EditProperties;
    11: Option_EditProperties;
    12: TimeLine_EditProperties(CResource(node.Data).rindex);
    13: Extension_EditProperties;
    else
      ShowMessage('Internal error: Cannot change properties of ' + node.Text);
  end;
end;

procedure ResourceTree_ChangeName(node: TTreeNode; name: string);
var
  rt, rk, ri: Integer;
begin
  if node = nil then
    Exit;
  if node.Text = name then
    Exit;
  node.Text := name;
  rt := ResourceTree_Type(node);
  rk := ResourceTree_Kind(node);
  ri := ResourceTree_Index(node);
  ResourceTree_Changed := True;
  if rt <> 3 then
    Exit;
  case rk of
    1: Object_SetName(ri, name);
    2: Sprite_SetName(ri, name);
    3: Sound_SetName(ri, name);
    4: Room_SetName(ri, name);
    6: Background_SetName(ri, name);
    7: Script_SetName(ri, name);
    8: Path_SetName(ri, name);
    9: Font_SetName(ri, name);
    12: TimeLine_SetName(ri, name);
  end;
end;

procedure ResourceTree_Init;
begin
  thetree := MainForm.ResourceTree;
  hiddentree := MainForm.HiddenResourceTree;
  thetree.Items.Clear;
  hiddentree.Items.Clear;
  Resource_Icon_Init;
  SpriteRoot := CreateRootResource('Sprites', 1, 2, 0, True);
  SoundRoot := CreateRootResource('Sounds', 1, 3, 0, True);
  BackgroundRoot := CreateRootResource('Backgrounds', 1, 6, 0, True);
  PathRoot := CreateRootResource('Paths', 1, 8, 0, pref_advanced);
  ScriptRoot := CreateRootResource('Scripts', 1, 7, 0, pref_advanced);
  FontRoot := CreateRootResource('Fonts', 1, 9, 0, pref_advanced);
  TimeLineRoot := CreateRootResource('Time Lines', 1, 12, 0, pref_advanced);
  ObjectRoot := CreateRootResource('Objects', 1, 1, 0, True);
  RoomRoot := CreateRootResource('Rooms', 1, 4, 0, True);
  HelpNode := CreateRootResource('Game Information', 3, 10, 0, True);
  OptionsNode := CreateRootResource('Global Game Settings', 3, 11, 0, True);
  ExtensionsNode := CreateRootResource('Extension Packages', 3, 13, 0, pref_advanced);
  ResourceTree_Changed := False;
end;

function ResourceTree_Load(str: CStream): Boolean;
var
  ver: Integer;
begin
  Result := False;
  ver := str.ReadInteger;
  if (ver < 500) or (ver > 800) then
    Exit;
  LoadAsList(str);
  thetree.Items.Clear;
  hiddentree.Items.Clear;
  SpriteRoot := LoadRootResourceTree(str, True);
  SoundRoot := LoadRootResourceTree(str, True);
  BackgroundRoot := LoadRootResourceTree(str, True);
  PathRoot := LoadRootResourceTree(str, pref_advanced);
  ScriptRoot := LoadRootResourceTree(str, pref_advanced);
  if ver < 540 then
  begin
    FontRoot := CreateRootResource('Fonts', 1, 9, 0, pref_advanced);
    LoadRootResourceTree(str, False);
  end
  else
    FontRoot := LoadRootResourceTree(str, pref_advanced);
  TimeLineRoot := LoadRootResourceTree(str, pref_advanced);
  ObjectRoot := LoadRootResourceTree(str, True);
  RoomRoot := LoadRootResourceTree(str, True);
  HelpNode := LoadRootResourceTree(str, True);
  OptionsNode := LoadRootResourceTree(str, True);
  OptionsNode.Text := 'Global Game Settings';
  if ver < 700 then
    ExtensionsNode := CreateRootResource('Extension Packages', 3, 13, 0, pref_advanced)
  else
    ExtensionsNode := LoadRootResourceTree(str, pref_advanced);
  ResourceTree_Changed := False;
  Result := True;
end;

function ResourceTree_Merge(name: string; str: CStream;
  dsound, dsprite, dback, dpath, dscript, dobj, droom, dfont, dtime: Integer): Boolean;
var
  ver: Integer;
  node: TTreeNode;
begin
  Result := False;
  ver := str.ReadInteger;
  if (ver < 540) or (ver > 800) then
    Exit;
  LoadAsList(str);
  node := MergeResourceTree(str, SpriteRoot, dsprite);
  node.Text := name;
  if not node.HasChildren then
    node.Delete;
  node := MergeResourceTree(str, SoundRoot, dsound);
  node.Text := name;
  if not node.HasChildren then
    node.Delete;
  node := MergeResourceTree(str, BackgroundRoot, dback);
  node.Text := name;
  if not node.HasChildren then
    node.Delete;
  node := MergeResourceTree(str, PathRoot, dpath);
  node.Text := name;
  if not node.HasChildren then
    node.Delete;
  node := MergeResourceTree(str, ScriptRoot, dscript);
  node.Text := name;
  if not node.HasChildren then
    node.Delete;
  node := MergeResourceTree(str, FontRoot, dfont);
  node.Text := name;
  if not node.HasChildren then
    node.Delete;
  node := MergeResourceTree(str, TimeLineRoot, dtime);
  node.Text := name;
  if not node.HasChildren then
    node.Delete;
  node := MergeResourceTree(str, ObjectRoot, dobj);
  node.Text := name;
  if not node.HasChildren then
    node.Delete;
  node := MergeResourceTree(str, RoomRoot, droom);
  node.Text := name;
  if not node.HasChildren then
    node.Delete;
  ResourceTree_Changed := True;
  Result := True;
end;

function ResourceTree_Save(str: CStream; exe: Boolean): Boolean;
begin
  str.WriteInteger(700);
  SaveAsList(str, RoomRoot);
  if not exe then
  begin
    SaveResourceTree(str, SpriteRoot);
    SaveResourceTree(str, SoundRoot);
    SaveResourceTree(str, BackgroundRoot);
    SaveResourceTree(str, PathRoot);
    SaveResourceTree(str, ScriptRoot);
    SaveResourceTree(str, FontRoot);
    SaveResourceTree(str, TimeLineRoot);
    SaveResourceTree(str, ObjectRoot);
    SaveResourceTree(str, RoomRoot);
    SaveResourceTree(str, HelpNode);
    SaveResourceTree(str, OptionsNode);
    SaveResourceTree(str, ExtensionsNode);
  end;
  Result := True;
end;

procedure ResourceTree_Collapse;
begin
  CollapseNode(SpriteRoot);
  CollapseNode(SoundRoot);
  CollapseNode(BackgroundRoot);
  CollapseNode(PathRoot);
  CollapseNode(ScriptRoot);
  CollapseNode(FontRoot);
  CollapseNode(TimeLineRoot);
  CollapseNode(ObjectRoot);
  CollapseNode(RoomRoot);
end;

procedure ResourceTree_Expand;
begin
  if thetree <> nil then
    thetree.FullExpand;
end;

procedure SaveTreePaths(str: CStream; path: string; node: TTreeNode);
var
  i, j: Integer;
  child: TTreeNode;
  subpath, nm: string;
begin
  if node = nil then
    Exit;
  for i := 0 to node.Count - 1 do
  begin
    child := node.Items[i];
    subpath := path + '/';
    nm := child.Text;
    for j := 1 to Length(nm) do
    begin
      if nm[j] = '/' then
        subpath := subpath + '\/'
      else if nm[j] = '\' then
        subpath := subpath + '\\'
      else
        subpath := subpath + nm[j];
    end;
    if CResource(child.Data).rtype = 3 then
    begin
      str.WriteString(subpath);
      str.WriteInteger(CResource(child.Data).rindex);
    end
    else
      SaveTreePaths(str, subpath, child);
  end;
end;

function AddPathNode(path: string; parent: TTreeNode; kind: Integer): TTreeNode;
var
  j, i: Integer;
  seg, rest: string;
  isLeaf: Boolean;
  grp: TTreeNode;
begin
  Result := nil;
  if (Length(path) = 0) or (path[1] <> '/') then
    Exit;
  seg := '';
  j := 2;
  while (j <= Length(path)) and (path[j] <> '/') do
  begin
    if path[j] = '\' then
    begin
      if j + 1 <= Length(path) then
        seg := seg + path[j + 1];
      Inc(j, 2);
    end
    else
    begin
      seg := seg + path[j];
      Inc(j);
    end;
  end;
  isLeaf := j > Length(path);
  rest := Copy(path, j, Length(path) - j + 1);
  if isLeaf then
  begin
    Result := ResourceTree_Add(parent, 3, kind);
    if Result <> nil then
      Result.Text := seg;
  end
  else
  begin
    grp := nil;
    for i := 0 to parent.Count - 1 do
    begin
      if (parent.Items[i].Text = seg) and (CResource(parent.Items[i].Data).rtype = 2) then
        grp := parent.Items[i];
    end;
    if grp = nil then
    begin
      grp := CreateResource(seg, 2, kind, 0);
      grp.MoveTo(parent, naAddChild);
    end;
    Result := AddPathNode(rest, grp, kind);
  end;
end;

function ResourceTree_SavePaths(str: CStream; kind: Integer): Boolean;
begin
  case kind of
    1: SaveTreePaths(str, '', ObjectRoot);
    2: SaveTreePaths(str, '', SpriteRoot);
    3: SaveTreePaths(str, '', SoundRoot);
    4: SaveTreePaths(str, '', RoomRoot);
    6: SaveTreePaths(str, '', BackgroundRoot);
    7: SaveTreePaths(str, '', ScriptRoot);
    8: SaveTreePaths(str, '', PathRoot);
    9: SaveTreePaths(str, '', FontRoot);
    12: SaveTreePaths(str, '', TimeLineRoot);
  end;
  str.WriteString('');
  str.WriteInteger(-1);
  Result := True;
end;

function ResourceTree_AddPath(path: string; kind: Integer): TTreeNode;
begin
  Result := nil;
  case kind of
    1: Result := AddPathNode(path, ObjectRoot, kind);
    2: Result := AddPathNode(path, SpriteRoot, kind);
    3: Result := AddPathNode(path, SoundRoot, kind);
    4: Result := AddPathNode(path, RoomRoot, kind);
    6: Result := AddPathNode(path, BackgroundRoot, kind);
    7: Result := AddPathNode(path, ScriptRoot, kind);
    8: Result := AddPathNode(path, PathRoot, kind);
    9: Result := AddPathNode(path, FontRoot, kind);
    12: Result := AddPathNode(path, TimeLineRoot, kind);
  end;
end;

initialization
  cb := CCallBack.Create;

finalization
  FreeAndNil(popupmenu);
  cb.Free;

end.
