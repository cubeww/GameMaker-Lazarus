unit Animation_Class;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Controls, Graphics, Dialogs, Math,
  Support_Bitmap24, GifAnim;

type
  TAnimation = class(TObject)
  private
    FTransparent: Boolean;
    bitmaps: array of TBitmap;
    procedure MakeImages;
  public
    width: Integer;
    height: Integer;
    number: Integer;
    images: TImageList;
    constructor Create(w, h: Integer);
    constructor CreateFromFile(fname: string);
    constructor CreateFromGraphic(gr: TBitmap);
    destructor Destroy; override;
    procedure SetTransparent(val: Boolean);
    function GetBitmap(ind: Integer): TBitmap;
    procedure Clear;
    procedure Assign(ani: TAnimation);
    procedure AddEmpty;
    procedure Add(gr: TBitmap);
    procedure InsertEmpty(ind: Integer);
    procedure Insert(ind: Integer; gr: TGraphic);
    procedure Delete(ind: Integer);
    procedure Replace(ind: Integer; gr: TGraphic);
    procedure Move(oldind, newind: Integer);
    procedure SaveAsStrip(fname: string);
    procedure SaveAsGIF(fname: string);
    procedure Resize(w, h, pos: Integer);
    procedure Stretch(w, h, qual: Integer);
    procedure Shift(dx, dy: Integer);
    procedure Mirror;
    procedure Flip;
    procedure Rotate(angle: Real; qual: Integer);
    procedure ScaleSize(w, h, qual, corner: Integer);
    procedure BW;
    procedure SetHue(hue: Integer);
    procedure SetHuePartial(hue1, hue2, newhue: Integer);
    procedure ShiftHue(shift: Integer);
    procedure ChangeValue(val: Integer);
    procedure ChangeSaturation(val: Integer);
    procedure Invert;
    procedure Fade(col: TColor; val: Integer);
    procedure Transparency(val: Integer);
    procedure Blur(rad: Integer);
    procedure Outline(col: TColor; inside, remove: Boolean);
    procedure Crop(border: Integer);
    property transparent: Boolean read FTransparent write SetTransparent;
  end;

implementation

procedure TAnimation.MakeImages;
var
  i: Integer;
begin
  images.Clear;
  images.Width := width;
  images.Height := height;
  images.Masked := False;
  for i := 0 to number - 1 do
    images.Add(bitmaps[i], nil);
end;

procedure TAnimation.SetTransparent(val: Boolean);
begin
  if FTransparent <> val then
  begin
    FTransparent := val;
    MakeImages;
  end;
end;

function TAnimation.GetBitmap(ind: Integer): TBitmap;
begin
  Result := nil;
  if (ind >= 0) and (ind < number) then
    Result := bitmaps[ind];
end;

constructor TAnimation.Create(w, h: Integer);
begin
  width := w;
  height := h;
  FTransparent := True;
  number := 0;
  images := TImageList.Create(nil);
  MakeImages;
end;

constructor TAnimation.CreateFromFile(fname: string);
var
  pic: TPicture;
  gif: TGifLoader;
  list: TGifList;
  bmp: TBitmap;
  i: Integer;
begin
  if not FileExists(fname) then
  begin
    ShowMessage('Cannot find the image file ' + fname);
    Exit;
  end;

  if CompareText(ExtractFileExt(fname), '.gif') = 0 then
  begin
    gif := nil;
    try
      gif := TGifLoader.Create(fname);
    except
      gif.Free;
      Self := nil;
      ShowMessage('An Error Occured Loading the image file ' + fname);
      Exit;
    end;
    list := TGifList.Create(True);
    gif.LoadAllBitmaps(list);
    Create(gif.Width, gif.Height);
    bmp := Bitmap24_CreateColor(gif.Width, gif.Height, $008040);
    for i := 0 to list.Count - 1 do
    begin
      bmp.Canvas.Draw(list[i].Left, list[i].Top, list[i].Bitmap);
      Add(bmp);
      case list[i].DisposalMethod of
        2:
          bmp.Canvas.FillRect(Rect(list[i].Left, list[i].Top,
            list[i].Left + list[i].Bitmap.Width,
            list[i].Top + list[i].Bitmap.Height));
        3:
          bmp.Canvas.FillRect(Rect(0, 0, gif.Width, gif.Height));
      end;
    end;
    bmp.Free;
    list.Free;
    gif.Free;
  end
  else
  begin
    pic := TPicture.Create;
    try
      pic.LoadFromFile(fname);
    except
      Self := nil;
      pic.Free;
      Exit;
    end;
    Create(pic.Width, pic.Height);
    Add(pic.Bitmap);
    pic.Free;
  end;
  MakeImages;
end;

constructor TAnimation.CreateFromGraphic(gr: TBitmap);
begin
  Create(gr.Width, gr.Height);
  Add(gr);
end;

destructor TAnimation.Destroy;
begin
  Clear;
  images.Free;
  inherited Destroy;
end;

procedure TAnimation.Clear;
var
  i: Integer;
begin
  for i := 0 to number - 1 do
    bitmaps[i].Free;
  SetLength(bitmaps, 0);
  images.Clear;
  number := 0;
end;

procedure TAnimation.Assign(ani: TAnimation);
var
  i: Integer;
begin
  Clear;
  width := ani.width;
  height := ani.height;
  number := ani.number;
  FTransparent := ani.FTransparent;
  SetLength(bitmaps, number);
  for i := 0 to number - 1 do
    bitmaps[i] := Bitmap24_CreateCopy(ani.bitmaps[i]);
  images.Assign(ani.images);
end;

procedure TAnimation.AddEmpty;
begin
  if Length(bitmaps) = number then
    SetLength(bitmaps, number + 5);
  Inc(number);
  bitmaps[number - 1] := Bitmap24_CreateColor(width, height, $008040);
  bitmaps[number - 1].Transparent := FTransparent;
  bitmaps[number - 1].TransparentColor := $008040;
  images.Add(bitmaps[number - 1], nil);
end;

procedure TAnimation.Add(gr: TBitmap);
begin
  if Length(bitmaps) = number then
    SetLength(bitmaps, number + 5);
  Inc(number);
  if gr.RawImage.Description.RedPrec > 8 then
    ShowMessage('Only 8bits per channel (or less) can be used, this image will load incorrectly');
  bitmaps[number - 1] := Bitmap24_Convert(gr, FTransparent);
  bitmaps[number - 1].Transparent := FTransparent;
  bitmaps[number - 1].TransparentColor := Bitmap24_TransparentColor(bitmaps[number - 1]) and $FFFFFF;
  images.Add(bitmaps[number - 1], nil);
end;

procedure TAnimation.InsertEmpty(ind: Integer);
var
  i: Integer;
begin
  if ind < 0 then ind := 0;
  if ind > number then ind := number;
  if Length(bitmaps) = number then
    SetLength(bitmaps, number + 5);
  Inc(number);
  for i := number - 1 downto ind + 1 do
    bitmaps[i] := bitmaps[i - 1];
  bitmaps[ind] := Bitmap24_CreateColor(width, height, $008040);
  bitmaps[ind].Transparent := FTransparent;
  bitmaps[ind].TransparentColor := $008040;
  images.Insert(ind, bitmaps[ind], nil);
end;

procedure TAnimation.Insert(ind: Integer; gr: TGraphic);
var
  i: Integer;
begin
  if ind < 0 then ind := 0;
  if ind > number then ind := number;
  if Length(bitmaps) = number then
    SetLength(bitmaps, number + 5);
  Inc(number);
  for i := number - 1 downto ind + 1 do
    bitmaps[i] := bitmaps[i - 1];
  bitmaps[ind] := Bitmap24_CreateColor(width, height, $008040);
  bitmaps[ind].Canvas.Draw(0, 0, gr);
  bitmaps[ind].Transparent := FTransparent;
  bitmaps[ind].TransparentColor := Bitmap24_TransparentColor(bitmaps[ind]) and $FFFFFF;
  images.Insert(ind, bitmaps[ind], nil);
end;

procedure TAnimation.Delete(ind: Integer);
var
  i: Integer;
begin
  if (ind < 0) or (ind >= number) then Exit;
  bitmaps[ind].Free;
  for i := ind to number - 2 do
    bitmaps[i] := bitmaps[i + 1];
  Dec(number);
  images.Delete(ind);
end;

procedure TAnimation.Replace(ind: Integer; gr: TGraphic);
begin
  if (ind < 0) or (ind >= number) then Exit;
  bitmaps[ind].Free;
  bitmaps[ind] := Bitmap24_CreateColor(width, height, $008040);
  bitmaps[ind].Canvas.Draw(0, 0, gr);
  bitmaps[ind].Transparent := FTransparent;
  if FTransparent then
  begin
    bitmaps[ind].TransparentColor := Bitmap24_TransparentColor(bitmaps[ind]);
    bitmaps[ind].Mask(bitmaps[ind].TransparentColor);
  end;
  bitmaps[ind].Masked := FTransparent;
  images.Replace(ind, bitmaps[ind], nil);
end;

procedure TAnimation.Move(oldind, newind: Integer);
var
  i: Integer;
  bmp: TBitmap;
begin
  if (oldind < 0) or (oldind >= number) then Exit;
  if (newind < 0) or (newind >= number) then Exit;
  if oldind = newind then Exit;
  bmp := bitmaps[oldind];
  if newind > oldind then
  begin
    for i := oldind to newind - 1 do
      bitmaps[i] := bitmaps[i + 1];
  end
  else
  begin
    for i := oldind downto newind + 1 do
      bitmaps[i] := bitmaps[i - 1];
  end;
  bitmaps[newind] := bmp;
  images.Move(oldind, newind);
end;

procedure TAnimation.SaveAsStrip(fname: string);
var
  bmp: TBitmap;
  i: Integer;
begin
  if number = 0 then Exit;
  bmp := Bitmap24_CreateColor(number * width, height, $008040);
  for i := 0 to number - 1 do
    bmp.Canvas.Draw(i * width, 0, bitmaps[i]);
  bmp.SaveToFile(fname);
  bmp.Free;
end;

procedure TAnimation.SaveAsGIF(fname: string);
begin
end;

procedure TAnimation.Resize(w, h, pos: Integer);
var
  i: Integer;
  bmp: TBitmap;
begin
  for i := 0 to number - 1 do
  begin
    bmp := Bitmap24_Resize(bitmaps[i], w, h, pos);
    bitmaps[i].Free;
    bitmaps[i] := bmp;
  end;
  width := w;
  height := h;
  MakeImages;
end;

procedure TAnimation.Stretch(w, h, qual: Integer);
var
  i: Integer;
  bmp: TBitmap;
begin
  for i := 0 to number - 1 do
  begin
    bmp := Bitmap24_Stretch(bitmaps[i], w, h, qual, FTransparent);
    bitmaps[i].Free;
    bitmaps[i] := bmp;
  end;
  width := w;
  height := h;
  MakeImages;
end;

procedure TAnimation.Shift(dx, dy: Integer);
var
  i: Integer;
  bmp: TBitmap;
begin
  for i := 0 to number - 1 do
  begin
    bmp := Bitmap24_Shift(bitmaps[i], dx, dy);
    bitmaps[i].Free;
    bitmaps[i] := bmp;
  end;
  MakeImages;
end;

procedure TAnimation.Mirror;
var
  i: Integer;
  bmp: TBitmap;
begin
  for i := 0 to number - 1 do
  begin
    bmp := Bitmap24_Mirror(bitmaps[i]);
    bitmaps[i].Free;
    bitmaps[i] := bmp;
  end;
  MakeImages;
end;

procedure TAnimation.Flip;
var
  i: Integer;
  bmp: TBitmap;
begin
  for i := 0 to number - 1 do
  begin
    bmp := Bitmap24_Flip(bitmaps[i]);
    bitmaps[i].Free;
    bitmaps[i] := bmp;
  end;
  MakeImages;
end;

procedure TAnimation.Rotate(angle: Real; qual: Integer);
var
  i: Integer;
  bmp: TBitmap;
begin
  for i := 0 to number - 1 do
  begin
    bmp := Bitmap24_Rotate(bitmaps[i], angle, qual, FTransparent);
    bitmaps[i].Free;
    bitmaps[i] := bmp;
  end;
  MakeImages;
end;

procedure TAnimation.ScaleSize(w, h, qual, corner: Integer);
var
  i: Integer;
  bmp: TBitmap;
begin
  for i := 0 to number - 1 do
  begin
    bmp := Bitmap24_ScaleSize(bitmaps[i], w, h, qual, corner, False, FTransparent);
    bitmaps[i].Free;
    bitmaps[i] := bmp;
  end;
  MakeImages;
end;

procedure TAnimation.BW;
var
  i: Integer;
  bmp: TBitmap;
begin
  for i := 0 to number - 1 do
  begin
    bmp := Bitmap24_BW(bitmaps[i], FTransparent);
    bitmaps[i].Free;
    bitmaps[i] := bmp;
  end;
  MakeImages;
end;

procedure TAnimation.SetHue(hue: Integer);
var
  i: Integer;
  bmp: TBitmap;
begin
  for i := 0 to number - 1 do
  begin
    bmp := Bitmap24_SetHue(bitmaps[i], hue, FTransparent);
    bitmaps[i].Free;
    bitmaps[i] := bmp;
  end;
  MakeImages;
end;

procedure TAnimation.SetHuePartial(hue1, hue2, newhue: Integer);
var
  i: Integer;
  bmp: TBitmap;
begin
  for i := 0 to number - 1 do
  begin
    bmp := Bitmap24_SetHuePartial(bitmaps[i], hue1, hue2, newhue, FTransparent);
    bitmaps[i].Free;
    bitmaps[i] := bmp;
  end;
  MakeImages;
end;

procedure TAnimation.ShiftHue(shift: Integer);
var
  i: Integer;
  bmp: TBitmap;
begin
  for i := 0 to number - 1 do
  begin
    bmp := Bitmap24_ShiftHue(bitmaps[i], shift, FTransparent);
    bitmaps[i].Free;
    bitmaps[i] := bmp;
  end;
  MakeImages;
end;

procedure TAnimation.ChangeValue(val: Integer);
var
  i: Integer;
  bmp: TBitmap;
begin
  for i := 0 to number - 1 do
  begin
    bmp := Bitmap24_ChangeValue(bitmaps[i], val, FTransparent);
    bitmaps[i].Free;
    bitmaps[i] := bmp;
  end;
  MakeImages;
end;

procedure TAnimation.ChangeSaturation(val: Integer);
var
  i: Integer;
  bmp: TBitmap;
begin
  for i := 0 to number - 1 do
  begin
    bmp := Bitmap24_ChangeSaturation(bitmaps[i], val, FTransparent);
    bitmaps[i].Free;
    bitmaps[i] := bmp;
  end;
  MakeImages;
end;

procedure TAnimation.Invert;
var
  i: Integer;
  bmp: TBitmap;
begin
  for i := 0 to number - 1 do
  begin
    bmp := Bitmap24_Invert(bitmaps[i]);
    bitmaps[i].Free;
    bitmaps[i] := bmp;
  end;
  MakeImages;
end;

procedure TAnimation.Fade(col: TColor; val: Integer);
var
  i: Integer;
  bmp: TBitmap;
begin
  for i := 0 to number - 1 do
  begin
    bmp := Bitmap24_Fade(bitmaps[i], col, val, FTransparent);
    bitmaps[i].Free;
    bitmaps[i] := bmp;
  end;
  MakeImages;
end;

procedure TAnimation.Transparency(val: Integer);
var
  i: Integer;
  bmp: TBitmap;
begin
  for i := 0 to number - 1 do
  begin
    bmp := Bitmap24_Transparency(bitmaps[i], val);
    bitmaps[i].Free;
    bitmaps[i] := bmp;
  end;
  MakeImages;
end;

procedure TAnimation.Blur(rad: Integer);
var
  i: Integer;
  bmp: TBitmap;
begin
  for i := 0 to number - 1 do
  begin
    bmp := Bitmap24_Blur(bitmaps[i], rad, FTransparent);
    bitmaps[i].Free;
    bitmaps[i] := bmp;
  end;
  MakeImages;
end;

procedure TAnimation.Outline(col: TColor; inside, remove: Boolean);
var
  i: Integer;
  bmp: TBitmap;
begin
  for i := 0 to number - 1 do
  begin
    bmp := Bitmap24_Outline(bitmaps[i], col, inside, remove);
    bitmaps[i].Free;
    bitmaps[i] := bmp;
  end;
  MakeImages;
end;

procedure TAnimation.Crop(border: Integer);
var
  i: Integer;
  bb, bb2: TRect;
  bmp: TBitmap;
begin
  bb := Rect(width - 1, height - 1, 0, 0);
  for i := 0 to number - 1 do
  begin
    bb2 := Bitmap24_BoundingBox(bitmaps[i]);
    bb.Left := Min(bb.Left, bb2.Left);
    bb.Right := Max(bb.Right, bb2.Right);
    bb.Top := Min(bb.Top, bb2.Top);
    bb.Bottom := Max(bb.Bottom, bb2.Bottom);
  end;
  if (bb.Right > bb.Left) and (bb.Bottom >= bb.Top) then
  begin
    Inc(bb.Right);
    Inc(bb.Bottom);
    bb2.Left := border;
    bb2.Right := border + bb.Right - bb.Left;
    bb2.Top := border;
    bb2.Bottom := border + bb.Bottom - bb.Top;
    width := 2 * border + bb.Right - bb.Left;
    height := 2 * border + bb.Bottom - bb.Top;
    for i := 0 to number - 1 do
    begin
      bmp := Bitmap24_CreateColor(width, height, bitmaps[i].Canvas.Pixels[0, bitmaps[i].Height - 1]);
      bmp.Canvas.CopyRect(bb2, bitmaps[i].Canvas, bb);
      bitmaps[i].Free;
      bitmaps[i] := bmp;
    end;
    MakeImages;
  end;
end;

end.
