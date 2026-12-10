unit Action_Class;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Support_Stream, Library_Actions;

type
  CAction = class(TObject)
  public
    libid: Integer;
    actid: Integer;
    kind: Integer;
    allowrelative: Boolean;
    isquestion: Boolean;
    canapplyto: Boolean;
    exectype: Integer;
    execinfo: string;
    code: string;
    argnumb: Integer;
    argkind: array[0..7] of Integer;
    appliesto: Integer;
    relative: Boolean;
  private
    fvalue: array[0..7] of string;
    function GetValue(n: Integer): string;
    procedure SetValue(n: Integer; val: string);
  public
    isnot: Boolean;
    property value[n: Integer]: string read GetValue write SetValue;
    function GetDefinition: CActionDefinition;
    procedure FillIn(lid, aid: Integer);
    constructor Create; overload;
    constructor Create(lid, aid: Integer); overload;
    destructor Destroy; override;
    procedure Clear;
    procedure Assign(act: CAction);
    function LoadFromStream(str: CStream): Boolean;
    function SaveToStream(str: CStream): Boolean;
    procedure Adjust(dsnd, dspr, dbgr, dpth, dscr, dobj, drm, dfnt, dtl: Integer);
  end;

implementation

uses
  Library_Main;

function MyStrToInt(str: string; def: Integer): Integer;
begin
  if str = '' then
    Result := def
  else
  begin
    try
      Result := StrToInt(str);
    except
      Result := def;
    end;
  end;
end;

function CAction.GetValue(n: Integer): string;
begin
  Result := '';
  if (n >= 0) and (n < 8) then
    Result := fvalue[n];
end;

procedure CAction.SetValue(n: Integer; val: string);
begin
  if (n >= 0) and (n < 8) then
    fvalue[n] := val;
end;

function CAction.GetDefinition: CActionDefinition;
begin
  Result := Library_FindAction(libid, actid);
end;

procedure CAction.FillIn(lid, aid: Integer);
var
  def: CActionDefinition;
  i: Integer;
begin
  libid := lid;
  actid := aid;
  def := GetDefinition;
  if def <> nil then
  begin
    kind := def.kind;
    allowrelative := def.relative;
    isquestion := def.isquestion;
    canapplyto := def.applyto;
    exectype := def.exectype;
    execinfo := def.execinfo;
    code := def.code;
    argnumb := def.argnumb;
    for i := 0 to 7 do
      argkind[i] := def.ArgumentKind[i];
  end;
end;

constructor CAction.Create;
begin
  Clear;
end;

constructor CAction.Create(lid, aid: Integer);
begin
  FillIn(lid, aid);
  Clear;
end;

procedure CAction.Clear;
var
  def: CActionDefinition;
  i: Integer;
begin
  appliesto := -1;
  relative := False;
  isnot := False;
  def := GetDefinition;
  if def <> nil then
  begin
    for i := 0 to 7 do
      fvalue[i] := def.ArgumentDefault[i];
  end
  else
  begin
    for i := 0 to 7 do
      fvalue[i] := '0';
  end;
end;

procedure CAction.Assign(act: CAction);
var
  i: Integer;
begin
  Clear;
  libid := act.libid;
  actid := act.actid;
  kind := act.kind;
  allowrelative := act.allowrelative;
  isquestion := act.isquestion;
  canapplyto := act.canapplyto;
  exectype := act.exectype;
  execinfo := act.execinfo;
  code := act.code;
  argnumb := act.argnumb;
  for i := 0 to 7 do
    argkind[i] := act.argkind[i];
  appliesto := act.appliesto;
  relative := act.relative;
  isnot := act.isnot;
  for i := 0 to 7 do
    fvalue[i] := act.fvalue[i];
end;

function CAction.LoadFromStream(str: CStream): Boolean;
var
  ver, i, n: Integer;
begin
  Result := False;
  Clear;
  ver := str.ReadInteger;
  if ver <> 440 then
    Exit;
  libid := str.ReadInteger;
  actid := str.ReadInteger;
  kind := str.ReadInteger;
  allowrelative := str.ReadBoolean;
  isquestion := str.ReadBoolean;
  canapplyto := str.ReadBoolean;
  exectype := str.ReadInteger;
  execinfo := str.ReadString;
  code := str.ReadString;
  argnumb := str.ReadInteger;
  n := str.ReadInteger;
  for i := 0 to n - 1 do
    argkind[i] := str.ReadInteger;
  FillIn(libid, actid);
  appliesto := str.ReadInteger;
  relative := str.ReadBoolean;
  n := str.ReadInteger;
  for i := 0 to n - 1 do
    fvalue[i] := str.ReadString;
  isnot := str.ReadBoolean;
  Result := True;
end;

function CAction.SaveToStream(str: CStream): Boolean;
var
  i: Integer;
begin
  FillIn(libid, actid);
  str.WriteInteger(440);
  str.WriteInteger(libid);
  str.WriteInteger(actid);
  str.WriteInteger(kind);
  str.WriteBoolean(allowrelative);
  str.WriteBoolean(isquestion);
  str.WriteBoolean(canapplyto);
  str.WriteInteger(exectype);
  str.WriteString(execinfo);
  str.WriteString(code);
  str.WriteInteger(argnumb);
  str.WriteInteger(8);
  for i := 0 to 7 do
    str.WriteInteger(argkind[i]);
  str.WriteInteger(appliesto);
  str.WriteBoolean(relative);
  str.WriteInteger(8);
  for i := 0 to 7 do
    str.WriteString(fvalue[i]);
  str.WriteBoolean(isnot);
  Result := True;
end;

procedure CAction.Adjust(dsnd, dspr, dbgr, dpth, dscr, dobj, drm, dfnt, dtl: Integer);
var
  i: Integer;
begin
  if appliesto >= 0 then
    appliesto := appliesto + dobj;
  for i := 0 to argnumb - 1 do
  begin
    case argkind[i] of
      ARG_SPRITE:
        if MyStrToInt(fvalue[i], -1) >= 0 then
          fvalue[i] := IntToStr(MyStrToInt(fvalue[i], -1) + dspr);
      ARG_SOUND:
        if MyStrToInt(fvalue[i], -1) >= 0 then
          fvalue[i] := IntToStr(MyStrToInt(fvalue[i], -1) + dsnd);
      ARG_BACKGROUND:
        if MyStrToInt(fvalue[i], -1) >= 0 then
          fvalue[i] := IntToStr(MyStrToInt(fvalue[i], -1) + dbgr);
      ARG_PATH:
        if MyStrToInt(fvalue[i], -1) >= 0 then
          fvalue[i] := IntToStr(MyStrToInt(fvalue[i], -1) + dpth);
      ARG_SCRIPT:
        if MyStrToInt(fvalue[i], -1) >= 0 then
          fvalue[i] := IntToStr(MyStrToInt(fvalue[i], -1) + dscr);
      ARG_OBJECT:
        if MyStrToInt(fvalue[i], -1) >= 0 then
          fvalue[i] := IntToStr(MyStrToInt(fvalue[i], -1) + dobj);
      ARG_ROOM:
        if MyStrToInt(fvalue[i], -1) >= 0 then
          fvalue[i] := IntToStr(MyStrToInt(fvalue[i], -1) + drm);
      ARG_FONT:
        if MyStrToInt(fvalue[i], -1) >= 0 then
          fvalue[i] := IntToStr(MyStrToInt(fvalue[i], -1) + dfnt);
      ARG_TIMELINE:
        if MyStrToInt(fvalue[i], -1) >= 0 then
          fvalue[i] := IntToStr(MyStrToInt(fvalue[i], -1) + dtl);
    end;
  end;
end;

destructor CAction.Destroy;
begin
  inherited Destroy;
end;

end.
