unit Image_EditForm;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, StdCtrls,
  ComCtrls, Buttons, Menus, Clipbrd, Math, LResources;

type

  { TImgEditForm }

  TImgEditForm = class(TForm)
    SavePictureDialog1: TSaveDialog;
    ScrollBox1: TScrollBox;
    Panel1: TPanel;
    StatusBar1: TStatusBar;
    Panel2: TPanel;
    TheImage: TImage;
    ColorDialog1: TColorDialog;
    ZoomInBtn: TSpeedButton;
    ZoomOutBtn: TSpeedButton;
    PaintBtn: TSpeedButton;
    FillBtn: TSpeedButton;
    RectangleBtn: TSpeedButton;
    LineBtn: TSpeedButton;
    EllipseBtn: TSpeedButton;
    RoundRectBtn: TSpeedButton;
    MainMenu1: TMainMenu;
    ToolBar: TToolBar;
    File1: TMenuItem;
    SaveAs1: TMenuItem;
    N1: TMenuItem;
    CloseSavingChanges1: TMenuItem;
    Edit1: TMenuItem;
    Undo1: TMenuItem;
    N2: TMenuItem;
    Image1: TMenuItem;
    MoveLeft1: TMenuItem;
    MoveRight1: TMenuItem;
    MoveUp1: TMenuItem;
    MoveDown1: TMenuItem;
    ToolButton1: TToolButton;
    ToolButton2: TToolButton;
    ToolButton3: TToolButton;
    ToolButton4: TToolButton;
    ToolButton5: TToolButton;
    ToolButton6: TToolButton;
    Colorize1: TMenuItem;
    N6: TMenuItem;
    BlackandWhite1: TMenuItem;
    Intensity1: TMenuItem;
    N7: TMenuItem;
    Blur1: TMenuItem;
    Transform1: TMenuItem;
    Mirrorhorizontal1: TMenuItem;
    Flipvertical1: TMenuItem;
    N4: TMenuItem;
    Rotate90clockwise1: TMenuItem;
    Rotate90counter1: TMenuItem;
    Rotate1801: TMenuItem;
    Rotate1: TMenuItem;
    N5: TMenuItem;
    Resizecanvas1: TMenuItem;
    Scale1: TMenuItem;
    Clear1: TMenuItem;
    GradientFill1: TMenuItem;
    Transparency1: TMenuItem;
    Copy1: TMenuItem;
    N3: TMenuItem;
    Paste1: TMenuItem;
    N8: TMenuItem;
    Shift1: TMenuItem;
    Fade1: TMenuItem;
    Panel20: TPanel;
    ColorImage2: TImage;
    Label1: TLabel;
    Label2: TLabel;
    UndoBtn: TToolButton;
    CopyBtn: TToolButton;
    PasteBtn: TToolButton;
    ToolButton10: TToolButton;
    InterfaceTimer: TTimer;
    ImageTimer: TTimer;
    GetColorBtn: TSpeedButton;
    SprayBtn: TSpeedButton;
    ShapePanel: TPanel;
    SpeedButton8: TSpeedButton;
    SpeedButton9: TSpeedButton;
    SpeedButton10: TSpeedButton;
    LinePanel: TPanel;
    SpeedButton2: TSpeedButton;
    SpeedButton4: TSpeedButton;
    SpeedButton6: TSpeedButton;
    SpeedButton11: TSpeedButton;
    SpeedButton12: TSpeedButton;
    SprayPanel: TPanel;
    SpeedButton13: TSpeedButton;
    SpeedButton14: TSpeedButton;
    SpeedButton15: TSpeedButton;
    Stretch1: TMenuItem;
    ChangeColorBtn: TSpeedButton;
    TextBtn: TSpeedButton;
    FontDialog1: TFontDialog;
    Text1: TMenuItem;
    LeftAlign1: TMenuItem;
    CenterAlign1: TMenuItem;
    RightAlign1: TMenuItem;
    Font1: TMenuItem;
    N10: TMenuItem;
    ToolButton7: TToolButton;
    GridBtn: TToolButton;
    Panel3: TPanel;
    ColorImage1: TImage;
    LeftColBut: TShape;
    RightColBut: TShape;
    BackgroundBtn: TShape;
    ShiftHue1: TMenuItem;
    ColorizePartial1: TMenuItem;
    New1: TMenuItem;
    N9: TMenuItem;
    ToolButton9: TToolButton;
    NewBtn: TToolButton;
    Outline1: TMenuItem;
    Boundary1: TMenuItem;
    SelectBtn: TSpeedButton;
    Invert1: TMenuItem;
    SelectAll1: TMenuItem;
    ToolButton8: TToolButton;
    PreviousBtn: TToolButton;
    NextBtn: TToolButton;
    PreviousImage1: TMenuItem;
    NextImage1: TMenuItem;
    N11: TMenuItem;
    procedure FormShow(Sender: TObject);
    procedure TheImageMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure ZoomInBtnClick(Sender: TObject);
    procedure ZoomOutBtnClick(Sender: TObject);
    procedure TheImageMouseMove(Sender: TObject; Shift: TShiftState;
      X, Y: Integer);
    procedure TheImageMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure DrawBtnClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure ColorMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure CloseSavingChanges1Click(Sender: TObject);
    procedure Undo1Click(Sender: TObject);
    procedure MoveLeft1Click(Sender: TObject);
    procedure MoveRight1Click(Sender: TObject);
    procedure MoveUp1Click(Sender: TObject);
    procedure MoveDown1Click(Sender: TObject);
    procedure SaveAs1Click(Sender: TObject);
    procedure Colorize1Click(Sender: TObject);
    procedure Mirrorhorizontal1Click(Sender: TObject);
    procedure Flipvertical1Click(Sender: TObject);
    procedure Rotate90clockwise1Click(Sender: TObject);
    procedure Rotate90counterclockwise1Click(Sender: TObject);
    procedure Rotate1801Click(Sender: TObject);
    procedure Rotate1Click(Sender: TObject);
    procedure Scale1Click(Sender: TObject);
    procedure BlackandWhite1Click(Sender: TObject);
    procedure Intensity1Click(Sender: TObject);
    procedure Blur1Click(Sender: TObject);
    procedure Resizecanvas1Click(Sender: TObject);
    procedure Clear1Click(Sender: TObject);
    procedure GradientFill1Click(Sender: TObject);
    procedure Transparency1Click(Sender: TObject);
    procedure Copy1Click(Sender: TObject);
    procedure Paste1Click(Sender: TObject);
    procedure Shift1Click(Sender: TObject);
    procedure Fade1Click(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure ColorImageMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure ColorImageMouseMove(Sender: TObject; Shift: TShiftState;
      X, Y: Integer);
    procedure ColorImageMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure Edit1Click(Sender: TObject);
    procedure InterfaceTimerTimer(Sender: TObject);
    procedure ImageTimerTimer(Sender: TObject);
    procedure ShapeStyleClick(Sender: TObject);
    procedure LineWidthClick(Sender: TObject);
    procedure SpraySizeClick(Sender: TObject);
    procedure Stretch1Click(Sender: TObject);
    procedure ChangeColorBtnClick(Sender: TObject);
    procedure Font1Click(Sender: TObject);
    procedure RightAlign1Click(Sender: TObject);
    procedure Image1Click(Sender: TObject);
    procedure Transform1Click(Sender: TObject);
    procedure File1Click(Sender: TObject);
    procedure GridBtnClick(Sender: TObject);
    procedure LeftColButMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure RightColButMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure ShiftHue1Click(Sender: TObject);
    procedure ColorizePartial1Click(Sender: TObject);
    procedure New1Click(Sender: TObject);
    procedure Outline1Click(Sender: TObject);
    procedure Boundary1Click(Sender: TObject);
    procedure FormKeyPress(Sender: TObject; var Key: Char);
    procedure Invert1Click(Sender: TObject);
    procedure SelectAll1Click(Sender: TObject);
    procedure PreviousImage1Click(Sender: TObject);
    procedure NextImage1Click(Sender: TObject);
  private
    { Private declarations }
    procedure SetLeftColor(col: TColor);
    procedure SetRightColor(col: TColor);
    procedure AssignTheBitmap(bmp: TBitmap; makeimg: Boolean);
  public
    { Public declarations }
  end;

var
  ImgEditForm: TImgEditForm;

function Image_Edit(var bmp: TBitmap; resizable, transparent, reset,
  hasprev, hasnext: Boolean; var nextact: Integer): Boolean;

implementation

uses
  Support_Color, Support_Bitmap24, Support_File, Support_ValuesDialog,
  Image_GradientDialog, Image_HueDialog, Image_ResizeDialog, Image_ValueDialog,
  Maker_Preferences, Maker_Images, Maker_Form;

{$R *.lfm}

const
  thebitmap: TBitmap = nil;
  scalefactor: Integer = 1;
  undoimg: TBitmap = nil;
  saveimg: TBitmap = nil;
  drawmode: Integer = 1;
  showgrid: Boolean = False;
  currentmode: Integer = 0;
  mbutton: Integer = -1;
  theselection: TBitmap = nil;
  selmode: Integer = 0;
  linewidth: Integer = 1;
  spraysize: Integer = 12;
  shapestyle: Integer = 0;
  textalign: Integer = 0;

var
  thecanvas: TCanvas;
  istransparent: Boolean;
  isresizable: Boolean;
  ischanged: Boolean;
  savechanges: Boolean;
  nextaction: Integer;
  xstart, ystart: Integer;
  leftcolor, rightcolor: TColor;
  colimg1, colimg2: TBitmap;
  selx1, sely1, selx2, sely2: Integer;
  selw, selh: Integer;
  selxoff, selyoff: Integer;
  paintcol: TColor;
  pxl, pyl: Integer;
  spraycol: TColor;
  spxl, spyl: Integer;
  linecol: TColor;
  lxl, lyl: Integer;
  shapecol1, shapecol2: TColor;
  sxl, syl: Integer;
  thetext: string;
  xtext, ytext: Integer;
  xofftext, yofftext: Integer;
  textleftcol: Boolean;

procedure PrepareTheBitmap;
begin
  if thebitmap <> nil then
    thebitmap.Canvas.AntialiasingMode := amOff;
end;

function Image_Edit_External(var bmp: TBitmap; resizable,
  transparent: Boolean): Boolean;
var
  fn: string;
  tmpbmp: TBitmap;
begin
  fn := File_TempFile('.bmp');
  tmpbmp := TBitmap.Create;
  tmpbmp.Width := bmp.Width;
  tmpbmp.Height := bmp.Height;
  tmpbmp.Canvas.Draw(0, 0, bmp);
  tmpbmp.SaveToFile(fn);
  MainForm.Hide;
  {$IFDEF DARWIN}
  Result := File_ShellExecute('open', '-W -n -a "' + pref_imageeditor + '" "' + fn + '"',
    ExtractFilePath(pref_imageeditor), True);
  {$ELSE}
  Result := File_ShellExecute(pref_imageeditor, '"' + fn + '"',
    ExtractFilePath(pref_imageeditor), True);
  {$ENDIF}
  MainForm.Show;
  if not FileExists(fn) then
  begin
    ShowMessage('Failed to read back the image file.');
  end
  else
  begin
    tmpbmp.LoadFromFile(fn);
    if resizable then
    begin
      bmp.Width := tmpbmp.Width;
      bmp.Height := tmpbmp.Height;
    end;
    bmp.Canvas.Draw(0, 0, tmpbmp);
    DeleteFile(fn);
    tmpbmp.Free;
  end;
end;

function Image_Edit(var bmp: TBitmap; resizable, transparent, reset,
  hasprev, hasnext: Boolean; var nextact: Integer): Boolean;
begin
  if (not pref_imageeditorinternal) and (pref_imageeditor <> '') and
     FileExists(pref_imageeditor) then
  begin
    Result := Image_Edit_External(bmp, resizable, transparent);
    Exit;
  end;

  if bmp.PixelFormat <> pf24bit then
  begin
    Result := False;
    ShowMessage('Internal error: Image is not 24-bit.');
    Exit;
  end;

  thebitmap := TBitmap.Create;
  thebitmap.PixelFormat := pf24bit;
  thebitmap.Assign(bmp);
  PrepareTheBitmap;
  thebitmap.Transparent := False;

  istransparent := transparent;
  isresizable := resizable;
  ischanged := False;
  savechanges := False;

  if reset then
  begin
    scalefactor := 1;
    ImgEditForm.ScrollBox1.HorzScrollBar.Position := 0;
    ImgEditForm.ScrollBox1.VertScrollBar.Position := 0;
  end;

  ImgEditForm.ZoomInBtn.Visible := scalefactor < 16;
  ImgEditForm.ZoomOutBtn.Visible := scalefactor > 1;
  nextaction := 0;

  ImgEditForm.Resizecanvas1.Visible := resizable;
  ImgEditForm.Stretch1.Visible := resizable;
  ImgEditForm.New1.Visible := resizable;
  ImgEditForm.NewBtn.Visible := resizable;

  ImgEditForm.PreviousBtn.Enabled := hasprev;
  ImgEditForm.PreviousImage1.Enabled := hasprev;
  ImgEditForm.NextBtn.Enabled := hasnext;
  ImgEditForm.NextImage1.Enabled := hasnext;
  ImgEditForm.PreviousBtn.Visible := hasprev or hasnext;
  ImgEditForm.PreviousImage1.Visible := hasprev or hasnext;
  ImgEditForm.NextBtn.Visible := hasprev or hasnext;
  ImgEditForm.NextImage1.Visible := hasprev or hasnext;

  ImgEditForm.ShowModal;
  nextact := nextaction;

  if savechanges then
  begin
    bmp.Assign(thebitmap);
    thebitmap.Free;
    Result := True;
  end
  else
  begin
    Result := False;
    thebitmap.Free;
  end;
end;

procedure SetHelpStatus(mode: Integer);
begin
  case mode of
    0: ImgEditForm.StatusBar1.Panels[1].Text := '';
    1: ImgEditForm.StatusBar1.Panels[1].Text := 'Paint using the mouse button. Hold <Cmd> to pick a color.';
    2: ImgEditForm.StatusBar1.Panels[1].Text := 'Pick the left or right color with the mouse buttons.';
    3: ImgEditForm.StatusBar1.Panels[1].Text := 'Fill using the left or right mouse button.';
    4: ImgEditForm.StatusBar1.Panels[1].Text := 'Draw a line. Hold <Shift> for diagonal lines.';
    5: ImgEditForm.StatusBar1.Panels[1].Text := 'Draw a rectangle. Hold <Shift> for squares.';
    7: ImgEditForm.StatusBar1.Panels[1].Text := 'Draw an ellipse. Hold <Shift> for circles.';
    9: ImgEditForm.StatusBar1.Panels[1].Text := 'Draw a rounded rectangle. Hold <Shift> for squares.';
    11: ImgEditForm.StatusBar1.Panels[1].Text := 'Spray paint by holding the mouse button.';
    12: ImgEditForm.StatusBar1.Panels[1].Text := 'Draw a text. Indicate the position with the mouse.';
    15: ImgEditForm.StatusBar1.Panels[1].Text := 'Select a region with the mouse.';
    16: ImgEditForm.StatusBar1.Panels[1].Text := 'Move to a new position. <Shift> = copy. Right mouse is transparent.';
    17: ImgEditForm.StatusBar1.Panels[1].Text := 'Move text to a new position. Right mouse is change text.';
  end;
end;

procedure Cursor_Set(mode: Integer);
var
  c: TCursor;
begin
  case mode of
    1: c := 5;
    2: c := 8;
    3: c := 14;
    4: c := 13;
    5: c := 10;
    7: c := 12;
    9: c := 11;
    11: c := 9;
    12: c := 6;
    15: c := 7;
    16: c := 15;
    17: c := 15;
  else
    c := 5;
  end;
  ImgEditForm.TheImage.Cursor := c;
  ImgEditForm.ScrollBox1.Cursor := c;
  SetHelpStatus(mode);
end;

procedure Cursors_Init;
begin
  Screen.Cursors[5] := LoadCursorFromLazarusResource('PAINT_CURSOR');
  Screen.Cursors[7] := LoadCursorFromLazarusResource('SELECT_CURSOR');
  Screen.Cursors[6] := LoadCursorFromLazarusResource('TEXT_CURSOR');
  Screen.Cursors[8] := LoadCursorFromLazarusResource('PICK_CURSOR');
  Screen.Cursors[9] := LoadCursorFromLazarusResource('SPRAY_CURSOR');
  Screen.Cursors[10] := LoadCursorFromLazarusResource('RECT_CURSOR');
  Screen.Cursors[11] := LoadCursorFromLazarusResource('RRECT_CURSOR');
  Screen.Cursors[12] := LoadCursorFromLazarusResource('CIRC_CURSOR');
  Screen.Cursors[13] := LoadCursorFromLazarusResource('LINE_CURSOR');
  Screen.Cursors[14] := LoadCursorFromLazarusResource('FILL_CURSOR');
  Screen.Cursors[15] := LoadCursorFromLazarusResource('MOVE_CURSOR');
  Cursor_Set(1);
  ImgEditForm.LeftColBut.Cursor := 8;
  ImgEditForm.RightColBut.Cursor := 8;
  ImgEditForm.BackgroundBtn.Cursor := 8;
  ImgEditForm.ColorImage1.Cursor := 8;
  ImgEditForm.ColorImage2.Cursor := 8;
end;

function MakeImage: Boolean;
var
  tmp: TBitmap;
begin
  Result := True;
  tmp := nil;
  try
    tmp := Bitmap24_Create(thebitmap.Width * scalefactor, thebitmap.Height * scalefactor);
    try
      tmp.Canvas.AntialiasingMode := amOff;
      ImgEditForm.TheImage.Picture.Assign(tmp);
      ImgEditForm.TheImage.Width := tmp.Width;
      ImgEditForm.TheImage.Height := tmp.Height;
      thecanvas := ImgEditForm.TheImage.Picture.Bitmap.Canvas;
      thecanvas.AntialiasingMode := amOff;
    finally
      FreeAndNil(tmp);
    end;
  except
    if tmp <> nil then
      FreeAndNil(tmp);
    Result := False;
  end;
end;

procedure DrawImage;
var
  i: Integer;
begin
  thecanvas.AntialiasingMode := amOff;
  if scalefactor = 1 then
    thecanvas.Draw(0, 0, thebitmap)
  else
    thecanvas.StretchDraw(
      Bounds(0, 0, Trunc(thebitmap.Width * scalefactor), Trunc(thebitmap.Height * scalefactor)),
      thebitmap);
  if (scalefactor >= 4) and showgrid then
  begin
    thecanvas.Pen.Color := clWhite;
    thecanvas.Pen.Mode := pmXor;
    for i := 0 to thebitmap.Width do
    begin
      thecanvas.MoveTo(i * scalefactor, 0);
      thecanvas.LineTo(i * scalefactor, thebitmap.Height * scalefactor);
    end;
    for i := 0 to thebitmap.Height do
    begin
      thecanvas.MoveTo(0, i * scalefactor);
      thecanvas.LineTo(thebitmap.Width * scalefactor, i * scalefactor);
    end;
  end;
  ImgEditForm.TheImage.Repaint;
end;

procedure DrawImagePart(x1, y1, x2, y2: Integer);
var
  r1, r2: TRect;
  i: Integer;
begin
  r1 := Rect(Min(x1, x2) - 1, Min(y1, y2) - 1, Max(x1, x2) + 1, Max(y1, y2) + 1);
  r2 := Rect(r1.Left * scalefactor, r1.Top * scalefactor, r1.Right * scalefactor, r1.Bottom * scalefactor);
  if r1.Top < 0 then r1.Top := 0;
  if r1.Left < 0 then r1.Left := 0;
  if r2.Top < 0 then r2.Top := 0;
  if r2.Left < 0 then r2.Left := 0;
  thecanvas.CopyRect(r2, thebitmap.Canvas, r1);
  if (scalefactor >= 4) and showgrid then
  begin
    thecanvas.Pen.Color := clWhite;
    thecanvas.Pen.Mode := pmXor;
    for i := r1.Left to r1.Right - 1 do
    begin
      thecanvas.MoveTo(i * scalefactor, r1.Top * scalefactor);
      thecanvas.LineTo(i * scalefactor, r1.Bottom * scalefactor);
    end;
    for i := r1.Top to r1.Bottom - 1 do
    begin
      thecanvas.MoveTo(r1.Left * scalefactor, i * scalefactor);
      thecanvas.LineTo(r1.Right * scalefactor, i * scalefactor);
    end;
  end;
end;

procedure SaveImage;
begin
  if saveimg = nil then
  begin
    saveimg := TBitmap.Create;
    saveimg.Canvas.AntialiasingMode := amOff;
  end;
  saveimg.Assign(thebitmap);
end;

procedure RestoreImagePart(x1, y1, x2, y2: Integer);
var
  r: TRect;
begin
  if saveimg = nil then Exit;
  r := Rect(Min(x1, x2) - 1, Min(y1, y2) - 1, Max(x1, x2) + 1, Max(y1, y2) + 1);
  if r.Left < 0 then r.Left := 0;
  if r.Top < 0 then r.Top := 0;
  thebitmap.Canvas.CopyRect(r, saveimg.Canvas, r);
  DrawImagePart(x1, y1, x2, y2);
end;

procedure SaveUndo;
begin
  if undoimg = nil then
  begin
    undoimg := TBitmap.Create;
    undoimg.PixelFormat := thebitmap.PixelFormat;
  end;
  undoimg.Assign(thebitmap);
end;

procedure RestoreUndo;
var
  tmp: TBitmap;
begin
  if undoimg = nil then Exit;
  tmp := thebitmap;
  thebitmap := undoimg;
  PrepareTheBitmap;
  undoimg := tmp;
  MakeImage;
  DrawImage;
end;

procedure DrawSelectBoundary(x1, y1, x2, y2: Integer);
var
  r: TRect;
begin
  r := Rect(Min(x1, x2), Min(y1, y2), Max(x1, x2), Max(y1, y2));
  thebitmap.Canvas.Pen.Width := 1;
  thebitmap.Canvas.Pen.Style := psDot;
  thebitmap.Canvas.Pen.Mode := pmXor;
  thebitmap.Canvas.Pen.Color := clWhite;
  thebitmap.Canvas.Brush.Style := bsClear;
  thebitmap.Canvas.Rectangle(r);
  thebitmap.Canvas.Pen.Style := psSolid;
  thebitmap.Canvas.Pen.Mode := pmCopy;
  thebitmap.Canvas.Brush.Style := bsSolid;
  DrawImagePart(x1, y1, x2, y2);
end;

procedure DrawLine(x1, y1, x2, y2: Integer; col: TColor; w: Integer);
begin
  thebitmap.Canvas.Pen.Width := w;
  thebitmap.Canvas.Pen.Color := col;
  thebitmap.Canvas.Pen.Style := psSolid;
  thebitmap.Canvas.Polyline([Point(x1, y1), Point(x2, y2)]);
  thebitmap.Canvas.Pixels[x1, y1] := col;
  thebitmap.Canvas.Pixels[x2, y2] := col;
  DrawImagePart(x1, y1, x2, y2);
end;

procedure Select_Start;
begin
  theselection := nil;
  selmode := 0;
end;

procedure Select_End;
begin
  if selmode = 0 then Exit;
  RestoreImagePart(selx1, sely1, selx2, sely2);
  if (selmode = 2) or (selmode = 3) then
  begin
    thebitmap.Canvas.Draw(selx1, sely1, theselection);
    DrawImagePart(selx1, sely1, selx2, sely2);
    ischanged := True;
    theselection.Free;
    theselection := nil;
  end;
  selmode := 0;
end;

procedure Select_Move(Shift: TShiftState; x, y: Integer);
begin
  case selmode of
    0:
      Cursor_Set(15);
    1:
      begin
        Cursor_Set(15);
        RestoreImagePart(selx1, sely1, selx2, sely2);
        selx2 := x;
        sely2 := y;
        DrawSelectBoundary(selx1, sely1, selx2, sely2);
      end;
    2:
      begin
        if (x < selx1) or (x > selx2) or (y < sely1) or (y > sely2) then
          Cursor_Set(15)
        else
          Cursor_Set(16);
      end;
    3:
      begin
        Cursor_Set(16);
        RestoreImagePart(selx1, sely1, selx2, sely2);
        selx1 := x + selxoff;
        sely1 := y + selyoff;
        selx2 := selx1 + selw;
        sely2 := sely1 + selh;
        thebitmap.Canvas.Draw(selx1, sely1, theselection);
        DrawImagePart(selx1, sely1, selx2, sely2);
      end;
  end;
end;

procedure Select_Down(Button: TMouseButton; Shift: TShiftState; x, y: Integer);
begin
  case selmode of
    0:
      begin
        selx1 := x;
        sely1 := y;
        selx2 := x;
        sely2 := y;
        selmode := 1;
        SaveImage;
        SaveUndo;
      end;
    1:
      ;
    2:
      begin
        if (x < selx1) or (x > selx2) or (y < sely1) or (y > sely2) then
        begin
          RestoreImagePart(selx1, sely1, selx2, sely2);
          thebitmap.Canvas.Draw(selx1, sely1, theselection);
          DrawImagePart(selx1, sely1, selx2, sely2);
          theselection.Free;
          theselection := nil;
          selx1 := x;
          sely1 := y;
          selx2 := x;
          sely2 := y;
          selmode := 1;
          SaveImage;
          SaveUndo;
        end
        else
        begin
          if ssShift in Shift then
          begin
            RestoreImagePart(selx1, sely1, selx2, sely2);
            thebitmap.Canvas.Draw(selx1, sely1, theselection);
            DrawImagePart(selx1, sely1, selx2, sely2);
            SaveImage;
            SaveUndo;
          end;
          theselection.Transparent := (Button = mbRight);
          theselection.TransparentColor := thebitmap.Canvas.Pixels[0, thebitmap.Height - 1];
          selxoff := selx1 - x;
          selyoff := sely1 - y;
          selmode := 3;
        end;
      end;
  end;
end;

procedure Select_Up(Button: TMouseButton; Shift: TShiftState; x, y: Integer);
var
  xx1, yy1: Integer;
begin
  case selmode of
    0:
      ;
    1:
      begin
        RestoreImagePart(selx1, sely1, selx2, sely2);
        xx1 := selx1;
        yy1 := sely1;
        selx1 := Max(0, Min(xx1, x));
        sely1 := Max(0, Min(yy1, y));
        selx2 := Min(thebitmap.Width, Max(xx1, x));
        sely2 := Min(thebitmap.Height, Max(yy1, y));
        selw := selx2 - selx1;
        selh := sely2 - sely1;
        if (selw = 0) or (selh = 0) then
        begin
          selmode := 0;
          Exit;
        end;
        theselection := TBitmap.Create;
        theselection.PixelFormat := pf24bit;
        theselection.Width := selw;
        theselection.Height := selh;
        theselection.Canvas.AntialiasingMode := amOff;
        theselection.Canvas.CopyRect(
          Rect(0, 0, selw, selh),
          thebitmap.Canvas,
          Rect(selx1, sely1, selx2, sely2));
        thebitmap.Canvas.Pen.Color := leftcolor;
        thebitmap.Canvas.Brush.Color := leftcolor;
        thebitmap.Canvas.Rectangle(selx1, sely1, selx2, sely2);
        SaveImage;
        thebitmap.Canvas.Draw(selx1, sely1, theselection);
        DrawSelectBoundary(selx1, sely1, selx2, sely2);
        DrawImagePart(selx1, sely1, selx2, sely2);
        selmode := 2;
      end;
    2:
      ;
    3:
      begin
        RestoreImagePart(selx1, sely1, selx2, sely2);
        selx1 := x + selxoff;
        sely1 := y + selyoff;
        selx2 := selx1 + selw;
        sely2 := sely1 + selh;
        thebitmap.Canvas.Draw(selx1, sely1, theselection);
        DrawSelectBoundary(selx1, sely1, selx2, sely2);
        DrawImagePart(selx1, sely1, selx2, sely2);
        selmode := 2;
      end;
  end;
end;

procedure Select_LoadClipboard;
begin
  theselection := TBitmap.Create;
  try
    theselection.LoadFromClipboardFormat(CF_Bitmap);
  except
    theselection.Free;
    theselection := nil;
    Exit;
  end;
  theselection.PixelFormat := pf24bit;
  selx1 := 0;
  selx2 := theselection.Width;
  sely1 := 0;
  sely2 := theselection.Height;
  selw := selx2 - selx1;
  selh := sely2 - sely1;
  SaveImage;
  thebitmap.Canvas.Draw(selx1, sely1, theselection);
  DrawSelectBoundary(selx1, sely1, selx2, sely2);
  DrawImagePart(selx1, sely1, selx2, sely2);
  selmode := 2;
  ischanged := True;
end;

procedure Select_All;
begin
  selx1 := 0;
  sely1 := 0;
  selx2 := thebitmap.Width;
  sely2 := thebitmap.Height;
  selw := selx2 - selx1;
  selh := sely2 - sely1;
  theselection := TBitmap.Create;
  theselection.PixelFormat := pf24bit;
  theselection.Width := selw;
  theselection.Height := selh;
  theselection.Canvas.AntialiasingMode := amOff;
  theselection.Canvas.CopyRect(
    Rect(0, 0, selw, selh),
    thebitmap.Canvas,
    Rect(selx1, sely1, selx2, sely2));
  thebitmap.Canvas.Pen.Color := leftcolor;
  thebitmap.Canvas.Brush.Color := leftcolor;
  thebitmap.Canvas.Rectangle(selx1, sely1, selx2, sely2);
  SaveImage;
  thebitmap.Canvas.Draw(selx1, sely1, theselection);
  DrawSelectBoundary(selx1, sely1, selx2, sely2);
  DrawImagePart(selx1, sely1, selx2, sely2);
  selmode := 2;
end;

procedure Paint_Move(Shift: TShiftState; x, y: Integer);
begin
  if (x >= 0) and (y >= 0) then
    DrawLine(pxl, pyl, x, y, paintcol, linewidth);
  pxl := x;
  pyl := y;
  ischanged := True;
end;

procedure Paint_Down(Button: TMouseButton; Shift: TShiftState; x, y: Integer);
begin
  if Button = mbRight then
    paintcol := rightcolor
  else
    paintcol := leftcolor;
  SaveUndo;
  DrawLine(x, y, x, y, paintcol, linewidth);
  pxl := x;
  pyl := y;
  ischanged := True;
end;

procedure Spray_Draw(x, y: Integer; col: TColor);
var
  x1, y1, x2, y2, i, n, xx, yy: Integer;
  r: Extended;
begin
  x1 := x - (spraysize div 2);
  y1 := y - (spraysize div 2);
  x2 := x + (spraysize div 2) + 1;
  y2 := y + (spraysize div 2) + 1;
  n := (spraysize * spraysize) div 12;
  r := spraysize / 2.0;
  for i := 1 to n do
  begin
    xx := x1 + Random(spraysize);
    yy := y1 + Random(spraysize);
    if (yy - y) * (yy - y) + (xx - x) * (xx - x) <= r * r then
      thebitmap.Canvas.Pixels[xx, yy] := col;
  end;
  DrawImagePart(x1, y1, x2, y2);
  ischanged := True;
end;

procedure Spray_Timer;
begin
  Spray_Draw(spxl, spyl, spraycol);
  ischanged := True;
end;

procedure Spray_Move(Shift: TShiftState; x, y: Integer);
begin
  spxl := x;
  spyl := y;
  ischanged := True;
end;

procedure Spray_Down(Button: TMouseButton; Shift: TShiftState; x, y: Integer);
begin
  if Button = mbRight then
    spraycol := rightcolor
  else
    spraycol := leftcolor;
  SaveUndo;
  Spray_Draw(x, y, spraycol);
  spxl := x;
  spyl := y;
  ischanged := True;
end;

procedure GetColor_Move(Shift: TShiftState; x, y: Integer);
begin
  if ssRight in Shift then
    ImgEditForm.SetRightColor(thebitmap.Canvas.Pixels[x, y])
  else
    ImgEditForm.SetLeftColor(thebitmap.Canvas.Pixels[x, y]);
end;

procedure GetColor_Down(Button: TMouseButton; Shift: TShiftState; x, y: Integer);
begin
  if Button = mbRight then
    ImgEditForm.SetRightColor(thebitmap.Canvas.Pixels[x, y])
  else
    ImgEditForm.SetLeftColor(thebitmap.Canvas.Pixels[x, y]);
end;

procedure Fill_Down(Button: TMouseButton; Shift: TShiftState; x, y: Integer);
begin
  if Button = mbRight then
    thebitmap.Canvas.Brush.Color := rightcolor
  else
    thebitmap.Canvas.Brush.Color := leftcolor;
  SaveUndo;
  thebitmap.Canvas.FloodFill(x, y, thebitmap.Canvas.Pixels[x, y], fsSurface);
  DrawImage;
  ischanged := True;
end;

procedure Line_Move(Shift: TShiftState; x, y: Integer);
var
  xx, yy, dx, dy: Integer;
begin
  xx := x;
  yy := y;
  if ssShift in Shift then
  begin
    dx := x - xstart;
    dy := y - ystart;
    if Abs(dx) >= Abs(dy) then
      yy := ystart + Abs(dx) * Sign(dy)
    else
      xx := xstart + Abs(dy) * Sign(dx);
    if Abs(dx) < Abs(xx - xstart) div 2 then
      xx := xstart;
    if Abs(dy) < Abs(yy - ystart) div 2 then
      yy := ystart;
  end;
  RestoreImagePart(xstart, ystart, lxl, lyl);
  DrawLine(xstart, ystart, xx, yy, linecol, linewidth);
  lxl := xx;
  lyl := yy;
  ischanged := True;
end;

procedure Line_Down(Button: TMouseButton; Shift: TShiftState; x, y: Integer);
begin
  SaveImage;
  if Button = mbRight then
    linecol := rightcolor
  else
    linecol := leftcolor;
  SaveUndo;
  DrawLine(x, y, x, y, linecol, linewidth);
  lxl := x;
  lyl := y;
  ischanged := True;
end;

procedure Shape_Draw(x1, y1, x2, y2, kind: Integer; col1, col2: TColor);
var
  xx1, yy1, xx2, yy2: Integer;
begin
  thebitmap.Canvas.Pen.Width := linewidth;
  thebitmap.Canvas.Pen.Color := col1;
  thebitmap.Canvas.Brush.Color := col2;
  if shapestyle = 2 then
    thebitmap.Canvas.Brush.Color := col1;
  if shapestyle = 0 then
    thebitmap.Canvas.Brush.Style := bsClear
  else
    thebitmap.Canvas.Brush.Style := bsSolid;
  xx1 := Min(x1, x2);
  xx2 := Max(x1, x2);
  yy1 := Min(y1, y2);
  yy2 := Max(y1, y2);
  case kind of
    5: thebitmap.Canvas.Rectangle(xx1, yy1, xx2 + 1, yy2 + 1);
    7: thebitmap.Canvas.Ellipse(xx1, yy1, xx2 + 1, yy2 + 1);
    9: thebitmap.Canvas.RoundRect(xx1, yy1, xx2 + 1, yy2 + 1, 8, 8);
  end;
  DrawImagePart(xx1, yy1, xx2, yy2);
  ischanged := True;
end;

procedure Shape_Move(Shift: TShiftState; x, y, kind: Integer);
var
  xx, yy, dx, dy: Integer;
begin
  xx := x;
  yy := y;
  if ssShift in Shift then
  begin
    dx := x - xstart;
    dy := y - ystart;
    if Abs(xx - xstart) >= Abs(yy - ystart) then
      yy := ystart + Abs(dx) * Sign(dy)
    else
      xx := xstart + Abs(dy) * Sign(dx);
  end;
  RestoreImagePart(xstart, ystart, sxl, syl);
  Shape_Draw(xstart, ystart, xx, yy, kind, shapecol1, shapecol2);
  sxl := xx;
  syl := yy;
  ischanged := True;
end;

procedure Shape_Down(Button: TMouseButton; Shift: TShiftState; x, y, kind: Integer);
begin
  SaveImage;
  if Button = mbRight then
  begin
    shapecol1 := rightcolor;
    shapecol2 := leftcolor;
  end
  else
  begin
    shapecol1 := leftcolor;
    shapecol2 := rightcolor;
  end;
  SaveUndo;
  Shape_Draw(x, y, x, y, kind, shapecol1, shapecol2);
  sxl := x;
  syl := y;
  ischanged := True;
end;

procedure Text_SetFont;
begin
  thebitmap.Canvas.Font.Assign(ImgEditForm.FontDialog1.Font);
  if textleftcol then
    thebitmap.Canvas.Font.Color := leftcolor
  else
    thebitmap.Canvas.Font.Color := rightcolor;
  thebitmap.Canvas.Brush.Style := bsClear;
  if ImgEditForm.LeftAlign1.Checked then
    textalign := 0;
  if ImgEditForm.CenterAlign1.Checked then
    textalign := 1;
  if ImgEditForm.RightAlign1.Checked then
    textalign := 2;
end;

procedure Text_GetBox(str: string; x, y: Integer; var x1, y1, w, h: Integer);
var
  i: Integer;
  s: string;
begin
  w := 0;
  h := 0;
  i := 1;
  while i <= Length(str) do
  begin
    s := '';
    while (i <= Length(str)) and (str[i] <> '#') do
    begin
      s := s + str[i];
      Inc(i);
    end;
    Inc(i);
    w := Max(w, thebitmap.Canvas.TextWidth(s));
    h := h + thebitmap.Canvas.TextHeight(s);
  end;
  case textalign of
    1: x1 := x - (w div 2);
    2: x1 := x - w;
  else
    x1 := x;
  end;
  y1 := y;
end;

procedure Text_Draw(str: string; x, y: Integer);
var
  i, yy, x1, y1, w, h: Integer;
  s: string;
begin
  i := 1;
  yy := y;
  while i <= Length(str) do
  begin
    s := '';
    while (i <= Length(str)) and (str[i] <> '#') do
    begin
      s := s + str[i];
      Inc(i);
    end;
    Inc(i);
    Text_GetBox(s, x, yy, x1, y1, w, h);
    thebitmap.Canvas.TextOut(x1, y1, s);
    yy := yy + thebitmap.Canvas.TextHeight(s);
  end;
  thebitmap.Canvas.Brush.Style := bsSolid;
end;

procedure Text_Start;
begin
  thetext := '';
end;

procedure Text_End;
var
  x1, y1, w, h: Integer;
begin
  if thetext = '' then Exit;
  Text_GetBox(thetext, xtext, ytext, x1, y1, w, h);
  RestoreImagePart(x1, y1, x1 + w, y1 + h);
  Text_SetFont;
  Text_Draw(thetext, xtext, ytext);
  Text_GetBox(thetext, xtext, ytext, x1, y1, w, h);
  DrawImagePart(x1, y1, x1 + w, y1 + h);
  thetext := '';
end;

procedure Text_Move(Shift: TShiftState; x, y: Integer);
var
  x1, y1, w, h: Integer;
begin
  if thetext = '' then
  begin
    Cursor_Set(12);
    Exit;
  end;
  Text_GetBox(thetext, xtext, ytext, x1, y1, w, h);
  if (x >= x1) and (x <= x1 + w) and (y >= y1) and (y <= y1 + h) then
    Cursor_Set(17)
  else
    Cursor_Set(12);
  if (ssLeft in Shift) or (ssRight in Shift) then
  begin
    RestoreImagePart(x1, y1, x1 + w, y1 + h);
    xtext := x + xofftext;
    ytext := y + yofftext;
    Text_SetFont;
    Text_Draw(thetext, xtext, ytext);
    Text_GetBox(thetext, xtext, ytext, x1, y1, w, h);
    DrawSelectBoundary(x1, y1, x1 + w, y1 + h);
    DrawImagePart(x1, y1, x1 + w, y1 + h);
  end;
end;

procedure Text_Update;
var
  x1, y1, w, h: Integer;
begin
  if thetext = '' then Exit;
  Text_GetBox(thetext, xtext, ytext, x1, y1, w, h);
  RestoreImagePart(x1, y1, x1 + w, y1 + h);
  Text_SetFont;
  Text_Draw(thetext, xtext, ytext);
  Text_GetBox(thetext, xtext, ytext, x1, y1, w, h);
  DrawSelectBoundary(x1, y1, x1 + w, y1 + h);
  DrawImagePart(x1, y1, x1 + w, y1 + h);
end;

procedure Text_Down(Button: TMouseButton; Shift: TShiftState; x, y: Integer);
var
  s: string;
  x1, y1, w, h: Integer;
  outside: Boolean;
begin
  outside := True;
  if thetext <> '' then
  begin
    Text_GetBox(thetext, xtext, ytext, x1, y1, w, h);
    outside := (x < x1) or (x > x1 + w) or (y < y1) or (y > y1 + h);
  end;
  if outside then
  begin
    Text_End;
    s := thetext;
    if InputQuery('Drawing a Text', 'The Text (use # for newline):', s) then
    begin
      textleftcol := (Button = mbLeft);
      SaveImage;
      xtext := x;
      ytext := y - 7;
      thetext := s;
      if thetext <> '' then
      begin
        SaveUndo;
        Text_SetFont;
        Text_Draw(thetext, xtext, ytext);
        Text_GetBox(thetext, xtext, ytext, x1, y1, w, h);
        DrawSelectBoundary(x1, y1, x1 + w, y1 + h);
        DrawImagePart(x1, y1, x1 + w, y1 + h);
        ischanged := True;
      end;
    end;
  end
  else if Button = mbRight then
  begin
    s := thetext;
    if InputQuery('Drawing a Text', 'The Text (use # for newline):', s) then
    begin
      Text_GetBox(thetext, xtext, ytext, x1, y1, w, h);
      RestoreImagePart(x1, y1, x1 + w, y1 + h);
      thetext := s;
      if thetext <> '' then
      begin
        Text_SetFont;
        Text_Draw(thetext, xtext, ytext);
        Text_GetBox(thetext, xtext, ytext, x1, y1, w, h);
        DrawSelectBoundary(x1, y1, x1 + w, y1 + h);
        DrawImagePart(x1, y1, x1 + w, y1 + h);
        ischanged := True;
      end;
    end;
  end
  else
  begin
    xofftext := xtext - x;
    yofftext := ytext - y;
  end;
end;

procedure Draw_Timer;
begin
  if currentmode = 11 then
    Spray_Timer;
end;

procedure Draw_Move(Shift: TShiftState; x, y: Integer);
begin
  if ({$IFDEF DARWIN}ssMeta in Shift{$ELSE}(ssMeta in Shift) or (ssCtrl in Shift){$ENDIF}) and
     ((currentmode = 0) or (currentmode = 2)) then
  begin
    currentmode := 2;
    Cursor_Set(2);
    if (not (ssLeft in Shift)) and (not (ssRight in Shift)) then Exit;
  end
  else
  begin
    if (currentmode <> 12) and (currentmode <> 15) then
      Cursor_Set(drawmode);
    if (not (ssLeft in Shift)) and (not (ssRight in Shift)) and
       (currentmode <> 12) and (currentmode <> 15) then
    begin
      currentmode := 0;
      Exit;
    end;
  end;
  case currentmode of
    1: Paint_Move(Shift, x, y);
    2: GetColor_Move(Shift, x, y);
    4: Line_Move(Shift, x, y);
    5: Shape_Move(Shift, x, y, 5);
    7: Shape_Move(Shift, x, y, 7);
    9: Shape_Move(Shift, x, y, 9);
    11: Spray_Move(Shift, x, y);
    12: Text_Move(Shift, x, y);
    15: Select_Move(Shift, x, y);
  end;
end;

procedure Draw_Down(Button: TMouseButton; Shift: TShiftState; x, y: Integer);
begin
  if currentmode = 0 then
  begin
    currentmode := drawmode;
    xstart := x;
    ystart := y;
  end;
  case currentmode of
    1: Paint_Down(Button, Shift, x, y);
    2: GetColor_Down(Button, Shift, x, y);
    3: Fill_Down(Button, Shift, x, y);
    4: Line_Down(Button, Shift, x, y);
    5: Shape_Down(Button, Shift, x, y, 5);
    7: Shape_Down(Button, Shift, x, y, 7);
    9: Shape_Down(Button, Shift, x, y, 9);
    11: Spray_Down(Button, Shift, x, y);
    12: Text_Down(Button, Shift, x, y);
    15: Select_Down(Button, Shift, x, y);
  end;
end;

procedure Draw_Up(Button: TMouseButton; Shift: TShiftState; x, y: Integer);
begin
  case currentmode of
    12: ;
    15: Select_Up(Button, Shift, x, y);
  else
    currentmode := 0;
  end;
end;

procedure Draw_End;
begin
  case currentmode of
    12: Text_End;
    15: Select_End;
  end;
  currentmode := 0;
end;

procedure Draw_Start(mode: Integer);
begin
  drawmode := mode;
  case drawmode of
    12: Text_Start;
    15: Select_Start;
  end;
  currentmode := 0;
  ImgEditForm.ShapePanel.Visible := False;
  ImgEditForm.LinePanel.Visible := False;
  ImgEditForm.SprayPanel.Visible := False;
  Cursor_Set(mode);
  if (mode = 5) or (mode = 7) or (mode = 9) then
    ImgEditForm.ShapePanel.Visible := True;
  if (mode = 1) or (mode = 4) then
    ImgEditForm.LinePanel.Visible := True;
  if mode = 11 then
    ImgEditForm.SprayPanel.Visible := True;
end;

procedure CreateColorImage;
begin
  colimg1 := Bitmap24_CreateColorSelector2(ImgEditForm.ColorImage1.Width, ImgEditForm.ColorImage1.Height);
  ImgEditForm.ColorImage1.Picture.Assign(colimg1);
  colimg2 := Bitmap24_CreateColorSelector(ImgEditForm.ColorImage2.Width, ImgEditForm.ColorImage2.Height);
  ImgEditForm.ColorImage2.Picture.Assign(colimg2);
end;

{ TImgEditForm }

procedure TImgEditForm.SetLeftColor(col: TColor);
begin
  LeftColBut.Brush.Color := col;
  leftcolor := col;
  if currentmode = 12 then
    Text_Update;
end;

procedure TImgEditForm.SetRightColor(col: TColor);
begin
  RightColBut.Brush.Color := col;
  rightcolor := col;
  if currentmode = 12 then
    Text_Update;
end;

procedure TImgEditForm.ColorMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  if Button = mbLeft then
    SetLeftColor(TShape(Sender).Brush.Color);
  if Button = mbRight then
    SetRightColor(TShape(Sender).Brush.Color);
end;

procedure TImgEditForm.LeftColButMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  ColorDialog1.Color := LeftColBut.Brush.Color;
  if ColorDialog1.Execute then
    SetLeftColor(ColorDialog1.Color);
end;

procedure TImgEditForm.RightColButMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  ColorDialog1.Color := RightColBut.Brush.Color;
  if ColorDialog1.Execute then
    SetRightColor(ColorDialog1.Color);
end;

procedure TImgEditForm.ColorImageMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Button = mbLeft then
    mbutton := 0;
  if Button = mbRight then
    mbutton := 1;
  ColorImageMouseMove(Sender, Shift, X, Y);
end;

procedure TImgEditForm.ColorImageMouseMove(Sender: TObject; Shift: TShiftState;
  X, Y: Integer);
var
  img: TBitmap;
begin
  if Sender = ColorImage1 then
    img := colimg1
  else
    img := colimg2;
  if (mbutton >= 0) and (X >= 0) and (X < img.Width) and (Y >= 0) and (Y < img.Height) then
  begin
    if mbutton = 0 then
      SetLeftColor(img.Canvas.Pixels[X, Y]);
    if mbutton = 1 then
      SetRightColor(img.Canvas.Pixels[X, Y]);
  end;
end;

procedure TImgEditForm.ColorImageMouseUp(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  mbutton := -1;
end;

procedure TImgEditForm.FormCreate(Sender: TObject);
begin
  CreateColorImage;
  SetLeftColor(clBlack);
  SetRightColor(clWhite);
  Cursors_Init;
end;

procedure TImgEditForm.FormShow(Sender: TObject);
begin
  Draw_Start(drawmode);
  BackgroundBtn.Brush.Color := thebitmap.Canvas.Pixels[0, thebitmap.Height - 1];
  MakeImage;
  DrawImage;
  InterfaceTimer.Enabled := True;
  ImageTimer.Enabled := True;
  ScrollBox1.UpdateScrollbars;
end;

procedure TImgEditForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
var
  res: Integer;
begin
  Draw_End;
  if ischanged and (not savechanges) then
  begin
    res := MessageDlg('Save the changes to the image?', mtWarning, [mbYes, mbNo, mbCancel], 0);
    if res = mrCancel then
    begin
      CloseAction := caNone;
      Exit;
    end;
    if res = mrYes then
      savechanges := True;
  end;
  if saveimg <> nil then
    saveimg.Free;
  saveimg := nil;
  if undoimg <> nil then
    undoimg.Free;
  undoimg := nil;
  InterfaceTimer.Enabled := False;
  ImageTimer.Enabled := False;
end;

procedure TImgEditForm.FormKeyPress(Sender: TObject; var Key: Char);
begin
  if Key = #27 then
    Draw_End;
end;

procedure TImgEditForm.InterfaceTimerTimer(Sender: TObject);
begin
  UndoBtn.Enabled := (undoimg <> nil);
  CopyBtn.Enabled := (drawmode = 15) and (theselection <> nil);
  PasteBtn.Enabled := Clipboard.HasFormat(CF_Bitmap);
  if thebitmap <> nil then
    BackgroundBtn.Brush.Color := thebitmap.Canvas.Pixels[0, thebitmap.Height - 1];
end;

procedure TImgEditForm.ZoomInBtnClick(Sender: TObject);
begin
  Inc(scalefactor);
  if scalefactor > 16 then
  begin
    scalefactor := 16;
    ShowMessage('Cannot zoom in any further.');
  end;
  if scalefactor = 16 then
    ZoomInBtn.Visible := False;
  ZoomOutBtn.Visible := True;
  MakeImage;
  DrawImage;
end;

procedure TImgEditForm.ZoomOutBtnClick(Sender: TObject);
begin
  Dec(scalefactor);
  if scalefactor < 1 then
  begin
    scalefactor := 1;
    ShowMessage('Cannot zoom out any further.');
  end;
  if scalefactor = 1 then
    ZoomOutBtn.Visible := False;
  ZoomInBtn.Visible := True;
  MakeImage;
  DrawImage;
end;

procedure TImgEditForm.ChangeColorBtnClick(Sender: TObject);
var
  bmp: TBitmap;
begin
  Draw_End;
  SaveUndo;
  bmp := Bitmap24_ChangeColor(thebitmap, leftcolor, rightcolor);
  thebitmap.Free;
  thebitmap := bmp;
  PrepareTheBitmap;
  DrawImage;
  ischanged := True;
end;

procedure TImgEditForm.DrawBtnClick(Sender: TObject);
begin
  Draw_End;
  SaveUndo;
  TSpeedButton(Sender).Down := True;
  Draw_Start(TComponent(Sender).Tag);
end;

procedure TImgEditForm.ShapeStyleClick(Sender: TObject);
begin
  shapestyle := TComponent(Sender).Tag;
end;

procedure TImgEditForm.LineWidthClick(Sender: TObject);
begin
  linewidth := TComponent(Sender).Tag;
end;

procedure TImgEditForm.SpraySizeClick(Sender: TObject);
begin
  spraysize := TComponent(Sender).Tag;
end;

procedure TImgEditForm.GridBtnClick(Sender: TObject);
begin
  showgrid := GridBtn.Down;
  DrawImage;
end;

procedure TImgEditForm.TheImageMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  Draw_Down(Button, Shift, X div scalefactor, Y div scalefactor);
end;

procedure TImgEditForm.TheImageMouseMove(Sender: TObject; Shift: TShiftState;
  X, Y: Integer);
begin
  StatusBar1.Panels[0].Text := '  (' + IntToStr(X div scalefactor) + ',' + IntToStr(Y div scalefactor) + ')';
  Draw_Move(Shift, X div scalefactor, Y div scalefactor);
end;

procedure TImgEditForm.TheImageMouseUp(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  Draw_Up(Button, Shift, X div scalefactor, Y div scalefactor);
end;

procedure TImgEditForm.ImageTimerTimer(Sender: TObject);
begin
  Draw_Timer;
end;

procedure TImgEditForm.File1Click(Sender: TObject);
begin
  Draw_End;
end;

procedure TImgEditForm.New1Click(Sender: TObject);
var
  w, h: Integer;
  bmp: TBitmap;
begin
  w := thebitmap.Width;
  h := thebitmap.Height;
  if Query2Values('Create a new image', 'Width:', w, 'Height:', h, 1, 9999, 1, 9999) then
  begin
    if (w > 0) and (h > 0) then
    begin
      Draw_End;
      SaveUndo;
      bmp := Bitmap24_CreateColor(w, h, leftcolor);
      thebitmap.Free;
      thebitmap := bmp;
      PrepareTheBitmap;
      MakeImage;
      DrawImage;
      ischanged := True;
    end;
  end;
end;

procedure TImgEditForm.SaveAs1Click(Sender: TObject);
begin
  if SavePictureDialog1.Execute then
    thebitmap.SaveToFile(SavePictureDialog1.FileName);
end;

procedure TImgEditForm.PreviousImage1Click(Sender: TObject);
var
  res: Integer;
begin
  if ischanged then
  begin
    res := MessageDlg('Save the changes to the image?', mtWarning, [mbYes, mbNo, mbCancel], 0);
    if res = mrCancel then Exit;
    savechanges := (res = mrYes);
    ischanged := False;
  end;
  nextaction := -1;
  Close;
end;

procedure TImgEditForm.NextImage1Click(Sender: TObject);
var
  res: Integer;
begin
  if ischanged then
  begin
    res := MessageDlg('Save the changes to the image?', mtWarning, [mbYes, mbNo, mbCancel], 0);
    if res = mrCancel then Exit;
    savechanges := (res = mrYes);
    ischanged := False;
  end;
  nextaction := 1;
  Close;
end;

procedure TImgEditForm.CloseSavingChanges1Click(Sender: TObject);
begin
  savechanges := True;
  nextaction := 0;
  Close;
end;

procedure TImgEditForm.Edit1Click(Sender: TObject);
begin
  Undo1.Enabled := (undoimg <> nil);
  Paste1.Enabled := Clipboard.HasFormat(CF_Bitmap);
  Copy1.Enabled := (drawmode = 15) and (theselection <> nil);
end;

procedure TImgEditForm.Undo1Click(Sender: TObject);
begin
  Draw_End;
  RestoreUndo;
  TheImage.Repaint;
end;

procedure TImgEditForm.Copy1Click(Sender: TObject);
begin
  if (drawmode = 15) and (theselection <> nil) then
  begin
    try
      theselection.SaveToClipboardFormat(CF_Bitmap);
    except
    end;
  end;
end;

procedure TImgEditForm.Paste1Click(Sender: TObject);
begin
  if Clipboard.HasFormat(CF_Bitmap) then
  begin
    Draw_End;
    DrawBtnClick(SelectBtn);
    currentmode := 15;
    Select_LoadClipboard;
  end;
end;

procedure TImgEditForm.SelectAll1Click(Sender: TObject);
begin
  Draw_End;
  DrawBtnClick(SelectBtn);
  currentmode := 15;
  Select_All;
end;

procedure TImgEditForm.MoveLeft1Click(Sender: TObject);
begin
  Draw_End;
  SaveUndo;
  thebitmap.Canvas.CopyRect(
    Rect(0, 0, thebitmap.Width - 1, thebitmap.Height),
    thebitmap.Canvas,
    Rect(1, 0, thebitmap.Width, thebitmap.Height));
  thebitmap.Canvas.CopyRect(
    Rect(thebitmap.Width - 1, 0, thebitmap.Width, thebitmap.Height),
    undoimg.Canvas,
    Rect(0, 0, 1, thebitmap.Height));
  DrawImage;
  ischanged := True;
end;

procedure TImgEditForm.MoveRight1Click(Sender: TObject);
begin
  Draw_End;
  SaveUndo;
  thebitmap.Canvas.CopyRect(
    Rect(1, 0, thebitmap.Width, thebitmap.Height),
    thebitmap.Canvas,
    Rect(0, 0, thebitmap.Width - 1, thebitmap.Height));
  thebitmap.Canvas.CopyRect(
    Rect(0, 0, 1, thebitmap.Height),
    undoimg.Canvas,
    Rect(thebitmap.Width - 1, 0, thebitmap.Width, thebitmap.Height));
  DrawImage;
  ischanged := True;
end;

procedure TImgEditForm.MoveUp1Click(Sender: TObject);
begin
  Draw_End;
  SaveUndo;
  thebitmap.Canvas.CopyRect(
    Rect(0, 0, thebitmap.Width, thebitmap.Height - 1),
    thebitmap.Canvas,
    Rect(0, 1, thebitmap.Width, thebitmap.Height));
  thebitmap.Canvas.CopyRect(
    Rect(0, thebitmap.Height - 1, thebitmap.Width, thebitmap.Height),
    undoimg.Canvas,
    Rect(0, 0, thebitmap.Width, 1));
  DrawImage;
  ischanged := True;
end;

procedure TImgEditForm.MoveDown1Click(Sender: TObject);
begin
  Draw_End;
  SaveUndo;
  thebitmap.Canvas.CopyRect(
    Rect(0, 1, thebitmap.Width, thebitmap.Height),
    thebitmap.Canvas,
    Rect(0, 0, thebitmap.Width, thebitmap.Height - 1));
  thebitmap.Canvas.CopyRect(
    Rect(0, 0, thebitmap.Width, 1),
    undoimg.Canvas,
    Rect(0, thebitmap.Height - 1, thebitmap.Width, thebitmap.Height));
  DrawImage;
  ischanged := True;
end;

procedure TImgEditForm.RightAlign1Click(Sender: TObject);
begin
  TMenuItem(Sender).Checked := True;
  if currentmode = 12 then
    Text_Update;
end;

procedure TImgEditForm.Font1Click(Sender: TObject);
begin
  FontDialog1.Execute;
  if currentmode = 12 then
    Text_Update;
end;

procedure TImgEditForm.AssignTheBitmap(bmp: TBitmap; makeimg: Boolean);
begin
  if bmp = nil then Exit;
  if thebitmap <> nil then
  begin
    thebitmap.Free;
    thebitmap := nil;
  end;
  thebitmap := bmp;
  PrepareTheBitmap;
  if makeimg then
    MakeImage;
  DrawImage;
  ischanged := True;
end;

procedure TImgEditForm.Transform1Click(Sender: TObject);
begin
  Draw_End;
end;

procedure TImgEditForm.Mirrorhorizontal1Click(Sender: TObject);
begin
  SaveUndo;
  AssignTheBitmap(Bitmap24_Mirror(thebitmap), False);
end;

procedure TImgEditForm.Flipvertical1Click(Sender: TObject);
begin
  SaveUndo;
  AssignTheBitmap(Bitmap24_Flip(thebitmap), False);
end;

procedure TImgEditForm.Shift1Click(Sender: TObject);
var
  dx, dy: Integer;
begin
  dx := 0;
  dy := 0;
  if Query2Values('Shift the images', 'horizontal:', dx, 'vertical:', dy, 0, 9999, 0, 9999) then
  begin
    SaveUndo;
    AssignTheBitmap(Bitmap24_Shift(thebitmap, dx, dy), False);
  end;
end;

procedure TImgEditForm.Rotate90clockwise1Click(Sender: TObject);
begin
  SaveUndo;
  AssignTheBitmap(Bitmap24_Rotate90(thebitmap, True, isresizable), True);
end;

procedure TImgEditForm.Rotate90counterclockwise1Click(Sender: TObject);
begin
  SaveUndo;
  AssignTheBitmap(Bitmap24_Rotate90(thebitmap, False, isresizable), True);
end;

procedure TImgEditForm.Rotate1801Click(Sender: TObject);
begin
  SaveUndo;
  AssignTheBitmap(Bitmap24_Rotate180(thebitmap), False);
end;

procedure TImgEditForm.Rotate1Click(Sender: TObject);
var
  ang, qual: Integer;
begin
  ang := 45;
  qual := 3;
  if Query2Values('Rotate the image', 'Angle in degrees (0-360):', ang, 'Quality (1-9):', qual, 0, 360, 1, 9) then
  begin
    if qual < 1 then qual := 1;
    if qual > 9 then qual := 9;
    if ang > 360 then ang := 360;
    SaveUndo;
    AssignTheBitmap(Bitmap24_Rotate(thebitmap, ang, qual, istransparent), False);
  end;
end;

procedure TImgEditForm.Resizecanvas1Click(Sender: TObject);
begin
  ResizeDialog.SetShowQuality(False);
  ResizeDialog.SetShowPosition(True);
  ResizeDialog.Caption := 'Resize';
  ResizeDialog.SetImageWidth(thebitmap.Width);
  ResizeDialog.SetImageHeight(thebitmap.Height);
  if ResizeDialog.Execute then
  begin
    SaveUndo;
    AssignTheBitmap(
      Bitmap24_Resize(thebitmap, ResizeDialog.GetImageWidth, ResizeDialog.GetImageHeight, ResizeDialog.GetCorner),
      True);
  end;
end;

procedure TImgEditForm.Stretch1Click(Sender: TObject);
begin
  ResizeDialog.SetShowQuality(True);
  ResizeDialog.SetShowPosition(False);
  ResizeDialog.Caption := 'Stretch Image';
  ResizeDialog.SetImageWidth(thebitmap.Width);
  ResizeDialog.SetImageHeight(thebitmap.Height);
  if ResizeDialog.Execute then
  begin
    SaveUndo;
    AssignTheBitmap(
      Bitmap24_Stretch(thebitmap, ResizeDialog.GetImageWidth, ResizeDialog.GetImageHeight, ResizeDialog.GetQuality, istransparent),
      True);
  end;
end;

procedure TImgEditForm.Scale1Click(Sender: TObject);
begin
  ResizeDialog.SetShowQuality(True);
  ResizeDialog.SetShowPosition(True);
  ResizeDialog.Caption := 'Scale Image';
  ResizeDialog.SetImageWidth(thebitmap.Width);
  ResizeDialog.SetImageHeight(thebitmap.Height);
  if ResizeDialog.Execute then
  begin
    SaveUndo;
    AssignTheBitmap(
      Bitmap24_ScaleSize(thebitmap, ResizeDialog.GetImageWidth, ResizeDialog.GetImageHeight, ResizeDialog.GetQuality, ResizeDialog.GetCorner, False, istransparent),
      False);
  end;
end;

procedure TImgEditForm.Image1Click(Sender: TObject);
begin
  Draw_End;
end;

procedure TImgEditForm.Clear1Click(Sender: TObject);
begin
  SaveUndo;
  AssignTheBitmap(Bitmap24_CreateColor(thebitmap.Width, thebitmap.Height, leftcolor), False);
end;

procedure TImgEditForm.GradientFill1Click(Sender: TObject);
var
  col1, col2: TColor;
  i, m: Integer;
  f: Real;
begin
  if GradientDialog.Execute then
  begin
    SaveUndo;
    col1 := GradientDialog.Color1;
    col2 := GradientDialog.Color2;
    case GradientDialog.Kind of
      0:
        for i := 0 to thebitmap.Width - 1 do
        begin
          thebitmap.Canvas.Pen.Color := Color_Merge(col1, col2, i / thebitmap.Width);
          thebitmap.Canvas.Pen.Width := 1;
          thebitmap.Canvas.MoveTo(i, 0);
          thebitmap.Canvas.LineTo(i, thebitmap.Height);
        end;
      1:
        for i := 0 to thebitmap.Height - 1 do
        begin
          thebitmap.Canvas.Pen.Color := Color_Merge(col1, col2, i / thebitmap.Height);
          thebitmap.Canvas.Pen.Width := 1;
          thebitmap.Canvas.MoveTo(0, i);
          thebitmap.Canvas.LineTo(thebitmap.Width, i);
        end;
      2:
        begin
          m := Min(thebitmap.Width, thebitmap.Height) div 2;
          for i := 0 to m do
          begin
            if m > 0 then f := i / m else f := 0;
            thebitmap.Canvas.Brush.Color := Color_Merge(col1, col2, f);
            thebitmap.Canvas.Pen.Color := Color_Merge(col1, col2, f);
            thebitmap.Canvas.Rectangle(i, i, thebitmap.Width - i, thebitmap.Height - i);
          end;
        end;
      3:
        begin
          thebitmap.Canvas.Brush.Color := col1;
          thebitmap.Canvas.FillRect(thebitmap.Canvas.ClipRect);
          m := Min(thebitmap.Width, thebitmap.Height) div 2;
          for i := 0 to m do
          begin
            if m > 0 then f := i / m else f := 0;
            thebitmap.Canvas.Brush.Color := Color_Merge(col1, col2, f);
            thebitmap.Canvas.Pen.Color := Color_Merge(col1, col2, f);
            thebitmap.Canvas.Ellipse(i, i, thebitmap.Width - i, thebitmap.Height - i);
          end;
        end;
      4:
        begin
          m := thebitmap.Width div 2;
          for i := 0 to m do
          begin
            if m > 0 then f := i / m else f := 0;
            thebitmap.Canvas.Pen.Color := Color_Merge(col1, col2, f);
            thebitmap.Canvas.Pen.Width := 1;
            thebitmap.Canvas.MoveTo(i, 0);
            thebitmap.Canvas.LineTo(i, thebitmap.Height);
            thebitmap.Canvas.MoveTo(thebitmap.Width - i, 0);
            thebitmap.Canvas.LineTo(thebitmap.Width - i, thebitmap.Height);
          end;
        end;
      5:
        begin
          m := thebitmap.Height div 2;
          for i := 0 to m do
          begin
            if m > 0 then f := i / m else f := 0;
            thebitmap.Canvas.Pen.Color := Color_Merge(col1, col2, f);
            thebitmap.Canvas.Pen.Width := 1;
            thebitmap.Canvas.MoveTo(0, i);
            thebitmap.Canvas.LineTo(thebitmap.Width, i);
            thebitmap.Canvas.MoveTo(0, thebitmap.Height - i);
            thebitmap.Canvas.LineTo(thebitmap.Width, thebitmap.Height - i);
          end;
        end;
    end;
    DrawImage;
    ischanged := True;
  end;
end;

procedure TImgEditForm.BlackandWhite1Click(Sender: TObject);
begin
  SaveUndo;
  AssignTheBitmap(Bitmap24_BW(thebitmap, istransparent), False);
end;

procedure TImgEditForm.Intensity1Click(Sender: TObject);
var
  bmp: TBitmap;
begin
  ValueDialog.SetTestBitmap(thebitmap);
  ValueDialog.transparent := istransparent;
  if ValueDialog.Execute then
  begin
    SaveUndo;
    bmp := Bitmap24_ChangeValue(thebitmap, ValueDialog.GetValue, istransparent);
    if bmp <> nil then
    begin
      AssignTheBitmap(Bitmap24_ChangeSaturation(bmp, ValueDialog.GetSaturation, istransparent), False);
      bmp.Free;
    end;
  end;
end;

procedure TImgEditForm.Invert1Click(Sender: TObject);
begin
  SaveUndo;
  AssignTheBitmap(Bitmap24_Invert(thebitmap), False);
end;

procedure TImgEditForm.Colorize1Click(Sender: TObject);
begin
  HueDialog.SetTestBitmap(thebitmap);
  HueDialog.transparent := istransparent;
  if HueDialog.Execute(0) then
  begin
    SaveUndo;
    AssignTheBitmap(Bitmap24_SetHue(thebitmap, HueDialog.GetHue, istransparent), False);
  end;
end;

procedure TImgEditForm.ColorizePartial1Click(Sender: TObject);
begin
  HueDialog.SetTestBitmap(thebitmap);
  HueDialog.transparent := istransparent;
  if HueDialog.Execute(2) then
  begin
    SaveUndo;
    AssignTheBitmap(
      Bitmap24_SetHuePartial(
        thebitmap,
        HueDialog.GetOldHue - HueDialog.GetPrecision,
        HueDialog.GetOldHue + HueDialog.GetPrecision,
        HueDialog.GetHue,
        istransparent),
      False);
  end;
end;

procedure TImgEditForm.ShiftHue1Click(Sender: TObject);
begin
  HueDialog.SetTestBitmap(thebitmap);
  HueDialog.transparent := istransparent;
  if HueDialog.Execute(1) then
  begin
    SaveUndo;
    AssignTheBitmap(Bitmap24_ShiftHue(thebitmap, HueDialog.GetHue, istransparent), False);
  end;
end;

procedure TImgEditForm.Fade1Click(Sender: TObject);
var
  val: Integer;
begin
  val := 128;
  if Query1Value('Fade to a color', 'Amount (0-256):', val, 0, 256) then
  begin
    if val < 0 then Exit;
    if val > 256 then val := 256;
    if ColorDialog1.Execute then
    begin
      SaveUndo;
      AssignTheBitmap(Bitmap24_Fade(thebitmap, ColorDialog1.Color, val, istransparent), False);
    end;
  end;
end;

procedure TImgEditForm.Transparency1Click(Sender: TObject);
var
  val: Integer;
begin
  val := 128;
  if Query1Value('Screen door transparency', 'Transparency (0-256):', val, 0, 256) then
  begin
    if val < 0 then Exit;
    if val > 256 then val := 256;
    SaveUndo;
    AssignTheBitmap(Bitmap24_Transparency(thebitmap, val), False);
  end;
end;

procedure TImgEditForm.Blur1Click(Sender: TObject);
var
  val: Integer;
begin
  val := 3;
  if Query1Value('Blurring the Image', 'Amount of blur (1-9):', val, 1, 9) then
  begin
    if val < 1 then Exit;
    if val > 9 then val := 9;
    SaveUndo;
    AssignTheBitmap(Bitmap24_Blur(thebitmap, val, istransparent), False);
  end;
end;

procedure TImgEditForm.Boundary1Click(Sender: TObject);
var
  res: Integer;
begin
  res := MessageDlg('Remove the current image?', mtConfirmation, [mbYes, mbNo, mbCancel], 0);
  if res = mrCancel then Exit;
  SaveUndo;
  AssignTheBitmap(Bitmap24_Outline(thebitmap, leftcolor, True, res = mrYes), False);
end;

procedure TImgEditForm.Outline1Click(Sender: TObject);
var
  res: Integer;
begin
  res := MessageDlg('Remove the current image?', mtConfirmation, [mbYes, mbNo, mbCancel], 0);
  if res = mrCancel then Exit;
  SaveUndo;
  AssignTheBitmap(Bitmap24_Outline(thebitmap, leftcolor, False, res = mrYes), False);
end;

initialization
  {$I Image_EditForm_Cursors.lrs}

end.
