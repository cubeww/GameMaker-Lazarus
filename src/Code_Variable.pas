unit Code_Variable;

{$mode delphi}{$H+}

interface

function Variable_Local_Exists(str: string): Boolean;
function Variable_Global_Exists(str: string): Boolean;
function Variable_Local_Number: Integer;
function Variable_Local_Name(numb: Integer): string;
function Variable_Global_Number: Integer;
function Variable_Global_Name(numb: Integer): string;

implementation

uses
  Dialogs;

const
  MAX_VARIABLES = 1000;

var
  glob_numb: Integer = 0;
  loc_numb: Integer = 0;
  glob_variables: array[0..MAX_VARIABLES] of string;
  loc_variables: array[0..MAX_VARIABLES] of string;

procedure AddGlobalVariable(name: string);
begin
  if glob_numb = MAX_VARIABLES then
    ShowMessage('INTERNAL ERROR: Adding too many global variables')
  else
  begin
    Inc(glob_numb);
    glob_variables[glob_numb - 1] := name;
  end;
end;

procedure AddLocalVariable(name: string);
begin
  if loc_numb = MAX_VARIABLES then
    ShowMessage('INTERNAL ERROR: Adding too many local variables')
  else
  begin
    Inc(loc_numb);
    loc_variables[loc_numb - 1] := name;
  end;
end;

function Variable_Local_Exists(str: string): Boolean;
var
  i: Integer;
begin
  Result := False;
  for i := 0 to loc_numb - 1 do
    if loc_variables[i] = str then
    begin
      Result := True;
      Exit;
    end;
end;

function Variable_Global_Exists(str: string): Boolean;
var
  i: Integer;
begin
  Result := False;
  for i := 0 to glob_numb - 1 do
    if glob_variables[i] = str then
    begin
      Result := True;
      Exit;
    end;
end;

function Variable_Local_Number: Integer;
begin
  Result := loc_numb;
end;

function Variable_Local_Name(numb: Integer): string;
begin
  Result := 'non-existing variable';
  if (numb >= 0) and (numb < loc_numb) then
    Result := loc_variables[numb];
end;

function Variable_Global_Number: Integer;
begin
  Result := glob_numb;
end;

function Variable_Global_Name(numb: Integer): string;
begin
  Result := 'non-existing variable';
  if (numb >= 0) and (numb < glob_numb) then
    Result := glob_variables[numb];
end;

procedure InitGlobalVariables;
begin
  AddGlobalVariable('argument_relative');
  AddGlobalVariable('argument');
  AddGlobalVariable('argument0');
  AddGlobalVariable('argument1');
  AddGlobalVariable('argument2');
  AddGlobalVariable('argument3');
  AddGlobalVariable('argument4');
  AddGlobalVariable('argument5');
  AddGlobalVariable('argument6');
  AddGlobalVariable('argument7');
  AddGlobalVariable('argument8');
  AddGlobalVariable('argument9');
  AddGlobalVariable('argument10');
  AddGlobalVariable('argument11');
  AddGlobalVariable('argument12');
  AddGlobalVariable('argument13');
  AddGlobalVariable('argument14');
  AddGlobalVariable('argument15');
  AddGlobalVariable('argument_count');
  AddGlobalVariable('room');
  AddGlobalVariable('room_first');
  AddGlobalVariable('room_last');
  AddGlobalVariable('transition_kind');
  AddGlobalVariable('transition_steps');
  AddGlobalVariable('transition_color');
  AddGlobalVariable('score');
  AddGlobalVariable('lives');
  AddGlobalVariable('health');
  AddGlobalVariable('game_id');
  AddGlobalVariable('working_directory');
  AddGlobalVariable('temp_directory');
  AddGlobalVariable('program_directory');
  AddGlobalVariable('instance_count');
  AddGlobalVariable('instance_id');
  AddGlobalVariable('room_width');
  AddGlobalVariable('room_height');
  AddGlobalVariable('room_caption');
  AddGlobalVariable('room_speed');
  AddGlobalVariable('room_persistent');
  AddGlobalVariable('background_color');
  AddGlobalVariable('background_showcolor');
  AddGlobalVariable('background_visible');
  AddGlobalVariable('background_foreground');
  AddGlobalVariable('background_index');
  AddGlobalVariable('background_x');
  AddGlobalVariable('background_y');
  AddGlobalVariable('background_width');
  AddGlobalVariable('background_height');
  AddGlobalVariable('background_htiled');
  AddGlobalVariable('background_vtiled');
  AddGlobalVariable('background_xscale');
  AddGlobalVariable('background_yscale');
  AddGlobalVariable('background_hspeed');
  AddGlobalVariable('background_vspeed');
  AddGlobalVariable('background_blend');
  AddGlobalVariable('background_alpha');
  AddGlobalVariable('view_enabled');
  AddGlobalVariable('view_current');
  AddGlobalVariable('view_visible');
  AddGlobalVariable('view_xview');
  AddGlobalVariable('view_yview');
  AddGlobalVariable('view_wview');
  AddGlobalVariable('view_hview');
  AddGlobalVariable('view_xport');
  AddGlobalVariable('view_yport');
  AddGlobalVariable('view_wport');
  AddGlobalVariable('view_hport');
  AddGlobalVariable('view_angle');
  AddGlobalVariable('view_hborder');
  AddGlobalVariable('view_vborder');
  AddGlobalVariable('view_hspeed');
  AddGlobalVariable('view_vspeed');
  AddGlobalVariable('view_object');
  AddGlobalVariable('mouse_x');
  AddGlobalVariable('mouse_y');
  AddGlobalVariable('mouse_button');
  AddGlobalVariable('mouse_lastbutton');
  AddGlobalVariable('keyboard_key');
  AddGlobalVariable('keyboard_lastkey');
  AddGlobalVariable('keyboard_lastchar');
  AddGlobalVariable('keyboard_string');
  AddGlobalVariable('cursor_sprite');
  AddGlobalVariable('show_score');
  AddGlobalVariable('show_lives');
  AddGlobalVariable('show_health');
  AddGlobalVariable('caption_score');
  AddGlobalVariable('caption_lives');
  AddGlobalVariable('caption_health');
  AddGlobalVariable('fps');
  AddGlobalVariable('current_time');
  AddGlobalVariable('current_year');
  AddGlobalVariable('current_month');
  AddGlobalVariable('current_day');
  AddGlobalVariable('current_weekday');
  AddGlobalVariable('current_hour');
  AddGlobalVariable('current_minute');
  AddGlobalVariable('current_second');
  AddGlobalVariable('event_type');
  AddGlobalVariable('event_number');
  AddGlobalVariable('event_object');
  AddGlobalVariable('event_action');
  AddGlobalVariable('secure_mode');
  AddGlobalVariable('debug_mode');
  AddGlobalVariable('error_occurred');
  AddGlobalVariable('error_last');
  AddGlobalVariable('gamemaker_registered');
  AddGlobalVariable('gamemaker_pro');
  AddGlobalVariable('gamemaker_version');
  AddGlobalVariable('os_type');
  AddGlobalVariable('os_device');
  AddGlobalVariable('display_aa');
end;

procedure InitLocalVariables;
begin
  AddLocalVariable('x');
  AddLocalVariable('y');
  AddLocalVariable('xprevious');
  AddLocalVariable('yprevious');
  AddLocalVariable('xstart');
  AddLocalVariable('ystart');
  AddLocalVariable('hspeed');
  AddLocalVariable('vspeed');
  AddLocalVariable('direction');
  AddLocalVariable('speed');
  AddLocalVariable('friction');
  AddLocalVariable('gravity');
  AddLocalVariable('gravity_direction');
  AddLocalVariable('object_index');
  AddLocalVariable('id');
  AddLocalVariable('alarm');
  AddLocalVariable('solid');
  AddLocalVariable('visible');
  AddLocalVariable('persistent');
  AddLocalVariable('depth');
  AddLocalVariable('bbox_left');
  AddLocalVariable('bbox_right');
  AddLocalVariable('bbox_top');
  AddLocalVariable('bbox_bottom');
  AddLocalVariable('sprite_index');
  AddLocalVariable('image_index');
  AddLocalVariable('image_single');
  AddLocalVariable('image_number');
  AddLocalVariable('sprite_width');
  AddLocalVariable('sprite_height');
  AddLocalVariable('sprite_xoffset');
  AddLocalVariable('sprite_yoffset');
  AddLocalVariable('image_xscale');
  AddLocalVariable('image_yscale');
  AddLocalVariable('image_angle');
  AddLocalVariable('image_speed');
  AddLocalVariable('image_alpha');
  AddLocalVariable('image_blend');
  AddLocalVariable('mask_index');
  AddLocalVariable('path_index');
  AddLocalVariable('path_position');
  AddLocalVariable('path_positionprevious');
  AddLocalVariable('path_speed');
  AddLocalVariable('path_scale');
  AddLocalVariable('path_orientation');
  AddLocalVariable('path_endaction');
  AddLocalVariable('timeline_index');
  AddLocalVariable('timeline_position');
  AddLocalVariable('timeline_speed');
  AddLocalVariable('timeline_running');
  AddLocalVariable('timeline_loop');
end;

initialization
  InitGlobalVariables;
  InitLocalVariables;

end.
