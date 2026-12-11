unit Support_Icon;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Graphics;

type
  PIconDirEntry = ^TIconDirEntry;
  TIconDirEntry = packed record
    bWidth: Byte;
    bHeight: Byte;
    bColorCount: Byte;
    bReserved: Byte;
    wPlanes: Word;
    wBitCount: Word;
    dwBytesInRes: LongWord;
    dwImageOffset: LongWord;
  end;

  PIconDir = ^TIconDir;
  TIconDir = packed record
    idReserved: Word;
    idType: Word;
    idCount: Word;
    idEntries: array[0..0] of TIconDirEntry;
  end;

  PGrpIconDirEntry = ^TGrpIconDirEntry;
  TGrpIconDirEntry = packed record
    bWidth: Byte;
    bHeight: Byte;
    bColorCount: Byte;
    bReserved: Byte;
    wPlanes: Word;
    wBitCount: Word;
    dwBytesInRes: LongWord;
    nID: Word;
  end;

  PGrpIconDir = ^TGrpIconDir;
  TGrpIconDir = packed record
    idReserved: Word;
    idType: Word;
    idCount: Word;
    idEntries: array[0..0] of TGrpIconDirEntry;
  end;

function Icon_IsValid(Data: Pointer; Size: LongWord): Boolean;
function Icon_LoadFromFile(Icon: TIcon; const FileName: string): Boolean;
function Icon_SaveToFile(Icon: TIcon; const FileName: string): Boolean;
function Icon_LoadFromStream(Icon: TIcon; Stream: TStream): Boolean;
function Icon_SaveToStream(Icon: TIcon; Stream: TStream): Boolean;
function Icon_ReplaceStreamInExe(const ExeFileName: string; Stream: TStream;
  const ResName: string = 'MAINICON'): Boolean;
function Icon_ReplaceFileInExe(const ExeFileName, IconFileName: string;
  const ResName: string = 'MAINICON'): Boolean;
function Icon_ReplaceInExe(const ExeFileName: string; Icon: TIcon;
  const ResName: string = 'MAINICON'): Boolean;
function ReplaceExeIcon(const ExeFileName: string; Icon: TIcon): Boolean;

implementation

{$IFDEF MSWINDOWS}
uses
  Windows;
{$ENDIF}

function Icon_IsValid(Data: Pointer; Size: LongWord): Boolean;
var
  Dir: PIconDir;
  Entry: PIconDirEntry;
  i: Integer;
  EndOff: LongWord;
begin
  Result := False;
  if (Data = nil) or (Size < 6) then
    Exit;
  Dir := PIconDir(Data);
  // Reject MZ executables or invalid headers
  if (Dir^.idReserved = 77) and (Dir^.idType = 90) then
    Exit;
  if Size < LongWord(6 + 16 * Integer(Dir^.idCount)) then
    Exit;
  for i := 0 to Integer(Dir^.idCount) - 1 do
  begin
    Entry := PIconDirEntry(PByte(Data) + 6 + i * SizeOf(TIconDirEntry));
    EndOff := Entry^.dwBytesInRes + Entry^.dwImageOffset;
    if (EndOff < Entry^.dwImageOffset) or (EndOff > Size) then
      Exit;
  end;
  Result := True;
end;

function Icon_LoadFromFile(Icon: TIcon; const FileName: string): Boolean;
begin
  Result := False;
  if (Icon = nil) or (not FileExists(FileName)) then
    Exit;
  try
    Icon.LoadFromFile(FileName);
    Result := True;
  except
    Result := False;
  end;
end;

function Icon_SaveToFile(Icon: TIcon; const FileName: string): Boolean;
begin
  Result := False;
  if Icon = nil then
    Exit;
  try
    Icon.SaveToFile(FileName);
    Result := True;
  except
    Result := False;
  end;
end;

function Icon_LoadFromStream(Icon: TIcon; Stream: TStream): Boolean;
begin
  Result := False;
  if (Icon = nil) or (Stream = nil) then
    Exit;
  try
    Icon.LoadFromStream(Stream);
    Result := True;
  except
    Result := False;
  end;
end;

function Icon_SaveToStream(Icon: TIcon; Stream: TStream): Boolean;
begin
  Result := False;
  if (Icon = nil) or (Stream = nil) then
    Exit;
  try
    Icon.SaveToStream(Stream);
    Result := True;
  except
    Result := False;
  end;
end;

{$IFDEF MSWINDOWS}
function EnumResLangCallback(hModule: HMODULE; lpszType: LPCWSTR;
  lpszName: LPCWSTR; wIDLanguage: WORD; lParam: LONG_PTR): WINBOOL; stdcall;
begin
  PWord(lParam)^ := wIDLanguage;
  Result := False;
end;

function GetResourceLanguage(hModule: HMODULE; lpType, lpName: PWideChar;
  out Lang: Word): Boolean;
begin
  Lang := 0;
  EnumResourceLanguagesW(hModule, lpType, lpName, @EnumResLangCallback, LONG_PTR(@Lang));
  Result := True;
end;

function Icon_ReplaceStreamInExe(const ExeFileName: string; Stream: TStream;
  const ResName: string): Boolean;
const
  LANG_EN_US = $0409;
var
  IconBuf: PByte;
  IconSize: LongWord;
  IconDir: PIconDir;
  IconEntry: PIconDirEntry;
  wExeName, wResName: UnicodeString;
  hUpdate: THandle;
  hMod: HMODULE;
  hResInfo: HRSRC;
  hResData: HGLOBAL;
  OldGroup: PGrpIconDir;
  OldEntry: PGrpIconDirEntry;
  NewGroup: PGrpIconDir;
  NewEntry: PGrpIconDirEntry;
  NewGroupSize: LongWord;
  Lang: Word;
  i: Integer;
  Ok: Boolean;
begin
  Result := False;
  if (Stream = nil) or (not FileExists(ExeFileName)) then
    Exit;

  IconSize := LongWord(Stream.Size);
  if IconSize < 6 then
    Exit;

  GetMem(IconBuf, IconSize);
  try
    Stream.Position := 0;
    Stream.ReadBuffer(IconBuf^, IconSize);
    if not Icon_IsValid(IconBuf, IconSize) then
      Exit;

    IconDir := PIconDir(IconBuf);
    wExeName := UnicodeString(ExeFileName);
    wResName := UnicodeString(ResName);

    hUpdate := BeginUpdateResourceW(PWideChar(wExeName), False);
    if hUpdate = 0 then
      Exit;

    Ok := False;
    hMod := LoadLibraryExW(PWideChar(wExeName), 0, LOAD_LIBRARY_AS_DATAFILE);
    NewGroup := nil;
    try
      if hMod <> 0 then
      begin
        hResInfo := FindResourceW(hMod, PWideChar(wResName), PWideChar(RT_GROUP_ICON));
        if hResInfo <> 0 then
        begin
          hResData := LoadResource(hMod, hResInfo);
          if hResData <> 0 then
          begin
            OldGroup := PGrpIconDir(LockResource(hResData));
            if (OldGroup <> nil) and
               GetResourceLanguage(hMod, PWideChar(RT_GROUP_ICON), PWideChar(wResName), Lang) and
               UpdateResourceW(hUpdate, PWideChar(RT_GROUP_ICON), PWideChar(wResName), Lang, nil, 0) then
            begin
              Ok := True;
              // Remove old RT_ICON entries
              for i := 0 to Integer(OldGroup^.idCount) - 1 do
              begin
                OldEntry := PGrpIconDirEntry(PByte(OldGroup) + 6 + i * SizeOf(TGrpIconDirEntry));
                if not (GetResourceLanguage(hMod, PWideChar(RT_ICON), PWideChar(PtrUInt(OldEntry^.nID)), Lang) and
                        UpdateResourceW(hUpdate, PWideChar(RT_ICON), PWideChar(PtrUInt(OldEntry^.nID)), Lang, nil, 0)) then
                begin
                  Ok := False;
                  Break;
                end;
              end;

              if Ok then
              begin
                NewGroupSize := LongWord(6 + Integer(IconDir^.idCount) * SizeOf(TGrpIconDirEntry));
                GetMem(NewGroup, NewGroupSize);
                NewGroup^.idReserved := OldGroup^.idReserved;
                NewGroup^.idType := OldGroup^.idType;
                NewGroup^.idCount := IconDir^.idCount;

                for i := 0 to Integer(IconDir^.idCount) - 1 do
                begin
                  IconEntry := PIconDirEntry(IconBuf + 6 + i * SizeOf(TIconDirEntry));
                  NewEntry := PGrpIconDirEntry(PByte(NewGroup) + 6 + i * SizeOf(TGrpIconDirEntry));
                  NewEntry^.bWidth := IconEntry^.bWidth;
                  NewEntry^.bHeight := IconEntry^.bHeight;
                  NewEntry^.bColorCount := IconEntry^.bColorCount;
                  NewEntry^.bReserved := IconEntry^.bReserved;
                  NewEntry^.wPlanes := IconEntry^.wPlanes;
                  NewEntry^.wBitCount := IconEntry^.wBitCount;
                  NewEntry^.dwBytesInRes := IconEntry^.dwBytesInRes;
                  NewEntry^.nID := Word(i + 1);
                end;

                for i := 0 to Integer(IconDir^.idCount) - 1 do
                begin
                  IconEntry := PIconDirEntry(IconBuf + 6 + i * SizeOf(TIconDirEntry));
                  NewEntry := PGrpIconDirEntry(PByte(NewGroup) + 6 + i * SizeOf(TGrpIconDirEntry));
                  if not UpdateResourceW(
                    hUpdate,
                    PWideChar(RT_ICON),
                    PWideChar(PtrUInt(NewEntry^.nID)),
                    LANG_EN_US,
                    IconBuf + IconEntry^.dwImageOffset,
                    IconEntry^.dwBytesInRes) then
                  begin
                    Ok := False;
                    Break;
                  end;
                end;

                if Ok then
                  Ok := UpdateResourceW(
                    hUpdate,
                    PWideChar(RT_GROUP_ICON),
                    PWideChar(wResName),
                    LANG_EN_US,
                    NewGroup,
                    NewGroupSize);
              end;
            end;
          end;
        end;
        // Free module before EndUpdateResourceW so file is unlocked
        FreeLibrary(hMod);
        hMod := 0;
      end;
    finally
      if NewGroup <> nil then
        FreeMem(NewGroup);
      if hMod <> 0 then
        FreeLibrary(hMod);
    end;

    if Ok then
      Result := EndUpdateResourceW(hUpdate, False)
    else
      EndUpdateResourceW(hUpdate, True);
  finally
    FreeMem(IconBuf);
  end;
end;
{$ELSE}
function Icon_ReplaceStreamInExe(const ExeFileName: string; Stream: TStream;
  const ResName: string): Boolean;
begin
  Result := False;
end;
{$ENDIF}

function Icon_ReplaceFileInExe(const ExeFileName, IconFileName: string;
  const ResName: string): Boolean;
var
  ms: TMemoryStream;
begin
  Result := False;
  if not FileExists(IconFileName) then
    Exit;
  ms := TMemoryStream.Create;
  try
    ms.LoadFromFile(IconFileName);
    Result := Icon_ReplaceStreamInExe(ExeFileName, ms, ResName);
  finally
    ms.Free;
  end;
end;

function Icon_ReplaceInExe(const ExeFileName: string; Icon: TIcon;
  const ResName: string): Boolean;
var
  ms: TMemoryStream;
begin
  Result := False;
  if Icon = nil then
    Exit;
  ms := TMemoryStream.Create;
  try
    Icon.SaveToStream(ms);
    Result := Icon_ReplaceStreamInExe(ExeFileName, ms, ResName);
  finally
    ms.Free;
  end;
end;

function ReplaceExeIcon(const ExeFileName: string; Icon: TIcon): Boolean;
begin
  Result := Icon_ReplaceInExe(ExeFileName, Icon, 'MAINICON');
end;

end.
