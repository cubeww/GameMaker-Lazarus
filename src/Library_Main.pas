unit Library_Main;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Controls, ComCtrls,
  Support_Stream, Library_Actions, Library_Library;

var
  Library_Directory: string = '';

procedure Library_Init_Standard;
procedure Library_Init_Extension;
function Library_Count: Integer;
function Library_Find(ind: Integer): CActionLibrary;
function Library_FindAction(lid, aid: Integer): CActionDefinition;
function Library_Load_InitCode(str: CStream): Boolean;
function Library_Save_InitCode(str: CStream; pro: Boolean): Boolean;
procedure Library_Create_Panel(pc: TPageControl; mousedown: TMouseEvent);
procedure Library_Destroy_Panel(pc: TPageControl);

implementation

uses
  Forms, Dialogs, Graphics, StdCtrls, ExtCtrls,
  MOcomponents, Maker_Preferences, Maker_Registration, Extension_Main;

var
  thelibs: array[0..100] of CActionLibrary;
  libcount: Integer = 0;
  standardcount: Integer = 0;

procedure Library_Init_Standard;
var
  dirs, lst: TStringList;
  dir: string;
  sr: TSearchRec;
  i, d: Integer;
begin
  dirs := TStringList.Create;
  try
    dir := ExtractFilePath(Application.ExeName) + 'lib' + DirectorySeparator;
    dirs.Add(dir);
    if not DirectoryExists(dirs[0]) then
    begin
      ShowMessage('Cannot locate action library directory.');
      Exit;
    end;
    if (Library_Directory <> '') and DirectoryExists(Library_Directory) and
       (not SameText(dirs[0], IncludeTrailingPathDelimiter(Library_Directory))) then
      dirs.Add(IncludeTrailingPathDelimiter(Library_Directory));

    lst := TStringList.Create;
    try
      for d := 0 to dirs.Count - 1 do
      begin
        if FindFirst(dirs[d] + '*.lib', 0, sr) = 0 then
        begin
          try
            repeat
              lst.Add(dirs[d] + sr.Name);
            until FindNext(sr) <> 0;
          finally
            FindClose(sr);
          end;
        end;
      end;
      lst.Sort;

      for i := 0 to libcount - 1 do
        FreeAndNil(thelibs[i]);
      libcount := 0;

      for i := 0 to lst.Count - 1 do
      begin
        thelibs[libcount] := CActionLibrary.Create;
        if thelibs[libcount].LoadFromFile(lst[i]) then
        begin
          Inc(libcount);
          if libcount >= 100 then
          begin
            ShowMessage('Not all action libraries could be loaded.');
            Break;
          end;
        end
        else
        begin
          FreeAndNil(thelibs[libcount]);
          ShowMessage('Error loading action library: ' + ExtractFileName(lst[i]));
        end;
      end;
      standardcount := libcount;
      if libcount = 0 then
        ShowMessage('No action libraries have been found.');
    finally
      lst.Free;
    end;
  finally
    dirs.Free;
  end;
end;

procedure Library_Init_Extension;
var
  dirs, lst: TStringList;
  i, d: Integer;
  loaded: Boolean;
begin
  dirs := TStringList.Create;
  try
    dirs.Add(ExtractFilePath(Application.ExeName) + 'extensions' + DirectorySeparator);
    dirs.Add(ExtractFilePath(Application.ExeName) + 'lib' + DirectorySeparator);
    if (not DirectoryExists(dirs[0])) or (not DirectoryExists(dirs[1])) then
    begin
      ShowMessage('Cannot locate action library directory.');
      Exit;
    end;
    if (Extension_Directory <> '') and DirectoryExists(Extension_Directory) then
      dirs.Add(IncludeTrailingPathDelimiter(Extension_Directory));
    if (Library_Directory <> '') and DirectoryExists(Library_Directory) then
      dirs.Add(IncludeTrailingPathDelimiter(Library_Directory));

    lst := TStringList.Create;
    try
      Extension_LibFiles(lst);
      lst.Sort;

      for i := standardcount to libcount - 1 do
        FreeAndNil(thelibs[i]);
      libcount := standardcount;

      for i := 0 to lst.Count - 1 do
      begin
        thelibs[libcount] := CActionLibrary.Create;
        loaded := False;
        for d := 0 to dirs.Count - 1 do
        begin
          if thelibs[libcount].LoadFromFile(dirs[d] + lst[i]) then
          begin
            loaded := True;
            Break;
          end;
        end;
        if loaded then
        begin
          Inc(libcount);
          if libcount >= 100 then
          begin
            ShowMessage('Not all action libraries could be loaded.');
            Break;
          end;
        end
        else
        begin
          FreeAndNil(thelibs[libcount]);
          ShowMessage('Error loading action library: ' + ExtractFileName(lst[i]));
        end;
      end;
    finally
      lst.Free;
    end;
  finally
    dirs.Free;
  end;
end;

function Library_Count: Integer;
begin
  Result := libcount;
end;

function Library_Find(ind: Integer): CActionLibrary;
begin
  if (ind >= 0) and (ind < libcount) then
    Result := thelibs[ind]
  else
    Result := nil;
end;

function Library_FindAction(lid, aid: Integer): CActionDefinition;
var
  i, j: Integer;
  act: CActionDefinition;
begin
  Result := nil;
  for i := 0 to libcount - 1 do
    if (thelibs[i] <> nil) and (thelibs[i].id = lid) then
      for j := 0 to thelibs[i].actnumb - 1 do
      begin
        act := thelibs[i].GetAction(j);
        if (act <> nil) and (act.id = aid) then
        begin
          Result := act;
          Exit;
        end;
      end;
end;

function Library_Load_InitCode(str: CStream): Boolean;
var
  i, n: Integer;
begin
  Result := False;
  if str.ReadInteger <> 500 then
    Exit;
  n := str.ReadInteger;
  for i := 0 to n - 1 do
    str.ReadString;
  Result := True;
end;

function Library_Save_InitCode(str: CStream; pro: Boolean): Boolean;
var
  i: Integer;
begin
  str.WriteInteger(500);
  str.WriteInteger(libcount);
  for i := 0 to libcount - 1 do
    str.WriteString(thelibs[i].initcode);
  Result := True;
end;

procedure Library_Create_Panel(pc: TPageControl; mousedown: TMouseEvent);
var
  i, j: Integer;
  lib: CActionLibrary;
  act: CActionDefinition;
  sheet: TTabSheet;
  xx, yy: Integer;
  img: TSimpleImage;
  bvl: TBevel;
  lbl: TLabel;
begin
  pc.Brush.Color := clWhite;
  for i := 0 to Library_Count - 1 do
  begin
    lib := Library_Find(i);
    if (lib <> nil) and ((not lib.advanced) or pref_advanced) then
    begin
      sheet := TTabSheet.Create(pc);
      sheet.Caption := lib.caption;
      sheet.PageControl := pc;
      sheet.Brush.Color := pc.Brush.Color;
      yy := 0;
      xx := 0;
      for j := 0 to lib.actnumb - 1 do
      begin
        act := lib.GetAction(j);
        if (act <> nil) and (not act.hidden) then
        begin
          case act.kind of
            ACT_PLACEHOLDER:
              begin
                if (not act.advanced) or pref_advanced then
                begin
                  if xx = 2 then
                    yy := yy + 32;
                  xx := (xx + 1) mod 3;
                end;
              end;
            ACT_SEPARATOR:
              begin
              end;
            ACT_LABEL:
              begin
                if (not act.advanced) or pref_advanced then
                begin
                  if xx <> 0 then
                    yy := yy + 32;
                  xx := 0;
                  yy := yy - 2;
                  bvl := TBevel.Create(pc);
                  bvl.Shape := bsTopLine;
                  bvl.Width := 88;
                  bvl.Height := 4;
                  bvl.Top := yy + 6;
                  bvl.Left := 0;
                  bvl.Parent := sheet;
                  lbl := TLabel.Create(pc);
                  lbl.Transparent := False;
                  lbl.Caption := ' ' + act.name + ' ';
                  lbl.Left := 4;
                  lbl.Top := yy;
                  lbl.Parent := sheet;
                  lbl.Color := sheet.Brush.Color;
                  yy := yy + 16;
                end;
              end;
            else
              begin
                if (not act.advanced) or pref_advanced then
                begin
                  img := TSimpleImage.Create(pc);
                  img.DragMode := dmAutomatic;
                  img.Parent := sheet;
                  img.Tag := lib.id * 1000 + act.id;
                  img.Width := 25;
                  img.Height := 25;
                  img.ImageList := act.imagelist;
                  img.ImageIndex := act.imageindex;
                  img.Left := xx * 32;
                  img.Top := yy;
                  img.Hint := act.description;
                  img.ShowHint := True;
                  img.Enabled := Pro_Check or (not act.registered);
                  img.OnMouseDown := mousedown;
                  if not img.Enabled then
                    img.Hint := 'Standard edition only:' + #13 + img.Hint;
                  if xx = 2 then
                    yy := yy + 32;
                  xx := (xx + 1) mod 3;
                end;
              end;
          end;
        end;
      end;
    end;
  end;
  pc.Visible := True;
end;

procedure Library_Destroy_Panel(pc: TPageControl);
var
  i: Integer;
begin
  pc.Visible := False;
  for i := pc.PageCount - 1 downto 0 do
    pc.Pages[i].Free;
end;

end.
