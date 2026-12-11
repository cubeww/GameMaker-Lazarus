unit Event_Form;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, Buttons,
  Menus;

type
  TEventForm = class(TForm)
    AlarmMenu: TPopupMenu;
    Alarm01: TMenuItem;
    Alarm11: TMenuItem;
    Alarm21: TMenuItem;
    EventMenuItem: TMenuItem;
    Alarm41: TMenuItem;
    Alarm51: TMenuItem;
    Alarm61: TMenuItem;
    Alarm71: TMenuItem;
    StepMenu: TPopupMenu;
    MenuItem11: TMenuItem;
    MenuItem12: TMenuItem;
    MenuItem13: TMenuItem;
    MouseMenu: TPopupMenu;
    MenuItem1: TMenuItem;
    MenuItem2: TMenuItem;
    MenuItem3: TMenuItem;
    MenuItem4: TMenuItem;
    NoMouse1: TMenuItem;
    N19: TMenuItem;
    Leftpressed1: TMenuItem;
    Rightpressed1: TMenuItem;
    Middlepressed1: TMenuItem;
    N20: TMenuItem;
    Leftreleased1: TMenuItem;
    Rightreleased1: TMenuItem;
    Middlereleased1: TMenuItem;
    OtherMenu: TPopupMenu;
    MenuItem5: TMenuItem;
    MenuItem6: TMenuItem;
    N9: TMenuItem;
    GameStart1: TMenuItem;
    GameEnd1: TMenuItem;
    N10: TMenuItem;
    RoomStart1: TMenuItem;
    RoomEnd1: TMenuItem;
    N12: TMenuItem;
    Nomorelives1: TMenuItem;
    N14: TMenuItem;
    AnimationEnd1: TMenuItem;
    N15: TMenuItem;
    EndofPath1: TMenuItem;
    UserDefined1: TMenuItem;
    User01: TMenuItem;
    Usr11: TMenuItem;
    User21: TMenuItem;
    User31: TMenuItem;
    User41: TMenuItem;
    Uset51: TMenuItem;
    User61: TMenuItem;
    KeyBoardMenu: TPopupMenu;
    MenuItem7: TMenuItem;
    MenuItem8: TMenuItem;
    MenuItem9: TMenuItem;
    MenuItem10: TMenuItem;
    N8: TMenuItem;
    Ctrl1: TMenuItem;
    Alt1: TMenuItem;
    Shift1: TMenuItem;
    Space1: TMenuItem;
    Enter1: TMenuItem;
    N4: TMenuItem;
    Keypad1: TMenuItem;
    N01: TMenuItem;
    Keypad11: TMenuItem;
    Keypad21: TMenuItem;
    KeyPad31: TMenuItem;
    KeyPad41: TMenuItem;
    KeyPad51: TMenuItem;
    KeyPad61: TMenuItem;
    KeyPad71: TMenuItem;
    KeyPad81: TMenuItem;
    Keypad91: TMenuItem;
    Keypad2: TMenuItem;
    Keypad3: TMenuItem;
    Keypad4: TMenuItem;
    Keypad5: TMenuItem;
    Keypad6: TMenuItem;
    Digits1: TMenuItem;
    N02: TMenuItem;
    N11: TMenuItem;
    N21: TMenuItem;
    N31: TMenuItem;
    N41: TMenuItem;
    N51: TMenuItem;
    N61: TMenuItem;
    N71: TMenuItem;
    N81: TMenuItem;
    N91: TMenuItem;
    Letters1: TMenuItem;
    AAA39: TMenuItem;
    B1: TMenuItem;
    C1: TMenuItem;
    D1: TMenuItem;
    E1: TMenuItem;
    F1: TMenuItem;
    G1: TMenuItem;
    H1: TMenuItem;
    I1: TMenuItem;
    J1: TMenuItem;
    K1: TMenuItem;
    L1: TMenuItem;
    M1: TMenuItem;
    N7: TMenuItem;
    O1: TMenuItem;
    P1: TMenuItem;
    Q1: TMenuItem;
    R1: TMenuItem;
    S1: TMenuItem;
    T1: TMenuItem;
    U1: TMenuItem;
    V1: TMenuItem;
    W1: TMenuItem;
    X1: TMenuItem;
    U2: TMenuItem;
    Z1: TMenuItem;
    FunctionKeys1: TMenuItem;
    F11: TMenuItem;
    F21: TMenuItem;
    F31: TMenuItem;
    F41: TMenuItem;
    F51: TMenuItem;
    F61: TMenuItem;
    F71: TMenuItem;
    F81: TMenuItem;
    F91: TMenuItem;
    F101: TMenuItem;
    F111: TMenuItem;
    F121: TMenuItem;
    Others1: TMenuItem;
    Backspace1: TMenuItem;
    Escape1: TMenuItem;
    Home1: TMenuItem;
    End1: TMenuItem;
    PageUp1: TMenuItem;
    PageDown1: TMenuItem;
    Delte1: TMenuItem;
    Insert1: TMenuItem;
    N5: TMenuItem;
    NoKey1: TMenuItem;
    AnyKey1: TMenuItem;
    NoMoreHealth1: TMenuItem;
    N1: TMenuItem;
    Mouseenter1: TMenuItem;
    Mouseleave1: TMenuItem;
    N2: TMenuItem;
    Joystick1: TMenuItem;
    Up1: TMenuItem;
    Left1: TMenuItem;
    Right1: TMenuItem;
    Down1: TMenuItem;
    N3: TMenuItem;
    Button11: TMenuItem;
    Button21: TMenuItem;
    Button31: TMenuItem;
    Button41: TMenuItem;
    Button51: TMenuItem;
    Button61: TMenuItem;
    Button71: TMenuItem;
    Button81: TMenuItem;
    Joystick2: TMenuItem;
    Button82: TMenuItem;
    Button72: TMenuItem;
    Button62: TMenuItem;
    Button52: TMenuItem;
    Button42: TMenuItem;
    Button32: TMenuItem;
    Button22: TMenuItem;
    Button12: TMenuItem;
    N6: TMenuItem;
    Down2: TMenuItem;
    Up2: TMenuItem;
    Right2: TMenuItem;
    Left2: TMenuItem;
    N16: TMenuItem;
    N13: TMenuItem;
    Globalmousepress1: TMenuItem;
    Globalmouserelease1: TMenuItem;
    Globalmouse1: TMenuItem;
    Globalrightbutton1: TMenuItem;
    N17: TMenuItem;
    Globalleftbutton1: TMenuItem;
    Globalrightbutton2: TMenuItem;
    Globalmiddlebutton1: TMenuItem;
    N18: TMenuItem;
    Globalleftbutton2: TMenuItem;
    Globalrightbutton3: TMenuItem;
    Globalmiddlebutton2: TMenuItem;
    Alarm74: TMenuItem;
    Alarm75: TMenuItem;
    Alarm76: TMenuItem;
    Alarm77: TMenuItem;
    User72: TMenuItem;
    User73: TMenuItem;
    User74: TMenuItem;
    User75: TMenuItem;
    User76: TMenuItem;
    User77: TMenuItem;
    User78: TMenuItem;
    User79: TMenuItem;
    User710: TMenuItem;
    N22: TMenuItem;
    Mousewheelup1: TMenuItem;
    Mousewheeldown1: TMenuItem;
    N23: TMenuItem;
    CloseButton1: TMenuItem;
    N24: TMenuItem;
    Views1: TMenuItem;
    OutsideView01: TMenuItem;
    OutsideView02: TMenuItem;
    OutsideView03: TMenuItem;
    OutsideView04: TMenuItem;
    OutsideView05: TMenuItem;
    OutsideView06: TMenuItem;
    OutsideView07: TMenuItem;
    OutsideView61: TMenuItem;
    N25: TMenuItem;
    BoundaryView0: TMenuItem;
    BoundaryView01: TMenuItem;
    BoundaryView02: TMenuItem;
    BoundaryView03: TMenuItem;
    BoundaryView04: TMenuItem;
    BoundaryView05: TMenuItem;
    BoundaryView06: TMenuItem;
    BoundaryView07: TMenuItem;
    CancelBtn: TBitBtn;
    CreateBtn: TBitBtn;
    DestroyBtn: TBitBtn;
    AlarmBtn: TBitBtn;
    StepBtn: TBitBtn;
    CollisionBtn: TBitBtn;
    KeyboardBtn: TBitBtn;
    MouseBtn: TBitBtn;
    OtherBtn: TBitBtn;
    KeyPressBtn: TBitBtn;
    KeyReleaseBtn: TBitBtn;
    DrawingBtn: TBitBtn;
    TriggerBtn: TBitBtn;
    procedure EventMenuItemClick(Sender: TObject);
    procedure EventBtnClick(Sender: TObject);
    procedure FormCanResize(Sender: TObject; var NewWidth, NewHeight: Integer;
      var Resize: Boolean);
  private
    procedure DefineTriggerClick(Sender: TObject);
    procedure ShowTriggerMenu;
  public
    { Public declarations }
  end;

var
  EventForm: TEventForm;

function Get_Event(var etype, ekind: Integer): Boolean;

implementation

uses
  Resource_Tree, Trigger_Main, Maker_Preferences;

{$R *.lfm}

var
  TheType: Integer = -1;
  TheKind: Integer = -1;

function Get_Event(var etype, ekind: Integer): Boolean;
begin
  EventForm.TriggerBtn.Visible := pref_advanced;
  Result := (EventForm.ShowModal = mrOk);
  if Result then
  begin
    etype := TheType;
    ekind := TheKind;
  end
  else
  begin
    etype := -1;
    ekind := -1;
  end;
end;

procedure TEventForm.EventMenuItemClick(Sender: TObject);
begin
  TheKind := TMenuItem(Sender).Tag;
  if TheKind >= 0 then
    ModalResult := mrOk;
end;

procedure TEventForm.DefineTriggerClick(Sender: TObject);
begin
  Trigger_EditProperties(0);
  ModalResult := mrCancel;
end;

procedure TEventForm.ShowTriggerMenu;
var
  menu: TPopupMenu;
  item: TMenuItem;
  i: Integer;
begin
  menu := TPopupMenu.Create(nil);
  try
    for i := 0 to Trigger_Number - 1 do
    begin
      if Trigger_Exists(i) then
      begin
        item := TMenuItem.Create(menu.Items);
        item.Caption := Trigger_Name(i);
        item.Tag := i;
        item.OnClick := EventMenuItemClick;
        menu.Items.Add(item);
      end;
    end;
    item := TMenuItem.Create(menu.Items);
    item.Caption := '-';
    menu.Items.Add(item);

    item := TMenuItem.Create(menu.Items);
    item.Caption := 'Add/Modify Triggers...';
    item.OnClick := DefineTriggerClick;
    menu.Items.Add(item);

    menu.Popup(Mouse.CursorPos.X, Mouse.CursorPos.Y);
    Application.ProcessMessages;
  finally
    menu.Free;
  end;
end;

procedure TEventForm.EventBtnClick(Sender: TObject);
begin
  TheType := TBitBtn(Sender).Tag;
  TheKind := 0;
  case TheType of
    2: AlarmMenu.Popup(Mouse.CursorPos.X, Mouse.CursorPos.Y);
    3: StepMenu.Popup(Mouse.CursorPos.X, Mouse.CursorPos.Y);
    4: ResourceTree_ShowPopupMenuSpecial(1, '', EventMenuItemClick);
    5, 9, 10: KeyBoardMenu.Popup(Mouse.CursorPos.X, Mouse.CursorPos.Y);
    6: MouseMenu.Popup(Mouse.CursorPos.X, Mouse.CursorPos.Y);
    7: OtherMenu.Popup(Mouse.CursorPos.X, Mouse.CursorPos.Y);
    11: ShowTriggerMenu;
    else ModalResult := mrOk;
  end;
end;

procedure TEventForm.FormCanResize(Sender: TObject; var NewWidth,
  NewHeight: Integer; var Resize: Boolean);
begin
  Resize := False;
end;

end.
