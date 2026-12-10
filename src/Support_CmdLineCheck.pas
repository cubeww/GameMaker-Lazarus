{$mode delphi}{$H+}

unit Support_CmdLineCheck;

interface

uses
  Classes, SysUtils, md5, Support_ButtonDialog;

var
  g_VersionNumber: string;
  g_HashGM: string;
  g_HashYoYo: string;
  g_HashMain: string;
  g_MacAddress: string;
  g_LicenceHash: string;

function ExecPath(s: string): string;
function HashMain(expected, path: string): string;
function HashGM(expected: string): string;
function GetYoYoGamesFilePath(exePath: string): string;
function HashYoYo(expected: string): string;
function PerformGameMakerCheck: boolean;

implementation

function ExecPath(s: string): string;
var
  p: string;
begin
  p := ExtractFileDir(ExtractFileDir(ExtractFileDir(ExtractFileDir(ParamStr(0))))) +
       DirectorySeparator + 'Game Maker License Check';
  Result := p;
end;

function HashMain(expected, path: string): string;
var
  fn: string;
  d: TMDDigest;
begin
  fn := ExpandFileName(path);
  d := MDFile(fn, MD_VERSION_5, 1024);
  Result := MDPrint(d);
end;

function HashGM(expected: string): string;
var
  fn: string;
  d: TMDDigest;
begin
  try
    fn := ExpandFileName(ParamStr(0));
    d := MDFile(fn, MD_VERSION_5, 1024);
    Result := MDPrint(d);
  except
    Result := '';
  end;
end;

function GetYoYoGamesFilePath(exePath: string): string;
begin
  Result := ExtractFileDir(ExtractFileDir(ExtractFileDir(ExtractFileDir(exePath)))) +
            DirectorySeparator + 'YoYo70.tar.gz';
end;

function HashYoYo(expected: string): string;
var
  fn: string;
  d: TMDDigest;
begin
  fn := GetYoYoGamesFilePath(ExpandFileName(ParamStr(0)));
  try
    d := MDFile(fn, MD_VERSION_5, 1024);
    Result := MDPrint(d);
  except
    Result := '';
  end;
end;

function PerformGameMakerCheck: boolean;
var
  i, chk: integer;
  arg, execp, h: string;
begin
  chk := 255;
  execp := '';
  for i := 1 to ParamCount - 1 do
  begin
    arg := ParamStr(i);
    if (Length(arg) > 0) and (arg[1] = '-') then
    begin
      if arg = '-YYExecPath' then
      begin
        h := ExecPath(ParamStr(i + 1));
        execp := ParamStr(i + 1);
      end
      else if arg = '-YYHashMain' then
      begin
        h := HashMain(ParamStr(i + 1), execp);
        g_HashMain := ParamStr(i + 1);
        if h = ParamStr(i + 1) then
          Dec(chk);
      end
      else if arg = '-YYHashGM' then
      begin
        h := HashGM(ParamStr(i + 1));
        g_HashGM := ParamStr(i + 1);
        if h = ParamStr(i + 1) then
          Dec(chk);
      end
      else if arg = '-YYVersionNumber' then
      begin
        g_VersionNumber := ParamStr(i + 1);
      end
      else if arg = '-YYHashYoYo' then
      begin
        h := GetYoYoGamesFilePath(ExpandFileName(ParamStr(0)));
        h := HashYoYo(ParamStr(i + 1));
        g_HashYoYo := ParamStr(i + 1);
        if h = ParamStr(i + 1) then
          Dec(chk);
      end
      else if arg = '-YYMacAddr' then
      begin
        g_MacAddress := ParamStr(i + 1);
      end
      else if arg = '-YYLicence' then
      begin
        g_LicenceHash := ParamStr(i + 1);
      end;
    end;
  end;
  Result := (chk = 252);
end;

end.
