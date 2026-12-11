unit Action_Class;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Support_Stream, Library_Actions;

type
  TActionMapFunc = function(id: Integer): Integer;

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
    function GetArgType(n: Integer): Integer;
    function GetValue(n: Integer): string;
    procedure SetValue(n: Integer; val: string);
  public
    isnot: Boolean;
    property argtype[n: Integer]: Integer read GetArgType;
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
    procedure Adjust(dsnd, dspr, dbgr, dpth, dscr, dobj, drm, dfnt, dtl: Integer); overload;
    procedure Adjust(mapSnd, mapSpr, mapBgr, mapPth, mapScr, mapObj, mapRm, mapFnt, mapTl: TActionMapFunc); overload;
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

function CAction.GetArgType(n: Integer): Integer;
begin
  Result := -1;
  if (n >= 0) and (n < 8) then
    Result := argkind[n];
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
  inherited Create;
  Clear;
end;

constructor CAction.Create(lid, aid: Integer);
begin
  inherited Create;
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
  if act = nil then
    Exit;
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
  ver, i, n, v: Integer;
  s: string;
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
  begin
    v := str.ReadInteger;
    if i < 8 then
      argkind[i] := v;
  end;
  FillIn(libid, actid);
  appliesto := str.ReadInteger;
  relative := str.ReadBoolean;
  n := str.ReadInteger;
  for i := 0 to n - 1 do
  begin
    s := str.ReadString;
    if i < 8 then
      fvalue[i] := s;
  end;
  if ver = 440 then
    isnot := str.ReadBoolean
  else
    isnot := (fvalue[7] = '1');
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
  i, val: Integer;
begin
  if appliesto >= 0 then
    appliesto := appliesto + dobj;
  for i := 0 to argnumb - 1 do
  begin
    if i >= 8 then
      Break;
    case argkind[i] of
      ARG_SPRITE:
        begin
          val := MyStrToInt(fvalue[i], -1);
          if val >= 0 then
            fvalue[i] := IntToStr(val + dspr);
        end;
      ARG_SOUND:
        begin
          val := MyStrToInt(fvalue[i], -1);
          if val >= 0 then
            fvalue[i] := IntToStr(val + dsnd);
        end;
      ARG_BACKGROUND:
        begin
          val := MyStrToInt(fvalue[i], -1);
          if val >= 0 then
            fvalue[i] := IntToStr(val + dbgr);
        end;
      ARG_PATH:
        begin
          val := MyStrToInt(fvalue[i], -1);
          if val >= 0 then
            fvalue[i] := IntToStr(val + dpth);
        end;
      ARG_SCRIPT:
        begin
          val := MyStrToInt(fvalue[i], -1);
          if val >= 0 then
            fvalue[i] := IntToStr(val + dscr);
        end;
      ARG_OBJECT:
        begin
          val := MyStrToInt(fvalue[i], -1);
          if val >= 0 then
            fvalue[i] := IntToStr(val + dobj);
        end;
      ARG_ROOM:
        begin
          val := MyStrToInt(fvalue[i], -1);
          if val >= 0 then
            fvalue[i] := IntToStr(val + drm);
        end;
      ARG_FONT:
        begin
          val := MyStrToInt(fvalue[i], -1);
          if val >= 0 then
            fvalue[i] := IntToStr(val + dfnt);
        end;
      ARG_TIMELINE:
        begin
          val := MyStrToInt(fvalue[i], -1);
          if val >= 0 then
            fvalue[i] := IntToStr(val + dtl);
        end;
    end;
  end;
end;

procedure CAction.Adjust(mapSnd, mapSpr, mapBgr, mapPth, mapScr, mapObj, mapRm, mapFnt, mapTl: TActionMapFunc);
var
  i, val: Integer;
begin
  if (appliesto >= 0) and Assigned(mapObj) then
    appliesto := mapObj(appliesto);
  for i := 0 to argnumb - 1 do
  begin
    if i >= 8 then
      Break;
    case argkind[i] of
      ARG_SPRITE:
        if Assigned(mapSpr) then
        begin
          val := MyStrToInt(fvalue[i], -1);
          if val >= 0 then
            fvalue[i] := IntToStr(mapSpr(val));
        end;
      ARG_SOUND:
        if Assigned(mapSnd) then
        begin
          val := MyStrToInt(fvalue[i], -1);
          if val >= 0 then
            fvalue[i] := IntToStr(mapSnd(val));
        end;
      ARG_BACKGROUND:
        if Assigned(mapBgr) then
        begin
          val := MyStrToInt(fvalue[i], -1);
          if val >= 0 then
            fvalue[i] := IntToStr(mapBgr(val));
        end;
      ARG_PATH:
        if Assigned(mapPth) then
        begin
          val := MyStrToInt(fvalue[i], -1);
          if val >= 0 then
            fvalue[i] := IntToStr(mapPth(val));
        end;
      ARG_SCRIPT:
        if Assigned(mapScr) then
        begin
          val := MyStrToInt(fvalue[i], -1);
          if val >= 0 then
            fvalue[i] := IntToStr(mapScr(val));
        end;
      ARG_OBJECT:
        if Assigned(mapObj) then
        begin
          val := MyStrToInt(fvalue[i], -1);
          if val >= 0 then
            fvalue[i] := IntToStr(mapObj(val));
        end;
      ARG_ROOM:
        if Assigned(mapRm) then
        begin
          val := MyStrToInt(fvalue[i], -1);
          if val >= 0 then
            fvalue[i] := IntToStr(mapRm(val));
        end;
      ARG_FONT:
        if Assigned(mapFnt) then
        begin
          val := MyStrToInt(fvalue[i], -1);
          if val >= 0 then
            fvalue[i] := IntToStr(mapFnt(val));
        end;
      ARG_TIMELINE:
        if Assigned(mapTl) then
        begin
          val := MyStrToInt(fvalue[i], -1);
          if val >= 0 then
            fvalue[i] := IntToStr(mapTl(val));
        end;
    end;
  end;
end;

destructor CAction.Destroy;
begin
  inherited Destroy;
end;

end.
