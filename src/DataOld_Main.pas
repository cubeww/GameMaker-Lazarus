unit DataOld_Main;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Support_Stream;

function DataFile_Skip(str: CStream): Boolean;

implementation

function SkipFile(str: CStream): Boolean;
var
  mem: TMemoryStream;
begin
  Result := False;
  if str.ReadInteger <> 440 then
    Exit;
  str.ReadString;
  if str.ReadBoolean then
  begin
    mem := str.ReadStreamC;
    mem.Free;
  end;
  str.ReadInteger;
  str.ReadBoolean;
  str.ReadBoolean;
  str.ReadBoolean;
  Result := True;
end;

function DataFile_Skip(str: CStream): Boolean;
var
  n, i: Integer;
begin
  Result := False;
  if str.ReadInteger <> 440 then
    Exit;
  n := str.ReadInteger;
  for i := 0 to n - 1 do
  begin
    if str.ReadBoolean then
    begin
      str.ReadString;
      if not SkipFile(str) then
        Exit;
    end;
  end;
  Result := True;
end;

end.
