unit Script_Class;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Support_Stream;

type
  CScript = class(TObject)
  public
    script: string;
    constructor Create;
    destructor Destroy; override;
    procedure Clear;
    procedure Assign(scr: CScript);
    function LoadFromStream(str: CStream): Boolean;
    function SaveToStream(str: CStream; exe: Boolean): Boolean;
  end;

implementation

constructor CScript.Create;
begin
  Clear;
end;

procedure CScript.Clear;
begin
  script := '';
end;

procedure CScript.Assign(scr: CScript);
begin
  Clear;
  if scr <> nil then
    script := scr.script;
end;

function CScript.LoadFromStream(str: CStream): Boolean;
begin
  Result := False;
  Clear;
  if str.ReadInteger <> 400 then
    Exit;
  script := str.ReadString;
  Result := True;
end;

function CScript.SaveToStream(str: CStream; exe: Boolean): Boolean;
var
  cstr: CStream;
begin
  str.WriteInteger(400);
  if exe then
  begin
    cstr := CStream.Create;
    cstr.WriteString(script);
    cstr.Encrypt(12345);
    str.WriteStreamC(cstr);
    cstr.Free;
  end
  else
  begin
    str.WriteString(script);
  end;
  Result := True;
end;

destructor CScript.Destroy;
begin
  Clear;
  inherited Destroy;
end;

end.
