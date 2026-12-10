unit GifReader;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Types;

type
  TFColorA = packed record
    Red: Byte;
    Green: Byte;
    Blue: Byte;
    Alpha: Byte;
  end;

  TFColorALine = array of TFColorA;
  TDynFPColorArray = array of TFColorA;

  TProgressEvent = procedure(Sender: TObject; Stage: Integer; PercentDone: Byte;
    RedrawNow: Boolean; const R: TRect; const Msg: string; var Continue: Boolean) of object;

  TGifHeader = packed record
    Signature: array[0..2] of AnsiChar;
    Version: array[0..2] of AnsiChar;
    ScreenWidth: Word;
    ScreenHeight: Word;
    PackedFields: Byte;
    BackgroundColorIndex: Byte;
    PixelAspectRatio: Byte;
  end;

  TGifImageDescriptor = packed record
    Left: Word;
    Top: Word;
    Width: Word;
    Height: Word;
    PackedFields: Byte;
  end;

  TGifGraphicsControlExtension = packed record
    BlockSize: Byte;
    PackedFields: Byte;
    DelayTime: Word;
    TransparentColorIndex: Byte;
    Terminator: Byte;
  end;

  TGifImage = class(TObject)
  public
    Disposal: Integer;
    Position: TPoint;
    Width: Integer;
    Height: Integer;
    Lines: array of TFColorALine;
    constructor Create(AWidth, AHeight: Integer);
    procedure Draw(X, Y: Integer; Source: TGifImage);
    procedure Assign(Source: TGifImage);
    procedure FillRect(const R: TRect; Color: TFColorA);
  end;

  TFPCustomImageReader = class(TObject)
  public
    OnProgress: TProgressEvent;
    procedure Progress(Stage: Integer; PercentDone: Byte; RedrawNow: Boolean;
      const R: TRect; const Msg: string; var Continue: Boolean); virtual;
  end;

  TFPPalette = class(TObject)
  public
    Colors: TDynFPColorArray;
    Count: Integer;
    constructor Create(ACapacity: Integer);
    procedure Clear; virtual;
    procedure SetCount(ACount: Integer);
    function Add(const AColor: TFColorA): Integer; virtual;
  end;

  TFPReaderGif = class(TFPCustomImageReader)
  private
    FMultiFrame: Boolean;
    FLoopCount: Integer;
    FHasNetscape: Boolean;
    FHeader: TGifHeader;
    FDescriptor: TGifImageDescriptor;
    FGraphCtrl: TGifGraphicsControlExtension;
    FTransparent: Boolean;
    FHasGraphCtrl: Boolean;
    FScanLine: PByte;
    FLineSize: Integer;
    FPalette: TFPPalette;
    FWidth: Integer;
    FHeight: Integer;
    FInterlaced: Boolean;
    FBitsPerPixel: Byte;
    FBackground: Byte;
    FResolution: Byte;
    FSavedTransColor: TFColorA;
  protected
    procedure ReadPalette(Stream: TStream; Size: Integer);
    function AnalyzeHeader: Boolean;
    function SkipBlock(Stream: TStream): Byte;
    function InternalReadNext(Stream: TStream; out Img: TGifImage): Boolean;
    function ReadScanLine(Stream: TStream): Boolean; virtual;
    function WriteScanLine(Img: TGifImage): Boolean; virtual;
  public
    destructor Destroy; override;
    function InternalCheck(Stream: TStream): Boolean; virtual;
    procedure InternalRead(Stream: TStream; out Img: TGifImage); virtual;
    procedure ReadNext(Stream: TStream; BaseImg: TGifImage; out OutImg: TGifImage);
    property MultiFrame: Boolean read FMultiFrame;
    property LoopCount: Integer read FLoopCount;
    property Width: Integer read FWidth;
    property Height: Integer read FHeight;
  end;

const
  claTransparent: TFColorA = (Red: 0; Green: 0; Blue: 0; Alpha: 0);

procedure SaveGifToBitmapRK(Img: TGifImage; Stream: TStream);

implementation

{ TGifImage }

constructor TGifImage.Create(AWidth, AHeight: Integer);
var
  Y: Integer;
begin
  inherited Create;
  Width := AWidth;
  Height := AHeight;
  SetLength(Lines, Height);
  for Y := 0 to Height - 1 do
    SetLength(Lines[Y], Width);
end;

procedure TGifImage.Draw(X, Y: Integer; Source: TGifImage);
var
  MaxY, MaxX, I, J: Integer;
begin
  if Source = nil then Exit;
  MaxY := Height - Y - 1;
  if MaxY > Source.Height - 1 then
    MaxY := Source.Height - 1;
  for I := 0 to MaxY do
  begin
    MaxX := Width - X - 1;
    if MaxX > Source.Width - 1 then
      MaxX := Source.Width - 1;
    for J := 0 to MaxX do
    begin
      if Source.Lines[I][J].Alpha <> 0 then
        Lines[Y + I][X + J] := Source.Lines[I][J];
    end;
  end;
end;

procedure TGifImage.Assign(Source: TGifImage);
var
  MinH, MinW, Y: Integer;
begin
  if Source = nil then Exit;
  MinH := Height;
  if Source.Height < MinH then
    MinH := Source.Height;
  for Y := 0 to MinH - 1 do
  begin
    MinW := Width;
    if Source.Width < MinW then
      MinW := Source.Width;
    if MinW > 0 then
      Move(Source.Lines[Y][0], Lines[Y][0], MinW * SizeOf(TFColorA));
  end;
end;

procedure TGifImage.FillRect(const R: TRect; Color: TFColorA);
var
  W, MaxY, Y: Integer;
begin
  W := R.Right - R.Left;
  if R.Right > Width then
    W := Width - R.Left;
  if W <= 0 then Exit;
  MaxY := Height;
  if R.Bottom < MaxY then
    MaxY := R.Bottom;
  for Y := R.Top to MaxY - 1 do
    FillDWord(Lines[Y][R.Left], W, DWord(Color));
end;

{ TFPCustomImageReader }

procedure TFPCustomImageReader.Progress(Stage: Integer; PercentDone: Byte;
  RedrawNow: Boolean; const R: TRect; const Msg: string; var Continue: Boolean);
begin
  if Assigned(OnProgress) then
    OnProgress(Self, Stage, PercentDone, RedrawNow, R, Msg, Continue);
end;

{ TFPPalette }

constructor TFPPalette.Create(ACapacity: Integer);
begin
  inherited Create;
  Count := 0;
  if ACapacity > 0 then
    SetLength(Colors, ACapacity);
end;

procedure TFPPalette.Clear;
begin
  SetLength(Colors, 0);
  Count := 0;
end;

procedure TFPPalette.SetCount(ACount: Integer);
begin
  if ACount < 0 then
    ACount := 0;
  if ACount > Count then
  begin
    Count := ACount;
    SetLength(Colors, Count);
  end
  else
    Count := ACount;
end;

function TFPPalette.Add(const AColor: TFColorA): Integer;
var
  Cap: Integer;
begin
  Cap := Length(Colors);
  if Count >= Cap then
  begin
    if Cap = 0 then
      Cap := 16
    else
      Cap := Cap * 2;
    SetLength(Colors, Cap);
  end;
  Result := Count;
  Colors[Result] := AColor;
  Inc(Count);
end;

{ TFPReaderGif }

destructor TFPReaderGif.Destroy;
begin
  FreeAndNil(FPalette);
  if FScanLine <> nil then
  begin
    FreeMem(FScanLine);
    FScanLine := nil;
  end;
  inherited Destroy;
end;

procedure TFPReaderGif.ReadPalette(Stream: TStream; Size: Integer);
var
  I: Integer;
  RGB: array[0..2] of Byte;
  C: TFColorA;
begin
  FPalette.SetCount(0);
  for I := 0 to Size - 1 do
  begin
    Stream.Read(RGB, 3);
    C.Red := RGB[0];
    C.Green := RGB[1];
    C.Blue := RGB[2];
    C.Alpha := 255;
    FPalette.Add(C);
  end;
  if Size < 256 then
    SetLength(FPalette.Colors, 256);
  for I := Size to 255 do
    FPalette.Colors[I] := claTransparent;
end;

function TFPReaderGif.AnalyzeHeader: Boolean;
var
  C: TFColorA;
begin
  Result := False;
  FResolution := ((FHeader.PackedFields and $70) shr 5) + 1;
  FBitsPerPixel := (FHeader.PackedFields and 7) + 1;
  FBackground := FHeader.BackgroundColorIndex;
  FWidth := FDescriptor.Width;
  FHeight := FDescriptor.Height;
  FInterlaced := (FDescriptor.PackedFields and $40) = $40;
  FTransparent := FBackground <> 0;
  if FHasGraphCtrl then
  begin
    FTransparent := (FGraphCtrl.PackedFields and 1) <> 0;
    if FTransparent then
      FBackground := FGraphCtrl.TransparentColorIndex;
  end;
  FLineSize := FWidth * (FHeight + 1);
  if FScanLine <> nil then
    FreeMem(FScanLine);
  GetMem(FScanLine, FLineSize);
  if FTransparent and (FPalette <> nil) and (FBackground < Length(FPalette.Colors)) then
  begin
    FSavedTransColor := FPalette.Colors[FBackground];
    C := FSavedTransColor;
    C.Alpha := 0;
    FPalette.Colors[FBackground] := C;
  end;
  Result := True;
end;

function TFPReaderGif.InternalCheck(Stream: TStream): Boolean;
var
  OldPos: Int64;
  Sig, Ver: string;
begin
  Result := False;
  try
    OldPos := Stream.Position;
    Stream.Read(FHeader, SizeOf(TGifHeader));
    Sig := string(FHeader.Signature);
    Ver := string(FHeader.Version);
    Result := (Sig = 'GIF') and ((Ver = '87a') or (Ver = '89a'));
    Stream.Position := OldPos;
  except
    Result := False;
  end;
end;

function TFPReaderGif.SkipBlock(Stream: TStream): Byte;
var
  Introducer, ExtLabel, SubLen: Byte;
  AppId: string;
begin
  Introducer := Stream.ReadByte;
  if Introducer = $21 then // Extension
  begin
    ExtLabel := Stream.ReadByte;
    case ExtLabel of
      $F9: // Graphic Control Extension
        begin
          Stream.Read(FGraphCtrl, SizeOf(FGraphCtrl));
          FHasGraphCtrl := True;
        end;
      $01: // Plain Text Extension
        begin
          SubLen := Stream.ReadByte;
          Stream.Position := Stream.Position + SubLen;
          SubLen := Stream.ReadByte;
          while SubLen <> 0 do
          begin
            Stream.Position := Stream.Position + SubLen;
            SubLen := Stream.ReadByte;
          end;
        end;
      $FE: // Comment Extension
        begin
          SubLen := Stream.ReadByte;
          while SubLen <> 0 do
          begin
            Stream.Position := Stream.Position + SubLen;
            SubLen := Stream.ReadByte;
          end;
        end;
      $FF: // Application Extension
        begin
          while True do
          begin
            SubLen := Stream.ReadByte;
            if SubLen = 11 then
            begin
              SetLength(AppId, SubLen);
              Stream.Read(AppId[1], SubLen);
              if AppId = 'NETSCAPE2.0' then
              begin
                FHasNetscape := True;
                SubLen := Stream.ReadByte;
                if SubLen = 3 then
                begin
                  if Stream.ReadByte = 1 then
                  begin
                    FMultiFrame := True;
                    FLoopCount := Stream.ReadWord;
                    if FLoopCount = $FFFF then
                      FLoopCount := 0;
                  end
                  else
                    Stream.ReadWord;
                  SubLen := Stream.ReadByte;
                end;
              end;
            end;
            if SubLen = 0 then
              Break;
            Stream.Position := Stream.Position + SubLen;
          end;
        end;
    else
      if ExtLabel <> 0 then
      begin
        SubLen := Stream.ReadByte;
        while SubLen <> 0 do
        begin
          Stream.Position := Stream.Position + SubLen;
          SubLen := Stream.ReadByte;
        end;
      end;
    end;
  end;
  Result := Introducer;
end;

function TFPReaderGif.ReadScanLine(Stream: TStream): Boolean;
var
  CodeSize, BlockLen: Byte;
  OldPos: Int64;
  TotalBytes: Integer;
  PackedBuf, SrcPtr, DstPtr: PByte;
  StackBuf: array[0..4095] of Byte;
  SuffixBuf: array[0..4095] of Byte;
  PrefixBuf: array[0..4095] of Integer;
  StackPtr: PByte;
  ClearCode, EOICode, FirstFree, FreeCode, OldCode: Cardinal;
  CodeMask, CurCodeSize, BitBuf, BitCount: Cardinal;
  Code, InCode: Cardinal;
  PixelsLeft, I: Integer;
  FinChar: Byte;
  Cont: Boolean;
begin
  Result := False;
  PackedBuf := nil;
  Cont := True;
  try
    CodeSize := Stream.ReadByte;
    OldPos := Stream.Position;
    TotalBytes := 0;
    repeat
      BlockLen := Stream.ReadByte;
      if BlockLen > 0 then
      begin
        Inc(TotalBytes, BlockLen);
        Stream.Position := Stream.Position + BlockLen;
      end;
    until BlockLen = 0;

    if Stream.Size > 0 then
      Progress(1, Trunc(Stream.Position / Stream.Size * 100.0), False, Rect(0, 0, 0, 0), '', Cont);
    if not Cont then Exit;

    GetMem(PackedBuf, TotalBytes + 16);
    SrcPtr := PackedBuf;
    Stream.Position := OldPos;
    repeat
      BlockLen := Stream.ReadByte;
      if BlockLen > 0 then
      begin
        Stream.Read(SrcPtr^, BlockLen);
        Inc(SrcPtr, BlockLen);
      end;
    until BlockLen = 0;

    if Stream.Size > 0 then
      Progress(1, Trunc(Stream.Position / Stream.Size * 100.0), False, Rect(0, 0, 0, 0), '', Cont);
    if not Cont then Exit;

    SrcPtr := PackedBuf;
    DstPtr := FScanLine;
    CurCodeSize := CodeSize + 1;
    ClearCode := 1 shl CodeSize;
    EOICode := ClearCode + 1;
    FreeCode := ClearCode + 2;
    OldCode := 4096;
    CodeMask := (1 shl CurCodeSize) - 1;
    PixelsLeft := FWidth * FHeight;

    for I := 0 to ClearCode - 1 do
    begin
      PrefixBuf[I] := 4096;
      SuffixBuf[I] := I;
    end;

    StackPtr := @StackBuf[0];
    FinChar := 0;
    BitBuf := 0;
    BitCount := 0;

    while (PixelsLeft > 0) and (TotalBytes > 0) do
    begin
      BitBuf := BitBuf + (Cardinal(SrcPtr^) shl BitCount);
      Inc(BitCount, 8);
      while BitCount >= CurCodeSize do
      begin
        Code := BitBuf and CodeMask;
        BitBuf := BitBuf shr CurCodeSize;
        Dec(BitCount, CurCodeSize);

        if Code = EOICode then
          Break;

        if Code = ClearCode then
        begin
          CurCodeSize := CodeSize + 1;
          CodeMask := (1 shl CurCodeSize) - 1;
          FreeCode := ClearCode + 2;
          OldCode := 4096;
        end
        else
        begin
          if Code > FreeCode then
            Break;
          if OldCode = 4096 then
          begin
            FinChar := SuffixBuf[Code];
            DstPtr^ := FinChar;
            Inc(DstPtr);
            Dec(PixelsLeft);
            OldCode := Code;
          end
          else
          begin
            InCode := Code;
            if Code = FreeCode then
            begin
              StackPtr^ := FinChar;
              Inc(StackPtr);
              Code := OldCode;
            end;
            while Code > ClearCode do
            begin
              StackPtr^ := SuffixBuf[Code];
              Inc(StackPtr);
              Code := PrefixBuf[Code];
            end;
            FinChar := SuffixBuf[Code];
            StackPtr^ := FinChar;
            Inc(StackPtr);

            PrefixBuf[FreeCode] := OldCode;
            SuffixBuf[FreeCode] := FinChar;
            if (FreeCode = CodeMask) and (CurCodeSize < 12) then
            begin
              Inc(CurCodeSize);
              CodeMask := (1 shl CurCodeSize) - 1;
            end;
            if FreeCode < 4095 then
              Inc(FreeCode);
            OldCode := InCode;

            repeat
              Dec(StackPtr);
              DstPtr^ := StackPtr^;
              Inc(DstPtr);
              Dec(PixelsLeft);
            until StackPtr = @StackBuf[0];
          end;
        end;
      end;
      Inc(SrcPtr);
      Dec(TotalBytes);
    end;

    if Stream.Size > 0 then
      Progress(1, Trunc(Stream.Position / Stream.Size * 100.0), False, Rect(0, 0, 0, 0), '', Cont);
    if not Cont then Exit;

    Result := True;
  finally
    if PackedBuf <> nil then
      FreeMem(PackedBuf);
  end;
end;

function TFPReaderGif.WriteScanLine(Img: TGifImage): Boolean;
const
  InterlaceStart: array[0..3] of Integer = (0, 4, 2, 1);
  InterlaceStep: array[0..3] of Integer = (8, 8, 4, 2);
var
  Src: PByte;
  Pass, Y, X: Integer;
begin
  Result := False;
  Src := FScanLine;
  if FInterlaced then
  begin
    for Pass := 0 to 3 do
    begin
      Y := InterlaceStart[Pass];
      while Y < Img.Height do
      begin
        for X := 0 to Img.Width - 1 do
        begin
          Img.Lines[Y][X] := FPalette.Colors[Src^];
          Inc(Src);
        end;
        Inc(Y, InterlaceStep[Pass]);
      end;
    end;
  end
  else
  begin
    for Y := 0 to Img.Height - 1 do
    begin
      for X := 0 to Img.Width - 1 do
      begin
        Img.Lines[Y][X] := FPalette.Colors[Src^];
        Inc(Src);
      end;
    end;
  end;
  Result := True;
end;

function TFPReaderGif.InternalReadNext(Stream: TStream; out Img: TGifImage): Boolean;
var
  BlockType: Byte;
begin
  Result := False;
  Img := nil;
  if FScanLine <> nil then
  begin
    FreeMem(FScanLine);
    FScanLine := nil;
  end;
  if FTransparent and (FPalette <> nil) and (FBackground < FPalette.Count) then
    FPalette.Colors[FBackground] := FSavedTransColor;

  FHasGraphCtrl := False;
  repeat
    BlockType := SkipBlock(Stream);
  until (BlockType = $2C) or (BlockType = $3B);

  if BlockType = $2C then
  begin
    Stream.Read(FDescriptor, SizeOf(FDescriptor));
    if (FDescriptor.PackedFields and $80) <> 0 then
      ReadPalette(Stream, 1 shl ((FDescriptor.PackedFields and 7) + 1));
    if AnalyzeHeader then
    begin
      Img := TGifImage.Create(FWidth, FHeight);
      Img.Disposal := FGraphCtrl.PackedFields shr 2;
      Img.Position := Point(FDescriptor.Left, FDescriptor.Top);
      if ReadScanLine(Stream) then
        Result := WriteScanLine(Img);
    end;
  end;
end;

procedure TFPReaderGif.ReadNext(Stream: TStream; BaseImg: TGifImage; out OutImg: TGifImage);
var
  Frame: TGifImage;
begin
  OutImg := nil;
  InternalReadNext(Stream, Frame);
  if Frame <> nil then
  begin
    OutImg := TGifImage.Create(BaseImg.Width, BaseImg.Height);
    BaseImg.Draw(Frame.Position.X, Frame.Position.Y, Frame);
    OutImg.Assign(BaseImg);
    case OutImg.Disposal of
      2: BaseImg.FillRect(Rect(Frame.Position.X, Frame.Position.Y,
           Frame.Position.X + Frame.Width, Frame.Position.Y + Frame.Height), claTransparent);
      3: BaseImg.FillRect(Rect(0, 0, BaseImg.Width, BaseImg.Height), claTransparent);
    end;
    Frame.Free;
  end;
end;

procedure TFPReaderGif.InternalRead(Stream: TStream; out Img: TGifImage);
var
  Cont: Boolean;
  BlockType: Byte;
  FrameCount: Integer;
begin
  Img := nil;
  FMultiFrame := False;
  FLoopCount := 1;
  FHasGraphCtrl := False;
  if FPalette <> nil then
    FPalette.Clear
  else
    FPalette := TFPPalette.Create(256);

  if FScanLine <> nil then
  begin
    FreeMem(FScanLine);
    FScanLine := nil;
  end;

  Cont := True;
  Progress(0, 0, False, Rect(0, 0, 0, 0), '', Cont);
  if not Cont then Exit;

  Stream.Position := 0;
  Stream.Read(FHeader, SizeOf(FHeader));
  if Stream.Size > 0 then
    Progress(1, Trunc(Stream.Position / Stream.Size * 100.0), False, Rect(0, 0, 0, 0), '', Cont);
  if not Cont then Exit;

  if (FHeader.PackedFields and $80) <> 0 then
    ReadPalette(Stream, 1 shl ((FHeader.PackedFields and 7) + 1));

  FrameCount := 0;
  repeat
    repeat
      BlockType := SkipBlock(Stream);
    until (BlockType = $2C) or (BlockType = $3B);

    if BlockType = $3B then
    begin
      Stream.Position := Stream.Position - 1;
      Break;
    end;

    if BlockType = $2C then
    begin
      if FrameCount > 0 then
      begin
        FMultiFrame := True;
        Stream.Position := Stream.Position - 1;
        Break;
      end;
      Inc(FrameCount);
      Stream.Read(FDescriptor, SizeOf(FDescriptor));
      if (FDescriptor.PackedFields and $80) <> 0 then
        ReadPalette(Stream, 1 shl ((FDescriptor.PackedFields and 7) + 1));
      if not AnalyzeHeader then
        Exit;
      Img := TGifImage.Create(FWidth, FHeight);
      Img.Disposal := FGraphCtrl.PackedFields shr 2;
      Img.Position := Point(FDescriptor.Left, FDescriptor.Top);
      if (not ReadScanLine(Stream)) or (not WriteScanLine(Img)) then
        Exit;
    end;
  until FMultiFrame;

  Progress(2, 100, False, Rect(0, 0, FWidth, FHeight), '', Cont);
end;

procedure SaveGifToBitmapRK(Img: TGifImage; Stream: TStream);
var
  ImageSize: DWord;
  Row: array of TFColorA;
  Y, X: Integer;
begin
  if (Img = nil) or (Stream = nil) then Exit;
  ImageSize := DWord(4 * Img.Height * Img.Width);
  // BMP file header (14 bytes)
  Stream.WriteWord($4D42); // 'BM'
  Stream.WriteDWord(ImageSize + 54);
  Stream.WriteDWord(0);
  Stream.WriteDWord(54);
  // DIB BITMAPINFOHEADER (40 bytes)
  Stream.WriteDWord(40);
  Stream.WriteDWord(DWord(Img.Width));
  Stream.WriteDWord(DWord(Img.Height));
  Stream.WriteWord(1);
  Stream.WriteWord(32);
  Stream.WriteDWord(0);
  Stream.WriteDWord(ImageSize);
  Stream.WriteDWord(0);
  Stream.WriteDWord(0);
  Stream.WriteDWord(0);
  Stream.WriteDWord(0);

  SetLength(Row, Img.Width);
  for Y := Img.Height - 1 downto 0 do
  begin
    for X := 0 to Img.Width - 1 do
    begin
      Row[X].Red := Img.Lines[Y][X].Blue;
      Row[X].Green := Img.Lines[Y][X].Green;
      Row[X].Blue := Img.Lines[Y][X].Red;
      Row[X].Alpha := Img.Lines[Y][X].Alpha;
    end;
    if Img.Width > 0 then
      Stream.WriteBuffer(Row[0], 4 * Img.Width);
  end;
end;

end.
