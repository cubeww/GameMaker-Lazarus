unit Room_Class;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Types, Math, Graphics,
  Support_Stream, Action_Class;

type
  RBackground = record
    visible: Boolean;
    foreground: Boolean;
    back_index: Integer;
    x: Integer;
    y: Integer;
    htiled: Boolean;
    vtiled: Boolean;
    hspeed: Integer;
    vspeed: Integer;
    stretch: Boolean;
  end;

  RView = record
    visible: Boolean;
    view_x: Integer;
    view_y: Integer;
    view_w: Integer;
    view_h: Integer;
    port_x: Integer;
    port_y: Integer;
    port_w: Integer;
    port_h: Integer;
    hborder: Integer;
    vborder: Integer;
    hspeed: Integer;
    vspeed: Integer;
    obj_index: Integer;
  end;

  RInstance = record
    x: Integer;
    y: Integer;
    obj_index: Integer;
    id: Integer;
    code: string;
    locked: Boolean;
  end;

  RTile = record
    x: Integer;
    y: Integer;
    back_index: Integer;
    xoff: Integer;
    yoff: Integer;
    w: Integer;
    h: Integer;
    depth: Integer;
    id: Integer;
    locked: Boolean;
  end;

  REditInfo = record
    remember: Boolean;
    width: Integer;
    height: Integer;
    showgrid: Boolean;
    showobjects: Boolean;
    showtiles: Boolean;
    showbackgrounds: Boolean;
    showforegrounds: Boolean;
    showviews: Boolean;
    deleteunderlying: Boolean;
    deleteunderlyingtiles: Boolean;
    tab: Integer;
    xscroll: Integer;
    yscroll: Integer;
    maximized: Boolean;
  end;

  CRoom = class(TObject)
  public
    caption: string;
    speed: Integer;
    width: Integer;
    height: Integer;
    snapy: Integer;
    snapx: Integer;
    isometric: Boolean;
    persistent: Boolean;
    color: TColor;
    showcolor: Boolean;
  private
    fbackgrounds: array[0..7] of RBackground;
  public
    enableviews: Boolean;
    clearviewbackground: Boolean;
  private
    fviews: array[0..7] of RView;
  public
    code: string;
  private
    finstnumb: Integer;
    finstances: array of RInstance;
    ftilenumb: Integer;
    ftiles: array of RTile;
    function GetBackground(n: Integer): RBackground;
    procedure SetBackground(n: Integer; val: RBackground);
    function GetView(n: Integer): RView;
    procedure SetView(n: Integer; val: RView);
    function GetInstance(n: Integer): RInstance;
    procedure SetInstance(n: Integer; val: RInstance);
    function GetTile(n: Integer): RTile;
    procedure SetTile(n: Integer; val: RTile);
    procedure CleanUp;
  public
    editor: REditInfo;
    extents: TRect;
    property backgrounds[n: Integer]: RBackground read GetBackground write SetBackground;
    property views[n: Integer]: RView read GetView write SetView;
    property instnumb: Integer read finstnumb;
    property instances[n: Integer]: RInstance read GetInstance write SetInstance;
    property tilenumb: Integer read ftilenumb;
    property tiles[n: Integer]: RTile read GetTile write SetTile;
    constructor Create;
    destructor Destroy; override;
    procedure Clear;
    procedure Assign(rm: CRoom);
    procedure CalcExtents;
    function LoadFromStream(str: CStream): Boolean;
    function SaveToStream(str: CStream; exe: Boolean): Boolean;
    function BottomInstanceAt(ax, ay: Integer): Integer;
    function TopInstanceAt(ax, ay: Integer): Integer;
    function Add(ax, ay, obj: Integer): Integer;
    procedure Delete(n: Integer);
    procedure DeleteAll;
    procedure BringToFront(n: Integer);
    procedure SendToBack(n: Integer);
    procedure Shift(dx, dy: Integer);
    procedure Lock(val: Boolean);
    procedure SortInstances(kind: Integer);
    function Find(aid: Integer): Integer;
    function AddTile(tile: RTile): Integer;
    procedure DeleteTile(n: Integer);
    function TopTileAt(ax, ay, layer: Integer): Integer;
    procedure DeleteTilesAt(ax, ay, layer: Integer);
    procedure DeleteAllTiles(layer: Integer);
    procedure ShiftTiles(dx, dy, layer: Integer);
    procedure LockTiles(val: Boolean; layer: Integer);
    procedure SortTiles(kind, layer: Integer);
    function FindTile(aid: Integer): Integer;
    procedure Adjust(dbgr, dobj, drm: Integer); overload;
    procedure Adjust(mapBgr, mapObj: TActionMapFunc); overload;
    function CheckOutside: Boolean;
    procedure RemoveOutside;
    function CheckTileOutside: Boolean;
    procedure RemoveTileOutside;
    procedure DrawBackgrounds(bmp: TBitmap; fore: Boolean; scale: Single; xoff, yoff: Integer);
    procedure Draw(bmp: TBitmap; xoff, yoff: Integer; scale: Single = 1.0); overload;
    procedure Draw(can: TCanvas; xoff, yoff: Integer); overload;
  end;

var
  Room_MaxId: Integer = 100000;
  Room_MaxTileId: Integer = 10000000;

implementation

uses
  Sprite_Class, Sprite_Main, Background_Class, Background_Main,
  Object_Class, Object_Main, Maker_Preferences;

function CRoom.GetBackground(n: Integer): RBackground;
begin
  FillChar(Result, SizeOf(Result), 0);
  Result.back_index := -1;
  if (n >= 0) and (n < 8) then
    Result := fbackgrounds[n];
end;

procedure CRoom.SetBackground(n: Integer; val: RBackground);
begin
  if (n >= 0) and (n < 8) then
    fbackgrounds[n] := val;
end;

function CRoom.GetView(n: Integer): RView;
begin
  FillChar(Result, SizeOf(Result), 0);
  Result.obj_index := -1;
  if (n >= 0) and (n < 8) then
    Result := fviews[n];
end;

procedure CRoom.SetView(n: Integer; val: RView);
begin
  if (n >= 0) and (n < 8) then
    fviews[n] := val;
end;

function CRoom.GetInstance(n: Integer): RInstance;
begin
  Result.x := 0;
  Result.y := 0;
  Result.obj_index := -1;
  Result.id := 0;
  Result.code := '';
  Result.locked := False;
  if (n >= 0) and (n < finstnumb) then
    Result := finstances[n];
end;

procedure CRoom.SetInstance(n: Integer; val: RInstance);
begin
  if (n >= 0) and (n < finstnumb) then
    finstances[n] := val;
end;

function CRoom.GetTile(n: Integer): RTile;
begin
  FillChar(Result, SizeOf(Result), 0);
  Result.back_index := -1;
  if (n >= 0) and (n < ftilenumb) then
    Result := ftiles[n];
end;

procedure CRoom.SetTile(n: Integer; val: RTile);
begin
  if (n >= 0) and (n < ftilenumb) then
    ftiles[n] := val;
end;

procedure CRoom.CleanUp;
var
  i, j: Integer;
begin
  j := 0;
  for i := 0 to finstnumb - 1 do
  begin
    if Object_Data(finstances[i].obj_index) <> nil then
    begin
      finstances[j] := finstances[i];
      Inc(j);
    end;
  end;
  finstnumb := j;

  j := 0;
  for i := 0 to ftilenumb - 1 do
  begin
    if Background_Data(ftiles[i].back_index) <> nil then
    begin
      ftiles[j] := ftiles[i];
      Inc(j);
    end;
  end;
  ftilenumb := j;
end;

constructor CRoom.Create;
begin
  inherited Create;
  finstances := nil;
  finstnumb := 0;
  ftiles := nil;
  ftilenumb := 0;
  Clear;
end;

destructor CRoom.Destroy;
begin
  Clear;
  inherited Destroy;
end;

procedure CRoom.Clear;
var
  i: Integer;
begin
  caption := '';
  width := 640;
  height := 480;
  snapy := 32;
  snapx := 32;
  isometric := False;
  speed := 30;
  persistent := False;
  color := $C0C0C0;
  showcolor := True;
  extents := Rect(0, 0, width, height);
  code := '';
  for i := 0 to 7 do
  begin
    fbackgrounds[i].visible := False;
    fbackgrounds[i].foreground := False;
    fbackgrounds[i].back_index := -1;
    fbackgrounds[i].x := 0;
    fbackgrounds[i].y := 0;
    fbackgrounds[i].htiled := True;
    fbackgrounds[i].vtiled := True;
    fbackgrounds[i].hspeed := 0;
    fbackgrounds[i].vspeed := 0;
    fbackgrounds[i].stretch := False;
  end;
  enableviews := False;
  clearviewbackground := True;
  for i := 0 to 7 do
  begin
    fviews[i].visible := False;
    fviews[i].view_x := 0;
    fviews[i].view_y := 0;
    fviews[i].view_w := 640;
    fviews[i].view_h := 480;
    fviews[i].port_x := 0;
    fviews[i].port_y := 0;
    fviews[i].port_w := 640;
    fviews[i].port_h := 480;
    fviews[i].hborder := 32;
    fviews[i].vborder := 32;
    fviews[i].hspeed := -1;
    fviews[i].vspeed := -1;
    fviews[i].obj_index := -1;
  end;
  finstances := nil;
  ftiles := nil;
  finstnumb := 0;
  ftilenumb := 0;
  FillChar(editor, SizeOf(editor), 0);
  editor.remember := False;
end;

procedure CRoom.Assign(rm: CRoom);
var
  i: Integer;
begin
  Clear;
  if rm = nil then
    Exit;
  caption := rm.caption;
  width := rm.width;
  height := rm.height;
  snapy := rm.snapy;
  snapx := rm.snapx;
  isometric := rm.isometric;
  speed := rm.speed;
  persistent := rm.persistent;
  color := rm.color;
  showcolor := rm.showcolor;
  code := rm.code;
  for i := 0 to 7 do
    fbackgrounds[i] := rm.fbackgrounds[i];
  enableviews := rm.enableviews;
  clearviewbackground := rm.clearviewbackground;
  for i := 0 to 7 do
    fviews[i] := rm.fviews[i];
  finstnumb := rm.finstnumb;
  SetLength(finstances, finstnumb);
  for i := 0 to finstnumb - 1 do
    finstances[i] := rm.finstances[i];
  ftilenumb := rm.ftilenumb;
  SetLength(ftiles, ftilenumb);
  for i := 0 to ftilenumb - 1 do
    ftiles[i] := rm.ftiles[i];
  editor := rm.editor;
  CalcExtents;
end;

procedure CRoom.CalcExtents;
var
  i: Integer;
  obj: CObject;
  spr: CSprite;
  r: TRect;
begin
  extents := Rect(0, 0, width, height);
  for i := 0 to finstnumb - 1 do
  begin
    obj := Object_Data(finstances[i].obj_index);
    if obj <> nil then
    begin
      spr := Sprite_Data(obj.sprite_index);
      if spr <> nil then
        r := Rect(
          finstances[i].x - spr.xorigin,
          finstances[i].y - spr.yorigin,
          finstances[i].x - spr.xorigin + spr.width,
          finstances[i].y - spr.yorigin + spr.height)
      else
        r := Rect(
          finstances[i].x,
          finstances[i].y,
          finstances[i].x + 32,
          finstances[i].y + 32);
      UnionRect(extents, extents, r);
    end;
  end;
  for i := 0 to ftilenumb - 1 do
  begin
    r := Rect(
      ftiles[i].x,
      ftiles[i].y,
      ftiles[i].x + ftiles[i].w,
      ftiles[i].y + ftiles[i].h);
    UnionRect(extents, extents, r);
  end;
end;

function CRoom.LoadFromStream(str: CStream): Boolean;
var
  ver, flags, i, n: Integer;
begin
  Result := False;
  Clear;
  ver := str.ReadInteger;
  if (ver < 500) or (ver > 541) then
    Exit;
  caption := str.ReadString;
  width := str.ReadInteger;
  height := str.ReadInteger;
  snapy := str.ReadInteger;
  snapx := str.ReadInteger;
  if ver >= 520 then
    isometric := str.ReadBoolean;
  speed := str.ReadInteger;
  persistent := str.ReadBoolean;
  color := TColor(str.ReadInteger);
  flags := str.ReadInteger;
  showcolor := (flags and 1) <> 0;
  clearviewbackground := (flags and 2) = 0;
  code := Trim(str.ReadString);
  n := str.ReadInteger;
  for i := 0 to n - 1 do
  begin
    if i < 8 then
    begin
      fbackgrounds[i].visible := str.ReadBoolean;
      fbackgrounds[i].foreground := str.ReadBoolean;
      fbackgrounds[i].back_index := str.ReadInteger;
      fbackgrounds[i].x := str.ReadInteger;
      fbackgrounds[i].y := str.ReadInteger;
      fbackgrounds[i].htiled := str.ReadBoolean;
      fbackgrounds[i].vtiled := str.ReadBoolean;
      fbackgrounds[i].hspeed := str.ReadInteger;
      fbackgrounds[i].vspeed := str.ReadInteger;
      if ver >= 520 then
        fbackgrounds[i].stretch := str.ReadBoolean;
    end
    else
    begin
      str.ReadBoolean;
      str.ReadBoolean;
      str.ReadInteger;
      str.ReadInteger;
      str.ReadInteger;
      str.ReadBoolean;
      str.ReadBoolean;
      str.ReadInteger;
      str.ReadInteger;
      if ver >= 520 then
        str.ReadBoolean;
    end;
  end;
  enableviews := str.ReadBoolean;
  n := str.ReadInteger;
  for i := 0 to n - 1 do
  begin
    if i < 8 then
    begin
      fviews[i].visible := str.ReadBoolean;
      fviews[i].view_x := str.ReadInteger;
      fviews[i].view_y := str.ReadInteger;
      fviews[i].view_w := str.ReadInteger;
      fviews[i].view_h := str.ReadInteger;
      fviews[i].port_x := str.ReadInteger;
      fviews[i].port_y := str.ReadInteger;
      if ver < 540 then
        fviews[i].port_w := fviews[i].view_w
      else
        fviews[i].port_w := str.ReadInteger;
      if ver < 540 then
        fviews[i].port_h := fviews[i].view_h
      else
        fviews[i].port_h := str.ReadInteger;
      fviews[i].hborder := str.ReadInteger;
      fviews[i].vborder := str.ReadInteger;
      fviews[i].hspeed := str.ReadInteger;
      fviews[i].vspeed := str.ReadInteger;
      fviews[i].obj_index := str.ReadInteger;
    end
    else
    begin
      str.ReadBoolean;
      str.ReadInteger;
      str.ReadInteger;
      str.ReadInteger;
      str.ReadInteger;
      str.ReadInteger;
      str.ReadInteger;
      if ver >= 540 then
      begin
        str.ReadInteger;
        str.ReadInteger;
      end;
      str.ReadInteger;
      str.ReadInteger;
      str.ReadInteger;
      str.ReadInteger;
      str.ReadInteger;
    end;
  end;
  finstnumb := str.ReadInteger;
  SetLength(finstances, finstnumb);
  for i := 0 to finstnumb - 1 do
  begin
    finstances[i].x := str.ReadInteger;
    finstances[i].y := str.ReadInteger;
    finstances[i].obj_index := str.ReadInteger;
    finstances[i].id := str.ReadInteger;
    finstances[i].code := str.ReadString;
    finstances[i].locked := str.ReadBoolean;
  end;
  ftilenumb := str.ReadInteger;
  SetLength(ftiles, ftilenumb);
  for i := 0 to ftilenumb - 1 do
  begin
    ftiles[i].x := str.ReadInteger;
    ftiles[i].y := str.ReadInteger;
    ftiles[i].back_index := str.ReadInteger;
    ftiles[i].xoff := str.ReadInteger;
    ftiles[i].yoff := str.ReadInteger;
    ftiles[i].w := str.ReadInteger;
    ftiles[i].h := str.ReadInteger;
    ftiles[i].depth := str.ReadInteger;
    ftiles[i].id := str.ReadInteger;
    if ver >= 520 then
      ftiles[i].locked := str.ReadBoolean
    else
      ftiles[i].locked := False;
  end;
  editor.remember := str.ReadBoolean;
  editor.width := str.ReadInteger;
  editor.height := str.ReadInteger;
  editor.showgrid := str.ReadBoolean;
  editor.showobjects := str.ReadBoolean;
  editor.showtiles := str.ReadBoolean;
  if ver < 520 then
    str.ReadBoolean;
  editor.showbackgrounds := str.ReadBoolean;
  editor.showforegrounds := str.ReadBoolean;
  editor.showviews := str.ReadBoolean;
  editor.deleteunderlying := str.ReadBoolean;
  editor.deleteunderlyingtiles := str.ReadBoolean;
  if ver < 520 then
    str.ReadBoolean;
  if ver < 541 then
  begin
    str.ReadInteger;
    str.ReadInteger;
    str.ReadInteger;
    str.ReadInteger;
  end;
  if (ver >= 520) and (ver < 541) then
    str.ReadInteger;
  if (ver >= 520) and (ver < 541) then
    str.ReadInteger;
  editor.tab := str.ReadInteger;
  editor.xscroll := str.ReadInteger;
  editor.yscroll := str.ReadInteger;
  editor.maximized := False;
  CalcExtents;
  Result := True;
end;

function CRoom.SaveToStream(str: CStream; exe: Boolean): Boolean;
var
  i, flags: Integer;
begin
  CleanUp;
  str.WriteInteger(541);
  str.WriteString(caption);
  str.WriteInteger(width);
  str.WriteInteger(height);
  if not exe then
  begin
    str.WriteInteger(snapy);
    str.WriteInteger(snapx);
    str.WriteBoolean(isometric);
  end;
  str.WriteInteger(speed);
  str.WriteBoolean(persistent);
  str.WriteInteger(Integer(color));
  flags := 0;
  if showcolor then
    flags := 1;
  if not clearviewbackground then
    flags := flags + 2;
  str.WriteInteger(flags);
  str.WriteString(code);
  str.WriteInteger(8);
  for i := 0 to 7 do
  begin
    str.WriteBoolean(fbackgrounds[i].visible);
    str.WriteBoolean(fbackgrounds[i].foreground);
    str.WriteInteger(fbackgrounds[i].back_index);
    str.WriteInteger(fbackgrounds[i].x);
    str.WriteInteger(fbackgrounds[i].y);
    str.WriteBoolean(fbackgrounds[i].htiled);
    str.WriteBoolean(fbackgrounds[i].vtiled);
    str.WriteInteger(fbackgrounds[i].hspeed);
    str.WriteInteger(fbackgrounds[i].vspeed);
    str.WriteBoolean(fbackgrounds[i].stretch);
  end;
  str.WriteBoolean(enableviews);
  str.WriteInteger(8);
  for i := 0 to 7 do
  begin
    str.WriteBoolean(fviews[i].visible);
    str.WriteInteger(fviews[i].view_x);
    str.WriteInteger(fviews[i].view_y);
    str.WriteInteger(fviews[i].view_w);
    str.WriteInteger(fviews[i].view_h);
    str.WriteInteger(fviews[i].port_x);
    str.WriteInteger(fviews[i].port_y);
    str.WriteInteger(fviews[i].port_w);
    str.WriteInteger(fviews[i].port_h);
    str.WriteInteger(fviews[i].hborder);
    str.WriteInteger(fviews[i].vborder);
    str.WriteInteger(fviews[i].hspeed);
    str.WriteInteger(fviews[i].vspeed);
    str.WriteInteger(fviews[i].obj_index);
  end;
  str.WriteInteger(finstnumb);
  for i := 0 to finstnumb - 1 do
  begin
    str.WriteInteger(finstances[i].x);
    str.WriteInteger(finstances[i].y);
    str.WriteInteger(finstances[i].obj_index);
    str.WriteInteger(finstances[i].id);
    str.WriteString(finstances[i].code);
    if not exe then
      str.WriteBoolean(finstances[i].locked);
  end;
  str.WriteInteger(ftilenumb);
  for i := 0 to ftilenumb - 1 do
  begin
    str.WriteInteger(ftiles[i].x);
    str.WriteInteger(ftiles[i].y);
    str.WriteInteger(ftiles[i].back_index);
    str.WriteInteger(ftiles[i].xoff);
    str.WriteInteger(ftiles[i].yoff);
    str.WriteInteger(ftiles[i].w);
    str.WriteInteger(ftiles[i].h);
    str.WriteInteger(ftiles[i].depth);
    str.WriteInteger(ftiles[i].id);
    if not exe then
      str.WriteBoolean(ftiles[i].locked);
  end;
  if not exe then
  begin
    str.WriteBoolean(editor.remember);
    str.WriteInteger(editor.width);
    str.WriteInteger(editor.height);
    str.WriteBoolean(editor.showgrid);
    str.WriteBoolean(editor.showobjects);
    str.WriteBoolean(editor.showtiles);
    str.WriteBoolean(editor.showbackgrounds);
    str.WriteBoolean(editor.showforegrounds);
    str.WriteBoolean(editor.showviews);
    str.WriteBoolean(editor.deleteunderlying);
    str.WriteBoolean(editor.deleteunderlyingtiles);
    str.WriteInteger(editor.tab);
    str.WriteInteger(editor.xscroll);
    str.WriteInteger(editor.yscroll);
  end;
  Result := True;
end;

function CRoom.BottomInstanceAt(ax, ay: Integer): Integer;
var
  i, xx, yy: Integer;
  obj: CObject;
  spr: CSprite;
begin
  Result := -1;
  for i := 0 to finstnumb - 1 do
  begin
    obj := Object_Data(finstances[i].obj_index);
    if obj <> nil then
    begin
      spr := Sprite_Data(obj.sprite_index);
      if spr <> nil then
      begin
        xx := finstances[i].x - spr.xorigin;
        yy := finstances[i].y - spr.yorigin;
        if (ax >= xx) and (ax < xx + spr.width) and
           (ay >= yy) and (ay < yy + spr.height) then
        begin
          Result := i;
          Exit;
        end;
      end
      else
      begin
        xx := finstances[i].x;
        yy := finstances[i].y;
        if (ax >= xx) and (ax < xx + 16) and
           (ay >= yy) and (ay < yy + 16) then
        begin
          Result := i;
          Exit;
        end;
      end;
    end;
  end;
end;

function CRoom.TopInstanceAt(ax, ay: Integer): Integer;
var
  i, xx, yy: Integer;
  obj: CObject;
  spr: CSprite;
begin
  Result := -1;
  for i := finstnumb - 1 downto 0 do
  begin
    obj := Object_Data(finstances[i].obj_index);
    if obj <> nil then
    begin
      spr := Sprite_Data(obj.sprite_index);
      if spr <> nil then
      begin
        xx := finstances[i].x - spr.xorigin;
        yy := finstances[i].y - spr.yorigin;
        if (ax >= xx) and (ax < xx + spr.width) and
           (ay >= yy) and (ay < yy + spr.height) then
        begin
          Result := i;
          Exit;
        end;
      end
      else
      begin
        xx := finstances[i].x;
        yy := finstances[i].y;
        if (ax >= xx) and (ax < xx + 16) and
           (ay >= yy) and (ay < yy + 16) then
        begin
          Result := i;
          Exit;
        end;
      end;
    end;
  end;
end;

function CRoom.Add(ax, ay, obj: Integer): Integer;
begin
  if Length(finstances) <= finstnumb then
    SetLength(finstances, finstnumb + 10);
  Inc(finstnumb);
  finstances[finstnumb - 1].x := ax;
  finstances[finstnumb - 1].y := ay;
  finstances[finstnumb - 1].obj_index := obj;
  Inc(Room_MaxId);
  finstances[finstnumb - 1].id := Room_MaxId;
  finstances[finstnumb - 1].code := '';
  finstances[finstnumb - 1].locked := False;
  Result := finstnumb - 1;
  CalcExtents;
end;

procedure CRoom.Delete(n: Integer);
var
  i: Integer;
begin
  if (n >= 0) and (n < finstnumb) then
  begin
    for i := n to finstnumb - 2 do
      finstances[i] := finstances[i + 1];
    Dec(finstnumb);
    CalcExtents;
  end;
end;

procedure CRoom.DeleteAll;
begin
  finstnumb := 0;
  CalcExtents;
end;

procedure CRoom.BringToFront(n: Integer);
var
  tmp: RInstance;
  i: Integer;
begin
  if (n >= 0) and (n < finstnumb) then
  begin
    tmp := finstances[n];
    for i := n to finstnumb - 2 do
      finstances[i] := finstances[i + 1];
    finstances[finstnumb - 1] := tmp;
  end;
end;

procedure CRoom.SendToBack(n: Integer);
var
  tmp: RInstance;
  i: Integer;
begin
  if (n >= 0) and (n < finstnumb) then
  begin
    tmp := finstances[n];
    for i := n downto 1 do
      finstances[i] := finstances[i - 1];
    finstances[0] := tmp;
  end;
end;

procedure CRoom.Shift(dx, dy: Integer);
var
  i: Integer;
begin
  for i := 0 to finstnumb - 1 do
  begin
    finstances[i].x := finstances[i].x + dx;
    finstances[i].y := finstances[i].y + dy;
  end;
  CalcExtents;
end;

procedure CRoom.Lock(val: Boolean);
var
  i: Integer;
begin
  for i := 0 to finstnumb - 1 do
    finstances[i].locked := val;
end;

procedure CRoom.SortInstances(kind: Integer);
var
  i, j: Integer;
  doswap: Boolean;
  obj1, obj2: CObject;
  tmp: RInstance;
begin
  for i := 0 to finstnumb - 1 do
  begin
    for j := i downto 1 do
    begin
      if kind = 1 then
        doswap := finstances[j].x < finstances[j - 1].x
      else if kind = 2 then
        doswap := finstances[j].y < finstances[j - 1].y
      else
      begin
        obj1 := Object_Data(finstances[j].obj_index);
        obj2 := Object_Data(finstances[j - 1].obj_index);
        doswap := (obj1 <> nil) and (obj2 <> nil) and (obj1.depth > obj2.depth);
      end;
      if not doswap then
        Break;
      tmp := finstances[j];
      finstances[j] := finstances[j - 1];
      finstances[j - 1] := tmp;
    end;
  end;
end;

function CRoom.Find(aid: Integer): Integer;
var
  i: Integer;
begin
  Result := -1;
  for i := 0 to finstnumb - 1 do
    if finstances[i].id = aid then
    begin
      Result := i;
      Exit;
    end;
end;

function CRoom.AddTile(tile: RTile): Integer;
begin
  if Length(ftiles) <= ftilenumb then
    SetLength(ftiles, ftilenumb + 10);
  Inc(ftilenumb);
  ftiles[ftilenumb - 1] := tile;
  Inc(Room_MaxTileId);
  ftiles[ftilenumb - 1].id := Room_MaxTileId;
  Result := ftilenumb - 1;
  CalcExtents;
end;

procedure CRoom.DeleteTile(n: Integer);
var
  i: Integer;
begin
  if (n >= 0) and (n < ftilenumb) then
  begin
    for i := n to ftilenumb - 2 do
      ftiles[i] := ftiles[i + 1];
    Dec(ftilenumb);
    CalcExtents;
  end;
end;

function CRoom.TopTileAt(ax, ay, layer: Integer): Integer;
var
  i: Integer;
begin
  Result := -1;
  for i := ftilenumb - 1 downto 0 do
  begin
    if (ftiles[i].x <= ax) and (ftiles[i].x + ftiles[i].w > ax) and
       (ftiles[i].y <= ay) and (ftiles[i].y + ftiles[i].h > ay) and
       (ftiles[i].depth = layer) then
    begin
      Result := i;
      Exit;
    end;
  end;
end;

procedure CRoom.DeleteTilesAt(ax, ay, layer: Integer);
var
  i, j: Integer;
begin
  j := 0;
  for i := 0 to ftilenumb - 1 do
  begin
    if (ftiles[i].x > ax) or (ftiles[i].x + ftiles[i].w <= ax) or
       (ftiles[i].y > ay) or (ftiles[i].y + ftiles[i].h <= ay) or
       (ftiles[i].depth <> layer) then
    begin
      ftiles[j] := ftiles[i];
      Inc(j);
    end;
  end;
  ftilenumb := j;
  CalcExtents;
end;

procedure CRoom.DeleteAllTiles(layer: Integer);
var
  i, j: Integer;
begin
  j := 0;
  for i := 0 to ftilenumb - 1 do
  begin
    if ftiles[i].depth <> layer then
    begin
      ftiles[j] := ftiles[i];
      Inc(j);
    end;
  end;
  ftilenumb := j;
  CalcExtents;
end;

procedure CRoom.ShiftTiles(dx, dy, layer: Integer);
var
  i: Integer;
begin
  for i := 0 to ftilenumb - 1 do
  begin
    if ftiles[i].depth = layer then
    begin
      ftiles[i].x := ftiles[i].x + dx;
      ftiles[i].y := ftiles[i].y + dy;
    end;
  end;
  CalcExtents;
end;

procedure CRoom.LockTiles(val: Boolean; layer: Integer);
var
  i: Integer;
begin
  for i := 0 to ftilenumb - 1 do
    if ftiles[i].depth = layer then
      ftiles[i].locked := val;
end;

procedure CRoom.SortTiles(kind, layer: Integer);
var
  i, j: Integer;
  doswap: Boolean;
  tmp: RTile;
begin
  for i := 0 to ftilenumb - 1 do
  begin
    if (kind = 0) or (ftiles[i].depth = layer) then
    begin
      for j := i downto 1 do
      begin
        doswap := False;
        case kind of
          0: doswap := ftiles[j].depth > ftiles[j - 1].depth;
          1: doswap := ftiles[j].x < ftiles[j - 1].x;
          2: doswap := ftiles[j].y < ftiles[j - 1].y;
        end;
        if not doswap then
          Break;
        tmp := ftiles[j];
        ftiles[j] := ftiles[j - 1];
        ftiles[j - 1] := tmp;
      end;
    end;
  end;
end;

function CRoom.FindTile(aid: Integer): Integer;
var
  i: Integer;
begin
  Result := -1;
  for i := 0 to ftilenumb - 1 do
    if ftiles[i].id = aid then
    begin
      Result := i;
      Exit;
    end;
end;

procedure CRoom.Adjust(dbgr, dobj, drm: Integer);
var
  i: Integer;
begin
  for i := 0 to 7 do
    if fbackgrounds[i].back_index >= 0 then
      fbackgrounds[i].back_index := fbackgrounds[i].back_index + dbgr;
  for i := 0 to finstnumb - 1 do
  begin
    finstances[i].obj_index := finstances[i].obj_index + dobj;
    Inc(Room_MaxId);
    finstances[i].id := Room_MaxId;
  end;
  for i := 0 to ftilenumb - 1 do
  begin
    ftiles[i].back_index := ftiles[i].back_index + dbgr;
    Inc(Room_MaxTileId);
    ftiles[i].id := Room_MaxTileId;
  end;
  for i := 0 to 7 do
    if fviews[i].obj_index >= 0 then
      fviews[i].obj_index := fviews[i].obj_index + dobj;
end;

procedure CRoom.Adjust(mapBgr, mapObj: TActionMapFunc);
var
  i: Integer;
begin
  for i := 0 to 7 do
    if (fbackgrounds[i].back_index >= 0) and Assigned(mapBgr) then
      fbackgrounds[i].back_index := mapBgr(fbackgrounds[i].back_index);
  for i := 0 to finstnumb - 1 do
  begin
    if Assigned(mapObj) then
      finstances[i].obj_index := mapObj(finstances[i].obj_index);
    Inc(Room_MaxId);
    finstances[i].id := Room_MaxId;
  end;
  for i := 0 to ftilenumb - 1 do
  begin
    if Assigned(mapBgr) then
      ftiles[i].back_index := mapBgr(ftiles[i].back_index);
    Inc(Room_MaxTileId);
    ftiles[i].id := Room_MaxTileId;
  end;
  for i := 0 to 7 do
    if (fviews[i].obj_index >= 0) and Assigned(mapObj) then
      fviews[i].obj_index := mapObj(fviews[i].obj_index);
end;

function CRoom.CheckOutside: Boolean;
var
  i, xx, yy, ww, hh: Integer;
  obj: CObject;
  spr: CSprite;
begin
  Result := False;
  for i := 0 to finstnumb - 1 do
  begin
    obj := Object_Data(finstances[i].obj_index);
    if obj <> nil then
    begin
      spr := Sprite_Data(obj.sprite_index);
      xx := finstances[i].x;
      yy := finstances[i].y;
      if spr <> nil then
      begin
        xx := xx - spr.xorigin;
        yy := yy - spr.yorigin;
        ww := spr.width - 1;
        hh := spr.height - 1;
      end
      else
      begin
        ww := 0;
        hh := 0;
      end;
      if (xx >= width) or (xx + ww < 0) or (yy >= height) or (yy + hh < 0) then
      begin
        Result := True;
        Exit;
      end;
    end;
  end;
end;

procedure CRoom.RemoveOutside;
var
  i, j, xx, yy, ww, hh: Integer;
  obj: CObject;
  spr: CSprite;
begin
  j := 0;
  for i := 0 to finstnumb - 1 do
  begin
    obj := Object_Data(finstances[i].obj_index);
    if obj <> nil then
    begin
      spr := Sprite_Data(obj.sprite_index);
      xx := finstances[i].x;
      yy := finstances[i].y;
      if spr <> nil then
      begin
        xx := xx - spr.xorigin;
        yy := yy - spr.yorigin;
        ww := spr.width - 1;
        hh := spr.height - 1;
      end
      else
      begin
        ww := 0;
        hh := 0;
      end;
      if (xx < width) and (xx + ww >= 0) and (yy < height) and (yy + hh >= 0) then
      begin
        if i > j then
          finstances[j] := finstances[i];
        Inc(j);
      end;
    end;
  end;
  finstnumb := j;
  CalcExtents;
end;

function CRoom.CheckTileOutside: Boolean;
var
  i: Integer;
begin
  Result := False;
  for i := 0 to ftilenumb - 1 do
  begin
    if (ftiles[i].x >= width) or (ftiles[i].x + ftiles[i].w <= 0) or
       (ftiles[i].y >= height) or (ftiles[i].y + ftiles[i].h <= 0) then
    begin
      Result := True;
      Exit;
    end;
  end;
end;

procedure CRoom.RemoveTileOutside;
var
  i, j: Integer;
begin
  j := 0;
  for i := 0 to ftilenumb - 1 do
  begin
    if (ftiles[i].x < width) and (ftiles[i].x + ftiles[i].w > 0) and
       (ftiles[i].y < height) and (ftiles[i].y + ftiles[i].h > 0) then
    begin
      if i > j then
        ftiles[j] := ftiles[i];
      Inc(j);
    end;
  end;
  ftilenumb := j;
  CalcExtents;
end;

procedure CRoom.DrawBackgrounds(bmp: TBitmap; fore: Boolean; scale: Single;
  xoff, yoff: Integer);
var
  i: Integer;
  bg: RBackground;
  b: CBackground;
  xscale, yscale: Double;
begin
  if bmp = nil then
    Exit;
  if (not fore) and (showcolor or pref_fillroomwithbackground) then
  begin
    bmp.Canvas.Brush.Color := color;
    bmp.Canvas.Brush.Style := bsSolid;
    bmp.Canvas.FillRect(Rect(-xoff, -yoff,
      Floor(width * scale) - xoff, Floor(height * scale) - yoff));
  end;
  for i := 0 to 7 do
  begin
    bg := fbackgrounds[i];
    if (bg.foreground = fore) and bg.visible and Background_Exists(bg.back_index) then
    begin
      b := Background_Data(bg.back_index);
      if (b <> nil) and (b.width > 0) and (b.height > 0) then
      begin
        if bg.stretch then
        begin
          xscale := (width / b.width) * scale;
          yscale := (height / b.height) * scale;
        end
        else
        begin
          xscale := scale;
          yscale := scale;
        end;
        b.DrawTiled(bmp, Floor(bg.x * scale) - xoff, Floor(bg.y * scale) - yoff,
          bmp.Width, bmp.Height, 0, 0, bg.htiled, bg.vtiled, xscale, yscale, scale);
      end;
    end;
  end;
end;

procedure CRoom.Draw(bmp: TBitmap; xoff, yoff: Integer; scale: Single);
var
  i, j: Integer;
  inst: RInstance;
  tile: RTile;
  obj: CObject;
  spr: CSprite;
  bg: CBackground;
begin
  if bmp = nil then
    Exit;
  DrawBackgrounds(bmp, False, scale, xoff, yoff);
  SortInstances(0);
  SortTiles(0, 0);
  i := 0;
  if i < finstnumb then
    obj := Object_Data(instances[i].obj_index)
  else
    obj := nil;
  j := 0;
  while (i < finstnumb) or (j < ftilenumb) do
  begin
    if (i < finstnumb) and (obj = nil) then
    begin
      Inc(i);
      if i < finstnumb then
        obj := Object_Data(instances[i].obj_index)
      else
        obj := nil;
    end
    else if (j = ftilenumb) or ((i < finstnumb) and (obj.depth > tiles[j].depth)) then
    begin
      inst := instances[i];
      spr := Sprite_Data(obj.sprite_index);
      if spr <> nil then
        spr.Draw(bmp, Floor(inst.x * scale) - xoff, Floor(inst.y * scale) - yoff, 0, 0, scale);
      Inc(i);
      if i < finstnumb then
        obj := Object_Data(instances[i].obj_index)
      else
        obj := nil;
    end
    else
    begin
      tile := tiles[j];
      bg := Background_Data(tile.back_index);
      if bg <> nil then
        bg.DrawPart(bmp, 0, 0,
          Rect(tile.xoff, tile.yoff, tile.xoff + tile.w, tile.yoff + tile.h),
          scale, tile.x * scale - xoff, tile.y * scale - yoff);
      Inc(j);
    end;
  end;
  DrawBackgrounds(bmp, True, scale, xoff, yoff);
end;

procedure CRoom.Draw(can: TCanvas; xoff, yoff: Integer);

  procedure DrawBackgroundsCanvas(fore: Boolean);
  var
    i: Integer;
    bg: RBackground;
    b: CBackground;
    xscale, yscale: Double;
  begin
    if (not fore) and (showcolor or pref_fillroomwithbackground) then
    begin
      can.Brush.Color := color;
      can.Brush.Style := bsSolid;
      can.FillRect(can.ClipRect);
    end;
    for i := 0 to 7 do
    begin
      bg := fbackgrounds[i];
      if (bg.foreground = fore) and bg.visible and Background_Exists(bg.back_index) then
      begin
        b := Background_Data(bg.back_index);
        if (b <> nil) and (b.width > 0) and (b.height > 0) then
        begin
          if bg.stretch then
          begin
            xscale := width / b.width;
            yscale := height / b.height;
          end
          else
          begin
            xscale := 1.0;
            yscale := 1.0;
          end;
          b.DrawTiled(can, bg.x - xoff, bg.y - yoff, bg.htiled, bg.vtiled, xscale, yscale);
        end;
      end;
    end;
  end;

var
  i, j: Integer;
  inst: RInstance;
  tile: RTile;
  obj: CObject;
  spr: CSprite;
  bg: CBackground;
begin
  if can = nil then
    Exit;
  DrawBackgroundsCanvas(False);
  SortInstances(0);
  SortTiles(0, 0);
  i := 0;
  if i < finstnumb then
    obj := Object_Data(instances[i].obj_index)
  else
    obj := nil;
  j := 0;
  while (i < finstnumb) or (j < ftilenumb) do
  begin
    if (i < finstnumb) and (obj = nil) then
    begin
      Inc(i);
      if i < finstnumb then
        obj := Object_Data(instances[i].obj_index)
      else
        obj := nil;
    end
    else if (j = ftilenumb) or ((i < finstnumb) and (obj.depth > tiles[j].depth)) then
    begin
      inst := instances[i];
      spr := Sprite_Data(obj.sprite_index);
      if spr <> nil then
        spr.Draw(can, inst.x - xoff, inst.y - yoff);
      Inc(i);
      if i < finstnumb then
        obj := Object_Data(instances[i].obj_index)
      else
        obj := nil;
    end
    else
    begin
      tile := tiles[j];
      bg := Background_Data(tile.back_index);
      if bg <> nil then
        bg.DrawPart(can, tile.x - xoff, tile.y - yoff,
          Rect(tile.xoff, tile.yoff, tile.xoff + tile.w, tile.yoff + tile.h));
      Inc(j);
    end;
  end;
  DrawBackgroundsCanvas(True);
end;

end.
