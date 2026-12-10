unit Animation_Strip;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, StdCtrls,
  Spin,
  Animation_Class;

type
  TStripForm = class(TForm)
    ButtonPanel: TPanel;
    CancelBtn: TButton;
    HCellEdit: TSpinEdit;
    OKBtn: TButton;
    VCellEdit: TSpinEdit;
    XOffsetEdit: TSpinEdit;
    YOffsetEdit: TSpinEdit;
    XSepEdit: TSpinEdit;
    YSepEdit: TSpinEdit;
    Label1: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    Label5: TLabel;
    Label6: TLabel;
    Label7: TLabel;
    Label8: TLabel;
    ScrollBox1: TScrollBox;
    NumberEdit: TSpinEdit;
    WidthEdit: TSpinEdit;
    TheImage: TImage;
    Label12: TLabel;
    Label13: TLabel;
    HeightEdit: TSpinEdit;
    RowNumberEdit: TSpinEdit;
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
    { Private declarations }
  public
    { Public declarations }
  end;

var
  StripForm: TStripForm;

function CreateAnimationFromStrip(fname: string): TAnimation;
function AddAnimationFromStrip(fname: string; ww, hh: Integer): TAnimation;

implementation

{$R *.lfm}

var
  thebitmap: TBitmap;
  xoff: Integer = 0;
  yoff: Integer = 0;
  xcelloff: Integer = 0;
  ycelloff: Integer = 0;
  xsep: Integer = 0;
  ysep: Integer = 0;
  w: Integer = 32;
  h: Integer = 32;
  rownumb: Integer = 1;
  imgnumb: Integer = 1;
  but: Boolean = False;

function DoIt(fname: string): TAnimation;
var
  pic: TPicture;
  bmp: TBitmap;
  i, xx, yy, cnt: Integer;
begin
  Result := nil;
  pic := TPicture.Create;
  try
    pic.LoadFromFile(fname);
  except
    ShowMessage('Could not load the file.');
    pic.Free;
    Exit;
  end;

  thebitmap := TBitmap.Create;
  thebitmap.Width := pic.Width;
  thebitmap.Height := pic.Height;
  thebitmap.Canvas.Draw(0, 0, pic.Graphic);
  pic.Free;

  if (StripForm.ShowModal = mrCancel) or (imgnumb <= 0) then
  begin
    thebitmap.Free;
    Result := nil;
    Exit;
  end;

  Result := TAnimation.Create(w, h);
  xx := xoff + xcelloff * w;
  yy := yoff + ycelloff * h;
  cnt := 0;
  for i := 0 to imgnumb - 1 do
  begin
    bmp := TBitmap.Create;
    bmp.Width := w;
    bmp.Height := h;
    bmp.Canvas.CopyRect(Rect(0, 0, w, h), thebitmap.Canvas, Rect(xx, yy, xx + w, yy + h));
    Result.Add(bmp);
    bmp.Free;
    if cnt = rownumb - 1 then
    begin
      xx := xoff + xcelloff * w;
      yy := yy + h + ysep;
      cnt := 0;
    end
    else
    begin
      xx := xx + w + xsep;
      Inc(cnt);
    end;
  end;
  thebitmap.Free;
end;

function CreateAnimationFromStrip(fname: string): TAnimation;
begin
  StripForm.WidthEdit.Enabled := True;
  StripForm.HeightEdit.Enabled := True;
  Result := DoIt(fname);
end;

function AddAnimationFromStrip(fname: string; ww, hh: Integer): TAnimation;
begin
  w := ww;
  h := hh;
  StripForm.WidthEdit.Enabled := False;
  StripForm.HeightEdit.Enabled := False;
  Result := DoIt(fname);
end;

procedure DrawIt;
var
  bmp: TBitmap;
  i, xx, yy: Integer;
begin
  bmp := StripForm.TheImage.Picture.Bitmap;
  bmp.Canvas.Draw(0, 0, thebitmap);
  if rownumb = 0 then Exit;
  for i := 0 to imgnumb - 1 do
  begin
    xx := xoff + xcelloff * w + (w + xsep) * (i mod rownumb);
    yy := yoff + ycelloff * h + (h + ysep) * (i div rownumb);
    bmp.Canvas.Pen.Color := clWhite;
    bmp.Canvas.Pen.Mode := pmXor;
    bmp.Canvas.Brush.Style := bsClear;
    bmp.Canvas.Rectangle(xx, yy, xx + w, yy + h);
  end;
end;

procedure FillIn;
begin
  StripForm.XOffsetEdit.Value := xoff;
  StripForm.YOffsetEdit.Value := yoff;
  StripForm.HCellEdit.Value := xcelloff;
  StripForm.VCellEdit.Value := ycelloff;
  StripForm.XSepEdit.Value := xsep;
  StripForm.YSepEdit.Value := ysep;
  StripForm.NumberEdit.Value := imgnumb;
  StripForm.RowNumberEdit.Value := rownumb;
  StripForm.WidthEdit.Value := w;
  StripForm.HeightEdit.Value := h;
end;

procedure TStripForm.FormShow(Sender: TObject);
begin
  FillIn;
  TheImage.Picture.Assign(thebitmap);
  TheImage.Width := thebitmap.Width;
  TheImage.Height := thebitmap.Height;
  DrawIt;
end;

procedure TStripForm.NumberEditChange(Sender: TObject);
begin
  imgnumb := TSpinEdit(Sender).Value;
  DrawIt;
end;

procedure TStripForm.RownumberEditChange(Sender: TObject);
begin
  rownumb := TSpinEdit(Sender).Value;
  DrawIt;
end;

procedure TStripForm.WidthEditChange(Sender: TObject);
begin
  w := TSpinEdit(Sender).Value;
  DrawIt;
end;

procedure TStripForm.HeightEditChange(Sender: TObject);
begin
  h := TSpinEdit(Sender).Value;
  DrawIt;
end;

procedure TStripForm.XSepEditChange(Sender: TObject);
begin
  xsep := TSpinEdit(Sender).Value;
  DrawIt;
end;

procedure TStripForm.YSepEditChange(Sender: TObject);
begin
  ysep := TSpinEdit(Sender).Value;
  DrawIt;
end;

procedure TStripForm.XOffsetEditChange(Sender: TObject);
begin
  xoff := TSpinEdit(Sender).Value;
  DrawIt;
end;

procedure TStripForm.YOffsetEditChange(Sender: TObject);
begin
  yoff := TSpinEdit(Sender).Value;
  DrawIt;
end;

procedure TStripForm.HCellEditChange(Sender: TObject);
begin
  xcelloff := TSpinEdit(Sender).Value;
  DrawIt;
end;

procedure TStripForm.VCellEditChange(Sender: TObject);
begin
  ycelloff := TSpinEdit(Sender).Value;
  DrawIt;
end;

procedure TStripForm.TheImageMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  but := Button = mbLeft;
  TheImageMouseMove(Sender, Shift, X, Y);
end;

procedure TStripForm.TheImageMouseMove(Sender: TObject; Shift: TShiftState;
  X, Y: Integer);
begin
  if not but then Exit;
  xcelloff := 0;
  ycelloff := 0;
  xoff := X;
  yoff := Y;
  FillIn;
  DrawIt;
end;

procedure TStripForm.TheImageMouseUp(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  but := False;
end;

end.
