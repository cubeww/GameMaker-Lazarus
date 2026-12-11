unit TimeLine_Form;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Types, Forms, Controls, Graphics, Dialogs, ExtCtrls,
  StdCtrls, ComCtrls, Menus, Buttons, LCLType,
  TimeLine_Class, Event_Class;

type
  TTimeLineForm = class(TForm)
    ButtonPanel: TPanel;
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
    EventList: TListBox;
    Label3: TLabel;
    Label4: TLabel;
    ActionPages: TPageControl;
    EventsMenu: TPopupMenu;
    AddEvent1: TMenuItem;
    ChangeEvent1: TMenuItem;
    DeleteEvent1: TMenuItem;
    N4: TMenuItem;
    ShiftMoments1: TMenuItem;
    MergeMoments1: TMenuItem;
    AddBtn: TBitBtn;
    ChangeBtn: TBitBtn;
    Delete: TBitBtn;
    DuplicateBtn: TBitBtn;
    ShiftBtn: TBitBtn;
    MergeBtn: TBitBtn;
    ClearBtn: TBitBtn;
    SpreadBtn: TBitBtn;
    ShowInformationBtn: TBitBtn;
    procedure OKBtnClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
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
    procedure NameEditChange(Sender: TObject);
    procedure ActionListContextPopup(Sender: TObject; MousePos: TPoint;
      var Handled: Boolean);
    procedure AddBtnClick(Sender: TObject);
    procedure EventListClick(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure DeleteBtnClick(Sender: TObject);
    procedure ChangeBtnClick(Sender: TObject);
    procedure EventListContextPopup(Sender: TObject; MousePos: TPoint;
      var Handled: Boolean);
    procedure MergeBtnClick(Sender: TObject);
    procedure ClearBtnClick(Sender: TObject);
    procedure ShiftBtnClick(Sender: TObject);
    procedure ActionPagesDrawTab(Control: TCustomTabControl; TabIndex: Integer;
      const Rect: TRect; Active: Boolean);
    procedure DuplicateBtnClick(Sender: TObject);
    procedure RecreateActionPanel;
    procedure SpreadBtnClick(Sender: TObject);
    procedure ShowInformationBtnClick(Sender: TObject);
  private
    thetimeline: CTimeLine;
    backup: CTimeLine;
    backupname: string;
    changed: Boolean;
    theindex: Integer;
    currentevent: CEvent;
    procedure FillInProperties;
    procedure CreateEventList(ind: Integer);
    procedure FillInActions;
    procedure SetHint(str: string); reintroduce;
    procedure ActionImageMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
  public
  end;

function TimeLine_ShowForm(ind: Integer): TTimeLineForm;

implementation

uses
  LCLIntf,
  TimeLine_Main, TimeLine_Information, Object_Form, Maker_Form,
  Maker_Preferences, Maker_Registration, Resource_Tree, Support_ValuesDialog,
  MOcomponents, Library_Actions, Library_Main, Action_Class, Action_Main,
  Action_Form;

{$R *.lfm}

const
  TCM_GETROWCOUNT_MSG = $132C;

var
  dragitem: Integer = -1;
  dragcopy: Boolean = False;
  dragform: TTimeLineForm = nil;

function TimeLine_ShowForm(ind: Integer): TTimeLineForm;
begin
  Result := TTimeLineForm.Create(nil);
  if MainForm <> nil then
    MainForm.CorrectMDIPosition(Result);
  Result.thetimeline := TimeLine_Data(ind);
  if Result.thetimeline <> nil then
    Result.thetimeline.CleanUp;
  Result.theindex := ind;
  Result.backup := CTimeLine.Create;
  Result.backup.Assign(Result.thetimeline);
  Result.backupname := TimeLine_Name(ind);
  Result.changed := False;
  if Object_ClipEvent = nil then
    Object_ClipEvent := CEvent.Create;
  Result.FillInProperties;
  Result.CreateEventList(0);
  Result.ModalResult := mrCancel;
end;

procedure TTimeLineForm.RecreateActionPanel;
begin
  Library_Destroy_Panel(ActionPages);
  Library_Create_Panel(ActionPages, ActionImageMouseDown);
  FormResize(Self);
end;

procedure TTimeLineForm.FillInProperties;
begin
  NameEdit.Text := TimeLine_Name(theindex);
  Caption := 'Time Line Properties: ' + NameEdit.Text;
end;

procedure TTimeLineForm.NameEditChange(Sender: TObject);
begin
  if TimeLine_Name(theindex) <> NameEdit.Text then
  begin
    Caption := 'Time Line Properties: ' + NameEdit.Text;
    TimeLine_SetName(theindex, NameEdit.Text);
    ResourceTree_Repaint;
    TimeLine_SetChanged(theindex);
    changed := True;
  end;
end;

procedure TTimeLineForm.CreateEventList(ind: Integer);
var
  i: Integer;
begin
  currentevent := nil;
  EventList.Items.Clear;
  if thetimeline = nil then
    Exit;
  for i := 0 to thetimeline.numb - 1 do
    EventList.Items.Add('Step ' + IntToStr(thetimeline.steps[i]));
  if ind >= thetimeline.numb then
    ind := thetimeline.numb - 1;
  if ind >= 0 then
  begin
    EventList.ItemIndex := ind;
    currentevent := thetimeline.events[ind];
  end;
  FillInActions;
end;

procedure TTimeLineForm.EventListClick(Sender: TObject);
begin
  if (EventList.ItemIndex >= 0) and (thetimeline <> nil) then
  begin
    currentevent := thetimeline.events[EventList.ItemIndex];
    FillInActions;
  end;
end;

procedure TTimeLineForm.AddBtnClick(Sender: TObject);
var
  val, ind: Integer;
begin
  val := 0;
  if EventList.ItemIndex >= 0 then
    val := thetimeline.steps[EventList.ItemIndex] + 1;
  if Query1Value('Adding a Moment', 'Indicate the moment:', val) then
  begin
    if val >= 0 then
    begin
      ind := thetimeline.Add(val);
      CreateEventList(ind);
    end
    else
      ShowMessage('Moments cannot be negative.');
  end;
end;

procedure TTimeLineForm.DeleteBtnClick(Sender: TObject);
var
  v1, v2: Integer;
begin
  if (EventList.ItemIndex < 0) or (thetimeline = nil) or (currentevent = nil) then
    Exit;
  v1 := thetimeline.steps[EventList.ItemIndex];
  v2 := v1;
  if Query2Values('Deleting Moments', 'From moment:', v1, 'Till moment:', v2) then
  begin
    if v1 < 0 then
      v1 := 0;
    thetimeline.Delete(v1, v2);
    CreateEventList(EventList.ItemIndex);
    TimeLine_SetChanged(theindex);
    changed := True;
  end;
end;

procedure TTimeLineForm.ChangeBtnClick(Sender: TObject);
var
  oldval, newval, ind: Integer;
begin
  if (EventList.ItemIndex < 0) or (thetimeline = nil) or (currentevent = nil) then
    Exit;
  oldval := thetimeline.steps[EventList.ItemIndex];
  newval := oldval;
  if Query1Value('Changing a Moment', 'Indicate new moment:', newval) then
  begin
    if newval >= 0 then
    begin
      if oldval <> newval then
      begin
        ind := thetimeline.Change(oldval, newval);
        if ind >= 0 then
        begin
          CreateEventList(ind);
          TimeLine_SetChanged(theindex);
          changed := True;
        end
        else
          ShowMessage('New moment already exists.');
      end;
    end
    else
      ShowMessage('Moments cannot be negative.');
  end;
end;

procedure TTimeLineForm.DuplicateBtnClick(Sender: TObject);
var
  v1, v2, v3: Integer;
begin
  if (EventList.ItemIndex < 0) or (thetimeline = nil) or (currentevent = nil) then
    Exit;
  v1 := thetimeline.steps[EventList.ItemIndex];
  v2 := v1;
  v3 := v1 + 1;
  if Query3Values('Duplicate Moments', 'From moment:', v1, 'Till moment:', v2, 'To moment:', v3) then
  begin
    if v1 < 0 then
      v1 := 0;
    thetimeline.Duplicate(v1, v2, v3);
    CreateEventList(EventList.ItemIndex);
    TimeLine_SetChanged(theindex);
    changed := True;
  end;
end;

procedure TTimeLineForm.MergeBtnClick(Sender: TObject);
var
  v1, v2: Integer;
begin
  if (EventList.ItemIndex < 0) or (thetimeline = nil) or (currentevent = nil) then
    Exit;
  v1 := thetimeline.steps[EventList.ItemIndex];
  v2 := v1;
  if Query2Values('Merging Moments', 'From moment:', v1, 'Till moment:', v2) then
  begin
    if v1 < 0 then
      v1 := 0;
    thetimeline.Merge(v1, v2);
    CreateEventList(thetimeline.Find(v1));
    TimeLine_SetChanged(theindex);
    changed := True;
  end;
end;

procedure TTimeLineForm.ClearBtnClick(Sender: TObject);
begin
  if (EventList.ItemIndex < 0) or (thetimeline = nil) then
    Exit;
  if MessageDlg('Are you sure you want to remove all moments?',
    mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    thetimeline.Clear;
    CreateEventList(0);
    TimeLine_SetChanged(theindex);
    changed := True;
  end;
end;

procedure TTimeLineForm.ShiftBtnClick(Sender: TObject);
var
  v1, v2, v3: Integer;
begin
  if (EventList.ItemIndex < 0) or (thetimeline = nil) or (currentevent = nil) then
    Exit;
  v1 := thetimeline.steps[EventList.ItemIndex];
  v2 := v1;
  v3 := v1 + 1;
  if Query3Values('Shift Moments', 'From moment:', v1, 'Till moment:', v2, 'To moment:', v3) then
  begin
    if v1 < 0 then
      v1 := 0;
    thetimeline.Shift(v1, v2, v3);
    CreateEventList(EventList.ItemIndex);
    TimeLine_SetChanged(theindex);
    changed := True;
  end;
end;

procedure TTimeLineForm.SpreadBtnClick(Sender: TObject);
var
  v1, v2, v3: Integer;
begin
  if (EventList.ItemIndex < 0) or (thetimeline = nil) or (currentevent = nil) then
    Exit;
  v1 := thetimeline.steps[EventList.ItemIndex];
  v2 := v1;
  v3 := 100;
  if Query3Values('Spread Moments', 'From moment:', v1, 'Till moment:', v2, 'Percentage:', v3) then
  begin
    if v1 < 0 then
      v1 := 0;
    if v3 >= 0 then
    begin
      thetimeline.Spread(v1, v2, v3);
      CreateEventList(EventList.ItemIndex);
      TimeLine_SetChanged(theindex);
      changed := True;
    end
    else
      ShowMessage('Percentage cannot be negative.');
  end;
end;

procedure TTimeLineForm.ShowInformationBtnClick(Sender: TObject);
begin
  TimeLine_ShowInformation(theindex);
end;

procedure TTimeLineForm.EventListContextPopup(Sender: TObject; MousePos: TPoint;
  var Handled: Boolean);
begin
  EventList.ItemIndex := EventList.ItemAtPos(MousePos, True);
  if EventList.ItemIndex >= 0 then
    currentevent := thetimeline.events[EventList.ItemIndex];
  FillInActions;
  EventList.Repaint;
  ChangeEvent1.Enabled := EventList.ItemIndex >= 0;
  DeleteEvent1.Enabled := EventList.ItemIndex >= 0;
  ShiftMoments1.Enabled := EventList.ItemIndex >= 0;
  MergeMoments1.Enabled := EventList.ItemIndex >= 0;
  Handled := False;
end;

procedure TTimeLineForm.FillInActions;
var
  i: Integer;
begin
  ActionList.Items.Clear;
  if (thetimeline = nil) or (currentevent = nil) then
    Exit;
  for i := 0 to currentevent.numb - 1 do
    ActionList.Items.Add('');
end;

procedure TTimeLineForm.ActionListContextPopup(Sender: TObject; MousePos: TPoint;
  var Handled: Boolean);
var
  ind: Integer;
begin
  ind := ActionList.ItemAtPos(MousePos, True);
  if ind >= 0 then
    ActionList.ItemIndex := ind;
  Handled := ind < 0;
end;

procedure TTimeLineForm.ActionListMouseMove(Sender: TObject; Shift: TShiftState;
  X, Y: Integer);
var
  ind: Integer;
  s: string;
begin
  ActionList.ShowHint := pref_actionhints;
  if pref_actionhints then
  begin
    ind := ActionList.ItemAtPos(Types.Point(X, Y), True);
    if (ind >= 0) and (currentevent <> nil) then
      s := Action_HintText(currentevent.actions[ind])
    else if ActionList.Count = 0 then
      s := 'Drag actions here'
    else
    begin
      ActionList.ShowHint := False;
      Exit;
    end;
    ActionList.Hint := s;
    SetHint(s);
  end;
end;

procedure TTimeLineForm.ActionListMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  ind: Integer;
begin
  if Button <> mbLeft then
  begin
    ind := ActionList.ItemAtPos(Types.Point(X, Y), True);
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
  end
  else
  begin
    dragitem := ActionList.ItemAtPos(Types.Point(X, Y), True);
    dragcopy := ssAlt in Shift;
    dragform := Self;
  end;
end;

procedure TTimeLineForm.ActionListDragDrop(Sender, Source: TObject; X, Y: Integer);
var
  lb: TListBox;
  ind: Integer;
  r: TRect;
  act: CAction;
begin
  if currentevent = nil then
  begin
    ShowMessage('You need to select or add a moment before you can add actions.');
    Exit;
  end;
  lb := Sender as TListBox;
  ind := lb.ItemAtPos(Types.Point(X, Y), True);
  if ind <> -1 then
  begin
    r := lb.ItemRect(ind);
    if Y > r.Top + (lb.ItemHeight div 2) then
      Inc(ind);
  end;
  if ind = -1 then
    ind := lb.Items.Count;

  if Source is TSimpleImage then
  begin
    act := currentevent.Insert(ind, (Source as TSimpleImage).Tag div 1000,
      (Source as TSimpleImage).Tag mod 1000);
    FillInActions;
    lb.ItemIndex := ind;
    if not Action_EditProperties(act) then
    begin
      currentevent.Delete(ind);
      FillInActions;
    end;
    ActionList.Invalidate;
  end
  else if (Source is TListBox) and (dragitem >= 0) then
  begin
    act := currentevent.Insert(ind, 0, 0);
    if (ind <= dragitem) and (dragform = Self) then
      Inc(dragitem);
    act.Assign(dragform.currentevent.actions[dragitem]);
    if not dragcopy then
    begin
      dragform.currentevent.Delete(dragitem);
      if dragform <> Self then
        dragform.FillInActions;
    end;
    FillInActions;
    lb.ItemIndex := ind;
  end;
  TimeLine_SetChanged(theindex);
  changed := True;
end;

procedure TTimeLineForm.ActionImageMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  act: CAction;
begin
  if (thetimeline <> nil) and (Button = mbRight) then
  begin
    if currentevent <> nil then
    begin
      act := currentevent.Add(TComponent(Sender).Tag div 1000,
        TComponent(Sender).Tag mod 1000);
      FillInActions;
      ActionList.ItemIndex := ActionList.Items.Count - 1;
      if not Action_EditProperties(act) then
      begin
        currentevent.Delete(ActionList.Items.Count - 1);
        FillInActions;
      end
      else
      begin
        TimeLine_SetChanged(theindex);
        changed := True;
      end;
      ActionList.Invalidate;
    end
    else
      ShowMessage('You need to select or add a moment before you can add actions.');
  end;
end;

procedure TTimeLineForm.ActionListDragOver(Sender, Source: TObject; X, Y: Integer;
  State: TDragState; var Accept: Boolean);
begin
  Accept := False;
  if thetimeline = nil then
    Exit;
  if Source is TSimpleImage then
    Accept := True
  else if Source is TListBox then
  begin
    if dragitem >= 0 then
      Accept := (Source as TListBox).Parent.Parent is TTimeLineForm
    else
      (Source as TListBox).EndDrag(False);
  end;
end;

procedure TTimeLineForm.ActionListDblClick(Sender: TObject);
begin
  EditProperties1Click(Sender);
end;

procedure TTimeLineForm.ActionListDrawItem(Control: TWinControl; Index: Integer;
  ARect: TRect; State: TOwnerDrawState);
var
  lb: TListBox;
  indent, i: Integer;
begin
  lb := Control as TListBox;
  lb.Canvas.FillRect(ARect);
  if (currentevent <> nil) and (Index >= 0) and (Index < currentevent.numb) then
  begin
    indent := 0;
    for i := 0 to Index do
      if currentevent.actions[i].kind = ACT_BEGIN then
        indent := indent + 16;
    for i := 0 to Index - 1 do
      if currentevent.actions[i].kind = ACT_END then
        indent := indent - 16;
    if indent >= 112 then
      indent := 112;
    Action_DrawImage(currentevent.actions[Index], lb.Canvas,
      ARect.Left + indent + 2, ARect.Top + 1);
    Action_DrawListText(currentevent.actions[Index], lb.Canvas,
      ARect.Left + indent + 30, ARect.Top + 4);
  end;
end;

procedure TTimeLineForm.EditProperties1Click(Sender: TObject);
begin
  if (currentevent <> nil) and (ActionList.ItemIndex >= 0) and
     (ActionList.ItemIndex < currentevent.numb) then
  begin
    if Action_EditProperties(currentevent.actions[ActionList.ItemIndex]) then
    begin
      ActionList.Invalidate;
      TimeLine_SetChanged(theindex);
      changed := True;
    end;
  end;
end;

procedure TTimeLineForm.Cut1Click(Sender: TObject);
begin
  if ActionList.ItemIndex >= 0 then
  begin
    Copy1Click(Sender);
    Delete1Click(Sender);
  end;
end;

procedure TTimeLineForm.Copy1Click(Sender: TObject);
var
  i: Integer;
  act: CAction;
begin
  Object_ClipEvent.Clear;
  for i := 0 to ActionList.Count - 1 do
    if ActionList.Selected[i] then
    begin
      act := Object_ClipEvent.Add(0, 0);
      act.Assign(currentevent.actions[i]);
    end;
end;

procedure TTimeLineForm.Paste1Click(Sender: TObject);
var
  pos, i: Integer;
  act: CAction;
begin
  if (Object_ClipEvent.numb = 0) or (currentevent = nil) then
    Exit;
  pos := ActionList.ItemIndex;
  if pos < 0 then
    pos := currentevent.numb;
  for i := Object_ClipEvent.numb - 1 downto 0 do
  begin
    act := currentevent.Insert(pos, 0, 0);
    act.Assign(Object_ClipEvent.actions[i]);
  end;
  FillInActions;
  ActionList.ItemIndex := pos;
  TimeLine_SetChanged(theindex);
  changed := True;
end;

procedure TTimeLineForm.Delete1Click(Sender: TObject);
var
  pos, i: Integer;
begin
  pos := ActionList.ItemIndex;
  for i := ActionList.Count - 1 downto 0 do
    if ActionList.Selected[i] then
      currentevent.Delete(i);
  FillInActions;
  if pos >= currentevent.numb then
    pos := currentevent.numb - 1;
  ActionList.ItemIndex := pos;
  if pos >= 0 then
    ActionList.Selected[pos] := True;
  TimeLine_SetChanged(theindex);
  changed := True;
end;

procedure TTimeLineForm.SelectAll1Click(Sender: TObject);
begin
  ActionList.SelectAll;
end;

procedure TTimeLineForm.Clear1Click(Sender: TObject);
begin
  currentevent.Clear;
  FillInActions;
  TimeLine_SetChanged(theindex);
  changed := True;
end;

procedure TTimeLineForm.SetHint(str: string);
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
        if hw.Caption <> str then
        begin
          r := hw.CalcHintRect(600, str, nil);
          r.Left := r.Left + Mouse.CursorPos.X;
          r.Right := r.Right + Mouse.CursorPos.X;
          r.Top := r.Top + Mouse.CursorPos.Y + 24;
          r.Bottom := r.Bottom + Mouse.CursorPos.Y + 24;
          hw.ActivateHint(r, str);
        end;
        Break;
      end;
    end;
  end;
end;

procedure TTimeLineForm.FormCreate(Sender: TObject);
var
  idx: Integer;
begin
  Library_Create_Panel(ActionPages, ActionImageMouseDown);
  idx := pref_defaultobjecttab - 1;
  if idx > ActionPages.PageCount then
  begin
    pref_defaultobjecttab := ActionPages.PageCount;
    idx := ActionPages.PageCount - 1;
  end;
  if idx <= 0 then
  begin
    pref_defaultobjecttab := 1;
    idx := 0;
  end;
  if (ActionPages.PageCount > 0) and (idx >= 0) and (idx < ActionPages.PageCount) then
    ActionPages.ActivePageIndex := idx;
  FormResize(Sender);
end;

procedure TTimeLineForm.ActionPagesDrawTab(Control: TCustomTabControl;
  TabIndex: Integer; const Rect: TRect; Active: Boolean);
var
  s: string;
  {$IFDEF WINDOWS}
  lf: TLogFont;
  newFont, oldFont: HFONT;
  {$ENDIF}
begin
  if Control.InheritsFrom(TCustomControl) then
  begin
    TCustomControl(TObject(Control)).Canvas.FillRect(Rect);
    s := ActionPages.Pages[TabIndex].Caption;
    if ActionPages.TabPosition in [tpLeft, tpRight] then
    begin
      {$IFDEF WINDOWS}
      GetObject(TCustomControl(TObject(Control)).Canvas.Font.Handle, SizeOf(lf), @lf);
      lf.lfEscapement := 2700;
      lf.lfOrientation := 2700;
      newFont := CreateFontIndirect(lf);
      oldFont := SelectObject(TCustomControl(TObject(Control)).Canvas.Handle, newFont);
      TCustomControl(TObject(Control)).Canvas.TextOut(Rect.Right - 4, Rect.Top + 4, s);
      DeleteObject(SelectObject(TCustomControl(TObject(Control)).Canvas.Handle, oldFont));
      {$ELSE}
      TCustomControl(TObject(Control)).Canvas.TextOut(Rect.Left + 4, Rect.Top + 4, s);
      {$ENDIF}
    end
    else
      TCustomControl(TObject(Control)).Canvas.TextOut(Rect.Left + 4, Rect.Top + 4, s);
  end;
end;

procedure TTimeLineForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
var
  res: Integer;
begin
  if changed and pref_warning and (ModalResult <> mrOk) then
  begin
    res := MessageDlg('Save the changes to ' + TimeLine_Name(theindex) + '?',
      mtWarning, [mbYes, mbNo, mbCancel], 0);
    if res = mrCancel then
    begin
      CloseAction := caNone;
      Exit;
    end;
    if res = mrNo then
    begin
      thetimeline.Assign(backup);
      TimeLine_SetName(theindex, backupname);
    end;
  end;
  CloseAction := caFree;
  backup.Free;
  backup := nil;
  thetimeline := nil;
  currentevent := nil;
  TimeLine_Properties_Closed(theindex);
end;

procedure TTimeLineForm.OKBtnClick(Sender: TObject);
begin
  ModalResult := mrOk;
  Close;
end;

procedure TTimeLineForm.FormResize(Sender: TObject);
var
  rows: Integer;
begin
  rows := 1;
  {$IFDEF WINDOWS}
  if ActionPages.HandleAllocated then
    rows := SendMessage(ActionPages.Handle, TCM_GETROWCOUNT_MSG, 0, 0);
  {$ENDIF}
  if rows < 1 then
    rows := 1;
  ActionPages.Width := 96 + 24 * rows;
  ActionPanel.ReAlign;
  ActionList.Height := ActionPanel.Height - ActionList.Top - 5;
  ActionList.Width := ActionPanel.Width - ActionList.Left - 6;
  EventList.Height := ActionPanel.Height - EventList.Top - 5;
end;

end.
