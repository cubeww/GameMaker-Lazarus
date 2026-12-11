unit Option_Main;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Graphics,
  Support_Stream;

var
  option_fullscreen: Boolean = False;
  option_interpolate: Boolean = False;
  option_noborder: Boolean = False;
  option_showcursor: Boolean = True;
  option_scale: Integer = -1;
  option_sizeable: Boolean = False;
  option_stayontop: Boolean = False;
  option_windowcolor: TColor = clBlack;
  option_changeresolution: Boolean = False;
  option_colordepth: Integer = 0;
  option_resolution: Integer = 0;
  option_frequency: Integer = 0;
  option_nobuttons: Boolean = False;
  option_freeze: Boolean = False;
  option_sync: Integer = 0;
  option_noscreensaver: Boolean = True;
  option_screenkey: Boolean = True;
  option_helpkey: Boolean = True;
  option_quitkey: Boolean = True;
  option_savekey: Boolean = True;
  option_screenshotkey: Boolean = True;
  option_closeesc: Boolean = True;
  option_priority: Integer = 0;
  option_showprogress: Integer = 1;
  option_hasloadimage: Boolean = False;
  option_loadimage: TBitmap = nil;
  option_frontimage: TBitmap = nil;
  option_backimage: TBitmap = nil;
  option_loadtransparent: Boolean = False;
  option_loadalpha: Integer = 255;
  option_scaleprogress: Boolean = True;
  option_icon: TIcon = nil;
  option_icon_path: string = '';
  option_displayerrors: Boolean = True;
  option_writeerrors: Boolean = False;
  option_aborterrors: Boolean = False;
  option_variableerrors: Boolean = False;
  option_argumenterrors: Boolean = True;
  option_author: string = '';
  option_version: string = '100';
  option_lastchanged: TDateTime = 0;
  option_information: string = '';
  option_version_major: Integer = 1;
  option_version_minor: Integer = 0;
  option_version_release: Integer = 0;
  option_version_build: Integer = 0;
  option_version_company: string = '';
  option_version_product: string = '';
  option_version_copyright: string = '';
  option_version_description: string = '';
  option_gamemaker_version: Integer = 810;
  Option_Changed: Boolean = False;

procedure Option_Init;
function Option_Load(str: CStream): Boolean;
function Option_Merge(str: CStream): Boolean;
function Option_Save(str: CStream; exe: Boolean): Boolean;
function Option_GetLastChanged: TDateTime;
procedure Option_SetChanged;
procedure Option_EditProperties;

implementation

uses
  Forms,
  Support_Icon, Constant_Main,
  DataNew_Class, DataNew_Main,
  Option_Form;

var
  lastchanged: TDateTime = 0;

function ReadCompressedCStream(str: CStream): CStream;
var
  mem: TMemoryStream;
begin
  mem := str.ReadStreamC;
  try
    Result := CStream.Create;
    if mem.Size > 0 then
    begin
      mem.Position := 0;
      Result.CopyFrom(mem, mem.Size);
      Result.Position := 0;
    end;
  finally
    mem.Free;
  end;
end;

function ReadOldBitmap(str: CStream): TBitmap;
var
  flag: Integer;
  mem: TMemoryStream;
begin
  Result := nil;
  str.ReadBuffer(flag, 4);
  if flag <> -1 then
  begin
    Result := TBitmap.Create;
    mem := str.ReadStreamC;
    try
      try
        mem.Position := 0;
        Result.LoadFromStream(mem);
      except
        FreeAndNil(Result);
      end;
    finally
      mem.Free;
    end;
  end;
end;

procedure Option_Init;
begin
  option_fullscreen := False;
  option_interpolate := False;
  option_noborder := False;
  option_showcursor := True;
  option_scale := -1;
  option_sizeable := False;
  option_stayontop := False;
  option_windowcolor := clBlack;
  option_changeresolution := False;
  option_colordepth := 0;
  option_resolution := 0;
  option_frequency := 0;
  option_nobuttons := False;
  option_freeze := False;
  option_sync := 0;
  option_noscreensaver := True;
  option_screenkey := True;
  option_helpkey := True;
  option_quitkey := True;
  option_savekey := True;
  option_screenshotkey := True;
  option_closeesc := True;
  option_priority := 0;
  option_showprogress := 1;
  option_hasloadimage := False;
  FreeAndNil(option_loadimage);
  FreeAndNil(option_frontimage);
  FreeAndNil(option_backimage);
  option_loadtransparent := False;
  option_loadalpha := 255;
  option_scaleprogress := True;
  if option_icon = nil then
    option_icon := TIcon.Create;
  if OptionForm <> nil then
    option_icon.Assign(OptionForm.DefaultGameIcon.Picture.Icon);
  option_icon_path := '';
  option_displayerrors := True;
  option_writeerrors := False;
  option_aborterrors := False;
  option_variableerrors := False;
  option_argumenterrors := True;
  option_author := '';
  option_version := '100';
  option_lastchanged := Now;
  option_information := '';
  option_version_major := 1;
  option_version_minor := 0;
  option_version_release := 0;
  option_version_build := 0;
  option_version_company := '';
  option_version_product := '';
  option_version_copyright := '';
  option_version_description := '';
  Option_Changed := False;
  lastchanged := Now;
end;

function Option_LoadOld(str: CStream; ver: Integer): Boolean;
var
  i, n, ek: Integer;
  ow, rm: Boolean;
  mem: TMemoryStream;
  df: CDataFile;
  ind: array[0..10000] of Integer;
begin
  Result := False;
  Option_Init;
  if (ver < 500) or (ver > 702) then
    Exit;

  option_fullscreen := str.ReadBoolean;
  if ver >= 600 then
    option_interpolate := str.ReadBoolean;
  option_noborder := str.ReadBoolean;
  option_showcursor := str.ReadBoolean;
  option_scale := str.ReadInteger;
  if ver < 540 then
  begin
    str.ReadInteger;
  end
  else
  begin
    option_sizeable := str.ReadBoolean;
    option_stayontop := str.ReadBoolean;
    option_windowcolor := TColor(str.ReadInteger);
  end;
  if ver < 540 then
    str.ReadBoolean;
  option_changeresolution := str.ReadBoolean;
  if ver < 540 then
    str.ReadBoolean;
  option_colordepth := str.ReadInteger;
  if ver < 540 then
    option_colordepth := 0;
  option_resolution := str.ReadInteger;
  if ver < 540 then
    option_resolution := 0;
  option_frequency := str.ReadInteger;
  if ver < 540 then
  begin
    option_frequency := 0;
    str.ReadBoolean;
    str.ReadBoolean;
  end;
  option_nobuttons := str.ReadBoolean;
  if ver >= 542 then
    option_sync := str.ReadInteger;
  option_screenkey := str.ReadBoolean;
  option_helpkey := str.ReadBoolean;
  option_quitkey := str.ReadBoolean;
  option_savekey := str.ReadBoolean;
  if ver >= 701 then
    option_screenshotkey := str.ReadBoolean;
  if ver >= 620 then
    option_closeesc := str.ReadBoolean;
  if ver >= 520 then
    option_priority := str.ReadInteger;
  if ver < 540 then
  begin
    str.ReadBoolean;
    str.ReadBoolean;
  end;
  option_freeze := str.ReadBoolean;
  option_showprogress := str.ReadInteger;
  if option_showprogress = 2 then
  begin
    option_backimage := ReadOldBitmap(str);
    option_frontimage := ReadOldBitmap(str);
  end;
  option_hasloadimage := str.ReadBoolean;
  if option_hasloadimage then
    option_loadimage := ReadOldBitmap(str);
  if ver >= 510 then
  begin
    option_loadtransparent := str.ReadBoolean;
    option_loadalpha := str.ReadInteger;
    option_scaleprogress := str.ReadBoolean;
  end;
  mem := str.ReadStream;
  try
    Icon_LoadFromStream(option_icon, mem);
  finally
    mem.Free;
  end;
  option_displayerrors := str.ReadBoolean;
  option_writeerrors := str.ReadBoolean;
  option_aborterrors := str.ReadBoolean;
  option_variableerrors := str.ReadBoolean;
  option_argumenterrors := False;
  option_author := str.ReadString;
  if ver >= 700 then
    option_version := str.ReadString
  else
    option_version := IntToStr(str.ReadInteger);
  option_lastchanged := str.ReadReal;
  option_information := str.ReadString;

  if ver >= 530 then
    Constant_LoadOld(str);

  if ver >= 702 then
  begin
    option_version_major := str.ReadInteger;
    option_version_minor := str.ReadInteger;
    option_version_release := str.ReadInteger;
    option_version_build := str.ReadInteger;
    option_version_company := str.ReadString;
    option_version_product := str.ReadString;
    option_version_copyright := str.ReadString;
    option_version_description := str.ReadString;
  end;

  if (ver >= 541) and (ver < 620) then
  begin
    DataFile_Init;
    n := str.ReadInteger;
    for i := 0 to n - 1 do
    begin
      ind[i] := DataFile_Add;
      df := DataFile_Data(ind[i]);
      df.Clear;
      df.ChangeFile(str.ReadString, False);
      df.fname := ExtractFileName(df.origname);
    end;
    ek := str.ReadInteger;
    ow := str.ReadBoolean;
    rm := str.ReadBoolean;
    for i := 0 to n - 1 do
    begin
      df := DataFile_Data(ind[i]);
      if ek = 1 then
        df.export_kind := 1;
      df.overwrite := ow;
      df.remove_end := rm;
    end;
  end;

  Option_Changed := False;
  Result := True;
end;

function Option_Load(str: CStream): Boolean;
var
  ver, errflags: Integer;
  cstr: CStream;
  mem: TMemoryStream;
begin
  Result := False;
  ver := str.ReadInteger;
  if ver < 800 then
  begin
    Result := Option_LoadOld(str, ver);
    Exit;
  end;

  cstr := ReadCompressedCStream(str);
  try
    Option_Init;
    option_fullscreen := cstr.ReadBoolean;
    option_interpolate := cstr.ReadBoolean;
    option_noborder := cstr.ReadBoolean;
    option_showcursor := cstr.ReadBoolean;
    option_scale := cstr.ReadInteger;
    option_sizeable := cstr.ReadBoolean;
    option_stayontop := cstr.ReadBoolean;
    option_windowcolor := TColor(cstr.ReadInteger);
    option_changeresolution := cstr.ReadBoolean;
    option_colordepth := cstr.ReadInteger;
    option_resolution := cstr.ReadInteger;
    option_frequency := cstr.ReadInteger;
    option_nobuttons := cstr.ReadBoolean;
    option_sync := cstr.ReadInteger;
    option_noscreensaver := cstr.ReadBoolean;
    option_screenkey := cstr.ReadBoolean;
    option_helpkey := cstr.ReadBoolean;
    option_quitkey := cstr.ReadBoolean;
    option_savekey := cstr.ReadBoolean;
    option_screenshotkey := cstr.ReadBoolean;
    option_closeesc := cstr.ReadBoolean;
    option_priority := cstr.ReadInteger;
    option_freeze := cstr.ReadBoolean;
    option_showprogress := cstr.ReadInteger;
    if option_showprogress = 2 then
    begin
      option_backimage := cstr.ReadBitmap;
      option_frontimage := cstr.ReadBitmap;
    end;
    option_hasloadimage := cstr.ReadBoolean;
    if option_hasloadimage then
      option_loadimage := cstr.ReadBitmap;
    option_loadtransparent := cstr.ReadBoolean;
    option_loadalpha := cstr.ReadInteger;
    option_scaleprogress := cstr.ReadBoolean;
    mem := cstr.ReadStream;
    try
      Icon_LoadFromStream(option_icon, mem);
    finally
      mem.Free;
    end;
    option_displayerrors := cstr.ReadBoolean;
    option_writeerrors := cstr.ReadBoolean;
    option_aborterrors := cstr.ReadBoolean;
    errflags := cstr.ReadInteger;
    option_variableerrors := (errflags and 1) = 1;
    option_argumenterrors := (errflags and 2) = 2;
    option_author := cstr.ReadString;
    option_version := cstr.ReadString;
    option_lastchanged := cstr.ReadReal;
    option_information := cstr.ReadString;
    option_version_major := cstr.ReadInteger;
    option_version_minor := cstr.ReadInteger;
    option_version_release := cstr.ReadInteger;
    option_version_build := cstr.ReadInteger;
    option_version_company := cstr.ReadString;
    option_version_product := cstr.ReadString;
    option_version_copyright := cstr.ReadString;
    option_version_description := cstr.ReadString;
    lastchanged := cstr.ReadReal;
    Option_Changed := False;
    Result := True;
  finally
    cstr.Free;
  end;
end;

function Option_Merge(str: CStream): Boolean;
var
  ver, i, n, ek: Integer;
  ow, rm: Boolean;
  cname, cval: string;
  bmp: TBitmap;
  mem: TMemoryStream;
  df: CDataFile;
  ind: array[0..10000] of Integer;
begin
  Result := False;
  ver := str.ReadInteger;
  if ver >= 800 then
  begin
    mem := str.ReadStreamC;
    mem.Free;
    Result := True;
    Exit;
  end;

  if (ver < 600) or (ver > 702) then
    Exit;

  str.ReadBoolean;
  str.ReadBoolean;
  str.ReadBoolean;
  str.ReadBoolean;
  str.ReadInteger;
  str.ReadBoolean;
  str.ReadBoolean;
  str.ReadInteger;
  str.ReadBoolean;
  str.ReadInteger;
  str.ReadInteger;
  str.ReadInteger;
  str.ReadBoolean;
  str.ReadInteger;
  str.ReadBoolean;
  str.ReadBoolean;
  str.ReadBoolean;
  str.ReadBoolean;
  if ver >= 701 then
    str.ReadBoolean;
  if ver >= 620 then
    str.ReadBoolean;
  str.ReadInteger;
  str.ReadBoolean;
  if str.ReadInteger = 2 then
  begin
    bmp := ReadOldBitmap(str);
    bmp.Free;
    bmp := ReadOldBitmap(str);
    bmp.Free;
  end;
  if str.ReadBoolean then
  begin
    bmp := ReadOldBitmap(str);
    bmp.Free;
  end;
  str.ReadBoolean;
  str.ReadInteger;
  str.ReadBoolean;
  mem := str.ReadStream;
  mem.Free;
  str.ReadBoolean;
  str.ReadBoolean;
  str.ReadBoolean;
  str.ReadBoolean;
  str.ReadString;
  if ver >= 700 then
    str.ReadString
  else
    str.ReadInteger;
  str.ReadReal;
  str.ReadString;

  n := str.ReadInteger;
  for i := 0 to n - 1 do
  begin
    cname := str.ReadString;
    cval := str.ReadString;
    if (cname <> '') and (Constant_Find(cname) < 0) then
      Constant_Add(cname, cval);
  end;

  if ver >= 702 then
  begin
    str.ReadInteger;
    str.ReadInteger;
    str.ReadInteger;
    str.ReadInteger;
    str.ReadString;
    str.ReadString;
    str.ReadString;
    str.ReadString;
  end;

  if ver < 620 then
  begin
    n := str.ReadInteger;
    for i := 0 to n - 1 do
    begin
      ind[i] := DataFile_Add;
      df := DataFile_Data(ind[i]);
      df.Clear;
      df.ChangeFile(str.ReadString, False);
      df.fname := ExtractFileName(df.origname);
    end;
    ek := str.ReadInteger;
    ow := str.ReadBoolean;
    rm := str.ReadBoolean;
    for i := 0 to n - 1 do
    begin
      df := DataFile_Data(ind[i]);
      if ek = 1 then
        df.export_kind := 1;
      df.overwrite := ow;
      df.remove_end := rm;
    end;
  end;

  Result := True;
end;

function Option_Save(str: CStream; exe: Boolean): Boolean;
var
  cstr: CStream;
  mem: TMemoryStream;
  errflags: Integer;
begin
  str.WriteInteger(800);
  cstr := CStream.Create;
  try
    cstr.WriteBoolean(option_fullscreen);
    cstr.WriteBoolean(option_interpolate);
    cstr.WriteBoolean(option_noborder);
    cstr.WriteBoolean(option_showcursor);
    cstr.WriteInteger(option_scale);
    cstr.WriteBoolean(option_sizeable);
    cstr.WriteBoolean(option_stayontop);
    cstr.WriteInteger(Integer(option_windowcolor));
    cstr.WriteBoolean(option_changeresolution);
    cstr.WriteInteger(option_colordepth);
    cstr.WriteInteger(option_resolution);
    cstr.WriteInteger(option_frequency);
    cstr.WriteBoolean(option_nobuttons);
    cstr.WriteInteger(option_sync);
    cstr.WriteBoolean(option_noscreensaver);
    cstr.WriteBoolean(option_screenkey);
    cstr.WriteBoolean(option_helpkey);
    cstr.WriteBoolean(option_quitkey);
    cstr.WriteBoolean(option_savekey);
    cstr.WriteBoolean(option_screenshotkey);
    cstr.WriteBoolean(option_closeesc);
    cstr.WriteInteger(option_priority);
    cstr.WriteBoolean(option_freeze);

    if exe then
    begin
      cstr.WriteBoolean(option_showprogress > 0);
      if option_showprogress = 1 then
      begin
        if OptionForm <> nil then
        begin
          cstr.WriteBitmap(OptionForm.DefaultBackImage.Picture.Bitmap);
          cstr.WriteBitmap(OptionForm.DefaultFrontImage.Picture.Bitmap);
        end
        else
        begin
          cstr.WriteBitmap(nil);
          cstr.WriteBitmap(nil);
        end;
      end;
      if option_showprogress = 2 then
      begin
        cstr.WriteBitmap(option_backimage);
        cstr.WriteBitmap(option_frontimage);
      end;
      if option_hasloadimage then
        cstr.WriteBitmap(option_loadimage)
      else if OptionForm <> nil then
        cstr.WriteBitmap(OptionForm.DefaultLoadImage.Picture.Bitmap)
      else
        cstr.WriteBitmap(nil);
    end
    else
    begin
      cstr.WriteInteger(option_showprogress);
      if option_showprogress = 2 then
      begin
        cstr.WriteBitmap(option_backimage);
        cstr.WriteBitmap(option_frontimage);
      end;
      cstr.WriteBoolean(option_hasloadimage);
      if option_hasloadimage then
        cstr.WriteBitmap(option_loadimage);
    end;

    cstr.WriteBoolean(option_loadtransparent);
    cstr.WriteInteger(option_loadalpha);
    cstr.WriteBoolean(option_scaleprogress);

    if not exe then
    begin
      mem := TMemoryStream.Create;
      try
        if option_icon <> nil then
          Icon_SaveToStream(option_icon, mem);
        mem.Position := 0;
        cstr.WriteStream(mem);
      finally
        mem.Free;
      end;
    end;

    cstr.WriteBoolean(option_displayerrors);
    cstr.WriteBoolean(option_writeerrors);
    cstr.WriteBoolean(option_aborterrors);
    errflags := 0;
    if option_variableerrors then
      errflags := errflags or 1;
    if option_argumenterrors then
      errflags := errflags or 2;
    cstr.WriteInteger(errflags);

    if not exe then
    begin
      cstr.WriteString(option_author);
      cstr.WriteString(option_version);
      cstr.WriteReal(Now);
      cstr.WriteString(option_information);
      cstr.WriteInteger(option_version_major);
      cstr.WriteInteger(option_version_minor);
      cstr.WriteInteger(option_version_release);
      cstr.WriteInteger(option_version_build);
      cstr.WriteString(option_version_company);
      cstr.WriteString(option_version_product);
      cstr.WriteString(option_version_copyright);
      cstr.WriteString(option_version_description);
      cstr.WriteReal(lastchanged);
    end;

    str.WriteStreamC(cstr);
  finally
    cstr.Free;
  end;
  Result := True;
end;

function Option_GetLastChanged: TDateTime;
begin
  Result := lastchanged;
end;

procedure Option_SetChanged;
begin
  lastchanged := Now;
  Option_Changed := True;
end;

procedure Option_EditProperties;
begin
  Option_ShowForm;
end;

finalization
  FreeAndNil(option_loadimage);
  FreeAndNil(option_frontimage);
  FreeAndNil(option_backimage);
  FreeAndNil(option_icon);

end.
