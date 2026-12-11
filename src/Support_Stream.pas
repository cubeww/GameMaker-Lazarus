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
    procedure WriteStreamE(str: TMemoryStream);
    function ReadStreamE: TMemoryStream;
    procedure WriteBitmap(bmp: TBitmap);
    function ReadBitmap: TBitmap;
    procedure Encrypt(key: Integer; start: Integer = 0; len: Integer = 0);
    procedure Decrypt(key: Integer; start: Integer = 0; len: Integer = 0);
    procedure Encrypt2(key: Integer; start: Integer = 0; len: Integer = 0);
    procedure Decrypt2(key: Integer; start: Integer = 0; len: Integer = 0);
    function CheckSum: Integer;
    function ConvertToString: string;
    procedure ConvertFromString(str: string);
    procedure InitFastCRC;
    function CalcCRC(buf: PByte; len: Integer): LongWord;
    function LocalRandom(var seed1, seed2: LongWord): LongWord;
    procedure DecryptWad(offset: Integer);
  end;

procedure SetKey(key: Integer);

implementation

var
  map1: array[0..255] of Byte;
  map2: array[0..255] of Byte;
  CRCTable: array[0..255] of LongWord;
  CRCInitialized: Boolean = False;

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
  if l > 0 then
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
  if l > 0 then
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
  if l > 0 then
  begin
    mem := TMemoryStream.Create;
    try
      mem.CopyFrom(Self, l);
      mem.Position := 0;
      ZDecompressStream(mem, Result);
    finally
      mem.Free;
    end;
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
  try
    ZCompressStream(str, mem, zcDefault);
    mem.Position := 0;
    l := mem.Size;
    WriteInteger(l);
    if l > 0 then
      CopyFrom(mem, l);
  finally
    mem.Free;
  end;
  str.Position := p;
end;

procedure CStream.WriteStreamE(str: TMemoryStream);
var
  table: array[0..255] of Byte;
  i, j, n1, n2, sz: Integer;
  t: Byte;
  p: PByte;
begin
  Randomize;
  for i := 0 to 255 do
    table[i] := i;
  for i := 0 to 255 do
  begin
    t := table[i];
    j := Random(255);
    table[i] := table[j];
    table[j] := t;
  end;

  n1 := Random(500) + 100;
  n2 := Random(500) + 100;
  WriteInteger(n1);
  WriteInteger(n2);
  for i := 1 to n1 do
    WriteInteger(Random($0FFFFFFF));
  WriteBuffer(table[0], 256);
  for i := 1 to n2 do
    WriteInteger(Random($0FFFFFFF));

  str.Position := 0;
  p := PByte(str.Memory);
  sz := str.Size;

  for i := 0 to sz - 1 do
  begin
    j := i - table[i mod 256];
    if j < 0 then
      j := 0;
    t := p[i];
    p[i] := p[j];
    p[j] := t;
  end;

  for i := 1 to sz - 1 do
    p[i] := table[(i + p[i - 1] + p[i]) mod 256];

  str.Position := 0;
  WriteInteger(sz);
  if sz > 0 then
    CopyFrom(str, sz);
end;

function CStream.ReadStreamE: TMemoryStream;
var
  table, inv: array[0..255] of Byte;
  i, j, n1, n2, sz: Integer;
  t: Byte;
  p: PByte;
begin
  n1 := ReadInteger;
  n2 := ReadInteger;
  for i := 1 to n1 do
    ReadInteger;
  ReadBuffer(table[0], 256);
  for i := 1 to n2 do
    ReadInteger;

  for i := 0 to 255 do
    inv[table[i]] := i;

  Result := TMemoryStream.Create;
  sz := ReadInteger;
  if sz > 0 then
    Result.CopyFrom(Self, sz);

  p := PByte(Result.Memory);
  for i := Result.Size - 1 downto 1 do
    p[i] := Byte((Integer(inv[p[i]]) - Integer(p[i - 1]) - i) and $FF);

  for i := Result.Size - 1 downto 0 do
  begin
    j := i - table[i mod 256];
    if j < 0 then
      j := 0;
    t := p[i];
    p[i] := p[j];
    p[j] := t;
  end;

  Result.Position := 0;
end;

procedure CStream.WriteBitmap(bmp: TBitmap);
var
  mem: TMemoryStream;
begin
  WriteBoolean(bmp <> nil);
  if bmp <> nil then
  begin
    mem := TMemoryStream.Create;
    try
      bmp.SaveToStream(mem);
      WriteStreamC(mem);
    finally
      mem.Free;
    end;
  end;
end;

function CStream.ReadBitmap: TBitmap;
var
  mem: TMemoryStream;
begin
  Result := nil;
  if ReadBoolean then
  begin
    Result := TBitmap.Create;
    mem := ReadStreamC;
    try
      try
        Result.LoadFromStream(mem);
      except
        Result.Free;
        Result := nil;
      end;
    finally
      mem.Free;
    end;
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

function CStream.CheckSum: Integer;
var
  i: Integer;
  p: PByte;
begin
  Result := 0;
  p := PByte(Memory);
  for i := 0 to Size - 1 do
    Result := (Result + p[i]) mod 1000000;
end;

function CStream.ConvertToString: string;
var
  i: Integer;
  p: PByte;
begin
  Result := '';
  p := PByte(Memory);
  for i := 0 to Size - 1 do
    Result := Result + IntToHex(p[i], 2);
end;

procedure CStream.ConvertFromString(str: string);
var
  i: Integer;
  b: Byte;
begin
  Clear;
  for i := 1 to Length(str) div 2 do
  begin
    b := Byte(StrToInt('$' + str[2 * i - 1] + str[2 * i]));
    WriteBuffer(b, 1);
  end;
  Position := 0;
end;

procedure CStream.InitFastCRC;
var
  i, j: Integer;
  c: LongWord;
begin
  if not CRCInitialized then
  begin
    for i := 0 to 255 do
    begin
      c := LongWord(i);
      for j := 0 to 7 do
      begin
        if (c and 1) <> 0 then
          c := (c shr 1) xor $EDB88320
        else
          c := c shr 1;
      end;
      CRCTable[i] := c;
    end;
    CRCInitialized := True;
  end;
end;

function CStream.CalcCRC(buf: PByte; len: Integer): LongWord;
var
  i: Integer;
begin
  InitFastCRC;
  Result := $FFFFFFFF;
  for i := 0 to len - 1 do
    Result := CRCTable[(buf[i] xor Result) and $FF] xor (Result shr 8);
end;

function CStream.LocalRandom(var seed1, seed2: LongWord): LongWord;
begin
  seed1 := (seed1 shr 16) + 36969 * (seed1 and $FFFF);
  seed2 := (seed2 shr 16) + 18000 * (seed2 and $FFFF);
  Result := (seed2 and $FFFF) + (seed1 shl 16);
end;

procedure CStream.DecryptWad(offset: Integer);
var
  p, data: PByte;
  dataLen, i: Integer;
  seed0, seed1, seed2, val: LongWord;
  keyStr: UnicodeString;
begin
  InitFastCRC;
  p := PByte(Memory) + offset;
  dataLen := Size - offset - 12;
  seed0 := PLongWord(p)^;
  keyStr := '_MJD' + UnicodeString(IntToStr(seed0)) + '#RWK';
  seed2 := CalcCRC(PByte(PWideChar(keyStr)), Length(keyStr) * 2);
  seed1 := PLongWord(p + 4)^;
  data := p + 12;
  i := Integer(seed2 and $FF) + 6;
  while i < dataLen - 5 do
  begin
    val := PLongWord(data + i)^;
    PLongWord(data + i)^ := LocalRandom(seed1, seed2) xor val;
    Inc(i, 4);
  end;
end;

end.
