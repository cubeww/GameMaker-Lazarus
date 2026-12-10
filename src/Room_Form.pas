unit Room_Form;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Types, LCLType, Forms, Controls, Graphics, Dialogs,
  StdCtrls, ExtCtrls, ComCtrls, Buttons, Menus, Spin,
  Room_Class;

type
  TRoomForm = class(TForm)
    ChangeLayerBtn: TButton;
    XPortEdit: TSpinEdit;
    XValueEdit: TSpinEdit;
    YPortEdit: TSpinEdit;
    WPortEdit: TSpinEdit;
    HPortEdit: TSpinEdit;
    XViewEdit: TSpinEdit;
    HBorderEdit: TSpinEdit;
    VBorderEdit: TSpinEdit;
    HSpEdit: TSpinEdit;
    VSpEdit: TSpinEdit;
    YValueEdit: TSpinEdit;
    YViewEdit: TSpinEdit;
    WViewEdit: TSpinEdit;
    HViewEdit: TSpinEdit;
    Panel1: TPanel;
    HSnapValue: TSpinEdit;
    VSnapValue: TSpinEdit;
    HSpeedEdit: TSpinEdit;
    VSpeedEdit: TSpinEdit;
    WidthValue: TSpinEdit;
    TabPages: TPageControl;
    TabSettings: TTabSheet;
    Panel8: TPanel;
    RoomCaption: TEdit;
    Value1Text: TStaticText;
    StaticText1: TStaticText;
    StaticText2: TStaticText;
    StaticText4: TStaticText;
    Panel4: TPanel;
    StatusBar1: TStatusBar;
    ImagePanel: TPanel;
    RoomImg: TImage;
    HScrollBar: TScrollBar;
    VScrollBar: TScrollBar;
    TabObjects: TTabSheet;
    Panel3: TPanel;
    TabBackgrounds: TTabSheet;
    TabViews: TTabSheet;
    TabTiles: TTabSheet;
    Label8: TLabel;
    NameEdit: TEdit;
    PersistentCheck: TCheckBox;
    CodeBtn: TButton;
    Splitter1: TSplitter;
    Panel5: TPanel;
    DrawBackgroundColorCheck: TCheckBox;
    ColorDialog1: TColorDialog;
    BackgroundList: TListBox;
    BackgroundMenu: TSpeedButton;
    BackgroundName: TPanel;
    StaticText3: TStaticText;
    StaticText5: TStaticText;
    StaticText6: TStaticText;
    HeightValue: TSpinEdit;
    SpeedValue: TSpinEdit;
    StaticText7: TStaticText;
    HTiledBtn: TCheckBox;
    VTiledBtn: TCheckBox;
    ForegroundCheck: TCheckBox;
    VisibleCheck: TCheckBox;
    Panel6: TPanel;
    EnableViewsCheck: TCheckBox;
    ViewList: TListBox;
    ViewDefined: TCheckBox;
    Panel7: TPanel;
    Panel9: TPanel;
    ScrollBox2: TScrollBox;
    TileImage: TImage;
    TileSetName: TPanel;
    TileSetMenu: TSpeedButton;
    ObjectMenu: TSpeedButton;
    ObjectName: TPanel;
    UnderlyingObjCheck: TCheckBox;
    Label3: TLabel;
    ScrollBox1: TScrollBox;
    ObjectImage: TImage;
    ShowMenu: TPopupMenu;
    ShowObjects1: TMenuItem;
    ShowTiles1: TMenuItem;
    ShowBackgrounds1: TMenuItem;
    ShowViews1: TMenuItem;
    DeleteUnderlyingTileCheck: TCheckBox;
    ShowForegrounds1: TMenuItem;
    DefaultImage: TImage;
    HiddenPages: TPageControl;
    ObjectPopup: TPopupMenu;
    ObjectDelete1: TMenuItem;
    ObjectDeleteAll1: TMenuItem;
    N1: TMenuItem;
    ObjectSendtoBack1: TMenuItem;
    ObjectBringtoFront1: TMenuItem;
    N2: TMenuItem;
    ObjectCreationCode1: TMenuItem;
    N3: TMenuItem;
    ObjectLock1: TMenuItem;
    Label9: TLabel;
    BackgroundColor: TShape;
    ToolBar1: TToolBar;
    Label1: TLabel;
    Label2: TLabel;
    GridBtn: TToolButton;
    ToolButton1: TToolButton;
    Label10: TLabel;
    N4: TMenuItem;
    SnaptoGrid1: TMenuItem;
    TilePopup: TPopupMenu;
    TileDelete1: TMenuItem;
    TileDeleteAll1: TMenuItem;
    MenuItem3: TMenuItem;
    TileSnapToGrid1: TMenuItem;
    MenuItem5: TMenuItem;
    TileLocked1: TMenuItem;
    OKBtn: TToolButton;
    ToolButton2: TToolButton;
    ShowBtn: TToolButton;
    LayerList: TComboBox;
    ClearBtn: TToolButton;
    ToolButton3: TToolButton;
    ShiftBtn: TToolButton;
    SortXBtn: TToolButton;
    SortYBtn: TToolButton;
    AddLayerBtn: TButton;
    DeleteLayerBtn: TButton;
    ChangePosition1: TMenuItem;
    TileChangePosition2: TMenuItem;
    LockAllBtn: TToolButton;
    UnlockAllBtn: TToolButton;
    IsometricBtn: TToolButton;
    UndoBtn: TToolButton;
    ToolButton4: TToolButton;
    StretchBtn: TCheckBox;
    ViewGroup: TGroupBox;
    PortGroup: TGroupBox;
    ObjectGroup: TGroupBox;
    ViewObjectMenu: TSpeedButton;
    ViewObjectName: TPanel;
    Label5: TLabel;
    Label6: TLabel;
    Label7: TLabel;
    Label11: TLabel;
    Label12: TLabel;
    Label13: TLabel;
    Label14: TLabel;
    Label4: TLabel;
    Label15: TLabel;
    Label16: TLabel;
    Label17: TLabel;
    Label18: TLabel;
    Label19: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure HeightValueKeyPress(Sender: TObject; var Key: Char);
    procedure HeightValueKeyUp(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure OKBtnClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure ObjectNameClick(Sender: TObject);
    procedure RoomImgMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure HSnapValueChange(Sender: TObject);
    procedure RoomCaptionChange(Sender: TObject);
    procedure RoomImgPaint(Sender: TObject);
    procedure SpeedValueKeyUp(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure TabViewsContextPopup(Sender: TObject; MousePos: TPoint; var Handled: Boolean);
    procedure WidthValueChange(Sender: TObject);
    procedure HeightValueChange(Sender: TObject);
    procedure SpeedValueChange(Sender: TObject);
    procedure ClearBtnClick(Sender: TObject);
    procedure ShiftBtnClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure PersistentCheckClick(Sender: TObject);
    procedure NameEditChange(Sender: TObject);
    procedure VSnapValueChange(Sender: TObject);
    procedure SortXBtnClick(Sender: TObject);
    procedure SortYBtnClick(Sender: TObject);
    procedure RoomImgMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure RoomImgMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure ImagePanelResize(Sender: TObject);
    procedure HScrollBarChange(Sender: TObject);
    procedure VScrollBarChange(Sender: TObject);
    procedure CodeBtnClick(Sender: TObject);
    procedure UnderlyingObjCheckClick(Sender: TObject);
    procedure DrawBackgroundColorCheckClick(Sender: TObject);
    procedure BackgroundListDrawItem(Control: TWinControl; Index: Integer; Rect: TRect; State: TOwnerDrawState);
    procedure VSpeedEditChange(Sender: TObject);
    procedure BackgroundListClick(Sender: TObject);
    procedure VisibleCheckClick(Sender: TObject);
    procedure ForegroundCheckClick(Sender: TObject);
    procedure HTiledBtnClick(Sender: TObject);
    procedure VTiledBtnClick(Sender: TObject);
    procedure XValueEditChange(Sender: TObject);
    procedure YValueEditChange(Sender: TObject);
    procedure HSpeedEditChange(Sender: TObject);
    procedure BackgroundNameClick(Sender: TObject);
    procedure EnableViewsCheckClick(Sender: TObject);
    procedure ViewListClick(Sender: TObject);
    procedure ViewListDrawItem(Control: TWinControl; Index: Integer; Rect: TRect; State: TOwnerDrawState);
    procedure ViewDefinedClick(Sender: TObject);
    procedure XViewEditChange(Sender: TObject);
    procedure YViewEditChange(Sender: TObject);
    procedure WViewEditChange(Sender: TObject);
    procedure HViewEditChange(Sender: TObject);
    procedure XPortEditChange(Sender: TObject);
    procedure YPortEditChange(Sender: TObject);
    procedure HBorderEditChange(Sender: TObject);
    procedure VBorderEditChange(Sender: TObject);
    procedure HSpEditChange(Sender: TObject);
    procedure VSpEditChange(Sender: TObject);
    procedure ViewObjectNameClick(Sender: TObject);
    procedure TabPagesChange(Sender: TObject);
    procedure TileSetNameClick(Sender: TObject);
    procedure TileImageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure ShowGrid1Click(Sender: TObject);
    procedure DeleteUnderlyingTileCheckClick(Sender: TObject);
    procedure FormKeyPress(Sender: TObject; var Key: Char);
    procedure ObjectDelete1Click(Sender: TObject);
    procedure ObjectDeleteAll1Click(Sender: TObject);
    procedure ObjectSendtoBack1Click(Sender: TObject);
    procedure ObjectBringtoFront1Click(Sender: TObject);
    procedure ObjectCreationCode1Click(Sender: TObject);
    procedure ObjectLock1Click(Sender: TObject);
    procedure ObjectPopupPopup(Sender: TObject);
    procedure BackgroundColorMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure GridBtnClick(Sender: TObject);
    procedure SnaptoGrid1Click(Sender: TObject);
    procedure TileDeleteAll1Click(Sender: TObject);
    procedure TileDelete1Click(Sender: TObject);
    procedure TileImageMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure TileSnapToGrid1Click(Sender: TObject);
    procedure TileLocked1Click(Sender: TObject);
    procedure TilePopupPopup(Sender: TObject);
    procedure AddLayerBtnClick(Sender: TObject);
    procedure LayerListChange(Sender: TObject);
    procedure DeleteLayerBtnClick(Sender: TObject);
    procedure ChangeLayerBtnClick(Sender: TObject);
    procedure ChangePosition1Click(Sender: TObject);
    procedure TileChangePosition2Click(Sender: TObject);
    procedure LockAllBtnClick(Sender: TObject);
    procedure UnlockAllBtnClick(Sender: TObject);
    procedure IsometricBtnClick(Sender: TObject);
    procedure UndoBtnClick(Sender: TObject);
    procedure StretchBtnClick(Sender: TObject);
    procedure WPortEditChange(Sender: TObject);
    procedure HPortEditChange(Sender: TObject);
    procedure FormMouseWheelDown(Sender: TObject; Shift: TShiftState; MousePos: TPoint; var Handled: Boolean);
    procedure FormMouseWheelUp(Sender: TObject; Shift: TShiftState; MousePos: TPoint; var Handled: Boolean);
  private
    theroom: CRoom;
    origroom: CRoom;
    origname: string;
    changed: Boolean;
    undoroom: CRoom;
    roomind: Integer;
    curobj: Integer;
    curinst: Integer;
    curbgr: Integer;
    curtileset: Integer;
    curtile: Integer;
    tilew: Integer;
    tileh: Integer;
    tilexoff: Integer;
    tileyoff: Integer;
    tilehsep: Integer;
    tilevsep: Integer;
    curtilex: Integer;
    curtiley: Integer;
    curtilew: Integer;
    curtileh: Integer;
    tilebmp: TBitmap;
    layers: array[0..1000] of Integer;
    layernumb: Integer;
    curlayer: Integer;
    curbgrind: Integer;
    curview: Integer;
    curviewobj: Integer;
    showgrid: Boolean;
    showbackgrounds: Boolean;
    showforegrounds: Boolean;
    showobjects: Boolean;
    showtiles: Boolean;
    showviews: Boolean;
    oldx: Integer;
    oldy: Integer;
    dragdx: Integer;
    dragdy: Integer;
    popx: Integer;
    popy: Integer;
    xoffset: Integer;
    yoffset: Integer;
    deleteunderlying: Boolean;
    deleteunderlyingtiles: Boolean;
    inpopup: Boolean;
    procedure Undo_Save;
    procedure Undo_Restore;
    procedure InitToolbar;
    procedure SnapPosition(var x, y: Integer);
    procedure InitSettings;
    function InstanceRect(n: Integer): TRect;
    function MergeRect(r1, r2: TRect): TRect;
    procedure InitObjects;
    procedure DrawObjectImage;
    procedure HandleObjectMouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure HandleObjectMouseMove(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure HandleObjectMouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    function TileRect(n: Integer): TRect;
    procedure InitTiles;
    procedure DrawTileSet;
    procedure NewTileSet;
    procedure TileLayers_Init;
    procedure TileLayers_Add(d: Integer);
    procedure TileLayers_Delete(d: Integer);
    procedure TileLayers_Change(dold, dnew: Integer);
    procedure HandleTileMouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure HandleTileMouseMove(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure HandleTileMouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure InitBackgrounds;
    procedure FillInBackground(n: Integer);
    procedure ReadOutBackground;
    procedure InitViews;
    procedure FillInView(n: Integer);
    procedure ReadOutView;
    procedure DrawBackgrounds(fore: Boolean; ARect: TRect);
    procedure DrawObjects(ARect: TRect);
    procedure DrawGrid(ARect: TRect);
    procedure DrawViews(ARect: TRect);
    procedure DrawRoomPart(ARect: TRect);
    procedure DrawRoom;
    procedure SetInfo(Shift: TShiftState; X, Y: Integer);
    procedure RedrawRoom;
    procedure RedrawRoomPart(ARect: TRect);
    procedure CheckSpinEditTextValue(ed: TSpinEdit);
    procedure AdaptImage;
  public
    { Public declarations }
  end;

function Room_ShowForm(ind: Integer): TRoomForm;

implementation

uses
  Room_Main, Maker_Form, Maker_Images, Maker_Preferences,
  Resource_Tree, Support_File, Support_ValuesDialog, Action_Code,
  Object_Class, Object_Main, Sprite_Class, Sprite_Main,
  Background_Class, Background_Main;

{$R *.lfm}

const
  CTRL_SHIFT_KEY = {$IFDEF DARWIN} ssMeta {$ELSE} ssCtrl {$ENDIF};

function Room_ShowForm(ind: Integer): TRoomForm;
begin
  Result := TRoomForm.Create(Application);
  Result.theroom := Room_Data(ind);
  Result.roomind := ind;
  if not pref_advanced then
    Result.TabTiles.PageControl := Result.HiddenPages;
  if not pref_advanced then
    Result.TabViews.PageControl := Result.HiddenPages;
  Result.PersistentCheck.Visible := pref_advanced;
  Result.CodeBtn.Visible := pref_advanced;
  Result.ImagePanel.DoubleBuffered := True;
  Result.origroom := CRoom.Create;
  Result.origroom.Assign(Result.theroom);
  Result.origname := Room_Name(ind);
  Result.changed := False;
  Result.undoroom := nil;
  Result.InitSettings;
  Result.InitObjects;
  Result.InitTiles;
  Result.InitBackgrounds;
  Result.InitViews;
  Result.ModalResult := mrCancel;
  Result.oldx := -100;
  Result.oldy := -100;
  Result.inpopup := False;
  Result.xoffset := 0;
  Result.yoffset := 0;
  Result.AdaptImage;
  Result.showobjects := True;
  Result.showtiles := True;
  Result.showbackgrounds := True;
  Result.showforegrounds := True;
  Result.showviews := False;
  Result.showgrid := True;
  if pref_rememberroomsettings and Result.theroom.editor.remember then
  begin
    Result.Width := Result.theroom.editor.width;
    Result.Height := Result.theroom.editor.height;
    Result.showgrid := Result.theroom.editor.showgrid;
    Result.showobjects := Result.theroom.editor.showobjects;
    Result.showtiles := Result.theroom.editor.showtiles;
    Result.showbackgrounds := Result.theroom.editor.showbackgrounds;
    Result.showforegrounds := Result.theroom.editor.showforegrounds;
    Result.showviews := Result.theroom.editor.showviews;
    Result.deleteunderlying := Result.theroom.editor.deleteunderlying;
    Result.UnderlyingObjCheck.Checked := Result.deleteunderlying;
    Result.deleteunderlyingtiles := Result.theroom.editor.deleteunderlyingtiles;
    Result.DeleteUnderlyingTileCheck.Checked := Result.deleteunderlyingtiles;
    Result.TabPages.ActivePageIndex := Result.theroom.editor.tab;
    Result.xoffset := Result.theroom.editor.xscroll;
    Result.HScrollBar.Position := Result.xoffset;
    Result.yoffset := Result.theroom.editor.yscroll;
    Result.VScrollBar.Position := Result.yoffset;
  end;
  MainForm.CorrectMDIPosition(Result);
  Result.TabPagesChange(nil);
  Result.BringToFront;
end;

procedure TRoomForm.Undo_Save;
begin
  if undoroom = nil then
    undoroom := CRoom.Create;
  if theroom <> nil then
    undoroom.Assign(theroom);
end;

procedure TRoomForm.Undo_Restore;
var
  tmp: CRoom;
begin
  if (undoroom <> nil) and (theroom <> nil) then
  begin
    tmp := CRoom.Create;
    tmp.Assign(theroom);
    theroom.Assign(undoroom);
    undoroom.Free;
    undoroom := tmp;
  end;
end;

procedure TRoomForm.InitToolbar;
begin
  IsometricBtn.Visible := pref_advanced;
  SortXBtn.Visible := pref_advanced;
  SortYBtn.Visible := pref_advanced;
  LockAllBtn.Visible := pref_advanced;
  UnlockAllBtn.Visible := pref_advanced;

  ClearBtn.Enabled := False;
  ShiftBtn.Enabled := False;
  SortXBtn.Enabled := False;
  SortYBtn.Enabled := False;
  LockAllBtn.Enabled := False;
  UnlockAllBtn.Enabled := False;

  if TabPages.ActivePage = TabObjects then
  begin
    ClearBtn.Enabled := True;
    ClearBtn.Hint := 'Clear all instances from the room';
    ShiftBtn.Enabled := True;
    ShiftBtn.Hint := 'Shift all instances by a given amount';
    SortXBtn.Enabled := True;
    SortXBtn.Hint := 'Sort all instances by x-coordinate';
    SortYBtn.Enabled := True;
    SortYBtn.Hint := 'Sort all instances by y-coordinate';
    LockAllBtn.Enabled := True;
    LockAllBtn.Hint := 'Lock all instances';
    UnlockAllBtn.Enabled := True;
    UnlockAllBtn.Hint := 'Unlock all instances';
  end;

  if TabPages.ActivePage = TabTiles then
  begin
    ClearBtn.Enabled := True;
    ClearBtn.Hint := 'Clear all tiles in the current layer';
    ShiftBtn.Enabled := True;
    ShiftBtn.Hint := 'Shift all tiles in the current layer by a given amount';
    SortXBtn.Enabled := True;
    SortXBtn.Hint := 'Sort all tiles in the current layer by x-coordinate';
    SortYBtn.Enabled := True;
    SortYBtn.Hint := 'Sort all tiles in the current layer by y-coordinate';
    LockAllBtn.Enabled := True;
    LockAllBtn.Hint := 'Lock all tiles in the current layer';
    UnlockAllBtn.Enabled := True;
    UnlockAllBtn.Hint := 'Unlock all tiles in the current layer';
  end;

  HSnapValue.Value := theroom.snapx;
  VSnapValue.Value := theroom.snapy;
  GridBtn.Down := showgrid;
  IsometricBtn.Down := theroom.isometric;
  ShowObjects1.Checked := showobjects;
  ShowTiles1.Checked := showtiles;
  ShowBackgrounds1.Checked := showbackgrounds;
  ShowForegrounds1.Checked := showforegrounds;
  ShowViews1.Checked := showviews;
end;

procedure TRoomForm.SnapPosition(var x, y: Integer);
var
  xx, yy: Integer;
  dx, dy: Real;
begin
  if theroom.isometric then
  begin
    xx := theroom.snapx * (x div theroom.snapx);
    yy := theroom.snapy * (y div theroom.snapy);
    dx := (x - xx) / theroom.snapx - 0.5;
    dy := (y - yy) / theroom.snapy - 0.5;
    if (dx < 0) and (Abs(dx) + Abs(dy) > 0.5) then
      xx := xx - theroom.snapx div 2;
    if (dx > 0) and (Abs(dx) + Abs(dy) > 0.5) then
      xx := xx + theroom.snapx div 2;
    if (dy < 0) and (Abs(dx) + Abs(dy) > 0.5) then
      yy := yy - theroom.snapy div 2;
    if (dy > 0) and (Abs(dx) + Abs(dy) > 0.5) then
      yy := yy + theroom.snapy div 2;
    x := xx;
    y := yy;
  end
  else
  begin
    x := theroom.snapx * (x div theroom.snapx);
    y := theroom.snapy * (y div theroom.snapy);
  end;
end;

procedure TRoomForm.UndoBtnClick(Sender: TObject);
begin
  Undo_Restore;
  RedrawRoom;
end;

procedure TRoomForm.ClearBtnClick(Sender: TObject);
begin
  Undo_Save;
  if TabPages.ActivePage = TabObjects then
  begin
    if MessageDlg('Are you sure you want to delete all object instances?',
      mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
      Exit;
    Undo_Save;
    theroom.DeleteAll;
  end;
  if TabPages.ActivePage = TabTiles then
  begin
    if MessageDlg('Are you sure you want to delete all tiles in the current layer?',
      mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
      Exit;
    Undo_Save;
    theroom.DeleteAllTiles(curlayer);
  end;
  RedrawRoom;
  Room_Changed := True;
  changed := True;
end;

procedure TRoomForm.ShiftBtnClick(Sender: TObject);
var
  dx, dy: Integer;
begin
  dx := theroom.snapx;
  dy := theroom.snapy;
  if TabPages.ActivePage = TabObjects then
  begin
    if not Query2Values('Shifting all instances', 'Horizontal:', dx, 'Vertical:', dy,
      -999999, 999999, -999999, 999999) then
      Exit;
    Undo_Save;
    theroom.Shift(dx, dy);
  end;
  if TabPages.ActivePage = TabTiles then
  begin
    if not Query2Values('Shifting all tiles in the layer', 'Horizontal:', dx, 'Vertical:', dy,
      -999999, 999999, -999999, 999999) then
      Exit;
    Undo_Save;
    theroom.ShiftTiles(dx, dy, curlayer);
  end;
  RedrawRoom;
  Room_Changed := True;
  changed := True;
end;

procedure TRoomForm.SortXBtnClick(Sender: TObject);
begin
  if TabPages.ActivePage = TabObjects then
  begin
    Undo_Save;
    theroom.SortInstances(1);
  end;
  if TabPages.ActivePage = TabTiles then
  begin
    Undo_Save;
    theroom.SortTiles(1, curlayer);
  end;
  Room_Changed := True;
  changed := True;
  RedrawRoom;
end;

procedure TRoomForm.SortYBtnClick(Sender: TObject);
begin
  if TabPages.ActivePage = TabObjects then
  begin
    Undo_Save;
    theroom.SortInstances(2);
  end;
  if TabPages.ActivePage = TabTiles then
  begin
    Undo_Save;
    theroom.SortTiles(2, curlayer);
  end;
  Room_Changed := True;
  changed := True;
  RedrawRoom;
end;

procedure TRoomForm.LockAllBtnClick(Sender: TObject);
begin
  if TabPages.ActivePage = TabObjects then
  begin
    Undo_Save;
    theroom.Lock(True);
  end;
  if TabPages.ActivePage = TabTiles then
  begin
    Undo_Save;
    theroom.LockTiles(True, curlayer);
  end;
  Room_Changed := True;
  changed := True;
end;

procedure TRoomForm.UnlockAllBtnClick(Sender: TObject);
begin
  if TabPages.ActivePage = TabObjects then
  begin
    Undo_Save;
    theroom.Lock(False);
  end;
  if TabPages.ActivePage = TabTiles then
  begin
    Undo_Save;
    theroom.LockTiles(False, curlayer);
  end;
  Room_Changed := True;
  changed := True;
end;

procedure TRoomForm.HSnapValueChange(Sender: TObject);
begin
  if HSnapValue.Value <> theroom.snapx then
  begin
    theroom.snapx := HSnapValue.Value;
    Room_Changed := True;
    changed := True;
    if showgrid then
      RedrawRoom;
  end;
end;

procedure TRoomForm.VSnapValueChange(Sender: TObject);
begin
  if VSnapValue.Value <> theroom.snapy then
  begin
    theroom.snapy := VSnapValue.Value;
    Room_Changed := True;
    changed := True;
    if showgrid then
      RedrawRoom;
  end;
end;

procedure TRoomForm.GridBtnClick(Sender: TObject);
begin
  showgrid := GridBtn.Down;
  RedrawRoom;
end;

procedure TRoomForm.IsometricBtnClick(Sender: TObject);
begin
  theroom.isometric := IsometricBtn.Down;
  RedrawRoom;
end;

procedure TRoomForm.ShowGrid1Click(Sender: TObject);
var
  mi: TMenuItem;
begin
  mi := Sender as TMenuItem;
  mi.Checked := not mi.Checked;
  case mi.Tag of
    0: showobjects := mi.Checked;
    1: showtiles := mi.Checked;
    3: showbackgrounds := mi.Checked;
    4: showforegrounds := mi.Checked;
    5: showviews := mi.Checked;
  end;
  RedrawRoom;
end;

procedure TRoomForm.InitSettings;
begin
  NameEdit.Text := Room_Name(roomind);
  RoomCaption.Text := theroom.caption;
  WidthValue.Value := theroom.width;
  HeightValue.Value := theroom.height;
  SpeedValue.Value := theroom.speed;
  PersistentCheck.Checked := theroom.persistent;
end;

procedure TRoomForm.NameEditChange(Sender: TObject);
begin
  if NameEdit.Text <> Room_Name(roomind) then
  begin
    Room_SetName(roomind, NameEdit.Text);
    ResourceTree_Repaint;
    Room_Changed := True;
    changed := True;
  end;
end;

procedure TRoomForm.RoomCaptionChange(Sender: TObject);
begin
  if RoomCaption.Text <> theroom.caption then
  begin
    theroom.caption := RoomCaption.Text;
    Room_Changed := True;
    changed := True;
  end;
end;

procedure TRoomForm.RoomImgPaint(Sender: TObject);
begin
  DrawRoom;
end;

procedure TRoomForm.SpeedValueKeyUp(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
end;

procedure TRoomForm.TabViewsContextPopup(Sender: TObject; MousePos: TPoint; var Handled: Boolean);
begin
end;

procedure TRoomForm.WidthValueChange(Sender: TObject);
begin
  if WidthValue.Value <> theroom.width then
  begin
    theroom.width := WidthValue.Value;
    AdaptImage;
    RedrawRoom;
    Room_Changed := True;
    changed := True;
    if Sender <> nil then
      CheckSpinEditTextValue(Sender as TSpinEdit);
  end;
end;

procedure TRoomForm.HeightValueChange(Sender: TObject);
begin
  if HeightValue.Value <> theroom.height then
  begin
    theroom.height := HeightValue.Value;
    AdaptImage;
    RedrawRoom;
    Room_Changed := True;
    changed := True;
    if Sender <> nil then
      CheckSpinEditTextValue(Sender as TSpinEdit);
  end;
end;

procedure TRoomForm.SpeedValueChange(Sender: TObject);
begin
  if SpeedValue.Value <> theroom.speed then
  begin
    theroom.speed := SpeedValue.Value;
    Room_Changed := True;
    changed := True;
    if Sender <> nil then
      CheckSpinEditTextValue(Sender as TSpinEdit);
  end;
end;

procedure TRoomForm.PersistentCheckClick(Sender: TObject);
begin
  if PersistentCheck.Checked <> theroom.persistent then
  begin
    theroom.persistent := PersistentCheck.Checked;
    Room_Changed := True;
    changed := True;
  end;
end;

procedure TRoomForm.CodeBtnClick(Sender: TObject);
var
  str: string;
  who: Integer;
begin
  str := theroom.code;
  who := -1;
  if (not pref_codeeditorinternal) and (pref_codeeditor <> '') and FileExists(pref_codeeditor) then
  begin
    MainForm.Hide;
    str := File_EditExternal(str, pref_codeeditor);
    MainForm.Show;
    theroom.code := str;
    Room_Changed := True;
    changed := True;
  end
  else
  begin
    if Action_ShowCodeForm(str, who, 'Room Creation Code', True, False) then
    begin
      theroom.code := str;
      Room_Changed := True;
      changed := True;
    end;
  end;
end;

function TRoomForm.InstanceRect(n: Integer): TRect;
var
  obj: CObject;
  spr: CSprite;
begin
  Result := Types.Rect(10000000, 10000000, 0, 0);
  obj := Object_Data(theroom.instances[n].obj_index);
  if obj = nil then
    Exit;
  spr := Sprite_Data(obj.sprite_index);
  if spr = nil then
  begin
    Result.Left := theroom.instances[n].x;
    Result.Right := theroom.instances[n].x + 16;
    Result.Top := theroom.instances[n].y;
    Result.Bottom := theroom.instances[n].y + 16;
  end
  else
  begin
    Result.Left := theroom.instances[n].x - spr.xorigin;
    Result.Right := theroom.instances[n].x - spr.xorigin + spr.width;
    Result.Top := theroom.instances[n].y - spr.yorigin;
    Result.Bottom := theroom.instances[n].y - spr.yorigin + spr.height;
  end;
end;

function TRoomForm.MergeRect(r1, r2: TRect): TRect;
begin
  if r1.Left < r2.Left then
    Result.Left := r1.Left
  else
    Result.Left := r2.Left;
  if r1.Right > r2.Right then
    Result.Right := r1.Right
  else
    Result.Right := r2.Right;
  if r1.Top < r2.Top then
    Result.Top := r1.Top
  else
    Result.Top := r2.Top;
  if r1.Bottom > r2.Bottom then
    Result.Bottom := r1.Bottom
  else
    Result.Bottom := r2.Bottom;
end;

procedure TRoomForm.InitObjects;
var
  i: Integer;
begin
  curobj := -1;
  for i := 0 to Object_Number - 1 do
    if Object_Exists(i) then
      curobj := i;
  if curobj = -1 then
    ObjectName.Caption := '<undefined>'
  else
    ObjectName.Caption := Object_Name(curobj);
  curinst := -1;
  deleteunderlying := True;
  DrawObjectImage;
end;

procedure TRoomForm.DrawObjectImage;
var
  spr: CSprite;
  bmp: TBitmap;
  xx, yy: Integer;
begin
  spr := nil;
  if (curobj >= 0) and Object_Exists(curobj) then
    if Object_Data(curobj) <> nil then
      spr := Sprite_Data(Object_Data(curobj).sprite_index);
  ObjectImage.Visible := False;
  if spr <> nil then
  begin
    bmp := spr.GetBitmapDD(0);
    if bmp <> nil then
    begin
      ObjectImage.Picture.Assign(bmp);
      ObjectImage.Visible := True;
      ObjectImage.Transparent := bmp.Transparent;
    end;
    bmp.Free;
    xx := spr.xorigin;
    yy := spr.yorigin;
    with ObjectImage.Picture.Bitmap.Canvas do
    begin
      Pen.Color := clWhite;
      Pen.Mode := pmXor;
      Pen.Width := 1;
      MoveTo(xx - 32, yy);
      LineTo(xx + 32, yy);
      MoveTo(xx, yy - 32);
      LineTo(xx, yy + 32);
    end;
  end;
end;

procedure TRoomForm.ObjectNameClick(Sender: TObject);
var
  res: Integer;
begin
  inpopup := True;
  res := ResourceTree_ShowPopupMenu(1, '');
  inpopup := False;
  if res >= 0 then
  begin
    curobj := res;
    DrawObjectImage;
    if curobj <> -100 then
    begin
      if curobj = -1 then
        ObjectName.Caption := '<undefined>'
      else
        ObjectName.Caption := Object_Name(curobj);
    end;
  end;
end;

procedure TRoomForm.UnderlyingObjCheckClick(Sender: TObject);
begin
  deleteunderlying := UnderlyingObjCheck.Checked;
end;

procedure TRoomForm.ObjectPopupPopup(Sender: TObject);
var
  ind: Integer;
begin
  ind := theroom.TopInstanceAt(popx, popy);
  if (ind >= 0) and (ind < theroom.instnumb) then
  begin
    ObjectLock1.Checked := theroom.instances[ind].locked;
    ObjectLock1.Visible := pref_advanced;
    ObjectCreationCode1.Visible := pref_advanced;
    Undo_Save;
  end;
end;

procedure TRoomForm.ObjectDelete1Click(Sender: TObject);
var
  ind: Integer;
  r: TRect;
begin
  ind := theroom.TopInstanceAt(popx, popy);
  if (ind >= 0) and (ind < theroom.instnumb) then
  begin
    if not theroom.instances[ind].locked then
    begin
      r := InstanceRect(ind);
      theroom.Delete(ind);
      RedrawRoomPart(r);
      Room_Changed := True;
      changed := True;
    end;
  end;
end;

procedure TRoomForm.ObjectDeleteAll1Click(Sender: TObject);
var
  ind: Integer;
  r: TRect;
begin
  ind := theroom.TopInstanceAt(popx, popy);
  if (ind >= 0) and (ind < theroom.instnumb) then
  begin
    r := InstanceRect(-1);
    repeat
      ind := theroom.TopInstanceAt(popx, popy);
      if (ind < 0) or (ind >= theroom.instnumb) then
        Break;
      if theroom.instances[ind].locked then
        Break;
      r := MergeRect(r, InstanceRect(ind));
      theroom.Delete(ind);
      Room_Changed := True;
      changed := True;
    until ind < 0;
    RedrawRoomPart(r);
  end;
end;

procedure TRoomForm.ChangePosition1Click(Sender: TObject);
var
  ind: Integer;
  r: TRect;
  inst: RInstance;
begin
  ind := theroom.TopInstanceAt(popx, popy);
  if (ind >= 0) and (ind < theroom.instnumb) then
  begin
    if not theroom.instances[ind].locked then
    begin
      r := InstanceRect(ind);
      inst := theroom.instances[ind];
      if Query2Values('Change the position of the instance', 'X:', inst.x, 'Y:', inst.y,
        0, 9999, 0, 9999) then
      begin
        theroom.instances[ind] := inst;
        r := MergeRect(r, InstanceRect(ind));
        RedrawRoomPart(r);
        Room_Changed := True;
        changed := True;
      end;
    end;
  end;
end;

procedure TRoomForm.SnaptoGrid1Click(Sender: TObject);
var
  ind: Integer;
  r: TRect;
  inst: RInstance;
begin
  ind := theroom.TopInstanceAt(popx, popy);
  if (ind >= 0) and (ind < theroom.instnumb) then
  begin
    if not theroom.instances[ind].locked then
    begin
      r := InstanceRect(ind);
      inst := theroom.instances[ind];
      SnapPosition(inst.x, inst.y);
      theroom.instances[ind] := inst;
      r := MergeRect(r, InstanceRect(ind));
      RedrawRoomPart(r);
      Room_Changed := True;
      changed := True;
    end;
  end;
end;

procedure TRoomForm.ObjectSendtoBack1Click(Sender: TObject);
var
  ind: Integer;
  r: TRect;
begin
  ind := theroom.TopInstanceAt(popx, popy);
  if (ind >= 0) and (ind < theroom.instnumb) then
  begin
    if not theroom.instances[ind].locked then
    begin
      r := InstanceRect(ind);
      theroom.SendToBack(ind);
      RedrawRoomPart(r);
      Room_Changed := True;
      changed := True;
    end;
  end;
end;

procedure TRoomForm.ObjectBringtoFront1Click(Sender: TObject);
var
  ind: Integer;
  r: TRect;
begin
  ind := theroom.BottomInstanceAt(popx, popy);
  if (ind >= 0) and (ind < theroom.instnumb) then
  begin
    if not theroom.instances[ind].locked then
    begin
      r := InstanceRect(ind);
      theroom.BringToFront(ind);
      RedrawRoomPart(r);
      Room_Changed := True;
      changed := True;
    end;
  end;
end;

procedure TRoomForm.ObjectLock1Click(Sender: TObject);
var
  ind: Integer;
  inst: RInstance;
begin
  ind := theroom.TopInstanceAt(popx, popy);
  if (ind >= 0) and (ind < theroom.instnumb) then
  begin
    inst := theroom.instances[ind];
    inst.locked := not inst.locked;
    theroom.instances[ind] := inst;
    Room_Changed := True;
    changed := True;
  end;
end;

procedure TRoomForm.ObjectCreationCode1Click(Sender: TObject);
var
  ind: Integer;
  inst: RInstance;
  str: string;
  who: Integer;
begin
  ind := theroom.TopInstanceAt(popx, popy);
  if (ind >= 0) and (ind < theroom.instnumb) then
  begin
    inst := theroom.instances[ind];
    str := inst.code;
    who := -1;
    if (not pref_codeeditorinternal) and (pref_codeeditor <> '') and FileExists(pref_codeeditor) then
    begin
      MainForm.Hide;
      str := File_EditExternal(str, pref_codeeditor);
      MainForm.Show;
    end
    else
    begin
      if not Action_ShowCodeForm(str, who,
        'Instance Creation Code for Instance of ' + Object_Name(inst.obj_index), True, False) then
        Exit;
    end;
    if str <> inst.code then
    begin
      inst.code := str;
      theroom.instances[ind] := inst;
      Room_Changed := True;
      changed := True;
    end;
  end;
end;

procedure TRoomForm.HandleObjectMouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  ind: Integer;
  r: TRect;
begin
  if Button = mbLeft then
  begin
    if CTRL_SHIFT_KEY in Shift then
    begin
      ind := theroom.TopInstanceAt(X, Y);
      if ind < 0 then
        Exit;
      Undo_Save;
      dragdx := theroom.instances[ind].x - X;
      dragdy := theroom.instances[ind].y - Y;
      if theroom.instances[ind].locked then
        curinst := -1
      else
        curinst := theroom.instances[ind].id;
    end
    else if curobj >= 0 then
    begin
      Undo_Save;
      if not (ssAlt in Shift) then
        SnapPosition(X, Y);
      if deleteunderlying and (ssShift in Shift) then
      begin
        popx := X;
        popy := Y;
        ObjectDeleteAll1Click(nil);
      end;
      ind := theroom.Add(X, Y, curobj);
      curinst := theroom.instances[ind].id;
      dragdx := 0;
      dragdy := 0;
      r := InstanceRect(ind);
      RedrawRoomPart(r);
      Room_Changed := True;
      changed := True;
    end;
  end;
  if Button = mbRight then
  begin
    if CTRL_SHIFT_KEY in Shift then
    begin
      popx := X;
      popy := Y;
      if theroom.TopInstanceAt(X, Y) >= 0 then
        ObjectPopup.Popup(Mouse.CursorPos.X, Mouse.CursorPos.Y);
    end
    else
    begin
      Undo_Save;
      popx := X;
      popy := Y;
      if ssShift in Shift then
        ObjectDeleteAll1Click(nil)
      else
        ObjectDelete1Click(nil);
    end;
  end;
end;

procedure TRoomForm.HandleObjectMouseMove(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  ind: Integer;
  r: TRect;
  inst: RInstance;
begin
  if Button = mbLeft then
  begin
    if (ssShift in Shift) and (curobj >= 0) and (not (CTRL_SHIFT_KEY in Shift)) then
    begin
      ind := theroom.Find(curinst);
      if not (ssAlt in Shift) then
        SnapPosition(X, Y);
      if (ind >= 0) and (theroom.TopInstanceAt(X, Y) = ind) then
        Exit;
      if deleteunderlying then
      begin
        popx := X;
        popy := Y;
        ObjectDeleteAll1Click(nil);
      end;
      ind := theroom.Add(X, Y, curobj);
      curinst := theroom.instances[ind].id;
      r := InstanceRect(ind);
      RedrawRoomPart(r);
      Room_Changed := True;
      changed := True;
    end
    else
    begin
      ind := theroom.Find(curinst);
      if ind < 0 then
        Exit;
      if ssAlt in Shift then
      begin
        X := X + dragdx;
        Y := Y + dragdy;
      end
      else
        SnapPosition(X, Y);
      r := InstanceRect(ind);
      inst := theroom.instances[ind];
      inst.x := X;
      inst.y := Y;
      theroom.instances[ind] := inst;
      r := MergeRect(r, InstanceRect(ind));
      RedrawRoomPart(r);
      Room_Changed := True;
      changed := True;
    end;
  end;
  if (Button = mbRight) and (not (CTRL_SHIFT_KEY in Shift)) then
  begin
    popx := X;
    popy := Y;
    if ssShift in Shift then
      ObjectDeleteAll1Click(nil)
    else
      ObjectDelete1Click(nil);
  end;
end;

procedure TRoomForm.HandleObjectMouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  ind, xx: Integer;
  inst: RInstance;
  r: TRect;
begin
  ind := theroom.Find(curinst);
  if deleteunderlying and (ind >= 0) then
  begin
    inst := theroom.instances[ind];
    xx := inst.x;
    inst.x := -10000000;
    theroom.instances[ind] := inst;
    inst.x := xx;
    if not (ssAlt in Shift) then
      SnapPosition(X, Y);
    popx := X;
    popy := Y;
    ObjectDeleteAll1Click(nil);
    ind := theroom.Find(curinst);
    theroom.instances[ind] := inst;
    r := InstanceRect(ind);
    RedrawRoomPart(r);
  end;
  curinst := -1;
end;

function TRoomForm.TileRect(n: Integer): TRect;
begin
  Result := Types.Rect(10000000, 10000000, 0, 0);
  if (n >= 0) and (n < theroom.tilenumb) then
  begin
    Result.Left := theroom.tiles[n].x;
    Result.Right := theroom.tiles[n].x + theroom.tiles[n].w;
    Result.Top := theroom.tiles[n].y;
    Result.Bottom := theroom.tiles[n].y + theroom.tiles[n].h;
  end;
end;

procedure TRoomForm.InitTiles;
var
  i: Integer;
begin
  deleteunderlyingtiles := True;
  tilew := 16;
  tileh := 16;
  tilexoff := 0;
  tileyoff := 0;
  tilehsep := 0;
  tilevsep := 0;
  curtilex := 0;
  curtiley := 0;
  curtilew := 16;
  curtileh := 16;
  curtile := -1;
  curtileset := -1;
  for i := 0 to Background_Number - 1 do
    if Background_Exists(i) then
      curtileset := i;
  if curtileset >= 0 then
    TileSetName.Caption := Background_Name(curtileset)
  else
    TileSetName.Caption := '<undefined>';
  tilebmp := nil;
  NewTileSet;
  DrawTileSet;
  TileLayers_Init;
end;

procedure TRoomForm.DrawTileSet;
var
  bmp: TBitmap;
begin
  if tilebmp <> nil then
  begin
    bmp := TileImage.Picture.Bitmap;
    TileImage.Width := tilebmp.Width;
    TileImage.Height := tilebmp.Height;
    bmp.Canvas.Draw(0, 0, tilebmp);
    bmp.Canvas.Pen.Color := clWhite;
    bmp.Canvas.Pen.Mode := pmXor;
    bmp.Canvas.Pen.Width := 3;
    bmp.Canvas.Brush.Style := bsClear;
    bmp.Canvas.Rectangle(curtilex - 1, curtiley - 1, curtilex + curtilew + 1, curtiley + curtileh + 1);
  end;
  TileImage.Visible := (tilebmp <> nil);
end;

procedure TRoomForm.NewTileSet;
var
  bgr: CBackground;
begin
  if tilebmp <> nil then
  begin
    tilebmp.Free;
    tilebmp := nil;
  end;
  if (curtileset >= 0) and Background_Exists(curtileset) then
  begin
    bgr := Background_Data(curtileset);
    if bgr.tileset then
    begin
      tilew := bgr.tilewidth;
      tileh := bgr.tileheight;
      tilexoff := bgr.tilehoff;
      tileyoff := bgr.tilevoff;
      tilehsep := bgr.tilehsep;
      tilevsep := bgr.tilevsep;
    end
    else
    begin
      tilew := bgr.width;
      tileh := bgr.height;
      tilexoff := 0;
      tileyoff := 0;
      tilehsep := 0;
      tilevsep := 0;
    end;
    curtilew := tilew;
    curtileh := tileh;
    tilebmp := bgr.GetBitmapDD;
    if tilebmp <> nil then
    begin
      tilebmp.Transparent := False;
      TileImage.Picture.Assign(tilebmp);
    end;
  end;
end;

procedure TRoomForm.TileImageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  xoff, yoff, w, h: Integer;
begin
  if ssLeft in Shift then
  begin
    if (ssAlt in Shift) or (ssShift in Shift) or (CTRL_SHIFT_KEY in Shift) then
    begin
      if CTRL_SHIFT_KEY in Shift then
      begin
        xoff := 0;
        yoff := 0;
        w := theroom.snapx;
        h := theroom.snapy;
      end
      else if ssAlt in Shift then
      begin
        xoff := 0;
        yoff := 0;
        w := 1;
        h := 1;
      end
      else
      begin
        xoff := tilexoff;
        yoff := tileyoff;
        w := tilew;
        h := tileh;
      end;
      if w < 1 then w := 1;
      if h < 1 then h := 1;
      curtilex := xoff + w * ((X - xoff) div w);
      curtiley := yoff + h * ((Y - yoff) div h);
      curtilew := w;
      curtileh := h;
      DrawTileSet;
    end
    else
    begin
      if tilew + tilehsep > 0 then
        curtilex := tilexoff + (tilew + tilehsep) * ((X - tilexoff) div (tilew + tilehsep))
      else
        curtilex := tilexoff;
      if tileh + tilevsep > 0 then
        curtiley := tileyoff + (tileh + tilevsep) * ((Y - tileyoff) div (tileh + tilevsep))
      else
        curtiley := tileyoff;
      curtilew := tilew;
      curtileh := tileh;
      DrawTileSet;
    end;
  end;
end;

procedure TRoomForm.TileImageMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  w, h: Integer;
begin
  if ssLeft in Shift then
  begin
    if (ssAlt in Shift) or (ssShift in Shift) or (CTRL_SHIFT_KEY in Shift) then
    begin
      if CTRL_SHIFT_KEY in Shift then
      begin
        w := theroom.snapx;
        h := theroom.snapy;
      end
      else if ssAlt in Shift then
      begin
        w := 1;
        h := 1;
      end
      else
      begin
        w := tilew;
        h := tileh;
      end;
      if w < 1 then w := 1;
      if h < 1 then h := 1;
      if X <= curtilex + w then
        curtilew := w
      else
        curtilew := w * ((X - curtilex) div w + 1);
      if Y <= curtiley + h then
        curtileh := h
      else
        curtileh := h * ((Y - curtiley) div h + 1);
      DrawTileSet;
    end
    else
    begin
      if tilew + tilehsep > 0 then
        curtilex := tilexoff + (tilew + tilehsep) * ((X - tilexoff) div (tilew + tilehsep))
      else
        curtilex := tilexoff;
      if tileh + tilevsep > 0 then
        curtiley := tileyoff + (tileh + tilevsep) * ((Y - tileyoff) div (tileh + tilevsep))
      else
        curtiley := tileyoff;
      curtilew := tilew;
      curtileh := tileh;
      DrawTileSet;
    end;
  end;
end;

procedure TRoomForm.TileSetNameClick(Sender: TObject);
var
  res: Integer;
begin
  res := ResourceTree_ShowPopupMenu(6, '');
  if res >= -1 then
  begin
    curtileset := res;
    NewTileSet;
    DrawTileSet;
    if curtileset >= 0 then
      TileSetName.Caption := Background_Name(curtileset)
    else
      TileSetName.Caption := '<undefined>';
  end;
end;

procedure TRoomForm.DeleteUnderlyingTileCheckClick(Sender: TObject);
begin
  deleteunderlyingtiles := DeleteUnderlyingTileCheck.Checked;
end;

procedure TRoomForm.TileLayers_Init;
var
  i, j: Integer;
  isnew: Boolean;
begin
  layernumb := 0;
  theroom.SortTiles(0, 0);
  for i := 0 to theroom.tilenumb - 1 do
  begin
    isnew := True;
    for j := 0 to layernumb - 1 do
      if theroom.tiles[i].depth = layers[j] then
        isnew := False;
    if isnew then
    begin
      Inc(layernumb);
      layers[layernumb - 1] := theroom.tiles[i].depth;
    end;
  end;
  if layernumb = 0 then
  begin
    layernumb := 1;
    layers[0] := 1000000;
  end;
  LayerList.Items.Clear;
  for i := 0 to layernumb - 1 do
    LayerList.Items.Add('Layer ' + IntToStr(layers[i]));
  LayerList.ItemIndex := 0;
  curlayer := layers[0];
end;

procedure TRoomForm.TileLayers_Add(d: Integer);
var
  i, j: Integer;
begin
  i := 0;
  while (i < layernumb) and (layers[i] > d) do
    Inc(i);
  if (i = layernumb) or (layers[i] <> d) then
  begin
    for j := layernumb - 1 downto i do
      layers[j + 1] := layers[j];
    layers[i] := d;
    Inc(layernumb);
  end;
  LayerList.Items.Clear;
  for j := 0 to layernumb - 1 do
    LayerList.Items.Add('Layer ' + IntToStr(layers[j]));
  LayerList.ItemIndex := i;
  curlayer := d;
end;

procedure TRoomForm.TileLayers_Delete(d: Integer);
var
  i, j: Integer;
begin
  theroom.DeleteAllTiles(d);
  i := 0;
  while (i < layernumb) and (layers[i] <> d) do
    Inc(i);
  if i = layernumb then
    Exit;
  for j := i to layernumb - 2 do
    layers[j] := layers[j + 1];
  Dec(layernumb);
  if layernumb = 0 then
  begin
    layernumb := 1;
    layers[0] := 1000000;
  end;
  if i >= layernumb then
    i := layernumb - 1;
  curlayer := layers[i];
  LayerList.Items.Clear;
  for j := 0 to layernumb - 1 do
    LayerList.Items.Add('Layer ' + IntToStr(layers[j]));
  LayerList.ItemIndex := i;
end;

procedure TRoomForm.TileLayers_Change(dold, dnew: Integer);
var
  i, j, k: Integer;
  tile: RTile;
begin
  for i := 0 to theroom.tilenumb - 1 do
  begin
    tile := theroom.tiles[i];
    if tile.depth = dold then
      tile.depth := dnew;
    theroom.tiles[i] := tile;
  end;
  j := 0;
  while (j < layernumb) and (layers[j] <> dold) do
    Inc(j);
  if j = layernumb then
    Exit;
  for i := j to layernumb - 2 do
    layers[i] := layers[i + 1];
  Dec(layernumb);
  k := 0;
  while (k < layernumb) and (layers[k] > dnew) do
    Inc(k);
  if (k = layernumb) or (layers[k] <> dnew) then
  begin
    for i := layernumb - 1 downto k do
      layers[i + 1] := layers[i];
    layers[k] := dnew;
    Inc(layernumb);
  end;
  LayerList.Items.Clear;
  for i := 0 to layernumb - 1 do
    LayerList.Items.Add('Layer ' + IntToStr(layers[i]));
  LayerList.ItemIndex := k;
  curlayer := dnew;
end;

procedure TRoomForm.LayerListChange(Sender: TObject);
begin
  curlayer := layers[LayerList.ItemIndex];
  DrawRoom;
end;

procedure TRoomForm.AddLayerBtnClick(Sender: TObject);
var
  d: Integer;
begin
  d := curlayer;
  if Query1Value('Add a new tile layer', 'Depth:', d, -99999, 99999) then
  begin
    TileLayers_Add(d);
    DrawRoom;
  end;
end;

procedure TRoomForm.DeleteLayerBtnClick(Sender: TObject);
begin
  if MessageDlg('Deleting the current layer will remove all tiles on it. Are you sure you want to continue?',
    mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    Undo_Save;
    TileLayers_Delete(curlayer);
    DrawRoom;
    Room_Changed := True;
    changed := True;
  end;
end;

procedure TRoomForm.ChangeLayerBtnClick(Sender: TObject);
var
  d: Integer;
begin
  d := curlayer;
  if Query1Value('Change the depth of a tile layer', 'Depth:', d, 0, 9999) then
  begin
    if d <> curlayer then
    begin
      Undo_Save;
      TileLayers_Change(curlayer, d);
      DrawRoom;
      Room_Changed := True;
      changed := True;
    end;
  end;
end;

procedure TRoomForm.TilePopupPopup(Sender: TObject);
var
  ind: Integer;
begin
  ind := theroom.TopTileAt(popx, popy, curlayer);
  if (ind >= 0) and (ind < theroom.tilenumb) then
  begin
    TileLocked1.Checked := theroom.tiles[ind].locked;
    TileLocked1.Visible := pref_advanced;
    Undo_Save;
  end;
end;

procedure TRoomForm.TileDelete1Click(Sender: TObject);
var
  ind: Integer;
  r: TRect;
begin
  ind := theroom.TopTileAt(popx, popy, curlayer);
  if (ind >= 0) and (ind < theroom.tilenumb) then
  begin
    if not theroom.tiles[ind].locked then
    begin
      r := TileRect(ind);
      theroom.DeleteTile(ind);
      RedrawRoomPart(r);
      Room_Changed := True;
      changed := True;
    end;
  end;
end;

procedure TRoomForm.TileDeleteAll1Click(Sender: TObject);
var
  ind: Integer;
  r: TRect;
begin
  ind := theroom.TopTileAt(popx, popy, curlayer);
  if (ind >= 0) and (ind < theroom.tilenumb) then
  begin
    r := TileRect(-1);
    while True do
    begin
      ind := theroom.TopTileAt(popx, popy, curlayer);
      if (ind < 0) or (ind >= theroom.tilenumb) then
        Break;
      if theroom.tiles[ind].locked then
        Break;
      r := MergeRect(r, TileRect(ind));
      theroom.DeleteTile(ind);
      Room_Changed := True;
      changed := True;
    end;
    RedrawRoomPart(r);
  end;
end;

procedure TRoomForm.TileChangePosition2Click(Sender: TObject);
var
  ind: Integer;
  r: TRect;
  tile: RTile;
begin
  ind := theroom.TopTileAt(popx, popy, curlayer);
  if (ind >= 0) and (ind < theroom.tilenumb) then
  begin
    if not theroom.tiles[ind].locked then
    begin
      r := TileRect(ind);
      tile := theroom.tiles[ind];
      if Query2Values('Change the position of the tile', 'X:', tile.x, 'Y:', tile.y,
        0, 9999, 0, 9999) then
      begin
        theroom.tiles[ind] := tile;
        r := MergeRect(r, TileRect(ind));
        RedrawRoomPart(r);
        Room_Changed := True;
        changed := True;
      end;
    end;
  end;
end;

procedure TRoomForm.TileSnapToGrid1Click(Sender: TObject);
var
  ind: Integer;
  r: TRect;
  tile: RTile;
begin
  ind := theroom.TopTileAt(popx, popy, curlayer);
  if (ind >= 0) and (ind < theroom.tilenumb) then
  begin
    if not theroom.tiles[ind].locked then
    begin
      r := TileRect(ind);
      tile := theroom.tiles[ind];
      SnapPosition(tile.x, tile.y);
      theroom.tiles[ind] := tile;
      r := MergeRect(r, TileRect(ind));
      RedrawRoomPart(r);
      Room_Changed := True;
      changed := True;
    end;
  end;
end;

procedure TRoomForm.TileLocked1Click(Sender: TObject);
var
  ind: Integer;
  tile: RTile;
begin
  ind := theroom.TopTileAt(popx, popy, curlayer);
  if (ind >= 0) and (ind < theroom.tilenumb) then
  begin
    tile := theroom.tiles[ind];
    tile.locked := not tile.locked;
    theroom.tiles[ind] := tile;
    Room_Changed := True;
    changed := True;
  end;
end;

procedure TRoomForm.HandleTileMouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  ind: Integer;
  tile: RTile;
  r: TRect;
begin
  if Button = mbLeft then
  begin
    if CTRL_SHIFT_KEY in Shift then
    begin
      ind := theroom.TopTileAt(X, Y, curlayer);
      if ind < 0 then
        Exit;
      Undo_Save;
      dragdx := theroom.tiles[ind].x - X;
      dragdy := theroom.tiles[ind].y - Y;
      if theroom.tiles[ind].locked then
        curtile := -1
      else
        curtile := theroom.tiles[ind].id;
    end
    else if curtileset >= 0 then
    begin
      Undo_Save;
      if not (ssAlt in Shift) then
        SnapPosition(X, Y);
      if deleteunderlyingtiles and (ssShift in Shift) then
      begin
        popx := X;
        popy := Y;
        TileDeleteAll1Click(nil);
      end;
      tile.x := X;
      tile.y := Y;
      tile.back_index := curtileset;
      tile.xoff := curtilex;
      tile.yoff := curtiley;
      tile.w := curtilew;
      tile.h := curtileh;
      tile.locked := False;
      tile.depth := curlayer;
      tile.id := 0;
      ind := theroom.AddTile(tile);
      curtile := theroom.tiles[ind].id;
      dragdx := 0;
      dragdy := 0;
      r := TileRect(ind);
      RedrawRoomPart(r);
      Room_Changed := True;
      changed := True;
    end;
  end;
  if Button = mbRight then
  begin
    if CTRL_SHIFT_KEY in Shift then
    begin
      popx := X;
      popy := Y;
      if theroom.TopTileAt(X, Y, curlayer) >= 0 then
        TilePopup.Popup(Mouse.CursorPos.X, Mouse.CursorPos.Y);
    end
    else
    begin
      Undo_Save;
      popx := X;
      popy := Y;
      if ssShift in Shift then
        TileDeleteAll1Click(nil)
      else
        TileDelete1Click(nil);
    end;
  end;
end;

procedure TRoomForm.HandleTileMouseMove(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  ind: Integer;
  tile: RTile;
  r: TRect;
begin
  if Button = mbLeft then
  begin
    if (ssShift in Shift) and (curtileset >= 0) and (not (CTRL_SHIFT_KEY in Shift)) then
    begin
      ind := theroom.FindTile(curtile);
      if not (ssAlt in Shift) then
        SnapPosition(X, Y);
      if (ind >= 0) and (theroom.TopTileAt(X, Y, curlayer) = ind) then
        Exit;
      if deleteunderlyingtiles then
      begin
        popx := X;
        popy := Y;
        TileDeleteAll1Click(nil);
      end;
      tile.x := X;
      tile.y := Y;
      tile.back_index := curtileset;
      tile.xoff := curtilex;
      tile.yoff := curtiley;
      tile.w := curtilew;
      tile.h := curtileh;
      tile.locked := False;
      tile.depth := curlayer;
      tile.id := 0;
      ind := theroom.AddTile(tile);
      curtile := theroom.tiles[ind].id;
      r := TileRect(ind);
      RedrawRoomPart(r);
      Room_Changed := True;
      changed := True;
    end
    else
    begin
      ind := theroom.FindTile(curtile);
      if ind < 0 then
        Exit;
      if ssAlt in Shift then
      begin
        X := X + dragdx;
        Y := Y + dragdy;
      end
      else
        SnapPosition(X, Y);
      r := TileRect(ind);
      tile := theroom.tiles[ind];
      tile.x := X;
      tile.y := Y;
      theroom.tiles[ind] := tile;
      r := MergeRect(r, TileRect(ind));
      RedrawRoomPart(r);
      Room_Changed := True;
      changed := True;
    end;
  end;
  if (Button = mbRight) and (not (CTRL_SHIFT_KEY in Shift)) then
  begin
    popx := X;
    popy := Y;
    if ssShift in Shift then
      TileDeleteAll1Click(nil)
    else
      TileDelete1Click(nil);
  end;
end;

procedure TRoomForm.HandleTileMouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  ind, xx: Integer;
  tile: RTile;
  r: TRect;
begin
  ind := theroom.FindTile(curtile);
  if deleteunderlyingtiles and (ind >= 0) then
  begin
    tile := theroom.tiles[ind];
    xx := tile.x;
    tile.x := -10000000;
    theroom.tiles[ind] := tile;
    tile.x := xx;
    if not (ssAlt in Shift) then
      SnapPosition(X, Y);
    popx := X;
    popy := Y;
    TileDeleteAll1Click(nil);
    ind := theroom.FindTile(curtile);
    theroom.tiles[ind] := tile;
    r := TileRect(ind);
    RedrawRoomPart(r);
  end;
  curtile := -1;
end;

procedure TRoomForm.InitBackgrounds;
var
  i: Integer;
begin
  DrawBackgroundColorCheck.Checked := theroom.showcolor;
  BackgroundColor.Brush.Color := theroom.color;
  BackgroundList.Items.Clear;
  for i := 0 to 7 do
    BackgroundList.Items.Add('Background ' + IntToStr(i));
  BackgroundList.ItemIndex := 0;
  FillInBackground(0);
end;

procedure TRoomForm.FillInBackground(n: Integer);
var
  bg: RBackground;
begin
  curbgr := n;
  bg := theroom.backgrounds[n];
  VisibleCheck.Checked := bg.visible;
  ForegroundCheck.Checked := bg.foreground;
  curbgrind := bg.back_index;
  if curbgrind < 0 then
    BackgroundName.Caption := '<no background>'
  else
    BackgroundName.Caption := Background_Name(curbgrind);
  HTiledBtn.Checked := bg.htiled;
  VTiledBtn.Checked := bg.vtiled;
  StretchBtn.Checked := bg.stretch;
  XValueEdit.Value := bg.x;
  YValueEdit.Value := bg.y;
  HSpeedEdit.Value := bg.hspeed;
  VSpeedEdit.Value := bg.vspeed;
end;

procedure TRoomForm.ReadOutBackground;
var
  bg: RBackground;
begin
  bg.visible := VisibleCheck.Checked;
  bg.foreground := ForegroundCheck.Checked;
  bg.back_index := curbgrind;
  bg.htiled := HTiledBtn.Checked;
  bg.vtiled := VTiledBtn.Checked;
  bg.stretch := StretchBtn.Checked;
  bg.x := XValueEdit.Value;
  bg.y := YValueEdit.Value;
  bg.hspeed := HSpeedEdit.Value;
  bg.vspeed := VSpeedEdit.Value;
  theroom.backgrounds[curbgr] := bg;
end;

procedure TRoomForm.DrawBackgroundColorCheckClick(Sender: TObject);
begin
  if DrawBackgroundColorCheck.Checked <> theroom.showcolor then
  begin
    theroom.showcolor := DrawBackgroundColorCheck.Checked;
    DrawRoom;
    Room_Changed := True;
    changed := True;
  end;
end;

procedure TRoomForm.BackgroundColorMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  ColorDialog1.Color := BackgroundColor.Brush.Color;
  if ColorDialog1.Execute then
  begin
    if ColorDialog1.Color < 0 then
      ColorDialog1.Color := 0;
    BackgroundColor.Brush.Color := ColorDialog1.Color;
    BackgroundColor.Repaint;
    theroom.color := ColorDialog1.Color;
    if theroom.showcolor then
      DrawRoom;
    Room_Changed := True;
    changed := True;
  end;
end;

procedure TRoomForm.BackgroundListClick(Sender: TObject);
begin
  FillInBackground(BackgroundList.ItemIndex);
end;

procedure TRoomForm.BackgroundListDrawItem(Control: TWinControl; Index: Integer; Rect: TRect; State: TOwnerDrawState);
begin
  with (Control as TListBox) do
  begin
    Canvas.FillRect(Rect);
    if theroom.backgrounds[Index].visible then
      Canvas.Font.Style := [fsBold]
    else
      Canvas.Font.Style := [];
    Canvas.TextOut(Rect.Left, Rect.Top, Items[Index]);
  end;
end;

procedure TRoomForm.BackgroundNameClick(Sender: TObject);
var
  res: Integer;
begin
  res := ResourceTree_ShowPopupMenu(6, 'No background');
  if (res >= -1) and (res <> curbgrind) then
  begin
    if curbgrind < 0 then
      VisibleCheck.Checked := True;
    curbgrind := res;
    ReadOutBackground;
    if res >= 0 then
      BackgroundName.Caption := Background_Name(res)
    else
      BackgroundName.Caption := '<no background>';
    DrawRoom;
    Room_Changed := True;
    changed := True;
  end;
end;

procedure TRoomForm.VisibleCheckClick(Sender: TObject);
begin
  if VisibleCheck.Checked <> theroom.backgrounds[curbgr].visible then
  begin
    ReadOutBackground;
    BackgroundList.Repaint;
    DrawRoom;
    Room_Changed := True;
    changed := True;
  end;
end;

procedure TRoomForm.ForegroundCheckClick(Sender: TObject);
begin
  if ForegroundCheck.Checked <> theroom.backgrounds[curbgr].foreground then
  begin
    ReadOutBackground;
    DrawRoom;
    Room_Changed := True;
    changed := True;
  end;
end;

procedure TRoomForm.HTiledBtnClick(Sender: TObject);
begin
  if HTiledBtn.Checked <> theroom.backgrounds[curbgr].htiled then
  begin
    ReadOutBackground;
    DrawRoom;
    Room_Changed := True;
    changed := True;
  end;
end;

procedure TRoomForm.VTiledBtnClick(Sender: TObject);
begin
  if VTiledBtn.Checked <> theroom.backgrounds[curbgr].vtiled then
  begin
    ReadOutBackground;
    DrawRoom;
    Room_Changed := True;
    changed := True;
  end;
end;

procedure TRoomForm.StretchBtnClick(Sender: TObject);
begin
  if StretchBtn.Checked <> theroom.backgrounds[curbgr].stretch then
  begin
    ReadOutBackground;
    DrawRoom;
    Room_Changed := True;
    changed := True;
  end;
end;

procedure TRoomForm.XValueEditChange(Sender: TObject);
begin
  if XValueEdit.Value <> theroom.backgrounds[curbgr].x then
  begin
    ReadOutBackground;
    DrawRoom;
    Room_Changed := True;
    changed := True;
  end;
end;

procedure TRoomForm.YValueEditChange(Sender: TObject);
begin
  if YValueEdit.Value <> theroom.backgrounds[curbgr].y then
  begin
    ReadOutBackground;
    DrawRoom;
    Room_Changed := True;
    changed := True;
  end;
end;

procedure TRoomForm.HSpeedEditChange(Sender: TObject);
begin
  if HSpeedEdit.Value <> theroom.backgrounds[curbgr].hspeed then
  begin
    ReadOutBackground;
    Room_Changed := True;
    changed := True;
  end;
end;

procedure TRoomForm.VSpeedEditChange(Sender: TObject);
begin
  if VSpeedEdit.Value <> theroom.backgrounds[curbgr].vspeed then
  begin
    ReadOutBackground;
    Room_Changed := True;
    changed := True;
  end;
end;

procedure TRoomForm.InitViews;
var
  i: Integer;
begin
  EnableViewsCheck.Checked := theroom.enableviews;
  ViewList.Items.Clear;
  for i := 0 to 7 do
    ViewList.Items.Add('View ' + IntToStr(i));
  ViewList.ItemIndex := 0;
  FillInView(0);
end;

procedure TRoomForm.FillInView(n: Integer);
var
  vw: RView;
begin
  curview := n;
  vw := theroom.views[n];
  ViewDefined.Checked := vw.visible;
  XViewEdit.Value := vw.view_x;
  YViewEdit.Value := vw.view_y;
  WViewEdit.Value := vw.view_w;
  HViewEdit.Value := vw.view_h;
  XPortEdit.Value := vw.port_x;
  YPortEdit.Value := vw.port_y;
  WPortEdit.Value := vw.port_w;
  HPortEdit.Value := vw.port_h;
  HBorderEdit.Value := vw.hborder;
  VBorderEdit.Value := vw.vborder;
  HSpEdit.Value := vw.hspeed;
  VSpEdit.Value := vw.vspeed;
  curviewobj := vw.obj_index;
  if curviewobj < 0 then
    ViewObjectName.Caption := '<no object>'
  else
    ViewObjectName.Caption := Object_Name(curviewobj);
end;

procedure TRoomForm.ReadOutView;
var
  vw: RView;
begin
  vw.visible := ViewDefined.Checked;
  vw.view_x := XViewEdit.Value;
  vw.view_y := YViewEdit.Value;
  vw.view_w := WViewEdit.Value;
  vw.view_h := HViewEdit.Value;
  vw.port_x := XPortEdit.Value;
  vw.port_y := YPortEdit.Value;
  vw.port_w := WPortEdit.Value;
  vw.port_h := HPortEdit.Value;
  vw.hborder := HBorderEdit.Value;
  vw.vborder := VBorderEdit.Value;
  vw.hspeed := HSpEdit.Value;
  vw.vspeed := VSpEdit.Value;
  vw.obj_index := curviewobj;
  theroom.views[curview] := vw;
end;

procedure TRoomForm.EnableViewsCheckClick(Sender: TObject);
begin
  if EnableViewsCheck.Checked <> theroom.enableviews then
  begin
    theroom.enableviews := EnableViewsCheck.Checked;
    DrawRoom;
    Room_Changed := True;
    changed := True;
  end;
end;

procedure TRoomForm.ViewListClick(Sender: TObject);
begin
  FillInView(ViewList.ItemIndex);
end;

procedure TRoomForm.ViewListDrawItem(Control: TWinControl; Index: Integer; Rect: TRect; State: TOwnerDrawState);
begin
  with (Control as TListBox) do
  begin
    Canvas.FillRect(Rect);
    if theroom.views[Index].visible then
      Canvas.Font.Style := [fsBold]
    else
      Canvas.Font.Style := [];
    Canvas.TextOut(Rect.Left, Rect.Top, Items[Index]);
  end;
end;

procedure TRoomForm.ViewDefinedClick(Sender: TObject);
begin
  if ViewDefined.Checked <> theroom.views[curview].visible then
  begin
    ReadOutView;
    ViewList.Repaint;
    DrawRoom;
    Room_Changed := True;
    changed := True;
  end;
end;

procedure TRoomForm.XViewEditChange(Sender: TObject);
begin
  if XViewEdit.Value <> theroom.views[curview].view_x then
  begin
    ReadOutView;
    DrawRoom;
    Room_Changed := True;
    changed := True;
  end;
end;

procedure TRoomForm.YViewEditChange(Sender: TObject);
begin
  if YViewEdit.Value <> theroom.views[curview].view_y then
  begin
    ReadOutView;
    DrawRoom;
    Room_Changed := True;
    changed := True;
  end;
end;

procedure TRoomForm.WViewEditChange(Sender: TObject);
begin
  if WViewEdit.Value <> theroom.views[curview].view_w then
  begin
    ReadOutView;
    DrawRoom;
    Room_Changed := True;
    changed := True;
  end;
end;

procedure TRoomForm.HViewEditChange(Sender: TObject);
begin
  if HViewEdit.Value <> theroom.views[curview].view_h then
  begin
    ReadOutView;
    DrawRoom;
    Room_Changed := True;
    changed := True;
  end;
end;

procedure TRoomForm.XPortEditChange(Sender: TObject);
begin
  if XPortEdit.Value <> theroom.views[curview].port_x then
  begin
    ReadOutView;
    Room_Changed := True;
    changed := True;
  end;
end;

procedure TRoomForm.YPortEditChange(Sender: TObject);
begin
  if YPortEdit.Value <> theroom.views[curview].port_y then
  begin
    ReadOutView;
    Room_Changed := True;
    changed := True;
  end;
end;

procedure TRoomForm.WPortEditChange(Sender: TObject);
begin
  if WPortEdit.Value <> theroom.views[curview].port_w then
  begin
    ReadOutView;
    Room_Changed := True;
    changed := True;
  end;
end;

procedure TRoomForm.HPortEditChange(Sender: TObject);
begin
  if HPortEdit.Value <> theroom.views[curview].port_h then
  begin
    ReadOutView;
    Room_Changed := True;
    changed := True;
  end;
end;

procedure TRoomForm.HBorderEditChange(Sender: TObject);
begin
  if HBorderEdit.Value <> theroom.views[curview].hborder then
  begin
    ReadOutView;
    Room_Changed := True;
    changed := True;
  end;
end;

procedure TRoomForm.VBorderEditChange(Sender: TObject);
begin
  if VBorderEdit.Value <> theroom.views[curview].vborder then
  begin
    ReadOutView;
    Room_Changed := True;
    changed := True;
  end;
end;

procedure TRoomForm.HSpEditChange(Sender: TObject);
begin
  if HSpEdit.Value <> theroom.views[curview].hspeed then
  begin
    ReadOutView;
    Room_Changed := True;
    changed := True;
  end;
end;

procedure TRoomForm.VSpEditChange(Sender: TObject);
begin
  if VSpEdit.Value <> theroom.views[curview].vspeed then
  begin
    ReadOutView;
    Room_Changed := True;
    changed := True;
  end;
end;

procedure TRoomForm.ViewObjectNameClick(Sender: TObject);
var
  res: Integer;
begin
  res := ResourceTree_ShowPopupMenu(1, '<no object>');
  if (res >= -1) and (res <> curviewobj) then
  begin
    curviewobj := res;
    ReadOutView;
    if curviewobj < 0 then
      ViewObjectName.Caption := '<no object>'
    else
      ViewObjectName.Caption := Object_Name(curviewobj);
    Room_Changed := True;
    changed := True;
  end;
end;

procedure TRoomForm.DrawBackgrounds(fore: Boolean; ARect: TRect);
var
  i: Integer;
  bg: RBackground;
  bgr: CBackground;
  xscale, yscale: Real;
begin
  if not fore then
  begin
    if theroom.showcolor then
      RoomImg.Picture.Bitmap.Canvas.Brush.Color := theroom.color
    else
      RoomImg.Picture.Bitmap.Canvas.Brush.Color := clBlack;
    RoomImg.Picture.Bitmap.Canvas.FillRect(RoomImg.Picture.Bitmap.Canvas.ClipRect);
  end;
  for i := 0 to 7 do
  begin
    bg := theroom.backgrounds[i];
    if (bg.foreground = fore) and bg.visible and Background_Exists(bg.back_index) then
    begin
      bgr := Background_Data(bg.back_index);
      if (bgr.width > 0) and (bgr.height > 0) then
      begin
        if bg.stretch then
        begin
          xscale := theroom.width / bgr.width;
          yscale := theroom.height / bgr.height;
        end
        else
        begin
          xscale := 1.0;
          yscale := 1.0;
        end;
        bgr.DrawTiled(RoomImg.Picture.Bitmap.Canvas, bg.x - xoffset, bg.y - yoffset,
          bg.htiled, bg.vtiled, xscale, yscale);
      end;
    end;
  end;
end;

procedure TRoomForm.DrawObjects(ARect: TRect);
var
  i, j: Integer;
  inst: RInstance;
  tile: RTile;
  obj: CObject;
  spr: CSprite;
  bgr: CBackground;
begin
  theroom.SortInstances(0);
  theroom.SortTiles(0, 0);
  i := 0;
  j := 0;
  if i < theroom.instnumb then
    obj := Object_Data(theroom.instances[0].obj_index)
  else
    obj := nil;
  while (i < theroom.instnumb) or (j < theroom.tilenumb) do
  begin
    if (i < theroom.instnumb) and (obj = nil) then
    begin
      Inc(i);
      if i < theroom.instnumb then
        obj := Object_Data(theroom.instances[i].obj_index)
      else
        obj := nil;
    end
    else if (j = theroom.tilenumb) or
            ((i < theroom.instnumb) and (obj.depth > theroom.tiles[j].depth)) then
    begin
      if showobjects or (TabPages.ActivePage = TabObjects) then
      begin
        inst := theroom.instances[i];
        spr := Sprite_Data(obj.sprite_index);
        if spr <> nil then
        begin
          if (inst.x - spr.xorigin + spr.width >= ARect.Left) and
             (inst.x - spr.xorigin <= ARect.Right) and
             (inst.y - spr.yorigin + spr.height >= ARect.Top) and
             (inst.y - spr.yorigin <= ARect.Bottom) then
            spr.Draw(RoomImg.Picture.Bitmap.Canvas, inst.x - xoffset, inst.y - yoffset);
        end
        else
        begin
          if (inst.x + 16 >= ARect.Left) and
             (inst.x <= ARect.Right) and
             (inst.y + 16 >= ARect.Top) and
             (inst.y <= ARect.Bottom) then
            RoomImg.Picture.Bitmap.Canvas.Draw(inst.x - xoffset, inst.y - yoffset,
              DefaultImage.Picture.Bitmap);
        end;
      end;
      Inc(i);
      if i < theroom.instnumb then
        obj := Object_Data(theroom.instances[i].obj_index)
      else
        obj := nil;
    end
    else
    begin
      tile := theroom.tiles[j];
      if showtiles or ((TabPages.ActivePage = TabTiles) and (tile.depth = curlayer)) then
      begin
        bgr := Background_Data(tile.back_index);
        if (bgr <> nil) and
           (tile.x + tile.w >= ARect.Left) and
           (tile.x <= ARect.Right) and
           (tile.y + tile.h >= ARect.Top) and
           (tile.y <= ARect.Bottom) then
          bgr.DrawPart(RoomImg.Picture.Bitmap.Canvas, tile.x - xoffset, tile.y - yoffset,
            Types.Rect(tile.xoff, tile.yoff, tile.xoff + tile.w, tile.yoff + tile.h));
      end;
      Inc(j);
    end;
  end;
end;

procedure TRoomForm.DrawGrid(ARect: TRect);
var
  bmp: TBitmap;
  i, j, xx, yy: Integer;
begin
  bmp := RoomImg.Picture.Bitmap;
  bmp.Canvas.Pen.Color := clWhite;
  bmp.Canvas.Pen.Mode := pmXor;
  bmp.Canvas.Pen.Width := 1;
  if theroom.isometric then
  begin
    if (theroom.snapx >= 4) and (theroom.snapy >= 4) then
    begin
      for i := ARect.Left div theroom.snapx to ARect.Right div theroom.snapx do
        for j := ARect.Top div theroom.snapy to ARect.Bottom div theroom.snapy do
        begin
          xx := i * theroom.snapx + theroom.snapx div 2 - xoffset;
          yy := j * theroom.snapy + theroom.snapy div 2 - yoffset;
          bmp.Canvas.MoveTo(xx, yy - theroom.snapy div 2);
          bmp.Canvas.LineTo(xx + theroom.snapx div 2, yy);
          bmp.Canvas.LineTo(xx, yy + theroom.snapy div 2);
          bmp.Canvas.LineTo(xx - theroom.snapx div 2, yy);
          bmp.Canvas.LineTo(xx, yy - theroom.snapy div 2);
        end;
    end;
  end
  else
  begin
    if theroom.snapx >= 4 then
    begin
      for i := ARect.Left div theroom.snapx to ARect.Right div theroom.snapx do
      begin
        bmp.Canvas.MoveTo(i * theroom.snapx - xoffset, ARect.Top - yoffset);
        bmp.Canvas.LineTo(i * theroom.snapx - xoffset, ARect.Bottom - yoffset);
      end;
    end;
    if theroom.snapy >= 4 then
    begin
      for i := ARect.Top div theroom.snapy to ARect.Bottom div theroom.snapy do
      begin
        bmp.Canvas.MoveTo(ARect.Left - xoffset, i * theroom.snapy - yoffset);
        bmp.Canvas.LineTo(ARect.Right - xoffset, i * theroom.snapy - yoffset);
      end;
    end;
  end;
end;

procedure TRoomForm.DrawViews(ARect: TRect);
var
  bmp: TBitmap;
  i: Integer;
  vw: RView;
begin
  if not theroom.enableviews then
    Exit;
  bmp := RoomImg.Picture.Bitmap;
  bmp.Canvas.Pen.Color := clBlack;
  bmp.Canvas.Pen.Mode := pmCopy;
  bmp.Canvas.Pen.Width := 3;
  bmp.Canvas.Brush.Style := bsClear;
  for i := 0 to 7 do
  begin
    vw := theroom.views[i];
    if vw.visible then
      bmp.Canvas.Rectangle(
        vw.view_x - xoffset,
        vw.view_y - yoffset,
        vw.view_x + vw.view_w - xoffset,
        vw.view_y + vw.view_h - yoffset);
  end;
  bmp.Canvas.Pen.Color := clWhite;
  bmp.Canvas.Pen.Mode := pmCopy;
  bmp.Canvas.Pen.Width := 1;
  bmp.Canvas.Brush.Style := bsClear;
  for i := 0 to 7 do
  begin
    vw := theroom.views[i];
    if vw.visible then
      bmp.Canvas.Rectangle(
        vw.view_x - xoffset,
        vw.view_y - yoffset,
        vw.view_x + vw.view_w - xoffset,
        vw.view_y + vw.view_h - yoffset);
  end;
end;

procedure TRoomForm.DrawRoomPart(ARect: TRect);
var
  reg: TRegion;
begin
  if (ARect.Right < ARect.Left) or (ARect.Bottom < ARect.Top) then
    Exit;
  reg := TRegion.Create;
  try
    reg.ClipRect := Types.Rect(
      ARect.Left - xoffset,
      ARect.Top - yoffset,
      ARect.Right - xoffset,
      ARect.Bottom - yoffset);
    RoomImg.Canvas.Region := reg;
    if not showbackgrounds then
    begin
      RoomImg.Picture.Bitmap.Canvas.Brush.Color := clBlack;
      RoomImg.Picture.Bitmap.Canvas.FillRect(RoomImg.Picture.Bitmap.Canvas.ClipRect);
    end;
    if showbackgrounds or ((TabPages.ActivePage = TabBackgrounds) and (not ForegroundCheck.Checked)) then
      DrawBackgrounds(False, ARect);
    DrawObjects(ARect);
    if showforegrounds or ((TabPages.ActivePage = TabBackgrounds) and ForegroundCheck.Checked) then
      DrawBackgrounds(True, ARect);
    if showgrid then
      DrawGrid(ARect);
    if showviews or (TabPages.ActivePage = TabViews) then
      DrawViews(ARect);
    RoomImg.Refresh;
  finally
    reg.Free;
  end;
end;

procedure TRoomForm.DrawRoom;
begin
  DrawRoomPart(Types.Rect(xoffset, yoffset, xoffset + RoomImg.Width, yoffset + RoomImg.Height));
end;

procedure TRoomForm.SetInfo(Shift: TShiftState; X, Y: Integer);
var
  ind: Integer;
  str1, str2: string;
begin
  str1 := '';
  str2 := '';
  if TabPages.ActivePage = TabTiles then
  begin
    ind := theroom.TopTileAt(X, Y, curlayer);
    if ind >= 0 then
    begin
      str1 := ' tileset: ' + Background_Name(theroom.tiles[ind].back_index);
      str2 := ' id: ' + IntToStr(theroom.tiles[ind].id);
      if theroom.tiles[ind].locked then
        str2 := str2 + '    (locked)';
    end;
  end
  else
  begin
    ind := theroom.TopInstanceAt(X, Y);
    if ind >= 0 then
    begin
      str1 := ' object: ' + Object_Name(theroom.instances[ind].obj_index);
      str2 := ' id: ' + IntToStr(theroom.instances[ind].id);
      if theroom.instances[ind].code <> '' then
        str2 := str2 + '    has code';
      if theroom.instances[ind].locked then
        str2 := str2 + '    (locked)';
    end;
  end;
  if not (ssAlt in Shift) then
    SnapPosition(X, Y);
  StatusBar1.Panels[0].Text := ' x: ' + IntToStr(X);
  StatusBar1.Panels[1].Text := ' y: ' + IntToStr(Y);
  StatusBar1.Panels[2].Text := str1;
  StatusBar1.Panels[3].Text := str2;
end;

procedure TRoomForm.RedrawRoom;
begin
  DrawRoom;
end;

procedure TRoomForm.RedrawRoomPart(ARect: TRect);
begin
  DrawRoomPart(ARect);
end;

procedure TRoomForm.CheckSpinEditTextValue(ed: TSpinEdit);
var
  v: Int64;
  code: Integer;
begin
  Val(ed.Text, v, code);
  if (code <> 0) or (v < ed.MinValue) or (v > ed.MaxValue) then
    ed.Font.Color := clRed
  else
    ed.Font.Color := clWindowText;
end;

procedure TRoomForm.RoomImgMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  btn: TMouseButton;
  rx, ry: Integer;
begin
  rx := X + xoffset;
  ry := Y + yoffset;
  if ssLeft in Shift then
    btn := mbLeft
  else if ssRight in Shift then
    btn := mbRight
  else
  begin
    SetInfo(Shift, rx, ry);
    Exit;
  end;
  if TabPages.ActivePage = TabObjects then
    HandleObjectMouseMove(btn, Shift, rx, ry);
  if TabPages.ActivePage = TabTiles then
    HandleTileMouseMove(btn, Shift, rx, ry);
  SetInfo(Shift, rx, ry);
  RedrawRoom;
end;

procedure TRoomForm.RoomImgMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  rx, ry: Integer;
begin
  rx := X + xoffset;
  ry := Y + yoffset;
  if Button <> mbMiddle then
  begin
    {$IFDEF DARWIN}
    if ssMeta in Shift then
      WriteLn('Meta ', rx, ' ', ry);
    {$ENDIF}
    if TabPages.ActivePage = TabObjects then
      HandleObjectMouseDown(Button, Shift, rx, ry);
    if TabPages.ActivePage = TabTiles then
      HandleTileMouseDown(Button, Shift, rx, ry);
    DrawRoom;
  end;
end;

procedure TRoomForm.RoomImgMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  rx, ry: Integer;
begin
  rx := X + xoffset;
  ry := Y + yoffset;
  if Button <> mbMiddle then
  begin
    if TabPages.ActivePage = TabObjects then
      HandleObjectMouseUp(Button, Shift, rx, ry);
    if TabPages.ActivePage = TabTiles then
      HandleTileMouseUp(Button, Shift, rx, ry);
    DrawRoom;
  end;
end;

procedure TRoomForm.AdaptImage;
var
  w, h: Integer;
begin
  w := ImagePanel.Width;
  h := ImagePanel.Height;
  HScrollBar.Visible := (theroom.width > w);
  VScrollBar.Visible := (theroom.height > h);
  if VScrollBar.Visible then
    w := w - VScrollBar.Width - 4;
  if HScrollBar.Visible then
    h := h - HScrollBar.Height - 4;
  HScrollBar.Visible := (theroom.width > w);
  VScrollBar.Visible := (theroom.height > h);
  if theroom.width < w then
    w := theroom.width;
  if theroom.height < h then
    h := theroom.height;
  if w < 0 then
    w := 0;
  if h < 0 then
    h := 0;
  RoomImg.Width := w;
  RoomImg.Height := h;
  RoomImg.Picture.Bitmap.Width := RoomImg.Width;
  RoomImg.Picture.Bitmap.Height := RoomImg.Height;

  xoffset := 0;
  if HScrollBar.Position + w > HScrollBar.Max then
  begin
    if HScrollBar.Max - w >= 0 then
      HScrollBar.Position := HScrollBar.Max - w
    else
      HScrollBar.Position := 0;
  end;
  HScrollBar.PageSize := 0;
  HScrollBar.Max := theroom.width - w;
  HScrollBar.PageSize := w;
  if w <= 16 then
    HScrollBar.SmallChange := w
  else
    HScrollBar.SmallChange := 16;
  HScrollBar.LargeChange := w;
  xoffset := HScrollBar.Position;

  yoffset := 0;
  if VScrollBar.Position + h > theroom.height then
  begin
    if theroom.height - h >= 0 then
      VScrollBar.Position := theroom.height - h
    else
      VScrollBar.Position := 0;
  end;
  VScrollBar.PageSize := 0;
  VScrollBar.Max := theroom.height - h;
  VScrollBar.PageSize := h;
  if h <= 16 then
    VScrollBar.SmallChange := h
  else
    VScrollBar.SmallChange := 16;
  VScrollBar.LargeChange := h;
  yoffset := VScrollBar.Position;
end;

procedure TRoomForm.ImagePanelResize(Sender: TObject);
begin
  if theroom <> nil then
  begin
    AdaptImage;
    DrawRoom;
  end;
end;

procedure TRoomForm.HScrollBarChange(Sender: TObject);
begin
  if HScrollBar.Position < 0 then
    HScrollBar.Position := 0;
  xoffset := HScrollBar.Position;
  if theroom <> nil then
    DrawRoom;
end;

procedure TRoomForm.VScrollBarChange(Sender: TObject);
begin
  if VScrollBar.Position < 0 then
    VScrollBar.Position := 0;
  yoffset := VScrollBar.Position;
  if theroom <> nil then
    DrawRoom;
end;

procedure TRoomForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
var
  res: Integer;
  ed: REditInfo;
begin
  if inpopup then
  begin
    CloseAction := caNone;
    Exit;
  end;
  res := mrYes;
  if changed and Room_Changed and (ModalResult <> mrOK) then
  begin
    res := MessageDlg('Save the changes to ' + Room_Name(roomind) + '?',
      mtWarning, [mbYes, mbNo, mbCancel], 0);
    if res = mrCancel then
    begin
      CloseAction := caNone;
      Exit;
    end;
    if res = mrNo then
    begin
      theroom.Assign(origroom);
      Room_SetName(roomind, origname);
    end;
  end;
  if (res = mrYes) and changed and pref_removeoutside then
  begin
    if theroom.CheckOutside or theroom.CheckTileOutside then
    begin
      if MessageDlg('There are instances or tiles outside the room. Should I remove them? (You can switch this test off in the Preferences.)',
        mtWarning, [mbYes, mbNo], 0) = mrYes then
      begin
        theroom.RemoveOutside;
        theroom.RemoveTileOutside;
      end;
    end;
  end;
  CloseAction := caFree;
  origroom.Free;
  undoroom.Free;
  if tilebmp <> nil then
  begin
    tilebmp.Free;
    tilebmp := nil;
  end;
  Room_Properties_Closed(roomind);
  if pref_rememberroomsettings then
  begin
    ed := theroom.editor;
    ed.remember := True;
    ed.width := Width;
    ed.height := Height;
    ed.showgrid := showgrid;
    ed.showobjects := showobjects;
    ed.showtiles := showtiles;
    ed.showbackgrounds := showbackgrounds;
    ed.showforegrounds := showforegrounds;
    ed.showviews := showviews;
    ed.deleteunderlying := deleteunderlying;
    ed.deleteunderlyingtiles := deleteunderlyingtiles;
    ed.tab := TabPages.ActivePageIndex;
    ed.xscroll := xoffset;
    ed.yscroll := yoffset;
    theroom.editor := ed;
  end;
end;

procedure TRoomForm.OKBtnClick(Sender: TObject);
begin
  ModalResult := mrOK;
  Close;
end;

procedure TRoomForm.FormCreate(Sender: TObject);
begin
  {$IFDEF DARWIN}
  Label10.Caption := StringReplace(Label10.Caption, '<Ctrl>', '<Cmd>', [rfReplaceAll]);
  {$ELSE}
  Label10.Caption := StringReplace(Label10.Caption, '<Opt>', '<Alt>', [rfReplaceAll]);
  {$ENDIF}
end;

procedure TRoomForm.HeightValueKeyPress(Sender: TObject; var Key: Char);
begin
end;

procedure TRoomForm.HeightValueKeyUp(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  CheckSpinEditTextValue(Sender as TSpinEdit);
end;

procedure TRoomForm.FormActivate(Sender: TObject);
begin
  if theroom <> nil then
  begin
    AdaptImage;
    DrawRoom;
    if not Object_Exists(curobj) then
      curobj := -1;
    DrawObjectImage;
    if curobj = -1 then
      ObjectName.Caption := '<undefined>'
    else
      ObjectName.Caption := Object_Name(curobj);
    if not Background_Exists(curtileset) then
      curtileset := -1;
    NewTileSet;
    DrawTileSet;
    if curtileset >= 0 then
      TileSetName.Caption := Background_Name(curtileset)
    else
      TileSetName.Caption := '<undefined>';
  end;
end;

procedure TRoomForm.TabPagesChange(Sender: TObject);
begin
  InitToolbar;
  DrawRoom;
end;

procedure TRoomForm.FormKeyPress(Sender: TObject; var Key: Char);
begin
  if Key = #7 then
  begin
    GridBtn.Down := not GridBtn.Down;
    GridBtnClick(nil);
    Key := #0;
  end;
  if Key = #26 then
  begin
    UndoBtnClick(nil);
    Key := #0;
  end;
end;

procedure TRoomForm.FormMouseWheelDown(Sender: TObject; Shift: TShiftState;
  MousePos: TPoint; var Handled: Boolean);
var
  pt: TPoint;
begin
  pt := ImagePanel.ScreenToClient(MousePos);
  if (pt.X >= 0) and (pt.Y >= 0) and (pt.X <= ImagePanel.Width) and (pt.Y <= ImagePanel.Height) and
     (ImagePanel.Width > 0) and (ImagePanel.Height > 0) and
     (pt.Y / ImagePanel.Height >= pt.X / ImagePanel.Width) then
    HScrollBar.Position := HScrollBar.Position - HScrollBar.SmallChange
  else
    VScrollBar.Position := VScrollBar.Position + VScrollBar.SmallChange;
end;

procedure TRoomForm.FormMouseWheelUp(Sender: TObject; Shift: TShiftState;
  MousePos: TPoint; var Handled: Boolean);
var
  pt: TPoint;
begin
  pt := ImagePanel.ScreenToClient(MousePos);
  if (pt.X >= 0) and (pt.Y >= 0) and (pt.X <= ImagePanel.Width) and (pt.Y <= ImagePanel.Height) and
     (ImagePanel.Width > 0) and (ImagePanel.Height > 0) and
     (pt.Y / ImagePanel.Height >= pt.X / ImagePanel.Width) then
    HScrollBar.Position := HScrollBar.Position + HScrollBar.SmallChange
  else
    VScrollBar.Position := VScrollBar.Position - VScrollBar.SmallChange;
end;

end.
