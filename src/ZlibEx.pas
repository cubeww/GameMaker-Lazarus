unit ZlibEx;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, zbase, zdeflate, zinflate;

type
  TZCompressionLevel = (zcNone, zcFastest, zcDefault, zcMax);

const
  ZLevels: array[TZCompressionLevel] of Integer = (
    Z_NO_COMPRESSION,
    Z_BEST_SPEED,
    Z_DEFAULT_COMPRESSION,
    Z_BEST_COMPRESSION
  );

function ZCompressCheck(Code: Integer): Integer;
procedure ZCompressStream(InStream, OutStream: TStream; Level: TZCompressionLevel = zcDefault);
procedure ZDecompressStream(InStream, OutStream: TStream);

implementation

const
  ZLIB_BUF_SIZE = 32768;

function ZCompressCheck(Code: Integer): Integer;
begin
  Result := Code;
  if Code < 0 then
    raise Exception.CreateFmt('ZLib error: %d', [Code]);
end;

procedure ZCompressStream(InStream, OutStream: TStream; Level: TZCompressionLevel);
var
  Strm: z_stream;
  InBuf: array[0..ZLIB_BUF_SIZE - 1] of Byte;
  OutBuf: array[0..ZLIB_BUF_SIZE - 1] of Byte;
  Count: Integer;
  Res: Integer;
begin
  FillChar(Strm, SizeOf(Strm), 0);
  ZCompressCheck(deflateInit_(@Strm, ZLevels[Level], ZLIB_VERSION, SizeOf(Strm)));
  try
    Count := InStream.Read(InBuf, ZLIB_BUF_SIZE);
    while Count > 0 do
    begin
      Strm.next_in := @InBuf[0];
      Strm.avail_in := Count;
      while Strm.avail_in > 0 do
      begin
        Strm.next_out := @OutBuf[0];
        Strm.avail_out := ZLIB_BUF_SIZE;
        ZCompressCheck(deflate(Strm, Z_NO_FLUSH));
        OutStream.WriteBuffer(OutBuf, ZLIB_BUF_SIZE - Strm.avail_out);
      end;
      Count := InStream.Read(InBuf, ZLIB_BUF_SIZE);
    end;

    repeat
      Strm.next_out := @OutBuf[0];
      Strm.avail_out := ZLIB_BUF_SIZE;
      Res := ZCompressCheck(deflate(Strm, Z_FINISH));
      OutStream.WriteBuffer(OutBuf, ZLIB_BUF_SIZE - Strm.avail_out);
    until (Res = Z_STREAM_END) and (Strm.avail_out > 0);
  finally
    deflateEnd(Strm);
  end;
end;

procedure ZDecompressStream(InStream, OutStream: TStream);
var
  Strm: z_stream;
  InBuf: array[0..ZLIB_BUF_SIZE - 1] of Byte;
  OutBuf: array[0..ZLIB_BUF_SIZE - 1] of Byte;
  Count: Integer;
  Res: Integer;
begin
  FillChar(Strm, SizeOf(Strm), 0);
  ZCompressCheck(inflateInit_(@Strm, ZLIB_VERSION, SizeOf(Strm)));
  try
    Count := InStream.Read(InBuf, ZLIB_BUF_SIZE);
    while Count > 0 do
    begin
      Strm.next_in := @InBuf[0];
      Strm.avail_in := Count;
      while Strm.avail_in > 0 do
      begin
        Strm.next_out := @OutBuf[0];
        Strm.avail_out := ZLIB_BUF_SIZE;
        Res := ZCompressCheck(inflate(Strm, Z_NO_FLUSH));
        OutStream.WriteBuffer(OutBuf, ZLIB_BUF_SIZE - Strm.avail_out);
        if Res = Z_STREAM_END then
          Break;
      end;
      Count := InStream.Read(InBuf, ZLIB_BUF_SIZE);
    end;

    repeat
      Strm.next_out := @OutBuf[0];
      Strm.avail_out := ZLIB_BUF_SIZE;
      Res := inflate(Strm, Z_FINISH);
      if Res < 0 then
        Break;
      if ZLIB_BUF_SIZE - Strm.avail_out > 0 then
        OutStream.WriteBuffer(OutBuf, ZLIB_BUF_SIZE - Strm.avail_out);
    until (Res = Z_STREAM_END) or (Strm.avail_out > 0);
  finally
    inflateEnd(Strm);
  end;
end;

end.
