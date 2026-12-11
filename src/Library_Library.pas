unit Library_Library;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Types, Graphics, Controls, Dialogs, ImgList,
  Support_Stream, Library_Actions;

type
  CActionLibrary = class(TObject)
  public
    caption: string;
    id: Integer;
    author: string;
    version: Integer;
    changed: TDateTime;
    info: string;
    initcode: string;
    advanced: Boolean;
    actnumb: Integer;
    acts: array of CActionDefinition;
    order: Integer;
    imagelist: TImageList;
    function GetAction(n: Integer): CActionDefinition;
    property Action[n: Integer]: CActionDefinition read GetAction;
    procedure CreateImageList;
    constructor Create;
    destructor Destroy; override;
    procedure Clear;
    function LoadFromStream(str: CStream): Boolean;
    function LoadFromFile(fn: string): Boolean;
  end;

implementation

uses
  Maker_Registration, Maker_Images;

function CActionLibrary.GetAction(n: Integer): CActionDefinition;
begin
  Result := nil;
  if (n >= 0) and (n < actnumb) then
    Result := acts[n];
end;

procedure CActionLibrary.CreateImageList;
var
  i, cw, ch: Integer;
  bmp, tmp: TBitmap;
  maskColor: TColor;
begin
  imagelist.Clear;
  for i := 0 to actnumb - 1 do
  begin
    bmp := acts[i].image;
    if (bmp <> nil) and (bmp.Width > 0) and (bmp.Height > 0) then
    begin
      if acts[i].registered and (not Pro_Check) and (ImagesForm <> nil) then
        bmp.Canvas.Draw(0, 0, ImagesForm.RegOnlyImg.Picture.Bitmap);
      if (acts[i].kind <> ACT_PLACEHOLDER) and
         (acts[i].kind <> ACT_LABEL) and
         (acts[i].kind <> ACT_SEPARATOR) then
      begin
        maskColor := bmp.Canvas.Pixels[0, bmp.Height - 1];
        { GM .lib files store 32x32 bitmaps whose 24x24 icon sits at (0,0)-(23,23)
          with magenta padding on the right/bottom. Delphi's TImageList.AddMasked
          crops to ImageList.Width x Height (24x24), whereas Lazarus LCL stretches
          the full 32x32 image down to 24x24 (shrinking the icon to 18x18). Also
          converting to pf24bit drops the unused zero-alpha byte of 32bpp BMPs. }
        tmp := TBitmap.Create;
        try
          tmp.PixelFormat := pf24bit;
          tmp.SetSize(imagelist.Width, imagelist.Height);
          tmp.Canvas.Brush.Color := maskColor;
          tmp.Canvas.FillRect(Rect(0, 0, imagelist.Width, imagelist.Height));
          cw := bmp.Width;
          if cw > imagelist.Width then
            cw := imagelist.Width;
          ch := bmp.Height;
          if ch > imagelist.Height then
            ch := imagelist.Height;
          tmp.Canvas.CopyRect(Rect(0, 0, cw, ch), bmp.Canvas, Rect(0, 0, cw, ch));
          acts[i].imageindex := imagelist.AddMasked(tmp, maskColor);
        finally
          tmp.Free;
        end;
      end;
    end;
    acts[i].imagelist := imagelist;
    acts[i].FreeImage;
  end;
end;

constructor CActionLibrary.Create;
begin
  inherited Create;
  SetLength(acts, 0);
  actnumb := 0;
  imagelist := TImageList.Create(nil);
  imagelist.AllocBy := 16;
  imagelist.Width := 24;
  imagelist.Height := 24;
  Clear;
end;

procedure CActionLibrary.Clear;
var
  i: Integer;
begin
  caption := '';
  id := Random(10000) + 10000;
  author := '';
  version := 100;
  changed := Date + Time;
  info := '';
  initcode := '';
  advanced := False;
  order := 0;
  for i := 0 to actnumb - 1 do
    acts[i].Free;
  SetLength(acts, 0);
  actnumb := 0;
  imagelist.Clear;
end;

function CActionLibrary.LoadFromStream(str: CStream): Boolean;
var
  ver, i: Integer;
begin
  Result := False;
  Clear;
  ver := str.ReadInteger;
  if (ver < 500) or (ver > 520) then
    Exit;
  caption := str.ReadString;
  id := str.ReadInteger;
  author := str.ReadString;
  version := str.ReadInteger;
  changed := str.ReadReal;
  info := str.ReadString;
  initcode := str.ReadString;
  advanced := str.ReadBoolean;
  order := str.ReadInteger;
  actnumb := str.ReadInteger;
  SetLength(acts, actnumb);
  for i := 0 to actnumb - 1 do
  begin
    acts[i] := CActionDefinition.Create(0);
    if not acts[i].LoadFromStream(str) then
      Exit;
  end;
  CreateImageList;
  Result := True;
end;

function CActionLibrary.LoadFromFile(fn: string): Boolean;
var
  str: CStream;
begin
  Result := False;
  if FileExists(fn) then
  begin
    str := CStream.Create;
    try
      try
        str.LoadFromFile(fn);
        Result := LoadFromStream(str);
      except
        Result := False;
      end;
    finally
      str.Free;
    end;
  end;
end;

destructor CActionLibrary.Destroy;
begin
  Clear;
  FreeAndNil(imagelist);
  inherited Destroy;
end;

end.
