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
    function SaveToStream(str: CStream; exe: Boolean = False): Boolean;
  end;

implementation

constructor CScript.Create;
begin
  inherited Create;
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
var
  ver: Integer;
begin
  Result := False;
  Clear;
  ver := str.ReadInteger;
  if (ver <> 400) and (ver <> 800) then
    Exit;
  script := str.ReadString;
  Result := True;
end;

function CScript.SaveToStream(str: CStream; exe: Boolean): Boolean;
begin
  str.WriteInteger(800);
  str.WriteString(script);
  Result := True;
end;

destructor CScript.Destroy;
begin
  Clear;
  inherited Destroy;
end;

end.
