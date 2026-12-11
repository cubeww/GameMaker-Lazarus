unit DataNew_Class;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Support_Stream;

type
  CDataFile = class(TObject)
  public
    fname: string;
    origname: string;
    exists: Boolean;
    size: Integer;
    store: Boolean;
    data: TMemoryStream;
    export_kind: Integer;
    export_folder: string;
    overwrite: Boolean;
    free_memory: Boolean;
    remove_end: Boolean;
    constructor Create;
    destructor Destroy; override;
    procedure Clear;
    procedure Assign(df: CDataFile);
    function LoadFromStream(str: CStream): Boolean;
    function SaveToStream(str: CStream; exe: Boolean): Boolean;
    function ChangeFile(fn: string; st: Boolean): Boolean;
  end;

implementation

uses
  Dialogs;

constructor CDataFile.Create;
begin
  inherited Create;
  data := TMemoryStream.Create;
  Clear;
end;

procedure CDataFile.Clear;
begin
  fname := '';
  origname := '';
  exists := False;
  size := 0;
  store := False;
  data.Clear;
  export_kind := 2;
  export_folder := '';
  overwrite := False;
  free_memory := True;
  remove_end := True;
end;

procedure CDataFile.Assign(df: CDataFile);
begin
  Clear;
  if df = nil then
    Exit;
  fname := df.fname;
  origname := df.origname;
  exists := df.exists;
  size := df.size;
  store := df.store;
  data.Clear;
  if exists and store then
    data.CopyFrom(df.data, 0);
  export_kind := df.export_kind;
  export_folder := df.export_folder;
  overwrite := df.overwrite;
  free_memory := df.free_memory;
  remove_end := df.remove_end;
end;

function CDataFile.LoadFromStream(str: CStream): Boolean;
var
  ver: Integer;
begin
  Result := False;
  Clear;
  ver := str.ReadInteger;
  if (ver <> 620) and (ver <> 800) then
    Exit;
  fname := str.ReadString;
  origname := str.ReadString;
  exists := str.ReadBoolean;
  size := str.ReadInteger;
  store := str.ReadBoolean;
  if exists and store then
  begin
    data.Free;
    if ver >= 800 then
      data := str.ReadStream
    else
      data := str.ReadStreamC;
  end;
  export_kind := str.ReadInteger;
  export_folder := str.ReadString;
  overwrite := str.ReadBoolean;
  free_memory := str.ReadBoolean;
  remove_end := str.ReadBoolean;
  Result := True;
end;

function CDataFile.SaveToStream(str: CStream; exe: Boolean): Boolean;
var
  mem: TMemoryStream;
begin
  Result := False;
  str.WriteInteger(800);
  str.WriteString(fname);
  str.WriteString(origname);
  str.WriteBoolean(exists);
  str.WriteInteger(size);
  if not exe then
  begin
    str.WriteBoolean(store);
    if exists and store then
      str.WriteStream(data);
  end
  else
  begin
    str.WriteBoolean(True);
    if exists then
    begin
      if store then
        str.WriteStream(data)
      else
      begin
        mem := TMemoryStream.Create;
        try
          mem.Clear;
          if FileExists(origname) then
            mem.LoadFromFile(origname)
          else
          begin
            ShowMessage('Cannot locate include file: ' + origname);
            Exit;
          end;
          str.WriteStream(mem);
        finally
          mem.Free;
        end;
      end;
    end;
  end;
  str.WriteInteger(export_kind);
  str.WriteString(export_folder);
  str.WriteBoolean(overwrite);
  str.WriteBoolean(free_memory);
  str.WriteBoolean(remove_end);
  Result := True;
end;

function CDataFile.ChangeFile(fn: string; st: Boolean): Boolean;
var
  f: file of Byte;
  oldMode: Byte;
begin
  Result := False;
  if not FileExists(fn) then
    Exit;
  origname := fn;
  exists := True;
  store := st;
  if store then
  begin
    data.LoadFromFile(origname);
    size := data.Size;
  end
  else
  begin
    data.Clear;
    oldMode := FileMode;
    FileMode := fmOpenRead;
    try
      AssignFile(f, origname);
      Reset(f);
      size := FileSize(f);
      CloseFile(f);
    finally
      FileMode := oldMode;
    end;
  end;
  Result := True;
end;

destructor CDataFile.Destroy;
begin
  data.Free;
  inherited Destroy;
end;

end.
