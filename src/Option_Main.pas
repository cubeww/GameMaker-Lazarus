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
  option_sync: Boolean = False;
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
  option_author: string = '';
  option_version: string = '100';
  option_lastchanged: TDateTime;
  option_information: string = '';
  option_const_numb: Integer = 0;
  option_const_name: array of string;
  option_const_val: array of string;
  option_version_major: Integer = 1;
  option_version_minor: Integer = 0;
  option_version_release: Integer = 0;
  option_version_build: Integer = 0;
  option_version_company: string = '';
  option_version_product: string = '';
  option_version_copyright: string = '';
  option_version_description: string = '';
  Option_Changed: Boolean;

procedure Option_Init;
function Option_Load(str: CStream): Boolean;
function Option_Merge(str: CStream): Boolean;
function Option_Save(str: CStream; exe: Boolean): Boolean;
procedure Option_EditProperties;

implementation

uses
  Forms, base64,
  Support_Bitmap24, Support_File,
  DataNew_Class, DataNew_Main,
  Option_Form;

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
  option_sync := False;
  option_screenkey := True;
  option_helpkey := True;
  option_quitkey := True;
  option_savekey := True;
  option_screenshotkey := True;
  option_closeesc := True;
  option_priority := 0;
  option_showprogress := 1;
  option_hasloadimage := False;
  if option_loadimage <> nil then
    option_loadimage.Free;
  option_loadimage := nil;
  if option_frontimage <> nil then
    option_frontimage.Free;
  option_frontimage := nil;
  if option_backimage <> nil then
    option_backimage.Free;
  option_backimage := nil;
  option_loadtransparent := False;
  option_loadalpha := 255;
  option_scaleprogress := True;
  if option_icon = nil then
    option_icon := TIcon.Create;
  option_icon.Assign(OptionForm.DefaultGameIcon.Picture.Icon);
  option_displayerrors := True;
  option_writeerrors := False;
  option_aborterrors := False;
  option_variableerrors := False;
  option_author := '';
  option_version := '100';
  option_lastchanged := Now;
  option_information := '';
  option_const_numb := 0;
  SetLength(option_const_name, 0);
  SetLength(option_const_val, 0);
  option_version_major := 1;
  option_version_minor := 0;
  option_version_release := 0;
  option_version_build := 0;
  option_version_company := '';
  option_version_product := '';
  option_version_copyright := '';
  option_version_description := '';
  Option_Changed := False;
end;

function Option_Load(str: CStream): Boolean;
var
  ver, i, n, ek: Integer;
  ow, rm: Boolean;
  mem: TMemoryStream;
  ss: TStringStream;
  b64dec: TBase64DecodingStream;
  s: string;
  df: CDataFile;
  ind: array[0..10000] of Integer;
begin
  Result := False;
  Option_Init;
  ver := str.ReadInteger;
  if (ver < 500) or (ver > 702) then
    Exit;

  option_fullscreen := str.ReadBoolean;
  if ver >= 600 then
    option_interpolate := str.ReadBoolean;
  option_noborder := str.ReadBoolean;
  option_showcursor := str.ReadBoolean;
  option_scale := str.ReadInteger;
  if ver >= 540 then
    option_sizeable := str.ReadBoolean;
  if ver >= 540 then
    option_stayontop := str.ReadBoolean;
  if ver >= 540 then
    option_windowcolor := str.ReadInteger;
  if ver < 540 then
  begin
    str.ReadInteger;
    str.ReadBoolean;
  end;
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
    option_frequency := 0;
  if ver < 540 then
  begin
    str.ReadBoolean;
    str.ReadBoolean;
  end;
  option_nobuttons := str.ReadBoolean;
  if ver >= 542 then
    option_sync := str.ReadBoolean;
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
    option_backimage := Bitmap24_LoadFromStream(str);
    option_frontimage := Bitmap24_LoadFromStream(str);
  end;
  option_hasloadimage := str.ReadBoolean;
  if option_hasloadimage then
    option_loadimage := Bitmap24_LoadFromStream(str);
  if ver >= 510 then
  begin
    option_loadtransparent := str.ReadBoolean;
    option_loadalpha := str.ReadInteger;
    option_scaleprogress := str.ReadBoolean;
  end;
  mem := str.ReadStream;
  option_icon.LoadFromStream(mem);
  mem.Free;
  option_displayerrors := str.ReadBoolean;
  option_writeerrors := str.ReadBoolean;
  option_aborterrors := str.ReadBoolean;
  option_variableerrors := str.ReadBoolean;
  option_author := str.ReadString;
  if ver >= 700 then
    option_version := str.ReadString
  else
    option_version := IntToStr(str.ReadInteger);
  option_lastchanged := str.ReadReal;
  option_information := str.ReadString;

  if ver >= 530 then
  begin
    option_icon_path := '';
    option_const_numb := str.ReadInteger;
    SetLength(option_const_name, option_const_numb);
    SetLength(option_const_val, option_const_numb);
    for i := 0 to option_const_numb - 1 do
    begin
      s := str.ReadString;
      if s = '$$$MacIcon$$$' then
      begin
        s := str.ReadString;
        ss := TStringStream.Create(s);
        b64dec := TBase64DecodingStream.Create(ss);
        mem := TMemoryStream.Create;
        mem.CopyFrom(b64dec, b64dec.Size);
        option_icon_path := File_TempFile('.icns');
        mem.Position := 0;
        mem.SaveToFile(option_icon_path);
        mem.Free;
        b64dec.Free;
        ss.Free;
        try
          OptionForm.GameIcon.Picture.LoadFromFile(option_icon_path);
        except
        end;
      end
      else
      begin
        option_const_name[i] := s;
        option_const_val[i] := str.ReadString;
      end;
    end;
    if option_icon_path <> '' then
      Dec(option_const_numb);
  end;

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

function Option_Merge(str: CStream): Boolean;
var
  ver, i, j, n, ek: Integer;
  ow, rm: Boolean;
  cname, cval: string;
  bmp: TBitmap;
  mem: TMemoryStream;
  df: CDataFile;
  ind: array[0..10000] of Integer;
begin
  Result := False;
  ver := str.ReadInteger;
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
  str.ReadBoolean;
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
    bmp := Bitmap24_LoadFromStream(str);
    bmp.Free;
    bmp := Bitmap24_LoadFromStream(str);
    bmp.Free;
  end;
  if str.ReadBoolean then
  begin
    bmp := Bitmap24_LoadFromStream(str);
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
    for j := 0 to option_const_numb - 1 do
      if cname = option_const_name[j] then
        cname := '';
    if cname <> '' then
    begin
      Inc(option_const_numb);
      SetLength(option_const_name, option_const_numb);
      SetLength(option_const_val, option_const_numb);
      option_const_name[option_const_numb - 1] := cname;
      option_const_val[option_const_numb - 1] := cval;
    end;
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
  mem: TMemoryStream;
  ss: TStringStream;
  b64enc: TBase64EncodingStream;
  n, i: Integer;
begin
  str.WriteInteger(702);
  str.WriteBoolean(option_fullscreen);
  str.WriteBoolean(option_interpolate);
  str.WriteBoolean(option_noborder);
  str.WriteBoolean(option_showcursor);
  str.WriteInteger(option_scale);
  str.WriteBoolean(option_sizeable);
  str.WriteBoolean(option_stayontop);
  str.WriteInteger(option_windowcolor);
  str.WriteBoolean(option_changeresolution);
  str.WriteInteger(option_colordepth);
  str.WriteInteger(option_resolution);
  str.WriteInteger(option_frequency);
  str.WriteBoolean(option_nobuttons);
  str.WriteBoolean(option_sync);
  str.WriteBoolean(option_screenkey);
  str.WriteBoolean(option_helpkey);
  str.WriteBoolean(option_quitkey);
  str.WriteBoolean(option_savekey);
  str.WriteBoolean(option_screenshotkey);
  str.WriteBoolean(option_closeesc);
  str.WriteInteger(option_priority);
  str.WriteBoolean(option_freeze);

  if exe then
  begin
    str.WriteBoolean(option_showprogress > 0);
    if option_showprogress = 1 then
    begin
      str.WriteBitmap(OptionForm.DefaultBackImage.Picture.Bitmap);
      str.WriteBitmap(OptionForm.DefaultFrontImage.Picture.Bitmap);
    end;
    if option_showprogress = 2 then
    begin
      str.WriteBitmap(option_backimage);
      str.WriteBitmap(option_frontimage);
    end;
    if option_hasloadimage then
      str.WriteBitmap(option_loadimage)
    else
      str.WriteBitmap(OptionForm.DefaultLoadImage.Picture.Bitmap);
  end
  else
  begin
    str.WriteInteger(option_showprogress);
    if option_showprogress = 2 then
      Bitmap24_SaveToStream(option_backimage, str);
    if option_showprogress = 2 then
      Bitmap24_SaveToStream(option_frontimage, str);
    str.WriteBoolean(option_hasloadimage);
    if option_hasloadimage then
      Bitmap24_SaveToStream(option_loadimage, str);
  end;

  str.WriteBoolean(option_loadtransparent);
  str.WriteInteger(option_loadalpha);
  str.WriteBoolean(option_scaleprogress);

  if not exe then
  begin
    mem := TMemoryStream.Create;
    {$IFDEF DARWIN}
    mem.LoadFromFile(ExtractFilePath(Application.ExeName) + '../Resources/OptionIcon.ico');
    {$ELSE}
    if FileExists(ExtractFilePath(Application.ExeName) + 'OptionIcon.ico') then
      mem.LoadFromFile(ExtractFilePath(Application.ExeName) + 'OptionIcon.ico')
    else if option_icon <> nil then
      option_icon.SaveToStream(mem);
    {$ENDIF}
    str.WriteStream(mem);
    mem.Free;
  end;

  str.WriteBoolean(option_displayerrors);
  str.WriteBoolean(option_writeerrors);
  str.WriteBoolean(option_aborterrors);
  str.WriteBoolean(option_variableerrors);

  if not exe then
  begin
    str.WriteString(option_author);
    str.WriteString(option_version);
    str.WriteReal(Now);
    str.WriteString(option_information);
  end;

  n := option_const_numb;
  if (not exe) and (option_icon_path <> '') and FileExists(option_icon_path) then
    Inc(n);
  str.WriteInteger(n);
  for i := 0 to option_const_numb - 1 do
  begin
    str.WriteString(option_const_name[i]);
    str.WriteString(option_const_val[i]);
  end;
  if (not exe) and (option_icon_path <> '') and FileExists(option_icon_path) then
  begin
    ss := TStringStream.Create('');
    b64enc := TBase64EncodingStream.Create(ss);
    mem := TMemoryStream.Create;
    mem.LoadFromFile(option_icon_path);
    mem.SaveToStream(b64enc);
    str.WriteString('$$$MacIcon$$$');
    ss.Position := 0;
    str.WriteString(ss.DataString);
    mem.Free;
    b64enc.Free;
    ss.Free;
  end;

  if not exe then
  begin
    str.WriteInteger(option_version_major);
    str.WriteInteger(option_version_minor);
    str.WriteInteger(option_version_release);
    str.WriteInteger(option_version_build);
    str.WriteString(option_version_company);
    str.WriteString(option_version_product);
    str.WriteString(option_version_copyright);
    str.WriteString(option_version_description);
  end;

  Result := True;
end;

procedure Option_EditProperties;
begin
  Option_ShowForm;
end;

end.
