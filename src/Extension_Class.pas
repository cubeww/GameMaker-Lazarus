unit Extension_Class;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Dialogs,
  Support_Stream;

type
  CExtensionConstant = class(TObject)
  public
    name: string;
    value: string;
    hidden: Boolean;
    constructor Create;
    destructor Destroy; override;
    procedure Clear;
    procedure Assign(other: CExtensionConstant);
    function LoadFromStream(str: CStream): Boolean;
    function SaveToStream(str: CStream): Boolean;
    function SaveToExeStream(str: CStream): Boolean;
  end;

  CExtensionFunction = class(TObject)
  public
    name: string;
    extname: string;
    calltype: Integer;
    id: Integer;
    helpline: string;
    hidden: Boolean;
    argnumb: Integer;
    argtype: array[0..16] of Integer;
    restype: Integer;
    constructor Create;
    destructor Destroy; override;
    procedure Clear;
    procedure Assign(other: CExtensionFunction);
    function LoadFromStream(str: CStream): Boolean;
    function SaveToStream(str: CStream): Boolean;
    function SaveToExeStream(str: CStream): Boolean;
  end;

  CExtensionFile = class(TObject)
  private
    ffunctions: array of CExtensionFunction;
    fcfunctions: Integer;
    fconstants: array of CExtensionConstant;
    fcconstants: Integer;
  public
    filename: string;
    origname: string;
    kind: Integer;
    init: string;
    final: string;
    constructor Create;
    destructor Destroy; override;
    procedure Clear;
    procedure Assign(other: CExtensionFile);
    procedure SetCFunctions(n: Integer);
    procedure SetCConstants(n: Integer);
    function LoadFromStream(str: CStream; var fid: Integer): Boolean;
    function SaveToStream(str: CStream): Boolean;
    function SaveToExeStream(str: CStream): Boolean;
    function FunctionFindName(nm: string; inchidden: Boolean): CExtensionFunction;
    function FunctionFindId(fid: Integer; inchidden: Boolean): CExtensionFunction;
    function ConstantFindName(nm: string; inchidden: Boolean): CExtensionConstant;
    procedure FunctionNames(inchidden: Boolean; var list: TStringList);
    procedure ConstantNames(inchidden: Boolean; var list: TStringList);
    procedure HelpLines(inchidden: Boolean; var list: TStringList); overload;
    procedure HelpLines(prefix: string; inchidden: Boolean; var list: TStringList); overload;
    property cfunctions: Integer read fcfunctions write SetCFunctions;
    property cconstants: Integer read fcconstants write SetCConstants;
  end;

  CExtensionPackage = class(TObject)
  private
    fuses: array of string;
    fcuses: Integer;
    fincludes: array of CExtensionFile;
    fcincludes: Integer;
  public
    name: string;
    folder: string;
    version: string;
    author: string;
    date: string;
    license: string;
    description: string;
    helpfile: string;
    hidden: Boolean;
    path: string;
    constructor Create;
    destructor Destroy; override;
    procedure Clear;
    procedure Assign(other: CExtensionPackage);
    function GetUses(ind: Integer): string;
    procedure SetCUses(n: Integer);
    function GetIncludes(ind: Integer): CExtensionFile;
    procedure SetCIncludes(n: Integer);
    function LoadFromStream(str: CStream; var fid: Integer): Boolean;
    function LoadFromFile(fn: string; var fid: Integer): Boolean;
    function SaveToStream(str: CStream): Boolean;
    function SaveToFile(fn: string): Boolean;
    function SaveToExeStream(str: CStream): Boolean;
    function FunctionFindName(nm: string; inchidden: Boolean): CExtensionFunction;
    function FunctionFindId(fid: Integer; inchidden: Boolean): CExtensionFunction;
    function ConstantFindName(nm: string; inchidden: Boolean): CExtensionConstant;
    procedure FunctionNames(inchidden: Boolean; var list: TStringList);
    procedure ConstantNames(inchidden: Boolean; var list: TStringList);
    procedure HelpLines(inchidden: Boolean; var list: TStringList); overload;
    procedure HelpLines(prefix: string; inchidden: Boolean; var list: TStringList); overload;
    procedure LibFiles(var list: TStringList);
    property cuses: Integer read fcuses write SetCUses;
    property cincludes: Integer read fcincludes write SetCIncludes;
    property includes[ind: Integer]: CExtensionFile read GetIncludes;
    property used[ind: Integer]: string read GetUses;
  end;

implementation

uses
  Extension_Main;

{ CExtensionConstant }

constructor CExtensionConstant.Create;
begin
  inherited Create;
  Clear;
end;

destructor CExtensionConstant.Destroy;
begin
  inherited Destroy;
end;

procedure CExtensionConstant.Clear;
begin
  name := '';
  value := '';
  hidden := False;
end;

procedure CExtensionConstant.Assign(other: CExtensionConstant);
begin
  if other = nil then Exit;
  name := other.name;
  value := other.value;
  hidden := other.hidden;
end;

function CExtensionConstant.LoadFromStream(str: CStream): Boolean;
begin
  Result := False;
  Clear;
  if str.ReadInteger <> 700 then Exit;
  name := str.ReadString;
  value := str.ReadString;
  hidden := str.ReadBoolean;
  Result := True;
end;

function CExtensionConstant.SaveToStream(str: CStream): Boolean;
begin
  str.WriteInteger(700);
  str.WriteString(name);
  str.WriteString(value);
  str.WriteBoolean(hidden);
  Result := True;
end;

function CExtensionConstant.SaveToExeStream(str: CStream): Boolean;
begin
  str.WriteInteger(700);
  str.WriteString(name);
  str.WriteString(value);
  Result := True;
end;

{ CExtensionFunction }

constructor CExtensionFunction.Create;
begin
  inherited Create;
  Clear;
end;

destructor CExtensionFunction.Destroy;
begin
  inherited Destroy;
end;

procedure CExtensionFunction.Clear;
var
  i: Integer;
begin
  name := '';
  extname := '';
  calltype := 0;
  id := -1;
  helpline := '';
  hidden := False;
  argnumb := -1;
  for i := 0 to 16 do
    argtype[i] := 2;
  restype := 2;
end;

procedure CExtensionFunction.Assign(other: CExtensionFunction);
var
  i: Integer;
begin
  if other = nil then Exit;
  name := other.name;
  extname := other.extname;
  calltype := other.calltype;
  id := other.id;
  helpline := other.helpline;
  hidden := other.hidden;
  argnumb := other.argnumb;
  for i := 0 to 16 do
    argtype[i] := other.argtype[i];
  restype := other.restype;
end;

function CExtensionFunction.LoadFromStream(str: CStream): Boolean;
var
  i: Integer;
begin
  Result := False;
  Clear;
  if str.ReadInteger <> 700 then Exit;
  name := str.ReadString;
  extname := str.ReadString;
  calltype := str.ReadInteger;
  helpline := str.ReadString;
  hidden := str.ReadBoolean;
  argnumb := str.ReadInteger;
  for i := 0 to 16 do
    argtype[i] := str.ReadInteger;
  restype := str.ReadInteger;
  if (restype < 1) or (restype > 2) then
    restype := 2;
  Result := True;
end;

function CExtensionFunction.SaveToStream(str: CStream): Boolean;
var
  i: Integer;
begin
  str.WriteInteger(700);
  str.WriteString(name);
  str.WriteString(extname);
  str.WriteInteger(calltype);
  str.WriteString(helpline);
  str.WriteBoolean(hidden);
  str.WriteInteger(argnumb);
  for i := 0 to 16 do
    str.WriteInteger(argtype[i]);
  str.WriteInteger(restype);
  Result := True;
end;

function CExtensionFunction.SaveToExeStream(str: CStream): Boolean;
var
  i: Integer;
begin
  str.WriteInteger(700);
  str.WriteString(name);
  str.WriteString(extname);
  str.WriteInteger(calltype);
  str.WriteInteger(id);
  str.WriteInteger(argnumb);
  for i := 0 to 16 do
    str.WriteInteger(argtype[i]);
  str.WriteInteger(restype);
  Result := True;
end;

{ CExtensionFile }

procedure CExtensionFile.SetCFunctions(n: Integer);
var
  i: Integer;
begin
  if n < 0 then n := 0;
  if fcfunctions > n then
    for i := n to fcfunctions - 1 do
      ffunctions[i].Free;
  SetLength(ffunctions, n);
  if fcfunctions < n then
    for i := fcfunctions to n - 1 do
      ffunctions[i] := CExtensionFunction.Create;
  fcfunctions := n;
end;

procedure CExtensionFile.SetCConstants(n: Integer);
var
  i: Integer;
begin
  if n < 0 then n := 0;
  if fcconstants > n then
    for i := n to fcconstants - 1 do
      fconstants[i].Free;
  SetLength(fconstants, n);
  if fcconstants < n then
    for i := fcconstants to n - 1 do
      fconstants[i] := CExtensionConstant.Create;
  fcconstants := n;
end;

constructor CExtensionFile.Create;
begin
  inherited Create;
  SetLength(ffunctions, 0);
  fcfunctions := 0;
  SetLength(fconstants, 0);
  fcconstants := 0;
  Clear;
end;

destructor CExtensionFile.Destroy;
begin
  Clear;
  inherited Destroy;
end;

procedure CExtensionFile.Clear;
begin
  filename := '';
  origname := '';
  kind := 0;
  init := '';
  final := '';
  SetCFunctions(0);
  SetCConstants(0);
end;

procedure CExtensionFile.Assign(other: CExtensionFile);
var
  i: Integer;
begin
  if other = nil then Exit;
  filename := other.filename;
  origname := other.origname;
  kind := other.kind;
  init := other.init;
  final := other.final;
  SetCFunctions(other.fcfunctions);
  for i := 0 to fcfunctions - 1 do
    ffunctions[i].Assign(other.ffunctions[i]);
  SetCConstants(other.fcconstants);
  for i := 0 to fcconstants - 1 do
    fconstants[i].Assign(other.fconstants[i]);
end;

function CExtensionFile.LoadFromStream(str: CStream; var fid: Integer): Boolean;
var
  i: Integer;
begin
  Result := False;
  Clear;
  if str.ReadInteger <> 700 then Exit;
  filename := str.ReadString;
  origname := str.ReadString;
  kind := str.ReadInteger;
  init := str.ReadString;
  final := str.ReadString;
  SetCFunctions(str.ReadInteger);
  for i := 0 to fcfunctions - 1 do
  begin
    ffunctions[i].LoadFromStream(str);
    ffunctions[i].id := fid;
    Inc(fid);
  end;
  SetCConstants(str.ReadInteger);
  for i := 0 to fcconstants - 1 do
    fconstants[i].LoadFromStream(str);
  Result := True;
end;

function CExtensionFile.SaveToStream(str: CStream): Boolean;
var
  i: Integer;
begin
  str.WriteInteger(700);
  str.WriteString(filename);
  str.WriteString(origname);
  str.WriteInteger(kind);
  str.WriteString(init);
  str.WriteString(final);
  str.WriteInteger(fcfunctions);
  for i := 0 to fcfunctions - 1 do
    ffunctions[i].SaveToStream(str);
  str.WriteInteger(fcconstants);
  for i := 0 to fcconstants - 1 do
    fconstants[i].SaveToStream(str);
  Result := True;
end;

function CExtensionFile.SaveToExeStream(str: CStream): Boolean;
var
  i: Integer;
begin
  str.WriteInteger(700);
  str.WriteString(filename);
  str.WriteInteger(kind);
  str.WriteString(init);
  str.WriteString(final);
  str.WriteInteger(fcfunctions);
  for i := 0 to fcfunctions - 1 do
    ffunctions[i].SaveToExeStream(str);
  str.WriteInteger(fcconstants);
  for i := 0 to fcconstants - 1 do
    fconstants[i].SaveToExeStream(str);
  Result := True;
end;

function CExtensionFile.FunctionFindName(nm: string; inchidden: Boolean): CExtensionFunction;
var
  i: Integer;
begin
  Result := nil;
  for i := 0 to fcfunctions - 1 do
    if (ffunctions[i].name = nm) and (inchidden or (not ffunctions[i].hidden)) then
    begin
      Result := ffunctions[i];
      Exit;
    end;
end;

function CExtensionFile.FunctionFindId(fid: Integer; inchidden: Boolean): CExtensionFunction;
var
  i: Integer;
begin
  Result := nil;
  for i := 0 to fcfunctions - 1 do
    if (ffunctions[i].id = fid) and (inchidden or (not ffunctions[i].hidden)) then
    begin
      Result := ffunctions[i];
      Exit;
    end;
end;

function CExtensionFile.ConstantFindName(nm: string; inchidden: Boolean): CExtensionConstant;
var
  i: Integer;
begin
  Result := nil;
  for i := 0 to fcconstants - 1 do
    if (fconstants[i].name = nm) and (inchidden or (not fconstants[i].hidden)) then
    begin
      Result := fconstants[i];
      Exit;
    end;
end;

procedure CExtensionFile.FunctionNames(inchidden: Boolean; var list: TStringList);
var
  i: Integer;
begin
  for i := 0 to fcfunctions - 1 do
    if inchidden or (not ffunctions[i].hidden) then
      list.Add(ffunctions[i].name);
end;

procedure CExtensionFile.ConstantNames(inchidden: Boolean; var list: TStringList);
var
  i: Integer;
begin
  for i := 0 to fcconstants - 1 do
    if inchidden or (not fconstants[i].hidden) then
      list.Add(fconstants[i].name);
end;

procedure CExtensionFile.HelpLines(inchidden: Boolean; var list: TStringList);
var
  i: Integer;
begin
  for i := 0 to fcfunctions - 1 do
    if inchidden or (not ffunctions[i].hidden) then
      list.Add(ffunctions[i].helpline);
end;

procedure CExtensionFile.HelpLines(prefix: string; inchidden: Boolean; var list: TStringList);
var
  i: Integer;
begin
  for i := 0 to fcfunctions - 1 do
    if ((prefix = '') or (Pos(prefix, ffunctions[i].name) = 1)) and
       (inchidden or (not ffunctions[i].hidden)) then
      list.Add(ffunctions[i].helpline);
  for i := 0 to fcconstants - 1 do
    if ((prefix = '') or (Pos(prefix, fconstants[i].name) = 1)) and
       (inchidden or (not fconstants[i].hidden)) then
      list.Add(fconstants[i].name + '#');
end;

{ CExtensionPackage }

function CExtensionPackage.GetUses(ind: Integer): string;
begin
  if (ind >= 0) and (ind < fcuses) then
    Result := fuses[ind]
  else
    Result := '';
end;

procedure CExtensionPackage.SetCUses(n: Integer);
var
  i: Integer;
begin
  if n < 0 then n := 0;
  SetLength(fuses, n);
  if fcuses < n then
    for i := fcuses to n - 1 do
      fuses[i] := '';
  fcuses := n;
end;

function CExtensionPackage.GetIncludes(ind: Integer): CExtensionFile;
begin
  if (ind >= 0) and (ind < fcincludes) then
    Result := fincludes[ind]
  else
    Result := nil;
end;

procedure CExtensionPackage.SetCIncludes(n: Integer);
var
  i: Integer;
begin
  if n < 0 then n := 0;
  if fcincludes > n then
    for i := n to fcincludes - 1 do
      fincludes[i].Free;
  SetLength(fincludes, n);
  if fcincludes < n then
    for i := fcincludes to n - 1 do
      fincludes[i] := CExtensionFile.Create;
  fcincludes := n;
end;

constructor CExtensionPackage.Create;
begin
  inherited Create;
  SetLength(fuses, 0);
  fcuses := 0;
  SetLength(fincludes, 0);
  fcincludes := 0;
  path := '';
  Clear;
end;

destructor CExtensionPackage.Destroy;
begin
  Clear;
  inherited Destroy;
end;

procedure CExtensionPackage.Clear;
begin
  name := '';
  folder := 'temp' + IntToStr(Random(999));
  version := '1.0';
  author := '';
  date := DateToStr(SysUtils.Date);
  license := 'Free to use, also for commercial games.';
  description := '';
  helpfile := '';
  hidden := False;
  SetCUses(0);
  SetCIncludes(0);
end;

procedure CExtensionPackage.Assign(other: CExtensionPackage);
var
  i: Integer;
begin
  Clear;
  if other = nil then Exit;
  name := other.name;
  folder := other.folder;
  version := other.version;
  author := other.author;
  date := other.date;
  license := other.license;
  description := other.description;
  helpfile := other.helpfile;
  hidden := other.hidden;
  path := other.path;
  SetCUses(other.fcuses);
  for i := 0 to fcuses - 1 do
    fuses[i] := other.fuses[i];
  SetCIncludes(other.fcincludes);
  for i := 0 to fcincludes - 1 do
    fincludes[i].Assign(other.fincludes[i]);
end;

function CExtensionPackage.LoadFromStream(str: CStream; var fid: Integer): Boolean;
var
  i: Integer;
begin
  Result := False;
  Clear;
  if str.ReadInteger <> 700 then Exit;
  str.ReadBoolean;
  name := str.ReadString;
  folder := str.ReadString;
  version := str.ReadString;
  author := str.ReadString;
  date := str.ReadString;
  license := str.ReadString;
  description := str.ReadString;
  helpfile := str.ReadString;
  helpfile := ExtractFileName(helpfile);
  hidden := str.ReadBoolean;
  SetCUses(str.ReadInteger);
  for i := 0 to fcuses - 1 do
    fuses[i] := str.ReadString;
  SetCIncludes(str.ReadInteger);
  for i := 0 to fcincludes - 1 do
    fincludes[i].LoadFromStream(str, fid);
  Result := True;
end;

function CExtensionPackage.LoadFromFile(fn: string; var fid: Integer): Boolean;
var
  str: CStream;
begin
  Result := False;
  if not FileExists(fn) then Exit;
  str := CStream.Create;
  try
    try
      str.LoadFromFile(fn);
      Result := LoadFromStream(str, fid);
    except
      Result := False;
    end;
  finally
    str.Free;
  end;
end;

function CExtensionPackage.SaveToStream(str: CStream): Boolean;
var
  i: Integer;
begin
  str.WriteInteger(700);
  str.WriteBoolean(False);
  str.WriteString(name);
  str.WriteString(folder);
  str.WriteString(version);
  str.WriteString(author);
  str.WriteString(date);
  str.WriteString(license);
  str.WriteString(description);
  str.WriteString(helpfile);
  str.WriteBoolean(hidden);
  str.WriteInteger(fcuses);
  for i := 0 to fcuses - 1 do
    str.WriteString(fuses[i]);
  str.WriteInteger(fcincludes);
  for i := 0 to fcincludes - 1 do
    fincludes[i].SaveToStream(str);
  Result := True;
end;

function CExtensionPackage.SaveToFile(fn: string): Boolean;
var
  str: CStream;
begin
  str := CStream.Create;
  try
    Result := SaveToStream(str);
    try
      str.SaveToFile(fn);
    except
      Result := False;
    end;
  finally
    str.Free;
  end;
end;

function CExtensionPackage.SaveToExeStream(str: CStream): Boolean;
var
  i: Integer;
  dirs: TStringList;
  fn: string;
  found: Boolean;
  mstr: TMemoryStream;
begin
  Result := False;
  str.WriteInteger(700);
  str.WriteString(name);
  str.WriteString(folder);
  str.WriteInteger(fcincludes);
  for i := 0 to fcincludes - 1 do
    fincludes[i].SaveToExeStream(str);

  dirs := TStringList.Create;
  try
    if path <> '' then
      dirs.Add(IncludeTrailingPathDelimiter(path));
    dirs.Add(ExtractFilePath(Application.ExeName) + 'extensions' + DirectorySeparator);
    if Extension_Directory <> '' then
      dirs.Add(IncludeTrailingPathDelimiter(Extension_Directory));

    found := False;
    fn := '';
    for i := 0 to dirs.Count - 1 do
    begin
      if FileExists(dirs[i] + name + '.dat') then
      begin
        fn := dirs[i] + name + '.dat';
        found := True;
        Break;
      end;
    end;

    if not found then
    begin
      MessageDlg('Failed to locate extension data file: ' + name + '.dat', mtError, [mbOK], 0);
      Exit;
    end;

    mstr := TMemoryStream.Create;
    try
      try
        mstr.LoadFromFile(fn);
      except
        MessageDlg('Failed to save extension data file: ' + name + '.dat', mtError, [mbOK], 0);
        Exit;
      end;
      str.WriteStream(mstr);
      Result := True;
    finally
      mstr.Free;
    end;
  finally
    dirs.Free;
  end;
end;

function CExtensionPackage.FunctionFindName(nm: string; inchidden: Boolean): CExtensionFunction;
var
  i: Integer;
begin
  Result := nil;
  for i := 0 to fcincludes - 1 do
  begin
    Result := fincludes[i].FunctionFindName(nm, inchidden);
    if Result <> nil then Exit;
  end;
end;

function CExtensionPackage.FunctionFindId(fid: Integer; inchidden: Boolean): CExtensionFunction;
var
  i: Integer;
begin
  Result := nil;
  for i := 0 to fcincludes - 1 do
  begin
    Result := fincludes[i].FunctionFindId(fid, inchidden);
    if Result <> nil then Exit;
  end;
end;

function CExtensionPackage.ConstantFindName(nm: string; inchidden: Boolean): CExtensionConstant;
var
  i: Integer;
begin
  Result := nil;
  for i := 0 to fcincludes - 1 do
  begin
    Result := fincludes[i].ConstantFindName(nm, inchidden);
    if Result <> nil then Exit;
  end;
end;

procedure CExtensionPackage.FunctionNames(inchidden: Boolean; var list: TStringList);
var
  i: Integer;
begin
  for i := 0 to fcincludes - 1 do
    fincludes[i].FunctionNames(inchidden, list);
end;

procedure CExtensionPackage.ConstantNames(inchidden: Boolean; var list: TStringList);
var
  i: Integer;
begin
  for i := 0 to fcincludes - 1 do
    fincludes[i].ConstantNames(inchidden, list);
end;

procedure CExtensionPackage.HelpLines(inchidden: Boolean; var list: TStringList);
var
  i: Integer;
begin
  for i := 0 to fcincludes - 1 do
    fincludes[i].HelpLines(inchidden, list);
end;

procedure CExtensionPackage.HelpLines(prefix: string; inchidden: Boolean; var list: TStringList);
var
  i: Integer;
begin
  for i := 0 to fcincludes - 1 do
    fincludes[i].HelpLines(prefix, inchidden, list);
end;

procedure CExtensionPackage.LibFiles(var list: TStringList);
var
  i: Integer;
begin
  for i := 0 to fcincludes - 1 do
    if fincludes[i].kind = 3 then
      list.Add(fincludes[i].filename);
end;

end.
