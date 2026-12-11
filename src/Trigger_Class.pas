unit Trigger_Class;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Support_Stream;

type
  CTrigger = class(TObject)
  public
    name: string;
    condition: string;
    constant: string;
    kind: Integer;
    constructor Create;
    destructor Destroy; override;
    procedure Clear;
    procedure Assign(tr: CTrigger);
    function LoadFromStream(str: CStream): Boolean;
    function SaveToStream(str: CStream): Boolean;
  end;

implementation

constructor CTrigger.Create;
begin
  inherited Create;
  Clear;
end;

procedure CTrigger.Clear;
begin
  name := '';
  condition := '';
  kind := 0;
  constant := '';
end;

procedure CTrigger.Assign(tr: CTrigger);
begin
  Clear;
  if tr = nil then
    Exit;
  name := tr.name;
  condition := tr.condition;
  kind := tr.kind;
  constant := tr.constant;
end;

function CTrigger.LoadFromStream(str: CStream): Boolean;
begin
  Result := False;
  Clear;
  if str.ReadInteger <> 800 then
    Exit;
  name := str.ReadString;
  condition := str.ReadString;
  kind := str.ReadInteger;
  constant := str.ReadString;
  Result := True;
end;

function CTrigger.SaveToStream(str: CStream): Boolean;
begin
  str.WriteInteger(800);
  str.WriteString(name);
  str.WriteString(condition);
  str.WriteInteger(kind);
  str.WriteString(constant);
  Result := True;
end;

destructor CTrigger.Destroy;
begin
  Clear;
  inherited Destroy;
end;

end.
