unit Event_Name;

{$mode delphi}{$H+}

interface

const
  EV_CREATE     = 0;
  EV_DESTROY    = 1;
  EV_ALARM      = 2;
  EV_STEP       = 3;
  EV_COLLISION  = 4;
  EV_KEYBOARD   = 5;
  EV_MOUSE      = 6;
  EV_OTHER      = 7;
  EV_DRAW       = 8;
  EV_KEYPRESS   = 9;
  EV_KEYRELEASE = 10;
  EV_TRIGGER    = 11;

function StepToStr(kind: Integer): string;
function KeyToStr(key: Integer): string;
function MouseToStr(kind: Integer): string;
function OtherToStr(kind: Integer): string;
function Get_Event_Name(etype, kind: Integer): string;
function Get_Event_Name_Short(etype, kind: Integer): string;

implementation

uses
  SysUtils, Object_Main, Trigger_Main;

function StepToStr(kind: Integer): string;
begin
  Result := '<unknown>';
  case kind of
    0: Result := '';
    1: Result := 'Begin';
    2: Result := 'End';
  end;
end;

function KeyToStr(key: Integer): string;
begin
  Result := '<unknown>';
  case key of
    0: Result := '<no key>';
    1: Result := '<any key>';
    8: Result := '<Backspace>';
    9: Result := '<Tab>';
    13: Result := '<Enter>';
    16: Result := '<Shift>';
    17: Result := '<Ctrl>';
    18: Result := '<Alt>';
    27: Result := '<Escape>';
    32: Result := '<Space>';
    33: Result := '<Page Up>';
    34: Result := '<Page Down>';
    35: Result := '<End>';
    36: Result := '<Home>';
    37: Result := '<Left>';
    38: Result := '<Up>';
    39: Result := '<Right>';
    40: Result := '<Down>';
    45: Result := '<Insert>';
    46: Result := '<Delete>';
    48..57: Result := Chr(key) + '-key';
    65..90: Result := Chr(key) + '-key';
    96..105: Result := 'Keypad ' + IntToStr(key - 96);
    106: Result := 'Keypad *';
    107: Result := 'Keypad +';
    109: Result := 'Keypad -';
    110: Result := 'Keypad .';
    111: Result := 'Keypad /';
    112..123: Result := 'F' + IntToStr(key - 111);
  end;
end;

function MouseToStr(kind: Integer): string;
begin
  Result := '<unknown>';
  case kind of
    0: Result := 'Left Button';
    1: Result := 'Right Button';
    2: Result := 'Middle Button';
    3: Result := 'No Button';
    4: Result := 'Left Pressed';
    5: Result := 'Right Pressed';
    6: Result := 'Middle Pressed';
    7: Result := 'Left Released';
    8: Result := 'Right Released';
    9: Result := 'Middle Released';
    10: Result := 'Mouse Enter';
    11: Result := 'Mouse Leave';
    16: Result := 'Joystick 1 Left';
    17: Result := 'Joystick 1 Right';
    18: Result := 'Joystick 1 Up';
    19: Result := 'Joystick 1 Down';
    21: Result := 'Joystick 1 Button 1';
    22: Result := 'Joystick 1 Button 2';
    23: Result := 'Joystick 1 Button 3';
    24: Result := 'Joystick 1 Button 4';
    25: Result := 'Joystick 1 Button 5';
    26: Result := 'Joystick 1 Button 6';
    27: Result := 'Joystick 1 Button 7';
    28: Result := 'Joystick 1 Button 8';
    31: Result := 'Joystick 2 Left';
    32: Result := 'Joystick 2 Right';
    33: Result := 'Joystick 2 Up';
    34: Result := 'Joystick 2 Down';
    36: Result := 'Joystick 2 Button 1';
    37: Result := 'Joystick 2 Button 2';
    38: Result := 'Joystick 2 Button 3';
    39: Result := 'Joystick 2 Button 4';
    40: Result := 'Joystick 2 Button 5';
    41: Result := 'Joystick 2 Button 6';
    42: Result := 'Joystick 2 Button 7';
    43: Result := 'Joystick 2 Button 8';
    50: Result := 'Glob Left Button';
    51: Result := 'Glob Right Button';
    52: Result := 'Glob Middle Button';
    53: Result := 'Glob Left Pressed';
    54: Result := 'Glob Right Pressed';
    55: Result := 'Glob Middle Pressed';
    56: Result := 'Glob Left Released';
    57: Result := 'Glob Right Released';
    58: Result := 'Glob Middle Released';
    60: Result := 'Mouse Wheel Up';
    61: Result := 'Mouse Wheel Down';
  end;
end;

function OtherToStr(kind: Integer): string;
begin
  Result := '<unknown>';
  case kind of
    0: Result := 'Outside Room';
    1: Result := 'Intersect Boundary';
    2: Result := 'Game Start';
    3: Result := 'Game End';
    4: Result := 'Room Start';
    5: Result := 'Room End';
    6: Result := 'No More Lives';
    7: Result := 'Animation End';
    8: Result := 'End Of Path';
    9: Result := 'No More Health';
    10: Result := 'User Defined 0';
    11: Result := 'User Defined 1';
    12: Result := 'User Defined 2';
    13: Result := 'User Defined 3';
    14: Result := 'User Defined 4';
    15: Result := 'User Defined 5';
    16: Result := 'User Defined 6';
    17: Result := 'User Defined 7';
    18: Result := 'User Defined 8';
    19: Result := 'User Defined 9';
    20: Result := 'User Defined 10';
    21: Result := 'User Defined 11';
    22: Result := 'User Defined 12';
    23: Result := 'User Defined 13';
    24: Result := 'User Defined 14';
    25: Result := 'User Defined 15';
    26: Result := 'User Defined 16';
    30: Result := 'Close Button';
    40: Result := 'Outside View 0';
    41: Result := 'Outside View 1';
    42: Result := 'Outside View 2';
    43: Result := 'Outside View 3';
    44: Result := 'Outside View 4';
    45: Result := 'Outside View 5';
    46: Result := 'Outside View 6';
    47: Result := 'Outside View 7';
    50: Result := 'Boundary View 0';
    51: Result := 'Boundary View 1';
    52: Result := 'Boundary View 2';
    53: Result := 'Boundary View 3';
    54: Result := 'Boundary View 4';
    55: Result := 'Boundary View 5';
    56: Result := 'Boundary View 6';
    57: Result := 'Boundary View 7';
  end;
end;

function Get_Event_Name(etype, kind: Integer): string;
begin
  Result := '<Unknown Event>';
  case etype of
    EV_CREATE: Result := 'Create Event';
    EV_DESTROY: Result := 'Destroy Event';
    EV_ALARM: Result := 'Alarm Event for alarm ' + IntToStr(kind);
    EV_STEP: Result := StepToStr(kind) + ' Step Event';
    EV_COLLISION: Result := 'Collision Event with object ' + Object_Name(kind);
    EV_KEYBOARD: Result := 'Keyboard Event for ' + KeyToStr(kind) + ' Key';
    EV_MOUSE: Result := 'Mouse Event for ' + MouseToStr(kind);
    EV_OTHER: Result := 'Other Event: ' + OtherToStr(kind);
    EV_DRAW: Result := 'Draw Event';
    EV_KEYPRESS: Result := 'Key Press Event for ' + KeyToStr(kind) + ' Key';
    EV_KEYRELEASE: Result := 'Key Release Event for ' + KeyToStr(kind) + ' Key';
    EV_TRIGGER: Result := 'Trigger Event: ' + Trigger_Name(kind);
  end;
end;

function Get_Event_Name_Short(etype, kind: Integer): string;
begin
  Result := '<Unknown Event>';
  case etype of
    EV_CREATE: Result := 'Create';
    EV_DESTROY: Result := 'Destroy';
    EV_ALARM: Result := 'Alarm ' + IntToStr(kind);
    EV_STEP: Result := StepToStr(kind) + ' Step';
    EV_COLLISION: Result := Object_Name(kind);
    EV_KEYBOARD: Result := KeyToStr(kind);
    EV_MOUSE: Result := MouseToStr(kind);
    EV_OTHER: Result := OtherToStr(kind);
    EV_DRAW: Result := 'Draw';
    EV_KEYPRESS: Result := 'press ' + KeyToStr(kind);
    EV_KEYRELEASE: Result := 'release ' + KeyToStr(kind);
    EV_TRIGGER: Result := Trigger_Name(kind);
  end;
end;

end.
