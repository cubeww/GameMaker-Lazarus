unit ImageEditor_Select;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Types, Graphics, Controls, ExtCtrls,
  BM32_Color, BM32_Bitmap, ImageEditor_Draw;

type
  DM_Select = class(DM_Base)
  private
    procedure SetHintCursor(code: Integer);
    procedure Fill(x, y: Integer; remove: Boolean);
    procedure Spray(x, y: Integer; remove: Boolean);
    procedure DoTimer(Sender: TObject);
    procedure CreateSelection(erase: Boolean);
    procedure DrawSelect;
    procedure DrawMask;
    procedure DrawSelRect;
    procedure Draw(showmask, showsel, showrect: Boolean);
    procedure CutCopy(docut: Boolean);
  public
    selbm: TBitmap32;
    maskbm: TBitmap32;
    origbm: TBitmap32;
    kind: Integer;
    state: Integer;
    dx, dy: Integer;
    movx, movy: Integer;
    timer: TTimer;
    step: Integer;
    constructor Create;
    destructor Destroy; override;
    procedure SetKind(k: Integer);
    procedure Draw_Start; override;
    procedure Draw_End; override;
    procedure Draw_Down(button: Integer; shift: TShiftState; x, y: Integer); override;
    procedure Draw_Move(button: Integer; shift: TShiftState; x, y: Integer); override;
    procedure Draw_Up(button: Integer; shift: TShiftState; x, y: Integer); override;
    function CanCut: Boolean;
    procedure Delete;
    procedure Cut;
    procedure Copy;
    procedure Paste;
    procedure PasteBitmap(bm: TBitmap32);
    procedure SelectAll;
  end;

implementation

uses
  Math, BM32_Misc, Support_Cursors, ImageEditor_Form;

function ContrastRectColor(px: TColor32): TColor32;
begin
  if (px.a < 128) or (Integer(px.b) + Integer(px.g) + Integer(px.r) > 384) then
    Result := c32DkGray
  else
    Result := c32LtGray;
end;

{ DM_Select }

constructor DM_Select.Create;
begin
  inherited Create;
  selbm := TBitmap32.Create;
  maskbm := TBitmap32.Create;
  origbm := TBitmap32.Create;
  timer := TTimer.Create(nil);
  timer.Interval := 200;
  timer.OnTimer := DoTimer;
  step := 0;
  kind := 1;
  state := 0;
  dx := 0;
  dy := 0;
end;

destructor DM_Select.Destroy;
begin
  if timer <> nil then
    timer.Enabled := False;
  FreeAndNil(timer);
  FreeAndNil(selbm);
  FreeAndNil(maskbm);
  FreeAndNil(origbm);
  inherited Destroy;
end;

procedure DM_Select.SetHintCursor(code: Integer);
begin
  case code of
    10:
      begin
        ImageEditorForm.curhint := 'Select a region with the mouse';
        ImageEditorForm.TheImage.Cursor := crSRect;
      end;
    11:
      begin
        ImageEditorForm.curhint := 'Add a region with the mouse';
        ImageEditorForm.TheImage.Cursor := crSRectP;
      end;
    12:
      begin
        ImageEditorForm.curhint := 'Remove a region with the mouse';
        ImageEditorForm.TheImage.Cursor := crSRectM;
      end;
    20:
      begin
        ImageEditorForm.curhint := 'Click to select with magic wand';
        ImageEditorForm.TheImage.Cursor := crSWand;
      end;
    21:
      begin
        ImageEditorForm.curhint := 'Click to add with magic wand';
        ImageEditorForm.TheImage.Cursor := crSWandP;
      end;
    22:
      begin
        ImageEditorForm.curhint := 'Click to remove with magic wand';
        ImageEditorForm.TheImage.Cursor := crSWandM;
      end;
    30:
      begin
        ImageEditorForm.curhint := 'Spray selection with the mouse';
        ImageEditorForm.TheImage.Cursor := crSSpray;
      end;
    31:
      begin
        ImageEditorForm.curhint := 'Add selection by spraying';
        ImageEditorForm.TheImage.Cursor := crSSprayP;
      end;
    32:
      begin
        ImageEditorForm.curhint := 'Remove selection by spraying';
        ImageEditorForm.TheImage.Cursor := crSSprayM;
      end;
    50:
      begin
        ImageEditorForm.curhint := 'Move with the mouse, <Right> for copy';
        ImageEditorForm.TheImage.Cursor := crMove;
      end;
  end;
  ImageEditorForm.UpdateStatus;
end;

procedure DM_Select.Fill(x, y: Integer; remove: Boolean);
var
  w, h, stackTop, cap, cx, cy: Integer;
  startCol: TColor32;
  visited: array of Byte;
  stackX, stackY: array of Integer;

  procedure TryPixel(px, py: Integer);
  var
    c: TColor32;
    diff, dr, dg, db, da: Integer;
    idx: Integer;
  begin
    idx := px + py * w;
    visited[idx] := 1;
    c := origbm.GetPixel(px, py);
    if ImageEditorForm.coloronly then
    begin
      diff := (Abs(Integer(c.r) - Integer(startCol.r)) +
               Abs(Integer(c.g) - Integer(startCol.g)) +
               Abs(Integer(c.b) - Integer(startCol.b))) div 3;
    end
    else
    begin
      dr := Abs(Integer(c.a) * Integer(c.r) - Integer(startCol.a) * Integer(startCol.r)) div 256;
      dg := Abs(Integer(c.a) * Integer(c.g) - Integer(startCol.a) * Integer(startCol.g)) div 256;
      db := Abs(Integer(c.a) * Integer(c.b) - Integer(startCol.a) * Integer(startCol.b)) div 256;
      da := Abs(Integer(c.a) - Integer(startCol.a));
      diff := (dr + dg + db + da) div 4;
    end;

    if diff <= ImageEditorForm.tolerance then
    begin
      if remove then
        maskbm.Data[idx] := c32Transparent
      else
        maskbm.Data[idx] := c32White;

      if stackTop >= cap then
      begin
        cap := cap + 10000;
        SetLength(stackX, cap);
        SetLength(stackY, cap);
      end;
      stackX[stackTop] := px;
      stackY[stackTop] := py;
      Inc(stackTop);
    end;
  end;

begin
  w := origbm.Width;
  h := origbm.Height;
  if (x < 0) or (x >= w) or (y < 0) or (y >= h) then
    Exit;

  startCol := origbm.GetPixel(x, y);
  SetLength(visited, w * h);
  FillChar(visited[0], w * h, 0);

  cap := 10000;
  SetLength(stackX, cap);
  SetLength(stackY, cap);
  stackTop := 0;

  TryPixel(x, y);
  while stackTop > 0 do
  begin
    Dec(stackTop);
    cx := stackX[stackTop];
    cy := stackY[stackTop];
    if (cx > 0) and (visited[(cx - 1) + cy * w] = 0) then
      TryPixel(cx - 1, cy);
    if (cx < w - 1) and (visited[(cx + 1) + cy * w] = 0) then
      TryPixel(cx + 1, cy);
    if (cy > 0) and (visited[cx + (cy - 1) * w] = 0) then
      TryPixel(cx, cy - 1);
    if (cy < h - 1) and (visited[cx + (cy + 1) * w] = 0) then
      TryPixel(cx, cy + 1);
  end;
end;

procedure DM_Select.Spray(x, y: Integer; remove: Boolean);
var
  rad, minX, maxX, minY, maxY, ix, iy, r2: Integer;
begin
  rad := Round(Power(2.0, ImageEditorForm.drawsize));
  r2 := rad * rad;
  minX := Max(0, x - rad);
  maxX := Min(maskbm.Width - 1, x + rad);
  minY := Max(0, y - rad);
  maxY := Min(maskbm.Height - 1, y + rad);

  for ix := minX to maxX do
    for iy := minY to maxY do
      if (y - iy) * (y - iy) + (x - ix) * (x - ix) <= r2 then
      begin
        if remove then
          maskbm.SetPixel(ix, iy, c32Transparent)
        else
          maskbm.SetPixel(ix, iy, c32White);
      end;
end;

procedure DM_Select.SetKind(k: Integer);
begin
  kind := k;
  SetHintCursor(10 * k);
  ImageEditorForm.FillGroup.Visible := (k = 2);
end;

procedure DM_Select.DoTimer(Sender: TObject);
begin
  if state = 1 then
  begin
    Inc(step);
    Draw(True, False, False);
  end
  else if state = 5 then
  begin
    Inc(step);
    Draw(True, True, False);
  end;
end;

procedure DM_Select.CreateSelection(erase: Boolean);
var
  w, h, i, n: Integer;
  imgData, maskData, selData: PColor32Array;
begin
  w := maskbm.Width;
  h := maskbm.Height;
  selbm.Resize(w, h, c32Transparent);
  imgData := ImageEditorForm.curimage.Data;
  maskData := maskbm.Data;
  selData := selbm.Data;
  n := w * h;
  for i := 0 to n - 1 do
  begin
    if maskData[i].r <> 0 then
    begin
      selData[i] := imgData[i];
      if erase then
        imgData[i] := c32Transparent;
    end;
  end;
end;

procedure DM_Select.DrawSelect;
var
  w, h, ix, iy, tx, ty, idx: Integer;
  selData, maskData: PColor32Array;
begin
  w := maskbm.Width;
  h := maskbm.Height;
  selData := selbm.Data;
  maskData := maskbm.Data;
  for iy := 0 to h - 1 do
  begin
    ty := iy + dy;
    if (ty < 0) or (ty >= h) then
      Continue;
    for ix := 0 to w - 1 do
    begin
      idx := ix + w * iy;
      if maskData[idx].r <> 0 then
      begin
        tx := ix + dx;
        if (tx >= 0) and (tx < w) then
          ImageEditorForm.curimage.DrawPixel(tx, ty, selData[idx], ImageEditorForm.blendmode);
      end;
    end;
  end;
end;

procedure DM_Select.DrawMask;
var
  w, h, ix, iy, tx, ty, idx: Integer;
  imgData, maskData: PColor32Array;
  edge: Boolean;
begin
  imgData := ImageEditorForm.curimage.Data;
  maskData := maskbm.Data;
  w := maskbm.Width;
  h := maskbm.Height;
  for iy := 0 to h - 1 do
  begin
    ty := iy + dy;
    if (ty < 0) or (ty >= h) then
      Continue;
    for ix := 0 to w - 1 do
    begin
      tx := ix + dx;
      if (tx >= 0) and (tx < w) then
      begin
        idx := ix + w * iy;
        if maskData[idx].r <> 0 then
        begin
          edge := (ix <= 0) or (ix >= w - 1) or (iy <= 0) or (iy >= h - 1) or
                  (maskData[ix + w * (iy - 1)].r = 0) or
                  (maskData[ix + w * (iy + 1)].r = 0) or
                  (maskData[idx - 1].r = 0) or
                  (maskData[idx + 1].r = 0);
          if edge then
          begin
            if ((step + 100000 - iy - ix) mod 8) >= 4 then
              imgData[tx + w * ty] := c32Black
            else
              imgData[tx + w * ty] := c32White;
          end;
        end;
      end;
    end;
  end;
end;

procedure DM_Select.DrawSelRect;
var
  bm: TBitmap32;
  data: PColor32Array;
  w, h, l, t, r, b, i: Integer;
begin
  bm := ImageEditorForm.curimage;
  data := bm.Data;
  w := bm.Width;
  h := bm.Height;
  if (w <= 0) or (h <= 0) then
    Exit;

  l := Max(0, drawrect.Left);
  r := Min(w - 1, drawrect.Right);
  t := Max(0, drawrect.Top);
  b := Min(h - 1, drawrect.Bottom);

  for i := l to r do
    data[i + w * t] := ContrastRectColor(data[i + w * t]);
  for i := l to r do
    data[i + w * b] := ContrastRectColor(data[i + w * b]);
  for i := t + 1 to b - 1 do
    data[l + w * i] := ContrastRectColor(data[l + w * i]);
  for i := t + 1 to b - 1 do
    data[r + w * i] := ContrastRectColor(data[r + w * i]);
end;

procedure DM_Select.Draw(showmask, showsel, showrect: Boolean);
begin
  if (ImageEditorForm = nil) or (ImageEditorForm.curimage = nil) then
    Exit;
  ImageEditorForm.curimage.Assign(origbm);
  if showsel then
    DrawSelect;
  if showmask then
    DrawMask;
  if showrect then
    DrawSelRect;
  ImageEditorForm.DrawImage;
  ImageEditorForm.TheImage.Refresh;
end;

procedure DM_Select.Draw_Start;
begin
  ImageEditorForm.DrawModeGroup.Visible := True;
  state := 0;
  SetHintCursor(10 * kind);
end;

procedure DM_Select.Draw_End;
begin
  if (state >= 1) and (state <= 3) then
    Draw(False, False, False)
  else if (state = 4) or (state = 5) then
    Draw(False, True, False);
  state := 0;
  SetHintCursor(10 * kind);
end;

procedure DM_Select.Draw_Down(button: Integer; shift: TShiftState; x, y: Integer);
begin
  if state = 0 then
  begin
    origbm.Assign(ImageEditorForm.curimage);
    maskbm.Resize(ImageEditorForm.curimage.Width, ImageEditorForm.curimage.Height, c32Transparent);
    dx := 0;
    dy := 0;
    if kind = 1 then
    begin
      if ssCtrl in shift then state := 3 else state := 2;
      x1 := x;
      y1 := y;
      drawrect := Bounds(x, y, 0, 0);
    end
    else if kind = 2 then
    begin
      state := 1;
      Fill(x, y, ssCtrl in shift);
      Draw(True, False, False);
    end
    else
    begin
      if ssCtrl in shift then state := 3 else state := 2;
      x2 := x;
      y2 := y;
      Spray(x, y, ssCtrl in shift);
      Draw(True, False, False);
    end;
  end
  else if state = 1 then
  begin
    if ssShift in shift then
    begin
      if kind = 1 then
      begin
        state := 2;
        x1 := x;
        y1 := y;
      end
      else if kind = 2 then
      begin
        Fill(x, y, False);
        Draw(True, False, False);
      end
      else
      begin
        state := 2;
        x2 := x;
        y2 := y;
        Spray(x, y, False);
        Draw(True, False, False);
      end;
    end
    else if ssCtrl in shift then
    begin
      if kind = 1 then
      begin
        state := 3;
        x1 := x;
        y1 := y;
      end
      else if kind = 2 then
      begin
        Fill(x, y, True);
        Draw(True, False, False);
      end
      else
      begin
        state := 3;
        x2 := x;
        y2 := y;
        Spray(x, y, True);
        Draw(True, False, False);
      end;
    end
    else if maskbm.GetPixel(x, y).r <> 0 then
    begin
      state := 4;
      ImageEditorForm.curimage.Assign(origbm);
      ImageEditorForm.Backup_Save;
      CreateSelection(button = 0);
      origbm.Assign(ImageEditorForm.curimage);
      dx := 0;
      dy := 0;
      movx := x;
      movy := y;
      Draw(False, True, False);
      ImageEditorForm.ischanged := True;
    end
    else
    begin
      maskbm.Resize(ImageEditorForm.curimage.Width, ImageEditorForm.curimage.Height, c32Transparent);
      if kind = 1 then
      begin
        state := 2;
        x1 := x;
        y1 := y;
      end
      else if kind = 2 then
      begin
        Fill(x, y, False);
        Draw(True, False, False);
      end
      else
      begin
        state := 2;
        x2 := x;
        y2 := y;
        Spray(x, y, False);
        Draw(True, False, False);
      end;
    end;
  end
  else if state = 5 then
  begin
    if maskbm.GetPixel(x - dx, y - dy).a = 0 then
    begin
      Draw(False, True, False);
      origbm.Assign(ImageEditorForm.curimage);
      maskbm.Resize(ImageEditorForm.curimage.Width, ImageEditorForm.curimage.Height, c32Transparent);
      dx := 0;
      dy := 0;
      if kind = 1 then
      begin
        state := 2;
        x1 := x;
        y1 := y;
        drawrect := Bounds(x, y, 0, 0);
      end
      else if kind = 2 then
      begin
        state := 1;
        Fill(x, y, False);
        Draw(True, False, False);
      end
      else
      begin
        state := 2;
        x2 := x;
        y2 := y;
        Spray(x, y, False);
        Draw(True, False, False);
      end;
    end
    else
    begin
      state := 4;
      movx := x - dx;
      movy := y - dy;
      Draw(False, True, False);
      if button = 1 then
      begin
        ImageEditorForm.Backup_Save;
        origbm.Assign(ImageEditorForm.curimage);
        ImageEditorForm.ischanged := True;
      end;
    end;
  end;
end;

procedure DM_Select.Draw_Move(button: Integer; shift: TShiftState; x, y: Integer);
var
  dist, ddx, ddy, cx, cy: Double;
  i, steps: Integer;
begin
  case state of
    0:
      begin
        if ssShift in shift then
          SetHintCursor(10 * kind + 1)
        else if ssCtrl in shift then
          SetHintCursor(10 * kind + 2)
        else
          SetHintCursor(10 * kind);
      end;
    1:
      begin
        if (not (ssShift in shift)) and (not (ssCtrl in shift)) and
           (maskbm.GetPixel(x - dx, y - dy).r <> 0) then
          SetHintCursor(50)
        else if ssShift in shift then
          SetHintCursor(10 * kind + 1)
        else if ssCtrl in shift then
          SetHintCursor(10 * kind + 2)
        else
          SetHintCursor(10 * kind);
      end;
    2, 3:
      begin
        if kind = 1 then
        begin
          drawrect.Left := Min(x1, x);
          drawrect.Right := Max(x1, x);
          drawrect.Top := Min(y1, y);
          drawrect.Bottom := Max(y1, y);
          Draw(True, False, True);
        end
        else
        begin
          dist := Sqrt(1.0 * (y - y2) * (y - y2) + 1.0 * (x - x2) * (x - x2));
          if dist >= 1.0 then
          begin
            ddx := (x - x2) / dist;
            ddy := (y - y2) / dist;
            cx := x2;
            cy := y2;
            steps := Floor(dist);
            for i := 0 to steps do
            begin
              Spray(Round(cx), Round(cy), state = 3);
              cx := cx + ddx;
              cy := cy + ddy;
            end;
            x2 := x;
            y2 := y;
            Draw(True, False, False);
          end;
        end;
      end;
    4:
      begin
        dx := x - movx;
        dy := y - movy;
        Draw(False, True, False);
        ImageEditorForm.ischanged := True;
      end;
    5:
      begin
        if maskbm.GetPixel(x - dx, y - dy).r = 0 then
          SetHintCursor(10 * kind)
        else
          SetHintCursor(50);
      end;
  end;
end;

procedure DM_Select.Draw_Up(button: Integer; shift: TShiftState; x, y: Integer);
begin
  case state of
    2:
      begin
        if kind = 1 then
        begin
          maskbm.FillRect(drawrect.Left, drawrect.Top,
            drawrect.Right - drawrect.Left + 1,
            drawrect.Bottom - drawrect.Top + 1,
            c32White, bmReplace);
          Draw(True, False, False);
        end;
        state := 1;
      end;
    3:
      begin
        if kind = 1 then
        begin
          maskbm.FillRect(drawrect.Left, drawrect.Top,
            drawrect.Right - drawrect.Left + 1,
            drawrect.Bottom - drawrect.Top + 1,
            c32Transparent, bmReplace);
          Draw(True, False, False);
        end;
        state := 1;
      end;
    4:
      state := 5;
  end;
end;

function DM_Select.CanCut: Boolean;
begin
  Result := (state = 1) or (state = 5);
end;

procedure DM_Select.Delete;
begin
  if (state = 1) or (state = 5) then
  begin
    if state = 1 then
    begin
      ImageEditorForm.curimage.Assign(origbm);
      ImageEditorForm.Backup_Save;
      CreateSelection(True);
      origbm.Assign(ImageEditorForm.curimage);
    end;
    selbm.Fill(c32Transparent, bmReplace);
    ImageEditorForm.ischanged := True;
    Draw_End;
  end;
end;

procedure DM_Select.CutCopy(docut: Boolean);
var
  tmp: TBitmap32;
begin
  if (state = 1) or (state = 5) then
  begin
    if state = 1 then
    begin
      ImageEditorForm.curimage.Assign(origbm);
      if docut then
        ImageEditorForm.Backup_Save;
      CreateSelection(docut);
      if docut then
        origbm.Assign(ImageEditorForm.curimage);
    end;
    tmp := TBitmap32.Create(selbm);
    try
      tmp.Crop(0);
      if (tmp.Width > 0) or (tmp.Height > 0) then
      begin
        BM32_CopyToClipboard(tmp);
        if docut then
        begin
          selbm.Fill(c32Transparent, bmReplace);
          ImageEditorForm.ischanged := True;
          Draw_End;
        end;
      end;
    finally
      tmp.Free;
    end;
  end;
end;

procedure DM_Select.Cut;
begin
  CutCopy(True);
end;

procedure DM_Select.Copy;
begin
  CutCopy(False);
end;

procedure DM_Select.Paste;
var
  bm: TBitmap32;
begin
  bm := BM32_PasteFromClipboard;
  if bm <> nil then
  begin
    try
      PasteBitmap(bm);
    finally
      bm.Free;
    end;
  end;
end;

procedure DM_Select.PasteBitmap(bm: TBitmap32);
begin
  if (bm = nil) or bm.IsEmpty then
    Exit;
  Draw_End;
  maskbm.Resize(ImageEditorForm.curimage.Width, ImageEditorForm.curimage.Height, c32Transparent);
  maskbm.FillRect(0, 0, bm.Width, bm.Height, c32White, bmReplace);
  selbm.Resize(ImageEditorForm.curimage.Width, ImageEditorForm.curimage.Height, c32Transparent);
  selbm.Draw(0, 0, bm, bmReplace);
  dx := Round(100.0 * ImageEditorForm.hscroll / ImageEditorForm.zoom);
  dy := Round(100.0 * ImageEditorForm.vscroll / ImageEditorForm.zoom);
  state := 5;
  origbm.Assign(ImageEditorForm.curimage);
  ImageEditorForm.Backup_Save;
  ImageEditorForm.ischanged := True;
  Draw(True, True, False);
end;

procedure DM_Select.SelectAll;
begin
  origbm.Assign(ImageEditorForm.curimage);
  maskbm.Resize(ImageEditorForm.curimage.Width, ImageEditorForm.curimage.Height, c32White);
  state := 1;
  dx := 0;
  dy := 0;
  Draw(True, False, False);
end;

end.
