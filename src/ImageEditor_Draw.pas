unit ImageEditor_Draw;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Types, Graphics, Controls, BM32_Color, BM32_Bitmap;

type
  DM_Base = class(TObject)
  public
    x1, y1: Integer;
    x2, y2: Integer;
    lastrect: TRect;
    drawrect: TRect;
    procedure Draw_Start; virtual;
    procedure Draw_End; virtual;
    procedure Draw_Update; virtual;
    procedure Draw_Down(button: Integer; shift: TShiftState; x, y: Integer); virtual;
    procedure Draw_Move(button: Integer; shift: TShiftState; x, y: Integer); virtual;
    procedure Draw_Up(button: Integer; shift: TShiftState; x, y: Integer); virtual;
  end;

  DM_GetColor = class(DM_Base)
  public
    procedure Draw_Start; override;
    procedure Draw_Down(button: Integer; shift: TShiftState; x, y: Integer); override;
    procedure Draw_Move(button: Integer; shift: TShiftState; x, y: Integer); override;
  end;

  DM_Fill = class(DM_Base)
  public
    procedure Draw_Start; override;
    procedure Draw_Down(button: Integer; shift: TShiftState; x, y: Integer); override;
  end;

  DM_ChangeColor = class(DM_Base)
  public
    procedure Draw_Start; override;
    procedure Draw_Down(button: Integer; shift: TShiftState; x, y: Integer); override;
  end;

  DM_Brush = class(DM_Base)
  public
    brush: TBitmap32;
    buffer: TBitmap32;
    stepsize: Double;
    bmode: Integer;
    lockdir: Integer;
    constructor Create;
    destructor Destroy; override;
    procedure Draw_Down(button: Integer; shift: TShiftState; x, y: Integer); override;
    procedure Draw_Move(button: Integer; shift: TShiftState; x, y: Integer); override;
  end;

  DM_Paint = class(DM_Brush)
  public
    procedure Draw_Start; override;
    procedure Draw_Down(button: Integer; shift: TShiftState; x, y: Integer); override;
  end;

  DM_Spray = class(DM_Brush)
  public
    procedure Draw_Start; override;
    procedure Draw_Down(button: Integer; shift: TShiftState; x, y: Integer); override;
  end;

  DM_Erase = class(DM_Brush)
  public
    procedure Draw_Start; override;
    procedure Draw_Down(button: Integer; shift: TShiftState; x, y: Integer); override;
  end;

  DM_Line = class(DM_Base)
  public
    procedure Draw_Start; override;
    procedure Draw_Down(button: Integer; shift: TShiftState; x, y: Integer); override;
    procedure Draw_Move(button: Integer; shift: TShiftState; x, y: Integer); override;
  end;

  DM_Polygon = class(DM_Base)
  private
    procedure Draw;
  public
    pbutton: Integer;
    pcount: Integer;
    pts: array[0..999] of TPoint;
    procedure Draw_Start; override;
    procedure Draw_Update; override;
    procedure Draw_Down(button: Integer; shift: TShiftState; x, y: Integer); override;
    procedure Draw_Move(button: Integer; shift: TShiftState; x, y: Integer); override;
  end;

  DM_Shape = class(DM_Base)
  public
    shape: Integer;
    procedure Draw_Down(button: Integer; shift: TShiftState; x, y: Integer); override;
    procedure Draw_Move(button: Integer; shift: TShiftState; x, y: Integer); override;
  end;

  DM_Rectangle = class(DM_Shape)
  public
    procedure Draw_Start; override;
  end;

  DM_Ellipse = class(DM_Shape)
  public
    procedure Draw_Start; override;
  end;

  DM_RoundRect = class(DM_Shape)
  public
    procedure Draw_Start; override;
  end;

  DM_Text = class(DM_Base)
  private
    procedure GetTextSize(const str: string; var w, h: Integer);
    procedure DrawText(showbox: Boolean);
  public
    thetext: string;
    tx, ty: Integer;
    tbutton: Integer;
    editing: Boolean;
    offx, offy: Integer;
    procedure Draw_Start; override;
    procedure Draw_End; override;
    procedure Draw_Update; override;
    procedure Draw_Down(button: Integer; shift: TShiftState; x, y: Integer); override;
    procedure Draw_Move(button: Integer; shift: TShiftState; x, y: Integer); override;
  end;

function UnionRectEx(const r1, r2: TRect): TRect;
procedure SaveTemp;
procedure RestoreTemp;
procedure RestoreTempRect(const r: TRect);

implementation

uses
  Math, Dialogs, BM32_Draw, BM32_Effect, Support_Cursors, ImageEditor_Form;

var
  tempbm: TBitmap32 = nil;
  textMeasureBmp: TBitmap = nil;

function UnionRectEx(const r1, r2: TRect): TRect;
begin
  Result.Left := Min(r1.Left, r2.Left);
  Result.Top := Min(r1.Top, r2.Top);
  Result.Right := Max(r1.Right, r2.Right);
  Result.Bottom := Max(r1.Bottom, r2.Bottom);
end;

procedure SaveTemp;
begin
  FreeAndNil(tempbm);
  if (ImageEditorForm <> nil) and (ImageEditorForm.curimage <> nil) then
    tempbm := TBitmap32.Create(ImageEditorForm.curimage);
end;

procedure RestoreTemp;
begin
  if (tempbm <> nil) and (ImageEditorForm <> nil) and (ImageEditorForm.curimage <> nil) then
    ImageEditorForm.curimage.Assign(tempbm);
end;

procedure RestoreTempRect(const r: TRect);
begin
  if (tempbm <> nil) and (ImageEditorForm <> nil) and (ImageEditorForm.curimage <> nil) then
    ImageEditorForm.curimage.DrawPart(
      r.Left, r.Top, tempbm,
      r.Left, r.Top, r.Right - r.Left + 1, r.Bottom - r.Top + 1, bmReplace);
end;

function MeasureLineWidth(const s: string; fnt: TFont): Integer;
begin
  if textMeasureBmp = nil then
  begin
    textMeasureBmp := TBitmap.Create;
    textMeasureBmp.SetSize(16, 16);
  end;
  if fnt <> nil then
    textMeasureBmp.Canvas.Font.Assign(fnt);
  Result := textMeasureBmp.Canvas.TextWidth(s);
end;

function MeasureLineHeight(const s: string; fnt: TFont): Integer;
var
  sample: string;
begin
  if textMeasureBmp = nil then
  begin
    textMeasureBmp := TBitmap.Create;
    textMeasureBmp.SetSize(16, 16);
  end;
  if fnt <> nil then
    textMeasureBmp.Canvas.Font.Assign(fnt);
  sample := s;
  if sample = '' then
    sample := 'Hg';
  Result := textMeasureBmp.Canvas.TextHeight(sample);
end;

{ DM_Base }

procedure DM_Base.Draw_Start;
begin
end;

procedure DM_Base.Draw_End;
begin
end;

procedure DM_Base.Draw_Update;
begin
end;

procedure DM_Base.Draw_Down(button: Integer; shift: TShiftState; x, y: Integer);
begin
end;

procedure DM_Base.Draw_Move(button: Integer; shift: TShiftState; x, y: Integer);
begin
end;

procedure DM_Base.Draw_Up(button: Integer; shift: TShiftState; x, y: Integer);
begin
end;

{ DM_GetColor }

procedure DM_GetColor.Draw_Start;
begin
  ImageEditorForm.curhint := 'Pick a color with the mouse';
  ImageEditorForm.TheImage.Cursor := crPick;
end;

procedure DM_GetColor.Draw_Down(button: Integer; shift: TShiftState; x, y: Integer);
begin
  Draw_Move(button, shift, x, y);
end;

procedure DM_GetColor.Draw_Move(button: Integer; shift: TShiftState; x, y: Integer);
var
  px: TColor32;
begin
  if button <> -1 then
  begin
    px := ImageEditorForm.curimage.GetPixel(x, y);
    if button = 1 then
      ImageEditorForm.rcolor := px
    else
      ImageEditorForm.lcolor := px;
    ImageEditorForm.AlphaValue.Value := px.a;
    ImageEditorForm.lcolor.a := Byte(ImageEditorForm.AlphaValue.Value);
    ImageEditorForm.rcolor.a := Byte(ImageEditorForm.AlphaValue.Value);
    ImageEditorForm.LeftColBut.Brush.Color := Color32ToColor(ImageEditorForm.lcolor);
    ImageEditorForm.RightColBut.Brush.Color := Color32ToColor(ImageEditorForm.rcolor);
  end;
end;

{ DM_Fill }

procedure DM_Fill.Draw_Start;
begin
  ImageEditorForm.curhint := 'Flood filling a region';
  ImageEditorForm.TheImage.Cursor := crFill;
  ImageEditorForm.FillGroup.Visible := True;
  ImageEditorForm.DrawModeGroup.Visible := True;
end;

procedure DM_Fill.Draw_Down(button: Integer; shift: TShiftState; x, y: Integer);
begin
  ImageEditorForm.Backup_Save;
  if button = 1 then
    DrawColor1 := ImageEditorForm.rcolor
  else
    DrawColor1 := ImageEditorForm.lcolor;
  DrawBlendMode := ImageEditorForm.blendmode;
  drawrect := BM32_FloodFill(ImageEditorForm.curimage, x, y,
    ImageEditorForm.tolerance, ImageEditorForm.coloronly);
  ImageEditorForm.DrawImage;
  ImageEditorForm.ischanged := True;
end;

{ DM_ChangeColor }

procedure DM_ChangeColor.Draw_Start;
begin
  ImageEditorForm.curhint := 'Click on the pixel whose color to change';
  ImageEditorForm.TheImage.Cursor := crChange;
  ImageEditorForm.FillGroup.Visible := True;
  ImageEditorForm.DrawModeGroup.Visible := True;
end;

procedure DM_ChangeColor.Draw_Down(button: Integer; shift: TShiftState; x, y: Integer);
var
  newCol, oldCol: TColor32;
begin
  ImageEditorForm.Backup_Save;
  if button = 1 then
    newCol := ImageEditorForm.rcolor
  else
    newCol := ImageEditorForm.lcolor;
  oldCol := ImageEditorForm.curimage.GetPixel(x, y);
  BM32_ChangeColor(ImageEditorForm.curimage, oldCol, newCol,
    ImageEditorForm.tolerance, not ImageEditorForm.coloronly,
    ImageEditorForm.blendmode = bmReplace);
  ImageEditorForm.DrawImage;
  ImageEditorForm.ischanged := True;
end;

{ DM_Line }

procedure DM_Line.Draw_Start;
begin
  ImageEditorForm.curhint := 'Draw a line. <Shift> for diagonal';
  ImageEditorForm.TheImage.Cursor := crLine;
  ImageEditorForm.LineGroup.Visible := True;
  ImageEditorForm.DrawModeGroup.Visible := True;
end;

procedure DM_Line.Draw_Down(button: Integer; shift: TShiftState; x, y: Integer);
begin
  ImageEditorForm.Backup_Save;
  SaveTemp;
  if button <> 0 then
  begin
    DrawColor1 := ImageEditorForm.rcolor;
    DrawColor2 := ImageEditorForm.lcolor;
  end
  else
  begin
    DrawColor1 := ImageEditorForm.lcolor;
    DrawColor2 := ImageEditorForm.rcolor;
  end;
  DrawWidth := 2 * ImageEditorForm.drawsize + 1;
  DrawAntiAlias := ImageEditorForm.antialias;
  DrawBlendMode := ImageEditorForm.blendmode;
  x1 := x;
  y1 := y;
  lastrect := Bounds(x, y, 0, 0);
  Draw_Move(button, shift, x, y);
end;

procedure DM_Line.Draw_Move(button: Integer; shift: TShiftState; x, y: Integer);
var
  tx, ty, dx, dy: Integer;
begin
  if button <> -1 then
  begin
    tx := x;
    ty := y;
    if ssShift in shift then
    begin
      dx := tx - x1;
      dy := ty - y1;
      if Abs(dy) <= Abs(dx) then
        ty := y1 + Abs(dx) * Sign(dy)
      else
        tx := x1 + Abs(dy) * Sign(dx);
      if Abs(dx) < Abs(tx - x1) div 2 then
        tx := x1;
      if Abs(dy) < Abs(ty - y1) div 2 then
        ty := y1;
    end;
    RestoreTempRect(lastrect);
    drawrect := lastrect;
    lastrect := BM32_DrawLine(ImageEditorForm.curimage, x1, y1, tx, ty, ImageEditorForm.linestyle);
    drawrect := UnionRectEx(lastrect, drawrect);
    ImageEditorForm.DrawImage;
    ImageEditorForm.TheImage.Refresh;
    ImageEditorForm.ischanged := True;
  end;
end;

{ DM_Polygon }

procedure DM_Polygon.Draw;
begin
  if pcount <> 0 then
  begin
    if pbutton <> 0 then
    begin
      DrawColor1 := ImageEditorForm.rcolor;
      DrawColor2 := ImageEditorForm.lcolor;
    end
    else
    begin
      DrawColor1 := ImageEditorForm.lcolor;
      DrawColor2 := ImageEditorForm.rcolor;
    end;
    DrawWidth := 2 * ImageEditorForm.drawsize + 1;
    if not ImageEditorForm.shapeoutline then
    begin
      DrawWidth := 0;
      DrawColor2 := DrawColor1;
    end;
    DrawAntiAlias := ImageEditorForm.antialias;
    DrawBlendMode := ImageEditorForm.blendmode;
    RestoreTempRect(lastrect);
    drawrect := lastrect;
    lastrect := BM32_DrawPolygon(ImageEditorForm.curimage, pts, pcount, False, ImageEditorForm.shapefill);
    drawrect := UnionRectEx(lastrect, drawrect);
    ImageEditorForm.DrawImage;
    ImageEditorForm.TheImage.Refresh;
  end;
end;

procedure DM_Polygon.Draw_Start;
begin
  ImageEditorForm.curhint := 'Draw a polygon. <Esc> to end';
  ImageEditorForm.TheImage.Cursor := crPolygon;
  ImageEditorForm.ShapeGroup.Visible := True;
  ImageEditorForm.DrawModeGroup.Visible := True;
  pcount := 0;
end;

procedure DM_Polygon.Draw_Update;
begin
  Draw;
end;

procedure DM_Polygon.Draw_Down(button: Integer; shift: TShiftState; x, y: Integer);
begin
  pbutton := button;
  if pcount = 0 then
  begin
    ImageEditorForm.Backup_Save;
    SaveTemp;
    lastrect := Bounds(x, y, 0, 0);
    pts[0].x := x;
    pts[0].y := y;
    pcount := 1;
  end;
  if pcount < 1000 then
  begin
    pts[pcount].x := x;
    pts[pcount].y := y;
    Inc(pcount);
    Draw_Move(button, shift, x, y);
  end;
end;

procedure DM_Polygon.Draw_Move(button: Integer; shift: TShiftState; x, y: Integer);
var
  tx, ty, dx, dy: Integer;
  prev: TPoint;
begin
  if (button <> -1) and (pcount > 1) then
  begin
    tx := x;
    ty := y;
    if ssShift in shift then
    begin
      prev := pts[pcount - 2];
      dx := tx - prev.x;
      dy := ty - prev.y;
      if Abs(dy) <= Abs(dx) then
        ty := prev.y + Abs(dx) * Sign(dy)
      else
        tx := prev.x + Abs(dy) * Sign(dx);
      if Abs(dx) < Abs(tx - prev.x) div 2 then
        tx := prev.x;
      if Abs(dy) < Abs(ty - prev.y) div 2 then
        ty := prev.y;
    end;
    pts[pcount - 1].x := tx;
    pts[pcount - 1].y := ty;
    Draw;
    ImageEditorForm.ischanged := True;
  end;
end;

{ DM_Shape }

procedure DM_Shape.Draw_Down(button: Integer; shift: TShiftState; x, y: Integer);
begin
  ImageEditorForm.Backup_Save;
  SaveTemp;
  if button <> 0 then
  begin
    DrawColor1 := ImageEditorForm.rcolor;
    DrawColor2 := ImageEditorForm.lcolor;
  end
  else
  begin
    DrawColor1 := ImageEditorForm.lcolor;
    DrawColor2 := ImageEditorForm.rcolor;
  end;
  if ImageEditorForm.drawsize = 0 then
    DrawWidth := 1
  else
    DrawWidth := 2 * ImageEditorForm.drawsize;
  if not ImageEditorForm.shapeoutline then
  begin
    DrawWidth := 0;
    DrawColor2 := DrawColor1;
  end;
  DrawAntiAlias := ImageEditorForm.antialias;
  DrawBlendMode := ImageEditorForm.blendmode;
  x1 := x;
  y1 := y;
  lastrect := Bounds(x, y, 0, 0);
  Draw_Move(button, shift, x, y);
end;

procedure DM_Shape.Draw_Move(button: Integer; shift: TShiftState; x, y: Integer);
var
  tx, ty, sx, sy: Integer;
begin
  if button <> -1 then
  begin
    tx := x;
    ty := y;
    if ssShift in shift then
    begin
      if Abs(tx - x1) >= Abs(ty - y1) then
        ty := y1 + Abs(tx - x1) * Sign(ty - y1)
      else
        tx := x1 + Abs(ty - y1) * Sign(tx - x1);
    end;
    sx := x1;
    sy := y1;
    if ssCtrl in shift then
    begin
      sx := x1 - (tx - x1);
      sy := y1 - (ty - y1);
    end;
    RestoreTempRect(lastrect);
    drawrect := lastrect;
    case shape of
      1: lastrect := BM32_DrawRect(ImageEditorForm.curimage, sx, sy, tx, ty, ImageEditorForm.shapefill);
      2: lastrect := BM32_DrawEllipse(ImageEditorForm.curimage, sx, sy, tx, ty, ImageEditorForm.shapefill);
      3: lastrect := BM32_DrawRoundRect(ImageEditorForm.curimage, sx, sy, tx, ty, ImageEditorForm.shapefill);
    end;
    drawrect := UnionRectEx(lastrect, drawrect);
    ImageEditorForm.DrawImage;
    ImageEditorForm.TheImage.Refresh;
    ImageEditorForm.ischanged := True;
  end;
end;

{ DM_Rectangle / DM_Ellipse / DM_RoundRect }

procedure DM_Rectangle.Draw_Start;
begin
  shape := 1;
  ImageEditorForm.curhint := 'Draw a rectangle. <Shift> for square';
  ImageEditorForm.TheImage.Cursor := crRect;
  ImageEditorForm.ShapeGroup.Visible := True;
  ImageEditorForm.DrawModeGroup.Visible := True;
end;

procedure DM_Ellipse.Draw_Start;
begin
  shape := 2;
  ImageEditorForm.curhint := 'Draw an ellipse. <Shift> for circle';
  ImageEditorForm.TheImage.Cursor := crCirc;
  ImageEditorForm.ShapeGroup.Visible := True;
  ImageEditorForm.DrawModeGroup.Visible := True;
end;

procedure DM_RoundRect.Draw_Start;
begin
  shape := 3;
  ImageEditorForm.curhint := 'Draw a rounded rectangle. <Shift> for square';
  ImageEditorForm.TheImage.Cursor := crRRect;
  ImageEditorForm.ShapeGroup.Visible := True;
  ImageEditorForm.DrawModeGroup.Visible := True;
end;

{ DM_Brush }

constructor DM_Brush.Create;
begin
  inherited Create;
  brush := nil;
  buffer := nil;
  bmode := bmBlend;
  stepsize := 1.0;
  lockdir := -1;
end;

destructor DM_Brush.Destroy;
begin
  FreeAndNil(brush);
  FreeAndNil(buffer);
  inherited Destroy;
end;

procedure DM_Brush.Draw_Down(button: Integer; shift: TShiftState; x, y: Integer);
var
  half, sz: Integer;
  tmp: TBitmap32;
  col: TColor32;
begin
  ImageEditorForm.Backup_Save;
  SaveTemp;
  if (brush = nil) or (buffer = nil) then
    Exit;
  half := brush.Width div 2;
  sz := 2 * half + 1;
  buffer.Draw(x - half, y - half, brush, bmBlend);
  if bmode <> bmReplace then
  begin
    tmp := TBitmap32.Create(sz, sz);
    try
      tmp.DrawPart(0, 0, buffer, x - half, y - half, sz, sz, bmReplace);
      BM32_Opacity(tmp, ImageEditorForm.lcolor.a shr 1, True);
      ImageEditorForm.curimage.Draw(x - half, y - half, tmp, bmode);
    finally
      tmp.Free;
    end;
  end
  else
  begin
    if button = 1 then
      col := ImageEditorForm.rcolor
    else
      col := ImageEditorForm.lcolor;
    ImageEditorForm.curimage.ColorMaskedPart(
      x - half, y - half, buffer, x - half, y - half, sz, sz, col);
  end;
  ImageEditorForm.DrawImage;
  ImageEditorForm.TheImage.Refresh;
  ImageEditorForm.ischanged := True;
  x2 := x;
  y2 := y;
  x1 := x;
  y1 := y;
  if ssShift in shift then
    lockdir := 0
  else
    lockdir := -1;
end;

procedure DM_Brush.Draw_Move(button: Integer; shift: TShiftState; x, y: Integer);
var
  half, tx, ty, i, steps, rw, rh: Integer;
  dist, ddx, ddy, cx, cy: Double;
  tmp: TBitmap32;
  col: TColor32;
begin
  if (button = -1) or (brush = nil) or (buffer = nil) then
    Exit;

  half := brush.Width div 2;
  tx := x;
  ty := y;

  if lockdir >= 0 then
  begin
    if lockdir = 0 then
    begin
      if (Abs(tx - x1) <= 1) and (Abs(ty - y1) <= 1) then
        Exit;
      if Abs(tx - x1) >= Abs(ty - y1) then
        lockdir := 1
      else
        lockdir := 2;
    end;
    if lockdir = 1 then
      ty := y1
    else
      tx := x1;
  end;

  dist := Sqrt(1.0 * (ty - y2) * (ty - y2) + 1.0 * (tx - x2) * (tx - x2));
  if dist >= stepsize then
  begin
    ddx := (tx - x2) * stepsize / dist;
    ddy := (ty - y2) * stepsize / dist;
    cx := x2;
    cy := y2;
    steps := Floor(dist / stepsize);
    for i := 0 to steps do
    begin
      buffer.Draw(Round(cx) - half, Round(cy) - half, brush, bmBlend);
      cx := cx + ddx;
      cy := cy + ddy;
    end;

    drawrect.Left := Min(x2, tx) - half;
    drawrect.Top := Min(y2, ty) - half;
    drawrect.Right := Max(x2, tx) + half;
    drawrect.Bottom := Max(y2, ty) + half;

    RestoreTempRect(drawrect);
    rw := drawrect.Right - drawrect.Left + 1;
    rh := drawrect.Bottom - drawrect.Top + 1;

    if bmode <> bmReplace then
    begin
      tmp := TBitmap32.Create(rw, rh);
      try
        tmp.DrawPart(0, 0, buffer, drawrect.Left, drawrect.Top, rw, rh, bmReplace);
        BM32_Opacity(tmp, ImageEditorForm.lcolor.a shr 1, True);
        ImageEditorForm.curimage.Draw(drawrect.Left, drawrect.Top, tmp, bmode);
      finally
        tmp.Free;
      end;
    end
    else
    begin
      if button = 1 then
        col := ImageEditorForm.rcolor
      else
        col := ImageEditorForm.lcolor;
      ImageEditorForm.curimage.ColorMaskedPart(
        drawrect.Left, drawrect.Top, buffer,
        drawrect.Left, drawrect.Top, rw, rh, col);
    end;

    ImageEditorForm.DrawImage;
    ImageEditorForm.TheImage.Refresh;
    ImageEditorForm.ischanged := True;
    x2 := tx;
    y2 := ty;
  end;
end;

{ DM_Spray }

procedure DM_Spray.Draw_Start;
begin
  ImageEditorForm.curhint := 'Spray with the mouse, <Shift> for hor/vert';
  ImageEditorForm.TheImage.Cursor := crSpray;
  ImageEditorForm.HardnessGroup.Visible := True;
  ImageEditorForm.DrawModeGroup.Visible := True;
end;

procedure DM_Spray.Draw_Down(button: Integer; shift: TShiftState; x, y: Integer);
var
  col: TColor32;
  bsize: Integer;
  bmp: TBitmap;
  mask: TBitmap32;
begin
  if button = 1 then
    col := ImageEditorForm.rcolor
  else
    col := ImageEditorForm.lcolor;
  col.a := 255;
  bmode := ImageEditorForm.blendmode;

  case ImageEditorForm.drawsize of
    0: begin bsize := 4;  stepsize := 1.0; end;
    1: begin bsize := 8;  stepsize := 2.0; end;
    2: begin bsize := 16; stepsize := 4.0; end;
    3: begin bsize := 32; stepsize := 4.0; end;
    4: begin bsize := 48; stepsize := 4.0; end;
  else
    bsize := 64;
    stepsize := 4.0;
  end;

  FreeAndNil(brush);
  brush := TBitmap32.Create(64, 64, col);
  bmp := TBitmap.Create;
  try
    if ImageEditorForm.SprayImageList.Count > 0 then
      ImageEditorForm.SprayImageList.GetBitmap(0, bmp);
    mask := TBitmap32.Create(bmp);
    try
      BM32_Invert(mask);
      BM32_AlphaFromBitmap(brush, mask);
    finally
      mask.Free;
    end;
  finally
    bmp.Free;
  end;

  BM32_ChangeOpacity(brush, ImageEditorForm.hardness);
  brush.Stretch(bsize, bsize, 3);

  FreeAndNil(buffer);
  buffer := TBitmap32.Create(ImageEditorForm.curimage.Width,
    ImageEditorForm.curimage.Height, c32Transparent);
  inherited Draw_Down(button, shift, x, y);
end;

{ DM_Paint }

procedure DM_Paint.Draw_Start;
begin
  ImageEditorForm.curhint := 'Paint with the mouse, <Shift> for hor/vert';
  ImageEditorForm.TheImage.Cursor := crPaint;
  ImageEditorForm.DrawModeGroup.Visible := True;
end;

procedure DM_Paint.Draw_Down(button: Integer; shift: TShiftState; x, y: Integer);
var
  col: TColor32;
  bmp: TBitmap;
  mask: TBitmap32;
  idx: Integer;
begin
  if button = 1 then
    col := ImageEditorForm.rcolor
  else
    col := ImageEditorForm.lcolor;
  col.a := 255;
  bmode := ImageEditorForm.blendmode;

  FreeAndNil(brush);
  brush := TBitmap32.Create(16, 16, col);
  bmp := TBitmap.Create;
  try
    idx := ImageEditorForm.drawsize;
    if (idx >= 0) and (idx < ImageEditorForm.PaintImageList.Count) then
      ImageEditorForm.PaintImageList.GetBitmap(idx, bmp);
    mask := TBitmap32.Create(bmp);
    try
      BM32_Invert(mask);
      BM32_AlphaFromBitmap(brush, mask);
    finally
      mask.Free;
    end;
  finally
    bmp.Free;
  end;

  FreeAndNil(buffer);
  buffer := TBitmap32.Create(ImageEditorForm.curimage.Width,
    ImageEditorForm.curimage.Height, c32Transparent);
  stepsize := 1.0;
  inherited Draw_Down(button, shift, x, y);
end;

{ DM_Erase }

procedure DM_Erase.Draw_Start;
begin
  ImageEditorForm.curhint := 'Erase with the mouse (based on transparency)';
  ImageEditorForm.TheImage.Cursor := crErase;
  ImageEditorForm.HardnessGroup.Visible := True;
end;

procedure DM_Erase.Draw_Down(button: Integer; shift: TShiftState; x, y: Integer);
var
  col: TColor32;
  bsize, imgIdx: Integer;
  bmp: TBitmap;
  mask: TBitmap32;
begin
  if button = 1 then
    col := ImageEditorForm.rcolor
  else
    col := ImageEditorForm.lcolor;
  col.a := 255;
  bmode := bmErase;

  FreeAndNil(brush);
  if ImageEditorForm.drawsize = 0 then
  begin
    stepsize := 1.0;
    brush := TBitmap32.Create(16, 16, col);
    bmp := TBitmap.Create;
    try
      if ImageEditorForm.PaintImageList.Count > 0 then
        ImageEditorForm.PaintImageList.GetBitmap(0, bmp);
      mask := TBitmap32.Create(bmp);
      try
        BM32_Invert(mask);
        BM32_AlphaFromBitmap(brush, mask);
      finally
        mask.Free;
      end;
    finally
      bmp.Free;
    end;
  end
  else
  begin
    case ImageEditorForm.drawsize of
      1: begin bsize := 4;  stepsize := 1.0; end;
      2: begin bsize := 8;  stepsize := 2.0; end;
      3: begin bsize := 16; stepsize := 4.0; end;
      4: begin bsize := 32; stepsize := 4.0; end;
    else
      bsize := 64;
      stepsize := 4.0;
    end;

    imgIdx := Ord(ssShift in shift);
    if imgIdx >= ImageEditorForm.SprayImageList.Count then
      imgIdx := 0;

    brush := TBitmap32.Create(64, 64, col);
    bmp := TBitmap.Create;
    try
      if ImageEditorForm.SprayImageList.Count > 0 then
        ImageEditorForm.SprayImageList.GetBitmap(imgIdx, bmp);
      mask := TBitmap32.Create(bmp);
      try
        BM32_Invert(mask);
        BM32_AlphaFromBitmap(brush, mask);
      finally
        mask.Free;
      end;
    finally
      bmp.Free;
    end;

    BM32_ChangeOpacity(brush, ImageEditorForm.hardness);
    brush.Stretch(bsize, bsize, 3);
  end;

  FreeAndNil(buffer);
  buffer := TBitmap32.Create(ImageEditorForm.curimage.Width,
    ImageEditorForm.curimage.Height, c32Transparent);
  inherited Draw_Down(button, shift, x, y);
end;

{ DM_Text }

procedure DM_Text.GetTextSize(const str: string; var w, h: Integer);
var
  i, len, lw: Integer;
  line: string;
begin
  w := 0;
  h := 0;
  i := 1;
  len := Length(str);
  while i <= len do
  begin
    line := '';
    while (i <= len) and (str[i] <> '#') do
    begin
      line := line + str[i];
      Inc(i);
    end;
    Inc(i);
    lw := MeasureLineWidth(line, ImageEditorForm.drawfont);
    if lw > w then
      w := lw;
    h := h + MeasureLineHeight(line, ImageEditorForm.drawfont);
  end;
end;

procedure DM_Text.DrawText(showbox: Boolean);
var
  w, h, i, len, lw, xx, yy: Integer;
  line: string;
  col: TColor32;
begin
  if tbutton = 1 then
    DrawColor1 := ImageEditorForm.rcolor
  else
    DrawColor1 := ImageEditorForm.lcolor;
  DrawBlendMode := ImageEditorForm.blendmode;

  RestoreTemp;
  GetTextSize(thetext, w, h);

  if showbox then
  begin
    for i := 0 to w do
    begin
      if (i mod 8) >= 4 then
        col := c32Black
      else
        col := c32White;
      ImageEditorForm.curimage.SetPixel(tx + i, ty, col);
      ImageEditorForm.curimage.SetPixel(tx + i, ty + h, col);
    end;
    for i := 0 to h do
    begin
      if (i mod 8) >= 4 then
        col := c32Black
      else
        col := c32White;
      ImageEditorForm.curimage.SetPixel(tx, ty + i, col);
      ImageEditorForm.curimage.SetPixel(tx + w, ty + i, col);
    end;
  end;

  i := 1;
  yy := ty;
  len := Length(thetext);
  while i <= len do
  begin
    line := '';
    while (i <= len) and (thetext[i] <> '#') do
    begin
      line := line + thetext[i];
      Inc(i);
    end;
    Inc(i);
    lw := MeasureLineWidth(line, ImageEditorForm.drawfont);
    xx := tx;
    if ImageEditorForm.textalign = 1 then
      xx := xx + (w - lw) div 2
    else if ImageEditorForm.textalign = 2 then
      xx := xx + (w - lw);
    BM32_DrawText(ImageEditorForm.curimage, xx, yy, line, ImageEditorForm.drawfont);
    yy := yy + MeasureLineHeight(line, ImageEditorForm.drawfont);
  end;

  ImageEditorForm.DrawImage;
  ImageEditorForm.TheImage.Refresh;
  ImageEditorForm.ischanged := True;
end;

procedure DM_Text.Draw_Start;
begin
  ImageEditorForm.curhint := 'Click the mouse to start a new text';
  ImageEditorForm.TheImage.Cursor := crText;
  ImageEditorForm.FontGroup.Visible := True;
  ImageEditorForm.DrawModeGroup.Visible := True;
  editing := False;
end;

procedure DM_Text.Draw_End;
begin
  if editing then
  begin
    DrawText(False);
    editing := False;
    ImageEditorForm.TheImage.Cursor := crText;
    ImageEditorForm.curhint := 'Click the mouse to start a new text';
    ImageEditorForm.UpdateStatus;
  end;
end;

procedure DM_Text.Draw_Update;
begin
  if editing then
    DrawText(True);
end;

procedure DM_Text.Draw_Down(button: Integer; shift: TShiftState; x, y: Integer);
var
  w, h: Integer;
begin
  if editing then
  begin
    GetTextSize(thetext, w, h);
    if (x >= tx) and (x <= tx + w) and (y >= ty) and (y <= ty + h) then
    begin
      if button = 1 then
      begin
        InputQuery('Enter Text', 'The Text (use # for newline):', thetext);
        Draw_Update;
      end
      else
      begin
        offx := x - tx;
        offy := y - ty;
      end;
      Exit;
    end;
    editing := False;
    DrawText(False);
  end;

  ImageEditorForm.TheImage.Cursor := crText;
  ImageEditorForm.Backup_Save;
  SaveTemp;
  tbutton := button;
  thetext := '';
  tx := x;
  ty := y - 7;
  if InputQuery('Enter Text', 'The Text (use # for newline):', thetext) and (thetext <> '') then
  begin
    editing := True;
    Draw_Update;
  end;
end;

procedure DM_Text.Draw_Move(button: Integer; shift: TShiftState; x, y: Integer);
var
  w, h: Integer;
begin
  if not editing then
    Exit;

  if button = -1 then
  begin
    GetTextSize(thetext, w, h);
    if (x >= tx) and (x <= tx + w) and (y >= ty) and (y <= ty + h) then
    begin
      ImageEditorForm.TheImage.Cursor := crMove;
      ImageEditorForm.curhint := 'Left to move, Right to change text';
    end
    else
    begin
      ImageEditorForm.TheImage.Cursor := crText;
      ImageEditorForm.curhint := 'Click the mouse to start a new text';
    end;
    ImageEditorForm.UpdateStatus;
  end
  else
  begin
    tx := x - offx;
    ty := y - offy;
    DrawText(True);
  end;
end;

finalization
  FreeAndNil(tempbm);
  FreeAndNil(textMeasureBmp);

end.
