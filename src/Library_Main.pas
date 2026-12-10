unit Library_Main;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Controls, ComCtrls,
  Support_Stream, Library_Actions, Library_Library;

var
  Library_Directory: string;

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
  Forms, Dialogs, StdCtrls, ExtCtrls,
  Graphics_SimpleImage, Maker_Preferences, Maker_Pro, Extension_Main;

var
  thelibs: array[0..100] of CActionLibrary;
  libcount: Integer = 0;
  standardcount: Integer = 0;

procedure Library_Init_Standard;
var
  dir: string;
  sr: TSearchRec;
  lst: TStringList;
  i: Integer;
begin
  dir := ExtractFilePath(Application.ExeName) + 'lib' + DirectorySeparator;
  if DirectoryExists(dir) then
  begin
    lst := TStringList.Create;
    if FindFirst(dir + '*.lib', 0, sr) = 0 then
    begin
      repeat
        lst.Add(dir + sr.Name);
      until FindNext(sr) <> 0;
      FindClose(sr);
    end;
    dir := Library_Directory;
    if DirectoryExists(dir) then
    begin
      if FindFirst(dir + '*.lib', 0, sr) = 0 then
      begin
        repeat
          lst.Add(dir + sr.Name);
        until FindNext(sr) <> 0;
        FindClose(sr);
      end;
    end;
    lst.Sort;
    for i := 0 to libcount - 1 do
      thelibs[i].Free;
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
        ShowMessage('Error loading action library: ' + ExtractFileName(lst[libcount]));
    end;
    lst.Free;
    standardcount := libcount;
    if libcount = 0 then
      ShowMessage('No action libraries have been found.');
  end
  else
    ShowMessage('Cannot locate action library directory.');
end;

procedure Library_Init_Extension;
var
  lst: TStringList;
  i: Integer;
  fn: string;
begin
  lst := TStringList.Create;
  Extension_LibFiles(lst);
  lst.Sort;
  for i := standardcount to libcount - 1 do
    thelibs[i].Free;
  libcount := standardcount;
  for i := 0 to lst.Count - 1 do
  begin
    thelibs[libcount] := CActionLibrary.Create;
    {$IFDEF DARWIN}
    fn := ExtractFilePath(Application.ExeName) + '../Resources/extensions/' + lst[i];
    {$ELSE}
    fn := ExtractFilePath(Application.ExeName) + 'extensions' + DirectorySeparator + lst[i];
    {$ENDIF}
    if not FileExists(fn) then
      fn := Extension_Directory + lst[i];
    if thelibs[libcount].LoadFromFile(fn) then
    begin
      Inc(libcount);
      if libcount >= 100 then
      begin
        ShowMessage('Not all action libraries could be loaded.');
        Break;
      end;
    end
    else
      ShowMessage('Error loading action library: ' + ExtractFileName(lst[libcount]));
  end;
  lst.Free;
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
begin
  Result := nil;
  for i := 0 to libcount - 1 do
    if thelibs[i].id = lid then
      for j := 0 to thelibs[i].actnumb - 1 do
        if thelibs[i].GetAction(j).id = aid then
        begin
          Result := thelibs[i].GetAction(j);
          Exit;
        end;
end;

function Library_Load_InitCode(str: CStream): Boolean;
var
  i, n: Integer;
  s: string;
begin
  Result := False;
  if str.ReadInteger <> 500 then
    Exit;
  n := str.ReadInteger;
  for i := 0 to n - 1 do
    s := str.ReadString;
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
  for i := 0 to Library_Count - 1 do
  begin
    lib := Library_Find(i);
    if (not lib.advanced) or pref_advanced then
    begin
      sheet := TTabSheet.Create(pc);
      sheet.Caption := lib.caption;
      sheet.PageControl := pc;
      yy := 0;
      xx := 0;
      for j := 0 to lib.actnumb - 1 do
      begin
        act := lib.GetAction(j);
        if not act.hidden then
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
                    img.Hint := 'PRO EDITION ONLY:' + #13 + img.Hint;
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
