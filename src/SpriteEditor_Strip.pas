unit SpriteEditor_Strip;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, StdCtrls,
  Buttons, MOcomponents, BM32_Color, BM32_Bitmap, SpriteEditor_Class;

type
  TStripForm = class(TForm)
    ButtonPanel: TPanel;
    Label1: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    Label5: TLabel;
    Label6: TLabel;
    Label7: TLabel;
    Label8: TLabel;
    ScrollBox1: TScrollBox;
    TheImage: TImage;
    Label12: TLabel;
    Label13: TLabel;
    NumberEdit: TValueEdit;
    RowNumberEdit: TValueEdit;
    WidthEdit: TValueEdit;
    HeightEdit: TValueEdit;
    HCellEdit: TValueEdit;
    VCellEdit: TValueEdit;
    XOffsetEdit: TValueEdit;
    YOffsetEdit: TValueEdit;
    XSepEdit: TValueEdit;
    YSepEdit: TValueEdit;
    BitBtn1: TBitBtn;
    BitBtn2: TBitBtn;
    procedure FormShow(Sender: TObject);
    procedure NumberEditChange(Sender: TObject);
    procedure RownumberEditChange(Sender: TObject);
    procedure WidthEditChange(Sender: TObject);
    procedure HeightEditChange(Sender: TObject);
    procedure XSepEditChange(Sender: TObject);
    procedure YSepEditChange(Sender: TObject);
    procedure XOffsetEditChange(Sender: TObject);
    procedure YOffsetEditChange(Sender: TObject);
    procedure HCellEditChange(Sender: TObject);
    procedure VCellEditChange(Sender: TObject);
    procedure TheImageMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure TheImageMouseMove(Sender: TObject; Shift: TShiftState;
      X, Y: Integer);
    procedure TheImageMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
  private
  public
  end;

var
  StripForm: TStripForm;

function GetStrip(bm: TBitmap32; w, h: Integer): TEditSprite;

implementation

uses
  Editor_TransparencyForm;

{$R *.lfm}

var
  thebm: TBitmap32 = nil;
  xoffset: Integer = 0;
  yoffset: Integer = 0;
  hcell: Integer = 0;
  vcell: Integer = 0;
  xsep: Integer = 0;
  ysep: Integer = 0;
  swidth: Integer = 32;
  sheight: Integer = 32;
  rownumb: Integer = 1;
  numb: Integer = 1;
  FStripDragging: Boolean = False;
  FStripUpdating: Boolean = False;

procedure DrawStrip;
var
  bg: TBitmap32;
  bmp: TBitmap;
  i, rx, ry, rnum: Integer;
begin
  if (StripForm = nil) or (thebm = nil) or thebm.IsEmpty then
    Exit;

  bg := CreateTransparencyBitmap32(thebm.Width, thebm.Height);
  try
    bg.Draw(0, 0, thebm, bmBlend);
    bmp := bg.CreateBitmap;
    try
      StripForm.TheImage.Picture.Assign(bmp);
    finally
      bmp.Free;
    end;
  finally
    bg.Free;
  end;

  if rownumb > 0 then
    rnum := rownumb
  else
    rnum := 1;

  bmp := StripForm.TheImage.Picture.Bitmap;
  for i := 0 to numb - 1 do
  begin
    rx := xoffset + hcell * (swidth + xsep) + (i mod rnum) * (swidth + xsep);
    ry := yoffset + vcell * (sheight + ysep) + (i div rnum) * (sheight + ysep);
    bmp.Canvas.Pen.Color := clWhite;
    bmp.Canvas.Pen.Mode := pmXor;
    bmp.Canvas.Brush.Style := bsClear;
    bmp.Canvas.Rectangle(rx, ry, rx + swidth, ry + sheight);
  end;
  StripForm.TheImage.Refresh;
end;

procedure UpdateEdits;
begin
  if StripForm = nil then
    Exit;
  FStripUpdating := True;
  try
    StripForm.XOffsetEdit.Value := xoffset;
    StripForm.YOffsetEdit.Value := yoffset;
    StripForm.HCellEdit.Value := hcell;
    StripForm.VCellEdit.Value := vcell;
    StripForm.XSepEdit.Value := xsep;
    StripForm.YSepEdit.Value := ysep;
    StripForm.NumberEdit.Value := numb;
    StripForm.RowNumberEdit.Value := rownumb;
    StripForm.WidthEdit.Value := swidth;
    StripForm.HeightEdit.Value := sheight;
  finally
    FStripUpdating := False;
  end;
end;

function GetStrip(bm: TBitmap32; w, h: Integer): TEditSprite;
var
  sub: TBitmap32;
  xx, yy, col, i, rnum: Integer;
begin
  Result := nil;
  if (bm = nil) or bm.IsEmpty then
    Exit;
  if StripForm = nil then
    StripForm := TStripForm.Create(Application);

  if w > 0 then swidth := w else swidth := 32;
  if h > 0 then sheight := h else sheight := 32;
  thebm := bm;
  FStripDragging := False;

  if (StripForm.ShowModal <> mrCancel) and (numb > 0) and (swidth > 0) and (sheight > 0) then
  begin
    Result := TEditSprite.Create;
    sub := TBitmap32.Create(swidth, sheight);
    try
      if rownumb > 0 then rnum := rownumb else rnum := 1;
      xx := xoffset + hcell * (swidth + xsep);
      yy := yoffset + vcell * (sheight + ysep);
      col := 0;
      for i := 0 to numb - 1 do
      begin
        sub.Fill(c32Transparent, bmReplace);
        sub.DrawPart(0, 0, thebm, xx, yy, swidth, sheight, bmReplace);
        Result.Add(sub);
        if col = rnum - 1 then
        begin
          xx := xoffset + hcell * (swidth + xsep);
          Inc(yy, sheight + ysep);
          col := 0;
        end
        else
        begin
          Inc(xx, swidth + xsep);
          Inc(col);
        end;
      end;
    finally
      sub.Free;
    end;
  end;
end;

{ TStripForm }

procedure TStripForm.FormShow(Sender: TObject);
begin
  UpdateEdits;
  if thebm <> nil then
  begin
    TheImage.Width := thebm.Width;
    TheImage.Height := thebm.Height;
  end;
  DrawStrip;
end;

procedure TStripForm.NumberEditChange(Sender: TObject);
begin
  if FStripUpdating then Exit;
  numb := NumberEdit.Value;
  DrawStrip;
end;

procedure TStripForm.RownumberEditChange(Sender: TObject);
begin
  if FStripUpdating then Exit;
  rownumb := RowNumberEdit.Value;
  DrawStrip;
end;

procedure TStripForm.WidthEditChange(Sender: TObject);
begin
  if FStripUpdating then Exit;
  swidth := WidthEdit.Value;
  DrawStrip;
end;

procedure TStripForm.HeightEditChange(Sender: TObject);
begin
  if FStripUpdating then Exit;
  sheight := HeightEdit.Value;
  DrawStrip;
end;

procedure TStripForm.XSepEditChange(Sender: TObject);
begin
  if FStripUpdating then Exit;
  xsep := XSepEdit.Value;
  DrawStrip;
end;

procedure TStripForm.YSepEditChange(Sender: TObject);
begin
  if FStripUpdating then Exit;
  ysep := YSepEdit.Value;
  DrawStrip;
end;

procedure TStripForm.XOffsetEditChange(Sender: TObject);
begin
  if FStripUpdating then Exit;
  xoffset := XOffsetEdit.Value;
  DrawStrip;
end;

procedure TStripForm.YOffsetEditChange(Sender: TObject);
begin
  if FStripUpdating then Exit;
  yoffset := YOffsetEdit.Value;
  DrawStrip;
end;

procedure TStripForm.HCellEditChange(Sender: TObject);
begin
  if FStripUpdating then Exit;
  hcell := HCellEdit.Value;
  DrawStrip;
end;

procedure TStripForm.VCellEditChange(Sender: TObject);
begin
  if FStripUpdating then Exit;
  vcell := VCellEdit.Value;
  DrawStrip;
end;

procedure TStripForm.TheImageMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  FStripDragging := (Button = mbLeft);
  TheImageMouseMove(Sender, Shift, X, Y);
end;

procedure TStripForm.TheImageMouseMove(Sender: TObject; Shift: TShiftState;
  X, Y: Integer);
begin
  if FStripDragging then
  begin
    hcell := 0;
    vcell := 0;
    xoffset := X;
    yoffset := Y;
    UpdateEdits;
    DrawStrip;
  end;
end;

procedure TStripForm.TheImageMouseUp(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  FStripDragging := False;
end;

end.
