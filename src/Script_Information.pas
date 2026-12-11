unit Script_Information;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ComCtrls, StdCtrls,
  PrintersDlgs, RichMemo;

type
  TScriptInfoForm = class(TForm)
    ToolBar: TToolBar;
    OKBtn: TToolButton;
    ToolButton2: TToolButton;
    SaveBtn: TToolButton;
    ToolButton3: TToolButton;
    PrintBtn: TToolButton;
    InfoStatus: TStatusBar;
    PrintDialog1: TPrintDialog;
    SaveDialog1: TSaveDialog;
    InfoList: TRichMemo;
    ToolButton1: TToolButton;
    RefreshBtn: TToolButton;
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure OKBtnClick(Sender: TObject);
    procedure SaveBtnClick(Sender: TObject);
    procedure PrintBtnClick(Sender: TObject);
    procedure InfoListMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure RefreshBtnClick(Sender: TObject);
  private
    kind: Integer;
    numb: Integer;
    items: array[0..16000] of string;
    colors: array[0..16000] of TColor;
    reskind: array[0..16000] of Integer;
    resind: array[0..16000] of Integer;
    resline: array[0..16000] of Integer;
    findstr: string;
    procedure ClearItems;
    procedure SortItems;
    procedure AddItem(str: string; rk, ri, rl: Integer; col: TColor);
    procedure FireItem(ind: Integer);
    procedure ComputeAllVariables;
    procedure ComputeAllFunctions;
    procedure ComputeExtensionFunctions;
    procedure ComputeAllConstants;
    procedure ComputeNamesSortedInfo;
    procedure ComputeNamesErrorsInfo;
    procedure ComputeScriptsErrorsInfo;
    procedure ComputeScriptsFindInfo;
    procedure ComputeInfo;
  public
    { Public declarations }
  end;

procedure ScriptInfo_ShowNamesSorted;
procedure ScriptInfo_ShowNamesErrors;
procedure ScriptInfo_ShowScriptsErrors;
procedure ScriptInfo_ShowScriptsFind(str: string);
procedure ScriptInfo_ShowAllVariables;
procedure ScriptInfo_ShowAllFunctions;
procedure ScriptInfo_ShowExtensionFunctions;
procedure ScriptInfo_ShowAllConstants;

implementation

uses
  {$IFDEF WINDOWS}Windows,{$ENDIF}
  StrUtils, Printers,
  Maker_Form, Maker_Images, Maker_Preferences, Maker_Registration,
  Code_Variable, Code_Function, Code_Constant, Code_Check,
  Constant_Main, Trigger_Class, Trigger_Main, Extension_Main,
  Library_Actions, Action_Class, Event_Class, Event_Name,
  Sprite_Main, Sound_Main, Background_Main, Path_Main,
  Script_Main, Font_Main, TimeLine_Class, TimeLine_Main,
  Object_Class, Object_Main, Room_Class, Room_Main;

{$R *.lfm}

var
  the_form: array[0..12] of TScriptInfoForm;
  i_init: Integer;

function StepName(kind: Integer): string;
begin
  Result := 'Step';
  if kind = 0 then
    Result := 'Step'
  else if kind = 1 then
    Result := 'Begin Step'
  else if kind = 2 then
    Result := 'End Step';
end;

function EventNameStr(evtype, evnumb: Integer): string;
begin
  Result := '<unknown>';
  case evtype of
    0: Result := 'Create';
    1: Result := 'Destroy';
    2: Result := 'Alarm ' + IntToStr(evnumb);
    3: Result := StepName(evnumb);
    4: Result := 'Collision ' + Object_Name(evnumb);
    5: Result := KeyToStr(evnumb);
    6: Result := MouseToStr(evnumb);
    7: Result := OtherToStr(evnumb);
    8: Result := 'Draw';
    9: Result := 'Key Press ' + KeyToStr(evnumb);
    10: Result := 'Key Release ' + KeyToStr(evnumb);
    11: Result := Trigger_Name(evnumb);
  end;
end;

function IsKeyword(str: string): Boolean;
begin
  Result :=
    (str = 'begin') or
    (str = 'end') or
    (str = 'if') or
    (str = 'then') or
    (str = 'else') or
    (str = 'while') or
    (str = 'do') or
    (str = 'for') or
    (str = 'break') or
    (str = 'continue') or
    (str = 'with') or
    (str = 'until') or
    (str = 'repeat') or
    (str = 'exit') or
    (str = 'and') or
    (str = 'or') or
    (str = 'xor') or
    (str = 'not') or
    (str = 'return') or
    (str = 'mod') or
    (str = 'div') or
    (str = 'self') or
    (str = 'other') or
    (str = 'all') or
    (str = 'noone') or
    (str = 'global') or
    (str = 'local') or
    (str = 'switch') or
    (str = 'case') or
    (str = 'default') or
    (str = 'var') or
    (str = 'globalvar');
end;

function IsInvalid(str: string): Boolean;
var
  k: Integer;
begin
  Result := True;
  if Length(str) = 0 then
    Exit;
  if not (((str[1] >= 'a') and (str[1] <= 'z')) or
          ((str[1] >= 'A') and (str[1] <= 'Z')) or
          (str[1] = '_')) then
    Exit;
  for k := 2 to Length(str) do
    if not (((str[k] >= 'a') and (str[k] <= 'z')) or
            ((str[k] >= 'A') and (str[k] <= 'Z')) or
            ((str[k] >= '0') and (str[k] <= '9')) or
            (str[k] = '_')) then
      Exit;
  Result := False;
end;

function InitForm(capt, status: string): TScriptInfoForm;
begin
  Result := TScriptInfoForm.Create(nil);
  if MainForm <> nil then
    MainForm.CorrectMDIPosition(Result);
  Result.ActiveControl := nil;
  Result.ClearItems;
  Result.Caption := capt;
  if Result.InfoStatus.Panels.Count > 0 then
    Result.InfoStatus.Panels[0].Text := status;
  Result.BringToFront;
end;

procedure TScriptInfoForm.ClearItems;
begin
  InfoList.Lines.Clear;
  numb := 0;
end;

procedure TScriptInfoForm.SortItems;
var
  i, j, tmp: Integer;
  stmp: string;
  ctmp: TColor;
begin
  for i := 0 to numb - 2 do
    for j := numb - 2 downto i do
      if CompareStr(items[j], items[j + 1]) > 0 then
      begin
        stmp := items[j];
        items[j] := items[j + 1];
        items[j + 1] := stmp;
        tmp := reskind[j];
        reskind[j] := reskind[j + 1];
        reskind[j + 1] := tmp;
        tmp := resind[j];
        resind[j] := resind[j + 1];
        resind[j + 1] := tmp;
        tmp := resline[j];
        resline[j] := resline[j + 1];
        resline[j + 1] := tmp;
        ctmp := colors[j];
        colors[j] := colors[j + 1];
        colors[j + 1] := ctmp;
      end;
  InfoList.Lines.BeginUpdate;
  try
    InfoList.Clear;
    for i := 0 to numb - 1 do
      InfoList.Lines.Add(items[i]);
  finally
    InfoList.Lines.EndUpdate;
  end;
end;

procedure TScriptInfoForm.AddItem(str: string; rk, ri, rl: Integer; col: TColor);
begin
  if numb >= 16000 then
    Exit;
  Inc(numb);
  items[numb - 1] := str;
  colors[numb - 1] := col;
  reskind[numb - 1] := rk;
  resind[numb - 1] := ri;
  resline[numb - 1] := rl;
  InfoList.Lines.Add(str);
end;

procedure TScriptInfoForm.FireItem(ind: Integer);
begin
  if (ind >= 0) and (ind < InfoList.Lines.Count) and (ind < numb) then
  begin
    case reskind[ind] of
      1: Sprite_EditProperties(resind[ind]);
      2: Sound_EditProperties(resind[ind]);
      3: Background_EditProperties(resind[ind]);
      4: Path_EditProperties(resind[ind]);
      5: Script_EditPropertiesLine(resind[ind], resline[ind]);
      6: Font_EditProperties(resind[ind]);
      7: TimeLine_EditProperties(resind[ind]);
      8: Object_EditProperties(resind[ind]);
      9: Room_EditProperties(resind[ind]);
      10: Trigger_EditProperties(resind[ind]);
    end;
  end;
end;

procedure TScriptInfoForm.ComputeAllVariables;
var
  i: Integer;
begin
  for i := 0 to Variable_Local_Number - 1 do
    AddItem('local:   ' + Variable_Local_Name(i), -1, -1, -1, clNavy);
  for i := 0 to Variable_Global_Number - 1 do
    AddItem('global:  ' + Variable_Global_Name(i), -1, -1, -1, clMaroon);
  SortItems;
end;

procedure TScriptInfoForm.ComputeAllFunctions;
var
  i: Integer;
begin
  for i := 0 to Code_Function_Number - 1 do
    AddItem(Code_Function_Name(i), -1, -1, -1, clNavy);
  SortItems;
end;

procedure TScriptInfoForm.ComputeExtensionFunctions;
var
  list: TStringList;
  i: Integer;
begin
  list := TStringList.Create;
  try
    Extension_Function_Names(list);
    for i := 0 to list.Count - 1 do
      AddItem(list[i], -1, -1, -1, clNavy);
    list.Clear;
    Extension_Constant_Names(list);
    for i := 0 to list.Count - 1 do
      AddItem(list[i], -1, -1, -1, clMaroon);
  finally
    list.Free;
  end;
  SortItems;
end;

procedure TScriptInfoForm.ComputeAllConstants;
var
  i: Integer;
begin
  for i := 0 to Code_Constant_Number - 1 do
    AddItem(Code_Constant_Name(i), -1, -1, -1, clMaroon);
  for i := 0 to Constant_Number - 1 do
    AddItem(Constant_Name(i), -1, -1, -1, clRed);
  SortItems;
end;

procedure TScriptInfoForm.ComputeNamesSortedInfo;
var
  i: Integer;
begin
  for i := 0 to Sprite_Number - 1 do
    if Sprite_Exists(i) then
      AddItem(Sprite_Name(i) + ': sprite', 1, i, -1, clPurple);
  for i := 0 to Sound_Number - 1 do
    if Sound_Exists(i) then
      AddItem(Sound_Name(i) + ': sound', 2, i, -1, clPurple);
  for i := 0 to Background_Number - 1 do
    if Background_Exists(i) then
      AddItem(Background_Name(i) + ': background', 3, i, -1, clPurple);
  for i := 0 to Path_Number - 1 do
    if Path_Exists(i) then
      AddItem(Path_Name(i) + ': path', 4, i, -1, clPurple);
  for i := 0 to Script_Number - 1 do
    if Script_Exists(i) then
      AddItem(Script_Name(i) + ': script', 5, i, -1, clPurple);
  for i := 0 to Font_Number - 1 do
    if Font_Exists(i) then
      AddItem(Font_Name(i) + ': font', 6, i, -1, clPurple);
  for i := 0 to TimeLine_Number - 1 do
    if TimeLine_Exists(i) then
      AddItem(TimeLine_Name(i) + ': time line', 7, i, -1, clPurple);
  for i := 0 to Object_Number - 1 do
    if Object_Exists(i) then
      AddItem(Object_Name(i) + ': object', 8, i, -1, clPurple);
  for i := 0 to Room_Number - 1 do
    if Room_Exists(i) then
      AddItem(Room_Name(i) + ': room', 9, i, -1, clPurple);
  SortItems;
end;

procedure TScriptInfoForm.ComputeNamesErrorsInfo;
var
  i: Integer;

  procedure CheckName(knd, ind: Integer; name: string);
  var
    str: string;
  begin
    case knd of
      1: str := 'Sprite name "' + name + '" is ';
      2: str := 'Sound name "' + name + '" is ';
      3: str := 'Background name "' + name + '" is ';
      4: str := 'Path name "' + name + '" is ';
      5: str := 'Script name "' + name + '" is ';
      6: str := 'Font name "' + name + '" is ';
      7: str := 'Time line name "' + name + '" is ';
      8: str := 'Object name "' + name + '" is ';
      9: str := 'Room name "' + name + '" is ';
      10: str := 'Trigger name "' + name + '" is ';
      else str := 'Internal Error';
    end;
    if IsInvalid(name) then
      AddItem(str + 'invalid.', knd, ind, -1, clNavy);
    if (knd = 1) and (Sprite_Find(name) <> ind) then
      AddItem(str + 'used twice.', 1, ind, -1, clMaroon);
    if (knd = 2) and (Sound_Find(name) <> ind) then
      AddItem(str + 'used twice.', 2, ind, -1, clMaroon);
    if (knd = 3) and (Background_Find(name) <> ind) then
      AddItem(str + 'used twice.', 3, ind, -1, clMaroon);
    if (knd = 4) and (Path_Find(name) <> ind) then
      AddItem(str + 'used twice.', 4, ind, -1, clMaroon);
    if (knd = 5) and (Script_Find(name) <> ind) then
      AddItem(str + 'used twice.', 5, ind, -1, clMaroon);
    if (knd = 6) and (Font_Find(name) <> ind) then
      AddItem(str + 'used twice.', 6, ind, -1, clMaroon);
    if (knd = 7) and (TimeLine_Find(name) <> ind) then
      AddItem(str + 'used twice.', 7, ind, -1, clMaroon);
    if (knd = 8) and (Object_Find(name) <> ind) then
      AddItem(str + 'used twice.', 8, ind, -1, clMaroon);
    if (knd = 9) and (Room_Find(name) <> ind) then
      AddItem(str + 'used twice.', 9, ind, -1, clMaroon);
    if (knd = 10) and (Trigger_Find_Constant(name) <> ind) then
      AddItem(str + 'used twice.', 10, ind, -1, clMaroon);
    if (knd <> 1) and (Sprite_Find(name) >= 0) then
      AddItem(str + 'equal to a sprite name.', knd, ind, -1, clMaroon);
    if (knd <> 2) and (Sound_Find(name) >= 0) then
      AddItem(str + 'equal to a sound name.', knd, ind, -1, clMaroon);
    if (knd <> 3) and (Background_Find(name) >= 0) then
      AddItem(str + 'equal to a background name.', knd, ind, -1, clMaroon);
    if (knd <> 4) and (Path_Find(name) >= 0) then
      AddItem(str + 'equal to a path name.', knd, ind, -1, clMaroon);
    if (knd <> 5) and (Script_Find(name) >= 0) then
      AddItem(str + 'equal to a script name.', knd, ind, -1, clMaroon);
    if (knd <> 6) and (Font_Find(name) >= 0) then
      AddItem(str + 'equal to a font name.', knd, ind, -1, clMaroon);
    if (knd <> 7) and (TimeLine_Find(name) >= 0) then
      AddItem(str + 'equal to a time line name.', knd, ind, -1, clMaroon);
    if (knd <> 8) and (Object_Find(name) >= 0) then
      AddItem(str + 'equal to an object name.', knd, ind, -1, clMaroon);
    if (knd <> 9) and (Room_Find(name) >= 0) then
      AddItem(str + 'equal to a room name.', knd, ind, -1, clMaroon);
    if (knd <> 10) and (Trigger_Find_Constant(name) >= 0) then
      AddItem(str + 'equal to a trigger name.', knd, ind, -1, clMaroon);
    if Variable_Local_Exists(name) then
      AddItem(str + 'equal to a local variable name.', knd, ind, -1, clGreen);
    if Variable_Global_Exists(name) then
      AddItem(str + 'equal to a global variable name.', knd, ind, -1, clGreen);
    if Code_Function_Find_Simple(name) then
      AddItem(str + 'equal to a function name.', knd, ind, -1, clGreen);
    if Code_Constant_Find_Simple(name) then
      AddItem(str + 'equal to a constant name.', knd, ind, -1, clGreen);
    if IsKeyword(name) then
      AddItem(str + 'equal to a keyword.', knd, ind, -1, clGreen);
  end;

begin
  for i := 0 to Sprite_Number - 1 do
    if Sprite_Exists(i) then
      CheckName(1, i, Sprite_Name(i));
  for i := 0 to Sound_Number - 1 do
    if Sound_Exists(i) then
      CheckName(2, i, Sound_Name(i));
  for i := 0 to Background_Number - 1 do
    if Background_Exists(i) then
      CheckName(3, i, Background_Name(i));
  for i := 0 to Path_Number - 1 do
    if Path_Exists(i) then
      CheckName(4, i, Path_Name(i));
  for i := 0 to Script_Number - 1 do
    if Script_Exists(i) then
      CheckName(5, i, Script_Name(i));
  for i := 0 to Font_Number - 1 do
    if Font_Exists(i) then
      CheckName(6, i, Font_Name(i));
  for i := 0 to TimeLine_Number - 1 do
    if TimeLine_Exists(i) then
      CheckName(7, i, TimeLine_Name(i));
  for i := 0 to Object_Number - 1 do
    if Object_Exists(i) then
      CheckName(8, i, Object_Name(i));
  for i := 0 to Room_Number - 1 do
    if Room_Exists(i) then
      CheckName(9, i, Room_Name(i));
  for i := 0 to Trigger_Number - 1 do
    if Trigger_Exists(i) then
      if Trigger_Constant(i) <> '' then
        CheckName(10, i, Trigger_Constant(i));
  if numb = 0 then
    AddItem('<No name conflicts were found>', -1, -1, -1, clGreen);
end;

procedure TScriptInfoForm.ComputeScriptsErrorsInfo;
var
  i, et, en, ai, j, mi: Integer;
  obj: CObject;
  ev: CEvent;
  act: CAction;
  rm: CRoom;
  inst: RInstance;
  tl: CTimeLine;
  tr: CTrigger;
  s: string;
  ok: Boolean;
begin
  // Scripts
  for i := 0 to Script_Number - 1 do
    if Script_Exists(i) then
      if not Code_Syntax_Check_Program(Script_Data(i).script) then
        AddItem('In script ' + Script_Name(i) + ' line ' + IntToStr(code_error_line) +
          ' pos ' + IntToStr(code_error_position) + ': ' + code_error_description,
          5, i, code_error_line, clNavy);

  if Pro_Check then
  begin
    // Objects
    for i := 0 to Object_Number - 1 do
    begin
      obj := Object_Data(i);
      if obj <> nil then
      begin
        for et := Low(obj.events) to High(obj.events) do
        begin
          for en := 0 to Length(obj.events[et]) - 1 do
          begin
            ev := obj.events[et][en];
            if ev <> nil then
            begin
              for ai := 0 to ev.numb - 1 do
              begin
                act := ev.actions[ai];
                if act <> nil then
                begin
                  for j := 0 to act.argnumb - 1 do
                  begin
                    s := act.value[j];
                    if (s <> '') and (act.argkind[j] <> ARG_BOTH) then
                    begin
                      ok := True;
                      if (act.exectype = EXEC_FUNCTION) or (act.exectype = EXEC_CODE) then
                      begin
                        if act.kind = ACT_CODE then
                          ok := Code_Syntax_Check_Program(s)
                        else
                          ok := Code_Syntax_Check_Expression(s);
                      end;
                      if not ok then
                      begin
                        if act.execinfo = 'action_execute_script' then
                          AddItem('In object ' + Object_Name(i) + ', event ' +
                            EventNameStr(et, en) + ', action ' + IntToStr(ai + 1) +
                            ', paramater ' + IntToStr(j) + ': ' + code_error_description,
                            8, i, code_error_line, clNavy)
                        else if act.kind = ACT_CODE then
                          AddItem('In object ' + Object_Name(i) + ', event ' +
                            EventNameStr(et, en) + ', action ' + IntToStr(ai + 1) +
                            ' at line ' + IntToStr(code_error_line) + ' pos ' +
                            IntToStr(code_error_position) + ': ' + code_error_description,
                            8, i, code_error_line, clNavy)
                        else
                          AddItem('In object ' + Object_Name(i) + ', event ' +
                            EventNameStr(et, en) + ', action ' + IntToStr(ai + 1) +
                            ': ' + code_error_description,
                            8, i, code_error_line, clNavy);
                      end;
                    end;
                  end;
                end;
              end;
            end;
          end;
        end;
      end;
    end;

    // Room creation code
    for i := 0 to Room_Number - 1 do
    begin
      rm := Room_Data(i);
      if (rm <> nil) and (rm.code <> '') then
      begin
        if not Code_Syntax_Check_Program(rm.code) then
          AddItem('In Room ' + Room_Name(i) + ', Room creation Code,  at line ' +
            IntToStr(code_error_line) + ': ' + code_error_description,
            9, i, code_error_line, clNavy);
      end;
    end;

    // Room instance creation code
    for i := 0 to Room_Number - 1 do
    begin
      rm := Room_Data(i);
      if rm <> nil then
      begin
        for j := 0 to rm.instnumb - 1 do
        begin
          inst := rm.instances[j];
          if (inst.code <> '') and (not Code_Syntax_Check_Program(inst.code)) then
            AddItem('In Room ' + Room_Name(i) + ' Instance creation code,  object name: ' +
              Object_Name(inst.obj_index) + ' at coordinate: ' + IntToStr(inst.x) +
              ',' + IntToStr(inst.y) + ' at line ' + IntToStr(code_error_line) +
              ': ' + code_error_description,
              9, i, code_error_line, clNavy);
        end;
      end;
    end;

    // Timelines
    for i := 0 to TimeLine_Number - 1 do
    begin
      tl := TimeLine_Data(i);
      if tl <> nil then
      begin
        for mi := 0 to tl.numb - 1 do
        begin
          ev := tl.events[mi];
          if ev <> nil then
          begin
            for ai := 0 to ev.numb - 1 do
            begin
              act := ev.actions[ai];
              if act <> nil then
              begin
                for j := 0 to act.argnumb - 1 do
                begin
                  s := act.value[j];
                  if s <> '' then
                  begin
                    ok := True;
                    if (act.exectype = EXEC_FUNCTION) or (act.exectype = EXEC_CODE) then
                    begin
                      if act.kind = ACT_CODE then
                        ok := Code_Syntax_Check_Program(s)
                      else
                        ok := Code_Syntax_Check_Expression(s);
                    end;
                    if not ok then
                      AddItem('In Timeline ' + TimeLine_Name(i) + ', moment ' +
                        IntToStr(tl.steps[mi]) + ', action ' + IntToStr(ai + 1) +
                        ' at line ' + IntToStr(code_error_line) + ': ' +
                        code_error_description,
                        7, i, code_error_line, clNavy);
                  end;
                end;
              end;
            end;
          end;
        end;
      end;
    end;

    // Triggers
    for i := 0 to Trigger_Number - 1 do
    begin
      tr := Trigger_Data(i);
      if (tr <> nil) and (tr.condition <> '') then
      begin
        if not Code_Syntax_Check_Program(tr.condition) then
          AddItem('In Trigger ' + Trigger_Name(i) + ' at line ' +
            IntToStr(code_error_line) + ': ' + code_error_description,
            10, i, code_error_line, clNavy);
      end;
    end;
  end;

  if numb = 0 then
    AddItem('<No errors were found>', -1, -1, -1, clGreen);
end;

function CountLineAtPos(const s: string; p: Integer): Integer;
var
  k: Integer;
begin
  Result := 1;
  for k := 1 to p do
    if (s[k] = #13) or ((s[k] = #10) and ((k = 1) or (s[k - 1] <> #13))) then
      Inc(Result);
end;

procedure TScriptInfoForm.ComputeScriptsFindInfo;
var
  i, p, line, et, en, ai, j, mi: Integer;
  obj: CObject;
  ev: CEvent;
  act: CAction;
  rm: CRoom;
  inst: RInstance;
  tl: CTimeLine;
  tr: CTrigger;
  s: string;
begin
  if findstr = '' then
    Exit;

  // Scripts
  for i := 0 to Script_Number - 1 do
    if Script_Exists(i) then
    begin
      s := Script_Data(i).script;
      p := 0;
      repeat
        p := PosEx(findstr, s, p + 1);
        if p > 0 then
        begin
          line := CountLineAtPos(s, p);
          AddItem('In script ' + Script_Name(i) + ' at line ' + IntToStr(line),
            5, i, line, clNavy);
        end;
      until p = 0;
    end;

  if Pro_Check then
  begin
    // Objects
    for i := 0 to Object_Number - 1 do
    begin
      obj := Object_Data(i);
      if obj <> nil then
      begin
        for et := Low(obj.events) to High(obj.events) do
        begin
          for en := 0 to Length(obj.events[et]) - 1 do
          begin
            ev := obj.events[et][en];
            if ev <> nil then
            begin
              for ai := 0 to ev.numb - 1 do
              begin
                act := ev.actions[ai];
                if act <> nil then
                begin
                  for j := 0 to 7 do
                  begin
                    s := act.value[j];
                    if s <> '' then
                    begin
                      p := 0;
                      repeat
                        p := PosEx(findstr, s, p + 1);
                        if p > 0 then
                        begin
                          line := CountLineAtPos(s, p);
                          if act.execinfo = 'action_execute_script' then
                            AddItem('In object ' + Object_Name(i) + ', event ' +
                              EventNameStr(et, en) + ', action ' + IntToStr(ai + 1) +
                              ', paramater ' + IntToStr(j),
                              8, i, line, clNavy)
                          else if act.kind = ACT_CODE then
                            AddItem('In object ' + Object_Name(i) + ', event ' +
                              EventNameStr(et, en) + ', action ' + IntToStr(ai + 1) +
                              ' at line ' + IntToStr(line),
                              8, i, line, clNavy)
                          else
                            AddItem('In object ' + Object_Name(i) + ', event ' +
                              EventNameStr(et, en) + ', action ' + IntToStr(ai + 1),
                              8, i, line, clNavy);
                        end;
                      until p = 0;
                    end;
                  end;
                end;
              end;
            end;
          end;
        end;
      end;
    end;

    // Room creation code
    for i := 0 to Room_Number - 1 do
    begin
      rm := Room_Data(i);
      if (rm <> nil) and (rm.code <> '') then
      begin
        s := rm.code;
        p := 0;
        repeat
          p := PosEx(findstr, s, p + 1);
          if p > 0 then
          begin
            line := CountLineAtPos(s, p);
            AddItem('In Room ' + Room_Name(i) + ', Room creation Code,  at line ' +
              IntToStr(line), 9, i, line, clNavy);
          end;
        until p = 0;
      end;
    end;

    // Room instance creation code
    for i := 0 to Room_Number - 1 do
    begin
      rm := Room_Data(i);
      if rm <> nil then
      begin
        for j := 0 to rm.instnumb - 1 do
        begin
          inst := rm.instances[j];
          if inst.code <> '' then
          begin
            s := inst.code;
            p := 0;
            repeat
              p := PosEx(findstr, s, p + 1);
              if p > 0 then
              begin
                line := CountLineAtPos(s, p);
                AddItem('In Room ' + Room_Name(i) + ' Instance creation code,  object name: ' +
                  Object_Name(inst.obj_index) + ' at coordinate: ' + IntToStr(inst.x) +
                  ',' + IntToStr(inst.y) + ' at line ' + IntToStr(line),
                  9, i, line, clNavy);
              end;
            until p = 0;
          end;
        end;
      end;
    end;

    // Timelines
    for i := 0 to TimeLine_Number - 1 do
    begin
      tl := TimeLine_Data(i);
      if tl <> nil then
      begin
        for mi := 0 to tl.numb - 1 do
        begin
          ev := tl.events[mi];
          if ev <> nil then
          begin
            for ai := 0 to ev.numb - 1 do
            begin
              act := ev.actions[ai];
              if act <> nil then
              begin
                for j := 0 to 7 do
                begin
                  s := act.value[j];
                  if s <> '' then
                  begin
                    p := 0;
                    repeat
                      p := PosEx(findstr, s, p + 1);
                      if p > 0 then
                      begin
                        line := CountLineAtPos(s, p);
                        AddItem('In Timeline ' + TimeLine_Name(i) + ', moment ' +
                          IntToStr(tl.steps[mi]) + ', action ' + IntToStr(ai + 1) +
                          ' at line ' + IntToStr(line),
                          7, i, line, clNavy);
                      end;
                    until p = 0;
                  end;
                end;
              end;
            end;
          end;
        end;
      end;
    end;

    // Triggers
    for i := 0 to Trigger_Number - 1 do
    begin
      tr := Trigger_Data(i);
      if (tr <> nil) and (tr.condition <> '') then
      begin
        s := tr.condition;
        p := 0;
        repeat
          p := PosEx(findstr, s, p + 1);
          if p > 0 then
          begin
            line := CountLineAtPos(s, p);
            AddItem('In Trigger ' + Trigger_Name(i) + ' at line ' + IntToStr(line),
              10, i, line, clNavy);
          end;
        until p = 0;
      end;
    end;
  end;
end;

procedure TScriptInfoForm.ComputeInfo;
begin
  ClearItems;
  case kind of
    1: ComputeNamesSortedInfo;
    2: ComputeNamesErrorsInfo;
    3: ComputeScriptsErrorsInfo;
    4: ComputeScriptsFindInfo;
    5: ComputeAllVariables;
    6: ComputeAllFunctions;
    7: ComputeAllConstants;
    8: ComputeExtensionFunctions;
  end;
end;

procedure TScriptInfoForm.OKBtnClick(Sender: TObject);
begin
  Close;
end;

procedure TScriptInfoForm.SaveBtnClick(Sender: TObject);
begin
  if SaveDialog1.Execute then
    InfoList.Lines.SaveToFile(SaveDialog1.FileName);
end;

procedure TScriptInfoForm.PrintBtnClick(Sender: TObject);
var
  i, y, lineH, margin: Integer;
begin
  if PrintDialog1.Execute then
  begin
    Printer.Title := Caption;
    Printer.BeginDoc;
    try
      Printer.Canvas.Font.Assign(InfoList.Font);
      lineH := Printer.Canvas.TextHeight('Ag') + 4;
      if lineH <= 0 then
        lineH := 20;
      margin := 100;
      y := margin;
      for i := 0 to InfoList.Lines.Count - 1 do
      begin
        if y + lineH > Printer.PageHeight - margin then
        begin
          Printer.NewPage;
          y := margin;
        end;
        if i < numb then
          Printer.Canvas.Font.Color := colors[i]
        else
          Printer.Canvas.Font.Color := clBlack;
        Printer.Canvas.TextOut(margin, y, InfoList.Lines[i]);
        Inc(y, lineH);
      end;
    finally
      Printer.EndDoc;
    end;
  end;
end;

procedure TScriptInfoForm.InfoListMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  ln: Integer;
  {$IFDEF WINDOWS}
  ch: LRESULT;
  {$ENDIF}
begin
  {$IFDEF WINDOWS}
  ch := SendMessage(InfoList.Handle, EM_CHARFROMPOS, 0, MakeLParam(X, Y));
  ln := SendMessage(InfoList.Handle, EM_LINEFROMCHAR, ch and $FFFF, 0);
  {$ELSE}
  ln := InfoList.CaretPos.Y;
  {$ENDIF}
  FireItem(ln);
end;

procedure TScriptInfoForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  if kind <> 4 then
    the_form[kind] := nil;
  CloseAction := caFree;
end;

procedure TScriptInfoForm.RefreshBtnClick(Sender: TObject);
begin
  ComputeInfo;
end;

procedure ScriptInfo_ShowNamesSorted;
begin
  if the_form[1] = nil then
  begin
    the_form[1] := InitForm('All Resource Names', 'Click on a line to open the resource');
    the_form[1].kind := 1;
  end;
  the_form[1].ComputeInfo;
  the_form[1].BringToFront;
end;

procedure ScriptInfo_ShowNamesErrors;
begin
  if the_form[2] = nil then
  begin
    the_form[2] := InitForm('Checking Resource Names', 'Click on a line to open the resource');
    the_form[2].kind := 2;
  end;
  the_form[2].ComputeInfo;
  the_form[2].BringToFront;
end;

procedure ScriptInfo_ShowScriptsErrors;
begin
  if the_form[3] = nil then
  begin
    the_form[3] := InitForm('Checking All Scripts', 'Click on a line to open the script');
    the_form[3].kind := 3;
  end;
  the_form[3].ComputeInfo;
  the_form[3].BringToFront;
end;

procedure ScriptInfo_ShowScriptsFind(str: string);
var
  f: TScriptInfoForm;
begin
  f := InitForm('Searching Scripts for "' + str + '"', 'Click on a line to open the script');
  f.findstr := str;
  f.kind := 4;
  f.ComputeInfo;
  f.BringToFront;
end;

procedure ScriptInfo_ShowAllVariables;
begin
  if the_form[5] = nil then
  begin
    the_form[5] := InitForm('All Built-In Variables', '');
    the_form[5].kind := 5;
  end;
  the_form[5].ComputeInfo;
  the_form[5].BringToFront;
end;

procedure ScriptInfo_ShowAllFunctions;
begin
  if the_form[6] = nil then
  begin
    the_form[6] := InitForm('All Built-In Functions', '');
    the_form[6].kind := 6;
  end;
  the_form[6].ComputeInfo;
  the_form[6].BringToFront;
end;

procedure ScriptInfo_ShowExtensionFunctions;
begin
  if the_form[8] = nil then
  begin
    the_form[8] := InitForm('Functions and Constants from Extension Packages', '');
    the_form[8].kind := 8;
  end;
  the_form[8].ComputeInfo;
  the_form[8].BringToFront;
end;

procedure ScriptInfo_ShowAllConstants;
begin
  if the_form[7] = nil then
  begin
    the_form[7] := InitForm('All Constants', '');
    the_form[7].kind := 7;
  end;
  the_form[7].ComputeInfo;
  the_form[7].BringToFront;
end;

initialization
  for i_init := 0 to 12 do
    the_form[i_init] := nil;

end.
