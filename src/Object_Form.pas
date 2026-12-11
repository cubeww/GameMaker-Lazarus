unit Object_Form;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Types, Forms, Controls, Graphics, Dialogs, StdCtrls,
  ExtCtrls, ComCtrls, Menus, Buttons, LCLType,
  MOcomponents, Object_Class, Event_Class;

type
  TObjectForm = class(TForm)
    Panel1: TPanel;
    OKBtn: TBitBtn;
    ActionPanel: TPanel;
    ActionList: TListBox;
    ListMenu: TPopupMenu;
    Cut1: TMenuItem;
    Copy1: TMenuItem;
    Paste1: TMenuItem;
    N1: TMenuItem;
    Delete1: TMenuItem;
    N2: TMenuItem;
    Clear1: TMenuItem;
    SelectAll1: TMenuItem;
    N3: TMenuItem;
    EditProperties1: TMenuItem;
    N6: TMenuItem;
    Label2: TLabel;
    NameEdit: TEdit;
    AddEventBtn: TButton;
    EventList: TListBox;
    Label3: TLabel;
    Label4: TLabel;
    DeleteEventBtn: TButton;
    ChangeEventBtn: TButton;
    EventsMenu: TPopupMenu;
    AddEvent1: TMenuItem;
    DeleteEvent1: TMenuItem;
    ChangeEvent1: TMenuItem;
    ActionPages: TPageControl;
    SolidCheck: TCheckBox;
    VisibleCheck: TCheckBox;
    AdvancedPanel: TPanel;
    ParentMenu: TSpeedButton;
    MaskMenu: TSpeedButton;
    Label1: TLabel;
    Label6: TLabel;
    Label7: TLabel;
    DepthValue: TValueEdit;
    ParentName: TPanel;
    PersistentCheck: TCheckBox;
    MaskName: TPanel;
    ShowInformationBtn: TBitBtn;
    GroupBox1: TGroupBox;
    SpriteMenu: TSpeedButton;
    SpriteName: TPanel;
    SpriteImg: TImage;
    NewSpriteBtn: TButton;
    EditSpriteBtn: TButton;
    DuplicateEvent1: TMenuItem;
    Splitter1: TSplitter;
    EventPanel2: TPanel;
    ActionPanel3: TPanel;
    procedure OKBtnClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure SpriteNameClick(Sender: TObject);
    procedure SolidCheckClick(Sender: TObject);
    procedure VisibleCheckClick(Sender: TObject);
    procedure DepthValueChange(Sender: TObject);
    procedure ParentNameClick(Sender: TObject);
    procedure ActionListDrawItem(Control: TWinControl; Index: Integer;
      ARect: TRect; State: TOwnerDrawState);
    procedure ActionListDragDrop(Sender, Source: TObject; X, Y: Integer);
    procedure ActionListDragOver(Sender, Source: TObject; X, Y: Integer;
      State: TDragState; var Accept: Boolean);
    procedure ActionListDblClick(Sender: TObject);
    procedure Cut1Click(Sender: TObject);
    procedure Copy1Click(Sender: TObject);
    procedure Paste1Click(Sender: TObject);
    procedure Delete1Click(Sender: TObject);
    procedure SelectAll1Click(Sender: TObject);
    procedure Clear1Click(Sender: TObject);
    procedure ActionListMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure FormCreate(Sender: TObject);
    procedure ActionListMouseMove(Sender: TObject; Shift: TShiftState;
      X, Y: Integer);
    procedure EditProperties1Click(Sender: TObject);
    procedure ShowInformationBtnClick(Sender: TObject);
    procedure PersistentCheckClick(Sender: TObject);
    procedure NameEditChange(Sender: TObject);
    procedure MaskNameClick(Sender: TObject);
    procedure ActionListContextPopup(Sender: TObject; MousePos: TPoint;
      var Handled: Boolean);
    procedure AddEventBtnClick(Sender: TObject);
    procedure EventListClick(Sender: TObject);
    procedure EventListDrawItem(Control: TWinControl; Index: Integer;
      ARect: TRect; State: TOwnerDrawState);
    procedure FormActivate(Sender: TObject);
    procedure EventListMouseMove(Sender: TObject; Shift: TShiftState;
      X, Y: Integer);
    procedure FormResize(Sender: TObject);
    procedure DeleteEventBtnClick(Sender: TObject);
    procedure ChangeEventBtnClick(Sender: TObject);
    procedure EventListContextPopup(Sender: TObject; MousePos: TPoint;
      var Handled: Boolean);
    procedure ActionPagesDrawTab(Control: TCustomTabControl; TabIndex: Integer;
      const Rect: TRect; Active: Boolean);
    procedure NewSpriteBtnClick(Sender: TObject);
    procedure EditSpriteBtnClick(Sender: TObject);
    procedure DuplicateEventBtnClick(Sender: TObject);
    procedure RecreateActionPanel;
  private
    theobj: CObject;
    backup: CObject;
    backupname: string;
    changed: Boolean;
    theindex: Integer;
    evtype: array[0..4000] of Integer;
    evnumb: array[0..4000] of Integer;
    evcount: Integer;
    theevent: CEvent;
    curtype: Integer;
    curnumb: Integer;
    inmenu: Boolean;
    procedure FillInProperties;
    procedure FillInSpriteInfo;
    procedure CreateEventList;
    function AddEvent(et, en: Integer): Integer;
    function DeleteEvent(ind: Integer): Boolean;
    procedure CorrectEventList;
    procedure FillInActions;
    procedure ActionImageMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure SetHintStr(str: string);
  public
    { Public declarations }
  end;

var
  Object_ClipEvent: CEvent = nil;

function Object_ShowForm(ind: Integer): TObjectForm;

implementation

uses
  LCLIntf,
  Maker_Form, Maker_Images, Maker_Preferences,
  Resource_Icon, Resource_Tree,
  Sprite_Class, Sprite_Main,
  Object_Main, Object_Information,
  Trigger_Main,
  Event_Form, Event_Name,
  Action_Class, Action_Form, Action_Main,
  Library_Actions, Library_Main;

{$R *.lfm}

const
  TCM_GETROWCOUNT = $132C;

var
  dragitem: Integer = -1;
  dragcopy: Boolean = False;
  dragform: TObjectForm = nil;

function Object_ShowForm(ind: Integer): TObjectForm;
begin
  Result := TObjectForm.Create(nil);
  if MainForm <> nil then
    MainForm.CorrectMDIPosition(Result);
  Result.AdvancedPanel.Visible := pref_advanced;
  Result.theobj := Object_Data(ind);
  Result.theindex := ind;
  Result.backup := CObject.Create;
  Result.backup.Assign(Result.theobj);
  Result.backupname := Object_Name(ind);
  Result.changed := False;
  Result.CreateEventList;
  if Object_ClipEvent = nil then
    Object_ClipEvent := CEvent.Create;
  Result.FillInProperties;
  Result.FillInActions;
  Result.ModalResult := mrCancel;
  Result.inmenu := False;
  Result.FormResize(Result);
  Result.Visible := True;
  Result.BringToFront;
end;

procedure TObjectForm.RecreateActionPanel;
begin
  Library_Destroy_Panel(ActionPages);
  Library_Create_Panel(ActionPages, ActionImageMouseUp);
  FormResize(Self);
end;

procedure TObjectForm.FillInProperties;
begin
  NameEdit.Text := Object_Name(theindex);
  Caption := 'Object Properties: ' + NameEdit.Text;
  FillInSpriteInfo;
  if theobj = nil then
    Exit;
  SolidCheck.Checked := theobj.solid;
  VisibleCheck.Checked := theobj.visible;
  DepthValue.Value := theobj.depth;
  PersistentCheck.Checked := theobj.persistent;
  if theobj.parent >= 0 then
    ParentName.Caption := Object_Name(theobj.parent)
  else
    ParentName.Caption := '<no parent>';
  if theobj.mask >= 0 then
    MaskName.Caption := Sprite_Name(theobj.mask)
  else
    MaskName.Caption := '<same as sprite>';
end;

procedure TObjectForm.FillInSpriteInfo;
var
  bmp: TBitmap;
begin
  if theobj = nil then
    Exit;
  if (theobj.sprite_index >= 0) and Sprite_Exists(theobj.sprite_index) then
  begin
    SpriteName.Caption := Sprite_Name(theobj.sprite_index);
    bmp := Sprite_Data(theobj.sprite_index).GetIcon;
    try
      SpriteImg.Picture.Assign(bmp);
      SpriteImg.Transparent := bmp.Transparent;
    finally
      bmp.Free;
    end;
    SpriteImg.Visible := True;
    EditSpriteBtn.Visible := True;
  end
  else
  begin
    SpriteName.Caption := '<no sprite>';
    SpriteImg.Visible := False;
    EditSpriteBtn.Visible := False;
  end;
end;

procedure TObjectForm.NameEditChange(Sender: TObject);
begin
  if NameEdit.Text <> Object_Name(theindex) then
  begin
    Caption := 'Object Properties: ' + NameEdit.Text;
    Object_SetName(theindex, NameEdit.Text);
    ResourceTree_Repaint;
    Object_SetChanged(theindex);
    changed := True;
  end;
end;

procedure TObjectForm.SpriteNameClick(Sender: TObject);
var
  res: Integer;
begin
  inmenu := True;
  res := ResourceTree_ShowPopupMenu(2, '<no sprite>');
  inmenu := False;
  if (res >= -1) and (theobj <> nil) and (theobj.sprite_index <> res) then
  begin
    theobj.sprite_index := res;
    FillInSpriteInfo;
    Object_SetChanged(theindex);
    changed := True;
    ResourceTree_Repaint;
  end;
end;

procedure TObjectForm.NewSpriteBtnClick(Sender: TObject);
begin
  ResourceTree_Add(SpriteRoot, 3, 2);
  if theobj <> nil then
  begin
    theobj.sprite_index := Sprite_Number - 1;
    Sprite_EditProperties(theobj.sprite_index);
    FillInSpriteInfo;
  end;
end;

procedure TObjectForm.EditSpriteBtnClick(Sender: TObject);
begin
  if (theobj <> nil) and (theobj.sprite_index >= 0) then
  begin
    Sprite_EditProperties(theobj.sprite_index);
    FillInSpriteInfo;
  end;
end;

procedure TObjectForm.SolidCheckClick(Sender: TObject);
begin
  if (theobj <> nil) and (SolidCheck.Checked <> theobj.solid) then
  begin
    theobj.solid := SolidCheck.Checked;
    Object_SetChanged(theindex);
    changed := True;
  end;
end;

procedure TObjectForm.VisibleCheckClick(Sender: TObject);
begin
  if (theobj <> nil) and (VisibleCheck.Checked <> theobj.visible) then
  begin
    theobj.visible := VisibleCheck.Checked;
    Object_SetChanged(theindex);
    changed := True;
  end;
end;

procedure TObjectForm.DepthValueChange(Sender: TObject);
begin
  if (theobj <> nil) and (DepthValue.Value <> theobj.depth) then
  begin
    theobj.depth := DepthValue.Value;
    Object_SetChanged(theindex);
    changed := True;
  end;
end;

procedure TObjectForm.PersistentCheckClick(Sender: TObject);
begin
  if (theobj <> nil) and (PersistentCheck.Checked <> theobj.persistent) then
  begin
    theobj.persistent := PersistentCheck.Checked;
    Object_SetChanged(theindex);
    changed := True;
  end;
end;

procedure TObjectForm.ParentNameClick(Sender: TObject);
var
  res, old: Integer;
begin
  inmenu := True;
  res := ResourceTree_ShowPopupMenu(1, '<no parent>');
  inmenu := False;
  if (res >= -1) and (theobj <> nil) and (theobj.parent <> res) then
  begin
    old := theobj.parent;
    theobj.parent := res;
    if theobj.CheckParentLoop then
    begin
      ShowMessage('This will create a loop in parents.');
      theobj.parent := old;
    end;
    if theobj.parent >= 0 then
      ParentName.Caption := Object_Name(theobj.parent)
    else
      ParentName.Caption := '<no parent>';
    Object_SetChanged(theindex);
    changed := True;
  end;
end;

procedure TObjectForm.ShowInformationBtnClick(Sender: TObject);
begin
  Object_ShowInformation(theindex);
end;

procedure TObjectForm.MaskNameClick(Sender: TObject);
var
  res: Integer;
begin
  inmenu := True;
  res := ResourceTree_ShowPopupMenu(2, '<same as sprite>');
  inmenu := False;
  if (res >= -1) and (theobj <> nil) and (theobj.mask <> res) then
  begin
    theobj.mask := res;
    if theobj.mask >= 0 then
      MaskName.Caption := Sprite_Name(theobj.mask)
    else
      MaskName.Caption := '<same as sprite>';
    Object_SetChanged(theindex);
    changed := True;
  end;
end;

procedure TObjectForm.CreateEventList;
var
  i, j, maxj: Integer;
begin
  evcount := 0;
  curtype := -1;
  curnumb := 0;
  theevent := nil;
  EventList.Items.Clear;
  if theobj = nil then
    Exit;
  for i := 0 to EV_NUMBER - 1 do
  begin
    if i = EV_COLLISION then
      maxj := Object_Number - 1
    else if (i = EV_TRIGGER) and (Trigger_Number - 1 > 1000) then
      maxj := Trigger_Number - 1
    else
      maxj := 1000;
    for j := 0 to maxj do
    begin
      if theobj.EventExistsDirect(i, j) then
      begin
        if evcount < Length(evtype) then
        begin
          evtype[evcount] := i;
          evnumb[evcount] := j;
          Inc(evcount);
          EventList.Items.Add('');
        end;
      end;
    end;
  end;
  if evcount >= 1 then
  begin
    EventList.ItemIndex := 0;
    curtype := evtype[0];
    curnumb := evnumb[0];
    theevent := theobj.GetEventDirect(curtype, curnumb);
  end;
end;

procedure TObjectForm.EventListClick(Sender: TObject);
begin
  if (EventList.ItemIndex >= 0) and (EventList.ItemIndex < evcount) and (theobj <> nil) then
  begin
    curtype := evtype[EventList.ItemIndex];
    curnumb := evnumb[EventList.ItemIndex];
    theevent := theobj.GetEventDirect(curtype, curnumb);
    FillInActions;
  end;
end;

function TObjectForm.AddEvent(et, en: Integer): Integer;
var
  i, pos: Integer;
begin
  Result := -1;
  if (et < 0) or (evcount >= Length(evtype)) then
    Exit;
  pos := 0;
  for i := 0 to evcount - 1 do
  begin
    if (evtype[i] = et) and (evnumb[i] = en) then
      Exit;
    if (evtype[i] < et) or ((evtype[i] = et) and (evnumb[i] < en)) then
      Inc(pos);
  end;
  Inc(evcount);
  for i := evcount - 1 downto pos + 1 do
  begin
    evtype[i] := evtype[i - 1];
    evnumb[i] := evnumb[i - 1];
  end;
  evtype[pos] := et;
  evnumb[pos] := en;
  EventList.Items.Add('');
  if EventList.ItemIndex >= pos then
    EventList.ItemIndex := EventList.ItemIndex + 1;
  Result := pos;
end;

function TObjectForm.DeleteEvent(ind: Integer): Boolean;
var
  ev: CEvent;
  i: Integer;
begin
  Result := False;
  if (ind < 0) or (ind >= evcount) or (theobj = nil) then
    Exit;
  ev := theobj.GetEventDirect(evtype[ind], evnumb[ind]);
  if ev = nil then
    Exit;
  ev.Clear;
  for i := ind to evcount - 2 do
  begin
    evtype[i] := evtype[i + 1];
    evnumb[i] := evnumb[i + 1];
  end;
  Dec(evcount);
  EventList.Items.Delete(ind);
  if EventList.ItemIndex < 0 then
    EventList.ItemIndex := evcount - 1;
  if EventList.ItemIndex < 0 then
  begin
    curtype := -1;
    curnumb := 0;
    theevent := nil;
  end
  else
  begin
    curtype := evtype[EventList.ItemIndex];
    curnumb := evnumb[EventList.ItemIndex];
    theevent := theobj.GetEventDirect(curtype, curnumb);
  end;
  Result := True;
end;

procedure TObjectForm.AddEventBtnClick(Sender: TObject);
var
  et, en, pos: Integer;
begin
  Get_Event(et, en);
  if et >= 0 then
  begin
    pos := AddEvent(et, en);
    if pos >= 0 then
    begin
      EventList.ItemIndex := pos;
      curtype := evtype[pos];
      curnumb := evnumb[pos];
      theevent := theobj.GetEventDirect(curtype, curnumb);
      EventList.Repaint;
      FillInActions;
    end;
  end;
end;

procedure TObjectForm.DeleteEventBtnClick(Sender: TObject);
begin
  if EventList.ItemIndex < 0 then
    Exit;
  if theevent = nil then
    Exit;
  if (theevent.numb <= 0) or
     (MessageDlg('Are you sure you want to remove the event with all its actions?',
       mtConfirmation, [mbYes, mbNo], 0) = mrYes) then
  begin
    if DeleteEvent(EventList.ItemIndex) then
    begin
      EventList.Repaint;
      FillInActions;
      Object_SetChanged(theindex);
      changed := True;
    end;
  end;
end;

procedure TObjectForm.ChangeEventBtnClick(Sender: TObject);
var
  oldpos, et, en, pos: Integer;
  tmpev: CEvent;
begin
  oldpos := EventList.ItemIndex;
  if (oldpos < 0) or (theevent = nil) then
    Exit;
  tmpev := CEvent.Create;
  try
    tmpev.Assign(theevent);
    Get_Event(et, en);
    if et >= 0 then
    begin
      pos := AddEvent(et, en);
      if pos >= 0 then
      begin
        EventList.ItemIndex := pos;
        curtype := evtype[pos];
        curnumb := evnumb[pos];
        theevent := theobj.GetEventDirect(curtype, curnumb);
        theevent.Assign(tmpev);
        if pos <= oldpos then
          Inc(oldpos);
        DeleteEvent(oldpos);
        EventList.Repaint;
        FillInActions;
        Object_SetChanged(theindex);
        changed := True;
      end;
    end;
  finally
    tmpev.Free;
  end;
end;

procedure TObjectForm.DuplicateEventBtnClick(Sender: TObject);
var
  et, en, pos: Integer;
  tmpev: CEvent;
begin
  if (EventList.ItemIndex < 0) or (theevent = nil) then
    Exit;
  tmpev := CEvent.Create;
  try
    tmpev.Assign(theevent);
    Get_Event(et, en);
    if et >= 0 then
    begin
      pos := AddEvent(et, en);
      if pos >= 0 then
      begin
        EventList.ItemIndex := pos;
        curtype := evtype[pos];
        curnumb := evnumb[pos];
        theevent := theobj.GetEventDirect(curtype, curnumb);
        theevent.Assign(tmpev);
        EventList.Repaint;
        FillInActions;
        Object_SetChanged(theindex);
        changed := True;
      end;
    end;
  finally
    tmpev.Free;
  end;
end;

procedure TObjectForm.CorrectEventList;
var
  i, n, sel: Integer;
begin
  n := 0;
  sel := EventList.ItemIndex;
  for i := 0 to evcount - 1 do
  begin
    if ((evtype[i] = EV_COLLISION) and (not Object_Exists(evnumb[i]))) or
       ((evtype[i] = EV_TRIGGER) and (not Trigger_Exists(evnumb[i]))) then
    begin
      EventList.Items.Delete(n);
      if sel >= i then
        Dec(sel);
    end
    else
    begin
      evtype[n] := evtype[i];
      evnumb[n] := evnumb[i];
      Inc(n);
    end;
  end;
  evcount := n;
  if (evcount > 0) and (sel < 0) then
    sel := 0;
  if sel < 0 then
  begin
    curtype := -1;
    curnumb := 0;
    theevent := nil;
  end
  else
  begin
    EventList.ItemIndex := sel;
    curtype := evtype[sel];
    curnumb := evnumb[sel];
    if theobj <> nil then
      theevent := theobj.GetEventDirect(curtype, curnumb)
    else
      theevent := nil;
  end;
  FillInActions;
  EventList.Repaint;
end;

procedure TObjectForm.EventListDrawItem(Control: TWinControl; Index: Integer;
  ARect: TRect; State: TOwnerDrawState);
var
  lb: TListBox;
begin
  lb := Control as TListBox;
  lb.Canvas.FillRect(ARect);
  if (Index < 0) or (Index >= evcount) then
    Exit;
  if (ImagesForm <> nil) and (evtype[Index] >= 0) and
     (evtype[Index] < ImagesForm.EventImages.Count) then
    ImagesForm.EventImages.Draw(lb.Canvas, ARect.Left, ARect.Top + 2, evtype[Index]);
  if evtype[Index] = EV_COLLISION then
  begin
    if ResourceIconForm <> nil then
      ResourceIconForm.TheIcons.Draw(lb.Canvas, ARect.Left + 20, ARect.Top + 2,
        Object_ImageIndex(evnumb[Index]));
    lb.Canvas.TextOut(ARect.Left + 40, ARect.Top + 2,
      Get_Event_Name_Short(evtype[Index], evnumb[Index]));
  end
  else
  begin
    lb.Canvas.TextOut(ARect.Left + 20, ARect.Top + 2,
      Get_Event_Name_Short(evtype[Index], evnumb[Index]));
  end;
end;

procedure TObjectForm.EventListMouseMove(Sender: TObject; Shift: TShiftState;
  X, Y: Integer);
var
  ind: Integer;
  str: string;
begin
  EventList.ShowHint := pref_actionhints;
  if pref_actionhints then
  begin
    ind := EventList.ItemAtPos(Point(X, Y), True);
    if (ind >= 0) and (ind < evcount) then
    begin
      str := Get_Event_Name(evtype[ind], evnumb[ind]);
      EventList.Hint := str;
      SetHintStr(str);
    end
    else
      EventList.ShowHint := False;
  end;
end;

procedure TObjectForm.EventListContextPopup(Sender: TObject; MousePos: TPoint;
  var Handled: Boolean);
begin
  EventList.ItemIndex := EventList.ItemAtPos(MousePos, True);
  if (EventList.ItemIndex < 0) or (EventList.ItemIndex >= evcount) then
  begin
    curtype := -1;
    curnumb := 0;
    theevent := nil;
  end
  else
  begin
    curtype := evtype[EventList.ItemIndex];
    curnumb := evnumb[EventList.ItemIndex];
    theevent := theobj.GetEventDirect(curtype, curnumb);
  end;
  FillInActions;
  EventList.Repaint;
  ChangeEvent1.Enabled := EventList.ItemIndex >= 0;
  DuplicateEvent1.Enabled := EventList.ItemIndex >= 0;
  DeleteEvent1.Enabled := EventList.ItemIndex >= 0;
  Handled := False;
end;

procedure TObjectForm.FillInActions;
var
  i: Integer;
begin
  ActionList.Items.Clear;
  if (theobj = nil) or (curtype < 0) then
    Exit;
  theevent := theobj.GetEventDirect(curtype, curnumb);
  if theevent = nil then
    Exit;
  for i := 0 to theevent.numb - 1 do
    ActionList.Items.Add('');
end;

procedure TObjectForm.ActionListContextPopup(Sender: TObject; MousePos: TPoint;
  var Handled: Boolean);
var
  ind: Integer;
begin
  ind := ActionList.ItemAtPos(MousePos, True);
  if ind >= 0 then
    ActionList.ItemIndex := ind;
  Handled := ind < 0;
end;

procedure TObjectForm.ActionListMouseMove(Sender: TObject; Shift: TShiftState;
  X, Y: Integer);
var
  ind: Integer;
  str: string;
begin
  ActionList.ShowHint := pref_actionhints;
  if pref_actionhints then
  begin
    ind := ActionList.ItemAtPos(Point(X, Y), True);
    if (ind >= 0) and (theevent <> nil) and (ind < theevent.numb) then
    begin
      str := Action_HintText(theevent.actions[ind]);
      ActionList.Hint := str;
      SetHintStr(str);
    end
    else if ActionList.Items.Count = 0 then
    begin
      str := 'Drag actions here';
      ActionList.Hint := str;
      SetHintStr(str);
    end
    else
      ActionList.ShowHint := False;
  end;
end;

procedure TObjectForm.ActionListMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  ind: Integer;
begin
  if Button = mbLeft then
  begin
    dragitem := ActionList.ItemAtPos(Point(X, Y), True);
    dragcopy := (ssCtrl in Shift) or (ssAlt in Shift);
    dragform := Self;
  end
  else
  begin
    ind := ActionList.ItemAtPos(Point(X, Y), True);
    if (ind >= 0) and (ind < ActionList.Items.Count) then
    begin
      if not ActionList.Selected[ind] then
        ActionList.ClearSelection;
      ActionList.ItemIndex := ind;
      ActionList.Selected[ind] := True;
    end;
    EditProperties1.Enabled := ActionList.SelCount > 0;
    Cut1.Enabled := ActionList.SelCount > 0;
    Copy1.Enabled := ActionList.SelCount > 0;
    Delete1.Enabled := ActionList.SelCount > 0;
    Paste1.Enabled := (Object_ClipEvent <> nil) and (Object_ClipEvent.numb > 0);
    SelectAll1.Enabled := ActionList.Items.Count > 0;
    Clear1.Enabled := ActionList.Items.Count > 0;
    ListMenu.Popup(Mouse.CursorPos.X, Mouse.CursorPos.Y);
    EditProperties1.Enabled := True;
    Cut1.Enabled := True;
    Copy1.Enabled := True;
    Delete1.Enabled := True;
    Paste1.Enabled := True;
    SelectAll1.Enabled := True;
    Clear1.Enabled := True;
  end;
end;

procedure TObjectForm.ActionListDragDrop(Sender, Source: TObject; X, Y: Integer);
var
  lb: TListBox;
  pos: Integer;
  act: CAction;
begin
  if theevent = nil then
  begin
    ShowMessage('You need to select or add an event before you can add actions.');
    Exit;
  end;
  lb := Sender as TListBox;
  pos := lb.ItemAtPos(Point(X, Y), True);
  if pos <> -1 then
  begin
    if Y > lb.ItemRect(pos).Top + (lb.ItemHeight div 2) then
      Inc(pos);
  end;
  if pos = -1 then
    pos := lb.Items.Count;

  if Source is TSimpleImage then
  begin
    act := theevent.Insert(pos, (Source as TSimpleImage).Tag div 1000,
      (Source as TSimpleImage).Tag mod 1000);
    FillInActions;
    lb.ItemIndex := pos;
    if not Action_EditProperties(act) then
    begin
      theevent.Delete(pos);
      FillInActions;
    end;
    ActionList.Invalidate;
  end
  else if (Source is TListBox) and (Source <> EventList) and (dragitem >= 0) and
          (dragform <> nil) and (dragform.theevent <> nil) then
  begin
    act := theevent.Insert(pos, 0, 0);
    if (pos <= dragitem) and (dragform = Self) then
      Inc(dragitem);
    act.Assign(dragform.theevent.actions[dragitem]);
    if not dragcopy then
    begin
      dragform.theevent.Delete(dragitem);
      if dragform <> Self then
        dragform.FillInActions;
    end;
    FillInActions;
    if pos >= lb.Items.Count then
      pos := lb.Items.Count - 1;
    lb.ItemIndex := pos;
  end;
  Object_SetChanged(theindex);
  changed := True;
end;

procedure TObjectForm.ActionImageMouseUp(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  act: CAction;
begin
  if (theobj = nil) or (Button <> mbRight) then
    Exit;
  if theevent <> nil then
  begin
    act := theevent.Add((Sender as TSimpleImage).Tag div 1000,
      (Sender as TSimpleImage).Tag mod 1000);
    FillInActions;
    ActionList.ItemIndex := ActionList.Items.Count - 1;
    if not Action_EditProperties(act) then
    begin
      theevent.Delete(ActionList.Items.Count - 1);
      FillInActions;
    end
    else
    begin
      Object_SetChanged(theindex);
      changed := True;
    end;
    ActionList.Invalidate;
  end
  else
    ShowMessage('You need to select or add an event before you can add actions.');
end;

procedure TObjectForm.ActionListDragOver(Sender, Source: TObject; X, Y: Integer;
  State: TDragState; var Accept: Boolean);
begin
  Accept := False;
  if theobj = nil then
    Exit;
  if Source is TSimpleImage then
    Accept := True
  else if (Source is TListBox) and (Source <> EventList) then
  begin
    if dragitem >= 0 then
      Accept := GetParentForm(Source as TListBox) is TObjectForm
    else
      ActionList.EndDrag(False);
  end;
end;

procedure TObjectForm.ActionListDblClick(Sender: TObject);
begin
  EditProperties1Click(Sender);
end;

procedure TObjectForm.ActionListDrawItem(Control: TWinControl; Index: Integer;
  ARect: TRect; State: TOwnerDrawState);
var
  lb: TListBox;
  i, indent: Integer;
begin
  lb := Control as TListBox;
  lb.Canvas.FillRect(ARect);
  if (theevent = nil) or (Index < 0) or (Index >= theevent.numb) then
    Exit;
  if theevent.actions[Index] = nil then
    Exit;
  indent := 0;
  for i := 0 to Index do
    if (theevent.actions[i] <> nil) and (theevent.actions[i].kind = ACT_BEGIN) then
      indent := indent + 16;
  for i := 0 to Index - 1 do
    if (theevent.actions[i] <> nil) and (theevent.actions[i].kind = ACT_END) then
      indent := indent - 16;
  if indent < 0 then
    indent := 0;
  if indent >= 112 then
    indent := 112;
  Action_DrawImage(theevent.actions[Index], lb.Canvas, ARect.Left + indent + 2, ARect.Top + 1);
  Action_DrawListText(theevent.actions[Index], lb.Canvas, ARect.Left + indent + 30, ARect.Top + 4);
end;

procedure TObjectForm.EditProperties1Click(Sender: TObject);
begin
  if (theevent <> nil) and (ActionList.ItemIndex >= 0) and
     (ActionList.ItemIndex < theevent.numb) then
  begin
    if Action_EditProperties(theevent.actions[ActionList.ItemIndex]) then
    begin
      ActionList.Invalidate;
      Object_SetChanged(theindex);
      changed := True;
    end;
  end;
end;

procedure TObjectForm.Cut1Click(Sender: TObject);
begin
  if ActionList.ItemIndex >= 0 then
  begin
    Copy1Click(Sender);
    Delete1Click(Sender);
  end;
end;

procedure TObjectForm.Copy1Click(Sender: TObject);
var
  i: Integer;
  act: CAction;
begin
  if (theevent = nil) or (Object_ClipEvent = nil) then
    Exit;
  Object_ClipEvent.Clear;
  for i := 0 to ActionList.Count - 1 do
  begin
    if ActionList.Selected[i] then
    begin
      act := Object_ClipEvent.Add(0, 0);
      act.Assign(theevent.actions[i]);
    end;
  end;
end;

procedure TObjectForm.Paste1Click(Sender: TObject);
var
  pos, i: Integer;
  act: CAction;
begin
  if (Object_ClipEvent = nil) or (Object_ClipEvent.numb = 0) or (theevent = nil) then
    Exit;
  pos := ActionList.ItemIndex;
  if pos < 0 then
    pos := theevent.numb;
  for i := Object_ClipEvent.numb - 1 downto 0 do
  begin
    act := theevent.Insert(pos, 0, 0);
    act.Assign(Object_ClipEvent.actions[i]);
  end;
  FillInActions;
  ActionList.ItemIndex := pos;
  Object_SetChanged(theindex);
  changed := True;
end;

procedure TObjectForm.Delete1Click(Sender: TObject);
var
  pos, i: Integer;
begin
  if theevent = nil then
    Exit;
  pos := ActionList.ItemIndex;
  for i := ActionList.Count - 1 downto 0 do
    if ActionList.Selected[i] then
      theevent.Delete(i);
  FillInActions;
  if pos >= theevent.numb then
    pos := theevent.numb - 1;
  ActionList.ItemIndex := pos;
  if pos >= 0 then
    ActionList.Selected[pos] := True;
  Object_SetChanged(theindex);
  changed := True;
end;

procedure TObjectForm.SelectAll1Click(Sender: TObject);
begin
  ActionList.SelectAll;
end;

procedure TObjectForm.Clear1Click(Sender: TObject);
begin
  if theevent = nil then
    Exit;
  theevent.Clear;
  FillInActions;
  Object_SetChanged(theindex);
  changed := True;
end;

procedure TObjectForm.SetHintStr(str: string);
var
  i: Integer;
  hw: THintWindow;
  r: TRect;
begin
  if Application.Active then
  begin
    Application.HintHidePause := 100000;
    for i := 0 to Application.ComponentCount - 1 do
    begin
      if Application.Components[i] is THintWindow then
      begin
        hw := THintWindow(Application.Components[i]);
        if hw.Visible and (str <> hw.Caption) then
        begin
          r := hw.CalcHintRect(600, str, nil);
          r.Left := r.Left + Mouse.CursorPos.X;
          r.Right := r.Right + Mouse.CursorPos.X;
          r.Top := r.Top + Mouse.CursorPos.Y + 24;
          r.Bottom := r.Bottom + Mouse.CursorPos.Y + 24;
          hw.ActivateHint(r, str);
        end
        else if not hw.Visible then
          hw.Caption := '';
        Break;
      end;
    end;
  end;
end;

procedure TObjectForm.FormCreate(Sender: TObject);
var
  tab: Integer;
begin
  Library_Create_Panel(ActionPages, ActionImageMouseUp);
  if ActionPages.PageCount > 0 then
  begin
    tab := pref_defaultobjecttab - 1;
    if tab >= ActionPages.PageCount then
    begin
      pref_defaultobjecttab := ActionPages.PageCount;
      tab := ActionPages.PageCount - 1;
    end;
    if tab < 0 then
    begin
      pref_defaultobjecttab := 1;
      tab := 0;
    end;
    ActionPages.ActivePageIndex := tab;
  end;
  FormResize(Sender);
end;

procedure TObjectForm.ActionPagesDrawTab(Control: TCustomTabControl;
  TabIndex: Integer; const Rect: TRect; Active: Boolean);
var
  s: string;
begin
  if (TabIndex >= 0) and (TabIndex < ActionPages.PageCount) then
  begin
    s := ActionPages.Pages[TabIndex].Caption;
    if TObject(Control) is TCustomControl then
    begin
      TCustomControl(TObject(Control)).Canvas.FillRect(Rect);
      TCustomControl(TObject(Control)).Canvas.TextOut(Rect.Left + 4, Rect.Top + 4, s);
    end;
  end;
end;

procedure TObjectForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
var
  res: Integer;
begin
  if inmenu then
  begin
    CloseAction := caNone;
    Exit;
  end;
  if changed and pref_warning and (ModalResult <> mrOk) then
  begin
    res := MessageDlg('Save the changes to ' + Object_Name(theindex) + '?',
      mtWarning, [mbYes, mbNo, mbCancel], 0);
    if res = mrCancel then
    begin
      CloseAction := caNone;
      Exit;
    end;
    if res = mrNo then
    begin
      if theobj <> nil then
        theobj.Assign(backup);
      Object_SetName(theindex, backupname);
    end;
  end;
  CloseAction := caFree;
  backup.Free;
  backup := nil;
  theobj := nil;
  theevent := nil;
  Object_Properties_Closed(theindex);
end;

procedure TObjectForm.OKBtnClick(Sender: TObject);
begin
  ModalResult := mrOk;
  Close;
end;

procedure TObjectForm.FormActivate(Sender: TObject);
begin
  CorrectEventList;
  FillInSpriteInfo;
end;

procedure TObjectForm.FormResize(Sender: TObject);
var
  rows: Integer;
begin
  rows := 1;
  {$IFDEF WINDOWS}
  if ActionPages.HandleAllocated then
  begin
    rows := SendMessage(ActionPages.Handle, TCM_GETROWCOUNT, 0, 0);
    if rows < 1 then
      rows := 1;
  end;
  {$ENDIF}
  ActionPages.Width := 24 * rows + 96;
  ActionPanel.ReAlign;
  ActionList.Height := ActionPanel3.ClientHeight - ActionList.Top - 7;
  ActionList.Width := ActionPanel3.ClientWidth - ActionList.Left - 6;
  EventList.Height := EventPanel2.ClientHeight - EventList.Top - 2 * AddEventBtn.Height - 21;
  AddEventBtn.Top := EventList.Top + EventList.Height + 7;
  DeleteEventBtn.Top := EventList.Top + EventList.Height + AddEventBtn.Height + 14;
  ChangeEventBtn.Top := EventList.Top + EventList.Height + AddEventBtn.Height + 14;
end;

end.
