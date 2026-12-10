unit Library_Library;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Graphics, Controls, Dialogs, ImgList,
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
  Maker_Pro, Maker_Images;

function CActionLibrary.GetAction(n: Integer): CActionDefinition;
begin
  Result := nil;
  if (n >= 0) and (n < actnumb) then
    Result := acts[n];
end;

procedure CActionLibrary.CreateImageList;
var
  i: Integer;
  bmp: TBitmap;
begin
  imagelist.Clear;
  for i := 0 to actnumb - 1 do
  begin
    bmp := acts[i].image;
    if acts[i].registered and (not Pro_Check) then
      bmp.Canvas.Draw(0, 0, ImagesForm.RegOnlyImg.Picture.Bitmap);
    bmp.Transparent := True;
    if (acts[i].kind <> ACT_PLACEHOLDER) and
       (acts[i].kind <> ACT_LABEL) and
       (acts[i].kind <> ACT_SEPARATOR) then
      acts[i].imageindex := imagelist.AddMasked(bmp, bmp.Canvas.Pixels[0, bmp.Height - 1]);
    acts[i].imagelist := imagelist;
    acts[i].FreeImage;
  end;
end;

constructor CActionLibrary.Create;
begin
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
    try
      str := CStream.Create;
      try
        str.LoadFromFile(fn);
        Result := LoadFromStream(str);
      finally
        str.Free;
      end;
    except
      on E: Exception do
        ShowMessage('Exception : ' + E.Message);
    end;
  end;
end;

destructor CActionLibrary.Destroy;
begin
  inherited Destroy;
end;

end.
