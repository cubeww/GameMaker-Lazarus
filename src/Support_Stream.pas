unit Support_Stream;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Graphics, ZlibEx;

type
  CStream = class(TMemoryStream)
  public
    function ReadInteger: Integer;
    function ReadReal: Real;
    function ReadString: string;
    function ReadBoolean: Boolean;
    procedure WriteInteger(val: Integer);
    procedure WriteReal(val: Real);
    procedure WriteString(str: string);
    procedure WriteBoolean(val: Boolean);
    function ReadStream: TMemoryStream;
    procedure WriteStream(str: TMemoryStream);
    function ReadStreamC: TMemoryStream;
    procedure WriteStreamC(str: TMemoryStream);
    procedure WriteBitmap(bmp: TBitmap);
    procedure Encrypt(key: Integer; start: Integer = 0; len: Integer = 0);
    procedure Decrypt(key: Integer; start: Integer = 0; len: Integer = 0);
    procedure Encrypt2(key: Integer; start: Integer = 0; len: Integer = 0);
    procedure Decrypt2(key: Integer; start: Integer = 0; len: Integer = 0);
  end;

procedure SetKey(key: Integer);

implementation

var
  map1: array[0..255] of Byte;
  map2: array[0..255] of Byte;

procedure SetKey(key: Integer);
var
  a, b, i, j: Integer;
  t: Byte;
begin
  a := 6 + (key mod 250);
  if a < 0 then
    a := a + 256;
  b := key div 250;
  if b < 0 then
    b := b + 256;

  for i := 0 to 255 do
    map1[i] := i;
  for i := 0 to 255 do
    map2[i] := i;

  for i := 1 to 10000 do
  begin
    j := 1 + ((i * a + b) mod 254);
    t := map1[j];
    map1[j] := map1[j + 1];
    map1[j + 1] := t;
  end;

  for i := 1 to 255 do
    map2[map1[i]] := i;
end;

function CStream.ReadInteger: Integer;
begin
  ReadBuffer(Result, 4);
end;

function CStream.ReadReal: Real;
begin
  ReadBuffer(Result, 8);
end;

function CStream.ReadString: string;
var
  l: Integer;
begin
  Result := '';
  l := ReadInteger;
  if l >= 1 then
  begin
    SetLength(Result, l);
    ReadBuffer(Result[1], l);
  end;
end;

function CStream.ReadBoolean: Boolean;
var
  val: Integer;
begin
  ReadBuffer(val, 4);
  Result := val > 0;
end;

procedure CStream.WriteInteger(val: Integer);
begin
  WriteBuffer(val, 4);
end;

procedure CStream.WriteReal(val: Real);
begin
  WriteBuffer(val, 8);
end;

procedure CStream.WriteString(str: string);
var
  l: Integer;
begin
  l := Length(str);
  WriteInteger(l);
  if l >= 1 then
    WriteBuffer(str[1], l);
end;

procedure CStream.WriteBoolean(val: Boolean);
var
  v: Integer;
begin
  if val then
    v := 1
  else
    v := 0;
  WriteBuffer(v, 4);
end;

function CStream.ReadStream: TMemoryStream;
var
  l: Integer;
begin
  Result := TMemoryStream.Create;
  l := ReadInteger;
  if l <> 0 then
    Result.CopyFrom(Self, l);
  Result.Position := 0;
end;

procedure CStream.WriteStream(str: TMemoryStream);
var
  p: Int64;
  l: Integer;
begin
  p := str.Position;
  str.Position := 0;
  l := str.Size;
  WriteInteger(l);
  CopyFrom(str, l);
  str.Position := p;
end;

function CStream.ReadStreamC: TMemoryStream;
var
  l: Integer;
  mem: TMemoryStream;
begin
  Result := TMemoryStream.Create;
  l := ReadInteger;
  if l <> 0 then
  begin
    mem := TMemoryStream.Create;
    mem.CopyFrom(Self, l);
    mem.Position := 0;
    ZDecompressStream(mem, Result);
    mem.Free;
    Result.Position := 0;
  end;
end;

procedure CStream.WriteStreamC(str: TMemoryStream);
var
  p: Int64;
  l: Integer;
  mem: TMemoryStream;
begin
  p := str.Position;
  str.Position := 0;
  mem := TMemoryStream.Create;
  ZCompressStream(str, mem, zcDefault);
  mem.Position := 0;
  l := mem.Size;
  WriteInteger(l);
  CopyFrom(mem, l);
  mem.Free;
  str.Position := p;
end;

procedure CStream.WriteBitmap(bmp: TBitmap);
var
  mem: TMemoryStream;
begin
  WriteBoolean(bmp <> nil);
  if bmp <> nil then
  begin
    mem := TMemoryStream.Create;
    bmp.SaveToStream(mem);
    WriteStreamC(mem);
    mem.Free;
  end;
end;

procedure CStream.Encrypt(key: Integer; start: Integer; len: Integer);
var
  i: Integer;
  p: PByte;
begin
  SetKey(key);
  if len <= 0 then
    len := Size - start;
  p := PByte(Memory);
  for i := start to start + len - 1 do
    p[i] := map1[p[i]];
end;

procedure CStream.Decrypt(key: Integer; start: Integer; len: Integer);
var
  i: Integer;
  p: PByte;
begin
  SetKey(key);
  if len <= 0 then
    len := Size - start;
  p := PByte(Memory);
  for i := start to start + len - 1 do
    p[i] := map2[p[i]];
end;

procedure CStream.Encrypt2(key: Integer; start: Integer; len: Integer);
var
  i: Integer;
  p: PByte;
begin
  SetKey(key);
  if len <= 0 then
    len := Size - start;
  p := PByte(Memory);
  for i := start to start + len - 1 do
    p[i] := map1[(p[i] + i) mod 256];
end;

procedure CStream.Decrypt2(key: Integer; start: Integer; len: Integer);
var
  i: Integer;
  p: PByte;
begin
  SetKey(key);
  if len <= 0 then
    len := Size - start;
  p := PByte(Memory);
  for i := start to start + len - 1 do
    p[i] := Byte((Integer(map2[p[i]]) - (i mod 256)) and $FF);
end;

end.
