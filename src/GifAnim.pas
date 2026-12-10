unit GifAnim;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Contnrs, Graphics, GifReader;

type
  TGifImage = class(TObject)
  public
    Bitmap: TBitmap;
    Delay: Word;
    Transparent: Boolean;
    TransparentColor: TColor;
    Left: Word;
    Top: Word;
    Width: Word;
    Height: Word;
    DisposalMethod: Byte;
    constructor Create;
    destructor Destroy; override;
  end;

  TGifList = class(TObjectList)
  private
    function GetItems(Index: Integer): TGifImage;
    procedure SetItems(Index: Integer; AValue: TGifImage);
  public
    function Add(AGifImage: TGifImage): Integer;
    property Items[Index: Integer]: TGifImage read GetItems write SetItems; default;
  end;

  TGifLoader = class(TObject)
  private
    FFileName: string;
    FWidth: Integer;
    FHeight: Integer;
    FTransparent: Boolean;
    FInterlaced: Boolean;
  public
    constructor Create(const AFileName: string);
    destructor Destroy; override;
    function LoadAllBitmaps(AList: TGifList): Boolean;
    property Width: Integer read FWidth;
    property Height: Integer read FHeight;
    property Transparent: Boolean read FTransparent write FTransparent;
    property Interlaced: Boolean read FInterlaced write FInterlaced;
  end;

implementation

{ TGifImage }

constructor TGifImage.Create;
begin
  inherited Create;
  Bitmap := TBitmap.Create;
  Delay := 10;
  Transparent := False;
  TransparentColor := clNone;
end;

destructor TGifImage.Destroy;
begin
  FreeAndNil(Bitmap);
  inherited Destroy;
end;

{ TGifList }

function TGifList.GetItems(Index: Integer): TGifImage;
begin
  Result := TGifImage(inherited Items[Index]);
end;

procedure TGifList.SetItems(Index: Integer; AValue: TGifImage);
begin
  inherited Items[Index] := AValue;
end;

function TGifList.Add(AGifImage: TGifImage): Integer;
begin
  Result := inherited Add(AGifImage);
end;

{ TGifLoader }

constructor TGifLoader.Create(const AFileName: string);
begin
  inherited Create;
  FFileName := AFileName;
end;

destructor TGifLoader.Destroy;
begin
  inherited Destroy;
end;

function TGifLoader.LoadAllBitmaps(AList: TGifList): Boolean;
var
  FS: TFileStream;
  Reader: gifreader.TFPReaderGif;
  BaseImg, NextImg: gifreader.TGifImage;
  Mem: TMemoryStream;
  Item: TGifImage;
begin
  Result := False;
  if (AList = nil) or not FileExists(FFileName) then Exit;
  FS := nil;
  Reader := nil;
  BaseImg := nil;
  try
    FS := TFileStream.Create(FFileName, fmOpenRead or fmShareDenyWrite);
    Reader := gifreader.TFPReaderGif.Create;
    if not Reader.InternalCheck(FS) then Exit;
    Reader.InternalRead(FS, BaseImg);
    if BaseImg = nil then Exit;

    FWidth := BaseImg.Width;
    FHeight := BaseImg.Height;

    Mem := TMemoryStream.Create;
    try
      SaveGifToBitmapRK(BaseImg, Mem);
      Mem.Position := 0;
      Item := TGifImage.Create;
      Item.Bitmap.LoadFromStream(Mem);
      Item.Width := BaseImg.Width;
      Item.Height := BaseImg.Height;
      AList.Add(Item);
    finally
      Mem.Free;
    end;

    NextImg := nil;
    while True do
    begin
      Reader.ReadNext(FS, BaseImg, NextImg);
      if NextImg = nil then Break;
      Mem := TMemoryStream.Create;
      try
        SaveGifToBitmapRK(NextImg, Mem);
        Mem.Position := 0;
        Item := TGifImage.Create;
        Item.Bitmap.LoadFromStream(Mem);
        Item.Width := NextImg.Width;
        Item.Height := NextImg.Height;
        AList.Add(Item);
      finally
        Mem.Free;
      end;
      FreeAndNil(NextImg);
    end;

    Result := AList.Count > 0;
  except
    Result := AList.Count > 0;
  end;
  FreeAndNil(BaseImg);
  FreeAndNil(Reader);
  FreeAndNil(FS);
end;

end.
