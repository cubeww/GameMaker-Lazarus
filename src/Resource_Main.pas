unit Resource_Main;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Dialogs, Support_Stream;

var
  Game_ID: Integer;
  Game_GUID: TGUID;

procedure Resource_Init;
function Resource_Load(fn: string): Boolean;
function Resource_Merge(fn: string): Boolean;
function Resource_Save(fn: string): Boolean;
function Resource_Changed: Boolean;

implementation

uses
  Support_Progress, Maker_Preferences, Resource_Tree,
  Option_Main, Trigger_Main, Constant_Main, Sound_Main, Sprite_Main,
  Background_Main, Path_Main, Script_Main, DataOld_Main, Font_Main,
  TimeLine_Main, Object_Main, Room_Main, DataNew_Main, Extension_Main,
  Help_Main, Library_Main;

function LoadIt(str: CStream): Boolean;
var
  ver, n1, n2, key, i: Integer;
begin
  Result := False;
  if str.ReadInteger <> 1234321 then
  begin
    ShowMessage('Error Loading: This is not a game maker file.');
    Exit;
  end;
  ver := str.ReadInteger;
  if ver < 500 then
  begin
    ShowMessage('Error Loading: Cannot load game file created before version 5.0.');
    Exit;
  end;
  if ver > 810 then
  begin
    ShowMessage('Error Loading: File was created with a newer version of game maker. Please get the new version from the web site.');
    Exit;
  end;
  Progress_SetPercentage(5);
  if (ver >= 701) and (ver < 800) then
  begin
    n1 := str.ReadInteger;
    n2 := str.ReadInteger;
    for i := 0 to n1 - 1 do
      str.ReadInteger;
    key := str.ReadInteger;
    for i := 0 to n2 - 1 do
      str.ReadInteger;
    str.Decrypt2(key, str.Position + 1, 0);
  end;
  if ver < 600 then
    str.ReadInteger;
  Game_ID := str.ReadInteger;
  str.ReadBuffer(Game_GUID, 16);

  if not Option_Load(str) then Exit;
  Progress_SetPercentage(10);
  if ver >= 800 then
  begin
    if not Trigger_Load(str) then Exit;
    if not Constant_Load(str) then Exit;
    Progress_SetPercentage(15);
  end;
  if not Sound_Load(str) then Exit;
  Progress_SetPercentage(30);
  if not Sprite_Load(str) then Exit;
  Progress_SetPercentage(55);
  if not Background_Load(str) then Exit;
  Progress_SetPercentage(65);
  if not Path_Load(str) then Exit;
  Progress_SetPercentage(70);
  if not Script_Load(str) then Exit;
  Progress_SetPercentage(75);
  if ver < 540 then
  begin
    if not DataFile_Skip(str) then Exit;
  end
  else
  begin
    if not Font_Load(str) then Exit;
  end;
  Progress_SetPercentage(80);
  if not TimeLine_Load(str) then Exit;
  Progress_SetPercentage(85);
  if not Object_Load(str) then Exit;
  Progress_SetPercentage(90);
  if not Room_Load(str) then Exit;
  Progress_SetPercentage(95);
  if (ver >= 620) and (not DataFile_Load(str)) then Exit;
  if (ver >= 620) and (not Extension_Load(str)) then Exit;
  if not Help_Load(str) then Exit;
  Progress_SetPercentage(100);
  if not Library_Load_InitCode(str) then Exit;
  if not ResourceTree_Load(str) then Exit;
  ResourceTree_Repaint;
  Result := True;
end;

function MergeIt(fn: string; str: CStream): Boolean;
var
  ver, n1, n2, key, i: Integer;
  dsound, dsprite, dback, dpath, dscript, dfont, dtime, dobj, droom: Integer;
  dummyguid: TGUID;
begin
  Result := False;
  if str.ReadInteger <> 1234321 then
  begin
    ShowMessage('This is not a game maker file.');
    Exit;
  end;
  ver := str.ReadInteger;
  if ver < 600 then
  begin
    ShowMessage('Cannot merge a game file created before version 6.0.');
    Exit;
  end;
  if ver > 810 then
  begin
    ShowMessage('File was created with a newer version of game maker. Please get the new version from the web site.');
    Exit;
  end;
  Progress_SetPercentage(5);
  if (ver >= 701) and (ver < 800) then
  begin
    n1 := str.ReadInteger;
    n2 := str.ReadInteger;
    for i := 0 to n1 - 1 do
      str.ReadInteger;
    key := str.ReadInteger;
    for i := 0 to n2 - 1 do
      str.ReadInteger;
    str.Decrypt2(key, str.Position + 1, 0);
  end;
  str.ReadInteger; // Game_ID
  str.ReadBuffer(dummyguid, 16);

  if not Option_Merge(str) then Exit;
  Progress_SetPercentage(10);
  if ver >= 800 then
  begin
    if not Trigger_Merge(str) then Exit;
    if not Constant_Merge(str) then Exit;
    Progress_SetPercentage(15);
  end;
  if not Sound_Merge(str, dsound) then Exit;
  Progress_SetPercentage(30);
  if not Sprite_Merge(str, dsprite) then Exit;
  Progress_SetPercentage(55);
  if not Background_Merge(str, dback) then Exit;
  Progress_SetPercentage(65);
  if not Path_Merge(str, dpath) then Exit;
  Progress_SetPercentage(70);
  if not Script_Merge(str, dscript) then Exit;
  Progress_SetPercentage(75);
  if not Font_Merge(str, dfont) then Exit;
  Progress_SetPercentage(80);
  if not TimeLine_Merge(str, dtime) then Exit;
  Progress_SetPercentage(85);
  if not Object_Merge(str, dobj) then Exit;
  Progress_SetPercentage(90);
  if not Room_Merge(str, droom) then Exit;
  Progress_SetPercentage(95);
  if (ver >= 620) and (not DataFile_Merge(str)) then Exit;
  if (ver >= 620) and (not Extension_Merge(str)) then Exit;
  if not Help_Skip(str) then Exit;
  Progress_SetPercentage(100);
  if not Library_Load_InitCode(str) then Exit;

  TimeLine_Adjust(dsound, dsprite, dback, dpath, dscript, dobj, droom, dfont, dtime);
  Object_Adjust(dsound, dsprite, dback, dpath, dscript, dobj, droom, dfont, dtime);
  Room_Adjust(dback, dobj, droom);

  if ResourceTree_Merge(ChangeFileExt(ExtractFileName(fn), ''), str,
    dsound, dsprite, dback, dpath, dscript, dobj, droom, dfont, dtime) then
  begin
    ResourceTree_Repaint;
    Result := True;
  end;
end;

function SaveIt(str: CStream): Boolean;
begin
  Result := False;
  str.WriteInteger(1234321);
  str.WriteInteger(810);
  Progress_SetPercentage(5);
  str.WriteInteger(Game_ID);
  str.WriteBuffer(Game_GUID, 16);

  if not Option_Save(str, False) then Exit;
  Progress_SetPercentage(10);
  if not Trigger_Save(str, False) then Exit;
  if not Constant_Save(str, False) then Exit;
  Progress_SetPercentage(15);
  if not Sound_Save(str, False) then Exit;
  Progress_SetPercentage(30);
  if not Sprite_Save(str, False) then Exit;
  Progress_SetPercentage(55);
  if not Background_Save(str, False) then Exit;
  Progress_SetPercentage(65);
  if not Path_Save(str, False) then Exit;
  Progress_SetPercentage(70);
  if not Script_Save(str, False) then Exit;
  Progress_SetPercentage(75);
  if not Font_Save(str, False) then Exit;
  Progress_SetPercentage(80);
  if not TimeLine_Save(str, False) then Exit;
  Progress_SetPercentage(85);
  if not Object_Save(str, False) then Exit;
  Progress_SetPercentage(90);
  if not Room_Save(str, False) then Exit;
  Progress_SetPercentage(95);
  if not DataFile_Save(str, False) then Exit;
  if not Extension_Save(str, False) then Exit;
  if not Help_Save(str, False) then Exit;
  Progress_SetPercentage(100);
  if not Library_Save_InitCode(str, False) then Exit;
  if not ResourceTree_Save(str, False) then Exit;
  Result := True;
end;

procedure Resource_Init;
begin
  Game_ID := Random(100000000) + 100000000;
  CreateGUID(Game_GUID);
  Trigger_Init;
  Constant_Init;
  Object_Init;
  Sound_Init;
  Sprite_Init;
  Room_Init;
  Background_Init;
  Path_Init;
  Script_Init;
  Font_Init;
  TimeLine_Init;
  DataFile_Init;
  Extension_Init;
  Help_Init;
  Option_Init;
  ResourceTree_Init;
  Library_Init_Extension;
end;

function Resource_Load(fn: string): Boolean;
var
  str: CStream;
begin
  Result := False;
  if not FileExists(fn) then
  begin
    ShowMessage('Error Loading: File "' + fn + '" does not exist.');
    Exit;
  end;
  Progress_Show('Loading Game Data ...');
  str := CStream.Create;
  try
    str.LoadFromFile(fn);
  except
    str.Free;
    Progress_Hide;
    ShowMessage('Error Loading: Failed to load the file.');
    Exit;
  end;

  Resource_Init;
  try
    Result := LoadIt(str);
  except
    on E: Exception do
      ShowMessage('Error : ' + E.Message);
  end;
  Progress_Hide;
  str.Free;
  if not Result then
  begin
    ShowMessage('Error Loading: File seems to be corrupted.');
    Resource_Init;
  end;
  Library_Init_Extension;
end;

function Resource_Merge(fn: string): Boolean;
var
  str: CStream;
begin
  Result := False;
  if not FileExists(fn) then
  begin
    ShowMessage('Error Merging: File does not exist.');
    Exit;
  end;
  str := CStream.Create;
  try
    str.LoadFromFile(fn);
  except
    ShowMessage('Error Loading: Failed to load the file.');
    str.Free;
    Exit;
  end;

  Progress_Show('Merging Game Data ...');
  try
    Result := MergeIt(fn, str);
  except
  end;
  Progress_Hide;
  str.Free;
  Library_Init_Extension;
end;

function Resource_Save(fn: string): Boolean;
var
  str: CStream;
  i: Integer;
  fn1, fn2: string;
begin
  Result := False;
  Progress_Show('Saving Game Data ...');
  str := CStream.Create;
  if not SaveIt(str) then
  begin
    str.Free;
    Progress_Hide;
    ShowMessage('Error Saving: Internal error. The game has not been saved!');
    Exit;
  end;

  if pref_backup and FileExists(fn) then
  begin
    for i := pref_maxbackup - 1 downto 1 do
    begin
      fn2 := ChangeFileExt(fn, '.gb' + IntToStr(i + 1));
      fn1 := ChangeFileExt(fn, '.gb' + IntToStr(i));
      DeleteFile(fn2);
      RenameFile(fn1, fn2);
    end;
    DeleteFile(ChangeFileExt(fn, '.gb1'));
    RenameFile(fn, ChangeFileExt(fn, '.gb1'));
  end;

  try
    str.SaveToFile(fn);
  except
    str.Free;
    Progress_Hide;
    ShowMessage('Error Saving: Cannot create the file. The game has not been saved!Try saving your work under a different name.');
    Exit;
  end;

  Progress_Hide;
  str.Free;
  Option_Changed := False;
  extension_changed := False;
  Sound_Changed := False;
  Trigger_Changed := False;
  Constant_Changed := False;
  Sprite_Changed := False;
  Background_Changed := False;
  Path_Changed := False;
  Script_Changed := False;
  Font_Changed := False;
  TimeLine_Changed := False;
  Object_Changed := False;
  Room_Changed := False;
  DataFile_Changed := False;
  help_changed := False;
  ResourceTree_Changed := False;
  Result := True;
end;

function Resource_Changed: Boolean;
begin
  Result :=
    ResourceTree_Changed or
    Object_Changed or
    Sound_Changed or
    Sprite_Changed or
    Room_Changed or
    Background_Changed or
    Path_Changed or
    Script_Changed or
    Font_Changed or
    TimeLine_Changed or
    help_changed or
    Option_Changed or
    extension_changed or
    DataFile_Changed or
    Trigger_Changed or
    Constant_Changed;
end;

end.
