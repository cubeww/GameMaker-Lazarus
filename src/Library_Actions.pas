unit Library_Actions;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Graphics, Controls, ImgList, Support_Stream;

const
  ACT_NORMAL      = 0;
  ACT_BEGIN       = 1;
  ACT_END         = 2;
  ACT_ELSE        = 3;
  ACT_EXIT        = 4;
  ACT_REPEAT      = 5;
  ACT_VARIABLE    = 6;
  ACT_CODE        = 7;
  ACT_PLACEHOLDER = 8;
  ACT_SEPARATOR   = 9;
  ACT_LABEL       = 10;

  INT_NORMAL = 0;
  INT_NONE   = 1;
  INT_ARROWS = 2;
  INT_CODE   = 5;
  INT_TEXT   = 6;

  EXEC_NONE     = 0;
  EXEC_FUNCTION = 1;
  EXEC_CODE     = 2;

  ARG_EXPR       = 0;
  ARG_STRING     = 1;
  ARG_BOTH       = 2;
  ARG_BOOL       = 3;
  ARG_MENU       = 4;
  ARG_SPRITE     = 5;
  ARG_SOUND      = 6;
  ARG_BACKGROUND = 7;
  ARG_PATH       = 8;
  ARG_SCRIPT     = 9;
  ARG_OBJECT     = 10;
  ARG_ROOM       = 11;
  ARG_FONT       = 12;
  ARG_COLOR      = 13;
  ARG_TIMELINE   = 14;
  ARG_FONTSTR    = 15;

type
  CActionDefinition = class(TObject)
  public
    name: string;
    id: Integer;
    image: TBitmap;
    imagelist: TImageList;
    imageindex: Integer;
    hidden: Boolean;
    advanced: Boolean;
    registered: Boolean;
    description: string;
    listtext: string;
    hinttext: string;
    kind: Integer;
    interfacekind: Integer;
    isquestion: Boolean;
    applyto: Boolean;
    relative: Boolean;
    argnumb: Integer;
  private
    fargname: array[0..7] of string;
    fargkind: array[0..7] of Integer;
    fargdefault: array[0..7] of string;
    fargmenu: array[0..7] of string;
    function GetArgumentName(n: Integer): string;
    function GetArgumentKind(n: Integer): Integer;
    function GetArgumentDefault(n: Integer): string;
    function GetArgumentMenu(n: Integer): string;
  public
    exectype: Integer;
    execinfo: string;
    code: string;
    property ArgumentName[n: Integer]: string read GetArgumentName;
    property ArgumentKind[n: Integer]: Integer read GetArgumentKind;
    property ArgumentDefault[n: Integer]: string read GetArgumentDefault;
    property ArgumentMenu[n: Integer]: string read GetArgumentMenu;
    constructor Create(aid: Integer);
    destructor Destroy; override;
    procedure Clear;
    function LoadFromStream(str: CStream): Boolean;
    procedure FreeImage;
  end;

implementation

function CActionDefinition.GetArgumentName(n: Integer): string;
begin
  Result := fargname[n];
end;

function CActionDefinition.GetArgumentKind(n: Integer): Integer;
begin
  Result := fargkind[n];
end;

function CActionDefinition.GetArgumentDefault(n: Integer): string;
begin
  Result := fargdefault[n];
end;

function CActionDefinition.GetArgumentMenu(n: Integer): string;
begin
  Result := fargmenu[n];
end;

constructor CActionDefinition.Create(aid: Integer);
begin
  inherited Create;
  image := nil;
  Clear;
  id := aid;
  name := 'Action ' + IntToStr(id);
end;

procedure CActionDefinition.Clear;
var
  i: Integer;
begin
  name := '';
  id := 0;
  FreeAndNil(image);
  image := TBitmap.Create;
  image.Transparent := True;
  image.Width := 32;
  image.Height := 32;
  imagelist := nil;
  imageindex := -1;
  hidden := False;
  advanced := False;
  registered := False;
  description := '';
  listtext := '';
  hinttext := '';
  kind := ACT_NORMAL;
  interfacekind := INT_NORMAL;
  isquestion := False;
  applyto := True;
  relative := True;
  argnumb := 0;
  for i := 0 to 7 do
  begin
    fargname[i] := 'Argument ' + IntToStr(i + 1) + ':';
    fargkind[i] := ARG_EXPR;
    fargdefault[i] := '0';
    fargmenu[i] := 'item 1|item 2';
  end;
  exectype := EXEC_NONE;
  execinfo := '';
  code := '';
end;

function CActionDefinition.LoadFromStream(str: CStream): Boolean;
var
  ver, i, n: Integer;
  mem: TMemoryStream;
  s1, s2, s3: string;
  k: Integer;
begin
  Result := False;
  Clear;
  ver := str.ReadInteger;
  if (ver < 500) or (ver > 520) then
    Exit;
  name := str.ReadString;
  id := str.ReadInteger;
  mem := str.ReadStream;
  try
    mem.Position := 0;
    if mem.Size > 0 then
      image.LoadFromStream(mem);
  finally
    mem.Free;
  end;
  hidden := str.ReadBoolean;
  advanced := str.ReadBoolean;
  if ver >= 520 then
    registered := str.ReadBoolean;
  description := str.ReadString;
  listtext := str.ReadString;
  hinttext := str.ReadString;
  kind := str.ReadInteger;
  interfacekind := str.ReadInteger;
  isquestion := str.ReadBoolean;
  applyto := str.ReadBoolean;
  relative := str.ReadBoolean;
  argnumb := str.ReadInteger;
  n := str.ReadInteger;
  for i := 0 to n - 1 do
  begin
    s1 := str.ReadString;
    k := str.ReadInteger;
    s2 := str.ReadString;
    s3 := str.ReadString;
    if i < 8 then
    begin
      fargname[i] := s1;
      fargkind[i] := k;
      fargdefault[i] := s2;
      fargmenu[i] := s3;
    end;
  end;
  exectype := str.ReadInteger;
  execinfo := str.ReadString;
  code := str.ReadString;
  Result := True;
end;

procedure CActionDefinition.FreeImage;
begin
  if image <> nil then
    image.Free;
  image := nil;
end;

destructor CActionDefinition.Destroy;
begin
  FreeImage;
  inherited Destroy;
end;

end.
