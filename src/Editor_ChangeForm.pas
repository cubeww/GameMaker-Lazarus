unit Editor_ChangeForm;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Math, Forms, Controls, Graphics, Dialogs, StdCtrls,
  Buttons, ExtCtrls, ComCtrls, MOcomponents,
  BM32_Color, BM32_Bitmap, BM32_Effect, BM32_Misc,
  Editor_TransparencyForm, Support_Cursors;

type
  TChangeForm = class(TForm)
    NewBox: TScrollBox;
    NewImage: TImage;
    OkBtn: TBitBtn;
    CancelBtn: TBitBtn;
    OrigBox: TScrollBox;
    OrigImage: TImage;
    Label1: TLabel;
    Label2: TLabel;
    FadeGroup: TGroupBox;
    ColorName: TLabel;
    AllCheck: TCheckBox;
    ColorDialog1: TColorDialog;
    FadeColorBtn: TShape;
    ValueGroup: TGroupBox;
    ValueBar: TTrackBar;
    ValueValue: TValueEdit;
    Label3: TLabel;
    SaturationBar: TTrackBar;
    Label4: TLabel;
    SaturationValue: TValueEdit;
    FadeAmountValue: TValueEdit;
    FadeAmountBar: TTrackBar;
    Label5: TLabel;
    TransparencyGroup: TGroupBox;
    Label9: TLabel;
    TransparencyValue2: TValueEdit;
    TransparencyBar2: TTrackBar;
    HueGroup: TGroupBox;
    Label7: TLabel;
    HueBar: TTrackBar;
    HueColor: TShape;
    ShiftCheck: TCheckBox;
    HuePartialGroup: TGroupBox;
    Label8: TLabel;
    NewHueColor: TShape;
    NewHueBar: TTrackBar;
    ShiftPartialCheck: TCheckBox;
    Label10: TLabel;
    OldHueBar: TTrackBar;
    OldHueColor: TShape;
    Label11: TLabel;
    ToleranceBar: TTrackBar;
    ToleranceValue: TValueEdit;
    EraseGroup: TGroupBox;
    Label12: TLabel;
    EraseColorBtn: TShape;
    Label14: TLabel;
    EraseValue: TValueEdit;
    EraseBar: TTrackBar;
    ShiftGroup: TGroupBox;
    Label13: TLabel;
    Label15: TLabel;
    ShiftXBar: TTrackBar;
    ShiftXValue: TValueEdit;
    ShiftYBar: TTrackBar;
    ShiftYValue: TValueEdit;
    MirrorGroup: TGroupBox;
    MirrorCheck: TCheckBox;
    FlipCheck: TCheckBox;
    Label16: TLabel;
    Label17: TLabel;
    Label18: TLabel;
    BackGroup: TGroupBox;
    Label19: TLabel;
    BackColorBtn: TShape;
    Label20: TLabel;
    Label21: TLabel;
    BackValue: TValueEdit;
    BackBar: TTrackBar;
    BlurGroup: TGroupBox;
    BlurSmall: TRadioButton;
    BlurMedium: TRadioButton;
    BlurLarge: TRadioButton;
    RotateGroup: TGroupBox;
    Label6: TLabel;
    RotateBar: TTrackBar;
    RotateValue: TValueEdit;
    ClockCheck: TCheckBox;
    Rotate90Btn: TButton;
    Rotate180Btn: TButton;
    Rotate270Btn: TButton;
    ScaleGroup: TGroupBox;
    Label22: TLabel;
    ScaleBar: TTrackBar;
    ScaleValue: TValueEdit;
    HorizontalCheck: TCheckBox;
    HalveBtn: TButton;
    DoubleBtn: TButton;
    VerticalCheck: TCheckBox;
    OutlineGroup: TGroupBox;
    Label23: TLabel;
    OutlineColorBtn: TShape;
    Label25: TLabel;
    InsideCheck: TCheckBox;
    RemoveCheck: TCheckBox;
    SmoothCheck: TCheckBox;
    Label24: TLabel;
    OutlineBar: TTrackBar;
    OutlineValue: TValueEdit;
    GlowGroup: TGroupBox;
    Label26: TLabel;
    GlowColorBtn: TShape;
    Label27: TLabel;
    Label28: TLabel;
    GlowBar: TTrackBar;
    GlowValue: TValueEdit;
    ShadowGroup: TGroupBox;
    Label29: TLabel;
    ShadowColorBtn: TShape;
    Label30: TLabel;
    Label31: TLabel;
    Label32: TLabel;
    ShadowXBar: TTrackBar;
    ShadowXValue: TValueEdit;
    ShadowYBar: TTrackBar;
    ShadowYValue: TValueEdit;
    Label33: TLabel;
    ShadowTransValue: TValueEdit;
    ShadowTransBar: TTrackBar;
    ShadowCheck: TCheckBox;
    Label34: TLabel;
    GlowTransValue: TValueEdit;
    GlowTransBar: TTrackBar;
    BlurColors: TCheckBox;
    BlurTransparency: TCheckBox;
    SkewGroup: TGroupBox;
    Label35: TLabel;
    Label36: TLabel;
    SkewXBar: TTrackBar;
    SkewXValue: TValueEdit;
    SkewYBar: TTrackBar;
    SkewYValue: TValueEdit;
    ButtonGroup: TGroupBox;
    Label37: TLabel;
    ButtonColorBtn: TShape;
    Label38: TLabel;
    Label39: TLabel;
    Label40: TLabel;
    ButtonBar: TTrackBar;
    ButtonValue: TValueEdit;
    ButtonTransValue: TValueEdit;
    ButtonTransBar: TTrackBar;
    ButtonCheck: TCheckBox;
    SharpenGroup: TGroupBox;
    SharpenSmall: TRadioButton;
    SharpenMedium: TRadioButton;
    SharpenLarge: TRadioButton;
    SharpenColors: TCheckBox;
    SharpenTransparency: TCheckBox;
    TransparencyRel: TCheckBox;
    GlowInside: TCheckBox;
    GradientGroup: TGroupBox;
    Label41: TLabel;
    GradientColor1: TShape;
    Label42: TLabel;
    GradientTransValue: TValueEdit;
    GradientTransBar: TTrackBar;
    GradientColor2: TShape;
    Label43: TLabel;
    Kind1Btn: TSpeedButton;
    Kind2Btn: TSpeedButton;
    Kind3Btn: TSpeedButton;
    Kind5Btn: TSpeedButton;
    Kind6Btn: TSpeedButton;
    Kind7Btn: TSpeedButton;
    Kind8Btn: TSpeedButton;
    Kind9Btn: TSpeedButton;
    Kind10Btn: TSpeedButton;
    Kind11Btn: TSpeedButton;
    Kind0Btn: TSpeedButton;
    Kind4Btn: TSpeedButton;
    Label44: TLabel;
    GradientReplace: TCheckBox;
    GradientChange: TCheckBox;
    ShiftWrapHCheck: TCheckBox;
    ShiftWrapVCheck: TCheckBox;
    HueValueLabel: TLabel;
    NewHueValueLabel: TLabel;
    OldHueValueLabel: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure SaturationBarChange(Sender: TObject);
    procedure SaturationValueChange(Sender: TObject);
    procedure ValueValueChange(Sender: TObject);
    procedure ValueBarChange(Sender: TObject);
    procedure FadeAmountBarChange(Sender: TObject);
    procedure FadeAmountValueChange(Sender: TObject);
    procedure FadeColorBtnMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure TransparencyValue2Change(Sender: TObject);
    procedure TransparencyBar2Change(Sender: TObject);
    procedure HueBarChange(Sender: TObject);
    procedure ShiftCheckClick(Sender: TObject);
    procedure ToleranceValueChange(Sender: TObject);
    procedure ToleranceBarChange(Sender: TObject);
    procedure ShiftPartialCheckClick(Sender: TObject);
    procedure NewHueBarChange(Sender: TObject);
    procedure OldHueBarChange(Sender: TObject);
    procedure EraseColorBtnMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure EraseBarChange(Sender: TObject);
    procedure EraseValueChange(Sender: TObject);
    procedure ShiftXBarChange(Sender: TObject);
    procedure ShiftXValueChange(Sender: TObject);
    procedure ShiftYBarChange(Sender: TObject);
    procedure ShiftYValueChange(Sender: TObject);
    procedure MirrorCheckClick(Sender: TObject);
    procedure FlipCheckClick(Sender: TObject);
    procedure OrigImageMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure BackColorBtnMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure BackBarChange(Sender: TObject);
    procedure BackValueChange(Sender: TObject);
    procedure BlurSmallClick(Sender: TObject);
    procedure Rotate90BtnClick(Sender: TObject);
    procedure Rotate180BtnClick(Sender: TObject);
    procedure Rotate270BtnClick(Sender: TObject);
    procedure ClockCheckClick(Sender: TObject);
    procedure RotateBarChange(Sender: TObject);
    procedure RotateValueChange(Sender: TObject);
    procedure ScaleBarChange(Sender: TObject);
    procedure ScaleValueChange(Sender: TObject);
    procedure HalveBtnClick(Sender: TObject);
    procedure DoubleBtnClick(Sender: TObject);
    procedure HorizontalCheckClick(Sender: TObject);
    procedure VerticalCheckClick(Sender: TObject);
    procedure OutlineColorBtnMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure InsideCheckClick(Sender: TObject);
    procedure RemoveCheckClick(Sender: TObject);
    procedure SmoothCheckClick(Sender: TObject);
    procedure OutlineBarChange(Sender: TObject);
    procedure OutlineValueChange(Sender: TObject);
    procedure GlowBarChange(Sender: TObject);
    procedure GlowValueChange(Sender: TObject);
    procedure GlowColorBtnMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure ShadowCheckClick(Sender: TObject);
    procedure ShadowYBarChange(Sender: TObject);
    procedure ShadowYValueChange(Sender: TObject);
    procedure ShadowXBarChange(Sender: TObject);
    procedure ShadowXValueChange(Sender: TObject);
    procedure ShadowTransBarChange(Sender: TObject);
    procedure ShadowTransValueChange(Sender: TObject);
    procedure ShadowColorBtnMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure GlowTransBarChange(Sender: TObject);
    procedure GlowTransValueChange(Sender: TObject);
    procedure BlurCheckClick(Sender: TObject);
    procedure SkewXBarChange(Sender: TObject);
    procedure SkewXValueChange(Sender: TObject);
    procedure SkewYBarChange(Sender: TObject);
    procedure SkewYValueChange(Sender: TObject);
    procedure ButtonValueChange(Sender: TObject);
    procedure ButtonBarChange(Sender: TObject);
    procedure ButtonTransValueChange(Sender: TObject);
    procedure ButtonTransBarChange(Sender: TObject);
    procedure ButtonColorBtnMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure ButtonCheckClick(Sender: TObject);
    procedure SharpenSmallClick(Sender: TObject);
    procedure SharpenTransparencyClick(Sender: TObject);
    procedure TransparencyRelClick(Sender: TObject);
    procedure GlowInsideClick(Sender: TObject);
    procedure GradientColor1MouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure GradientColor2MouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure GradientTransBarChange(Sender: TObject);
    procedure GradientTransValueChange(Sender: TObject);
    procedure GradientKindClick(Sender: TObject);
    procedure GradientReplaceClick(Sender: TObject);
    procedure GradientChangeClick(Sender: TObject);
    procedure OrigImageMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure ShiftWrapVCheckClick(Sender: TObject);
    procedure ShiftWrapHCheckClick(Sender: TObject);
  private
    FOrigBmp: TBitmap32;
    FScale: Double;
    FEffect: Integer;
    FGradientKind: Integer;
    procedure SetOriginal(bm: TBitmap32);
    procedure ShowPreview;
    procedure SetVisibility(box: TGroupBox; showall: Boolean);
    procedure DrawGradientButtons;
    function ShowEffect(effect: Integer; bm: TBitmap32; const cap: string;
      box: TGroupBox; showall: Boolean): Boolean;
  public
    destructor Destroy; override;
  end;

var
  ChangeForm: TChangeForm;

function Change_Shift(bm: TBitmap32; showall: Boolean; var dx, dy: Integer;
  var wraph, wrapv, doall: Boolean): Boolean;
function Change_Mirror(bm: TBitmap32; showall: Boolean;
  var mirror, flip, doall: Boolean): Boolean;
function Change_Erase(bm: TBitmap32; showall: Boolean;
  var col: TColor32; var doall: Boolean): Boolean;
function Change_BlackAndWhite(bm: TBitmap32; showall: Boolean;
  var doall: Boolean): Boolean;
function Change_Invert(bm: TBitmap32; showall: Boolean;
  var doall: Boolean): Boolean;
function Change_Intensity(bm: TBitmap32; showall: Boolean;
  var val, sat: Integer; var doall: Boolean): Boolean;
function Change_Fade(bm: TBitmap32; showall: Boolean;
  var col: TColor32; var amount: Integer; var doall: Boolean): Boolean;
function Change_Opacity(bm: TBitmap32; showall: Boolean;
  var val: Integer; var rel, doall: Boolean): Boolean;
function Change_Colorize(bm: TBitmap32; showall: Boolean;
  var hue: Integer; var shift, doall: Boolean): Boolean;
function Change_ColorizePartial(bm: TBitmap32; showall: Boolean;
  var newhue, oldhue, tol: Integer; var shift, doall: Boolean): Boolean;
function Change_EraseBackground(bm: TBitmap32; showall: Boolean;
  var col: TColor32; var tol: Integer; var doall: Boolean): Boolean;
function Change_Blur(bm: TBitmap32; showall: Boolean;
  var amount: Integer; var docolor, doalpha, doall: Boolean): Boolean;
function Change_Rotate(bm: TBitmap32; showall: Boolean;
  var angle: Integer; var doall: Boolean): Boolean;
function Change_Scale(bm: TBitmap32; showall: Boolean;
  var xscale, yscale: Integer; var doall: Boolean): Boolean;
function Change_Skew(bm: TBitmap32; showall: Boolean;
  var skewx, skewy: Integer; var doall: Boolean): Boolean;
function Change_Outline(bm: TBitmap32; showall: Boolean;
  var col: TColor32; var inside, remove, smooth: Boolean;
  var thick: Integer; var doall: Boolean): Boolean;
function Change_Smooth(bm: TBitmap32; showall: Boolean;
  var doall: Boolean): Boolean;
function Change_Solid(bm: TBitmap32; showall: Boolean;
  var doall: Boolean): Boolean;
function Change_Glow(bm: TBitmap32; showall: Boolean;
  var col: TColor32; var size: Integer; var inside, doall: Boolean): Boolean;
function Change_Buttonize(bm: TBitmap32; showall: Boolean;
  var col: TColor32; var size: Integer; var smooth, doall: Boolean): Boolean;
function Change_Shadow(bm: TBitmap32; showall: Boolean;
  var col: TColor32; var dx, dy: Integer; var smooth, doall: Boolean): Boolean;
function Change_Sharpen(bm: TBitmap32; showall: Boolean;
  var amount: Integer; var docolor, doalpha, doall: Boolean): Boolean;
function Change_Gradient(bm: TBitmap32; showall: Boolean;
  var col1, col2: TColor32; var kind: Integer;
  var replace, changealpha, doall: Boolean): Boolean;

implementation

{$R *.lfm}

procedure EnsureChangeForm;
begin
  if ChangeForm = nil then
    ChangeForm := TChangeForm.Create(Application);
end;

{ Public Effect Dialog Entry Points }

function Change_Shift(bm: TBitmap32; showall: Boolean; var dx, dy: Integer;
  var wraph, wrapv, doall: Boolean): Boolean;
begin
  EnsureChangeForm;
  Result := ChangeForm.ShowEffect(10, bm, 'Shift the Image', ChangeForm.ShiftGroup, showall);
  dx := ChangeForm.ShiftXBar.Position;
  dy := ChangeForm.ShiftYBar.Position;
  wraph := ChangeForm.ShiftWrapHCheck.Checked;
  wrapv := ChangeForm.ShiftWrapVCheck.Checked;
  doall := ChangeForm.AllCheck.Checked;
end;

function Change_Mirror(bm: TBitmap32; showall: Boolean;
  var mirror, flip, doall: Boolean): Boolean;
begin
  EnsureChangeForm;
  Result := ChangeForm.ShowEffect(6, bm, 'Mirror/Flip the Image', ChangeForm.MirrorGroup, showall);
  mirror := ChangeForm.MirrorCheck.Checked;
  flip := ChangeForm.FlipCheck.Checked;
  doall := ChangeForm.AllCheck.Checked;
end;

function Change_Erase(bm: TBitmap32; showall: Boolean;
  var col: TColor32; var doall: Boolean): Boolean;
begin
  EnsureChangeForm;
  Result := ChangeForm.ShowEffect(11, bm, 'Erase to a Color', ChangeForm.EraseGroup, showall);
  col := ColorToColor32(ChangeForm.EraseColorBtn.Brush.Color, Byte(ChangeForm.EraseBar.Position));
  doall := ChangeForm.AllCheck.Checked;
end;

function Change_BlackAndWhite(bm: TBitmap32; showall: Boolean;
  var doall: Boolean): Boolean;
begin
  EnsureChangeForm;
  Result := ChangeForm.ShowEffect(1, bm, 'Make Black and White', nil, showall);
  doall := ChangeForm.AllCheck.Checked;
end;

function Change_Invert(bm: TBitmap32; showall: Boolean;
  var doall: Boolean): Boolean;
begin
  EnsureChangeForm;
  Result := ChangeForm.ShowEffect(3, bm, 'Invert the Color', nil, showall);
  doall := ChangeForm.AllCheck.Checked;
end;

function Change_Intensity(bm: TBitmap32; showall: Boolean;
  var val, sat: Integer; var doall: Boolean): Boolean;
begin
  EnsureChangeForm;
  Result := ChangeForm.ShowEffect(2, bm, 'Change the Value and Saturation', ChangeForm.ValueGroup, showall);
  val := ChangeForm.ValueBar.Position;
  sat := ChangeForm.SaturationBar.Position;
  doall := ChangeForm.AllCheck.Checked;
end;

function Change_Fade(bm: TBitmap32; showall: Boolean;
  var col: TColor32; var amount: Integer; var doall: Boolean): Boolean;
begin
  EnsureChangeForm;
  Result := ChangeForm.ShowEffect(4, bm, 'Fade to a Color', ChangeForm.FadeGroup, showall);
  col := ColorToColor32(ChangeForm.FadeColorBtn.Brush.Color, 255);
  amount := ChangeForm.FadeAmountBar.Position;
  doall := ChangeForm.AllCheck.Checked;
end;

function Change_Opacity(bm: TBitmap32; showall: Boolean;
  var val: Integer; var rel, doall: Boolean): Boolean;
begin
  EnsureChangeForm;
  Result := ChangeForm.ShowEffect(5, bm, 'Change the Opacity (alpha)', ChangeForm.TransparencyGroup, showall);
  val := ChangeForm.TransparencyBar2.Position;
  rel := ChangeForm.TransparencyRel.Checked;
  doall := ChangeForm.AllCheck.Checked;
end;

function Change_Colorize(bm: TBitmap32; showall: Boolean;
  var hue: Integer; var shift, doall: Boolean): Boolean;
begin
  EnsureChangeForm;
  Result := ChangeForm.ShowEffect(8, bm, 'Colorize the Image', ChangeForm.HueGroup, showall);
  hue := ChangeForm.HueBar.Position;
  shift := ChangeForm.ShiftCheck.Checked;
  doall := ChangeForm.AllCheck.Checked;
end;

function Change_ColorizePartial(bm: TBitmap32; showall: Boolean;
  var newhue, oldhue, tol: Integer; var shift, doall: Boolean): Boolean;
begin
  EnsureChangeForm;
  Result := ChangeForm.ShowEffect(9, bm, 'Colorize the Image Partial', ChangeForm.HuePartialGroup, showall);
  newhue := ChangeForm.NewHueBar.Position;
  oldhue := ChangeForm.OldHueBar.Position;
  tol := ChangeForm.ToleranceBar.Position;
  shift := ChangeForm.ShiftPartialCheck.Checked;
  doall := ChangeForm.AllCheck.Checked;
end;

function Change_EraseBackground(bm: TBitmap32; showall: Boolean;
  var col: TColor32; var tol: Integer; var doall: Boolean): Boolean;
var
  px: TColor32;
begin
  EnsureChangeForm;
  if (bm <> nil) and (bm.Width > 0) and (bm.Height > 0) then
  begin
    px := bm.GetPixel(0, bm.Height - 1);
    ChangeForm.BackColorBtn.Brush.Color := Color32ToColor(px);
  end;
  Result := ChangeForm.ShowEffect(12, bm, 'Make a Color Transparent', ChangeForm.BackGroup, showall);
  col := ColorToColor32(ChangeForm.BackColorBtn.Brush.Color, 255);
  tol := ChangeForm.BackBar.Position;
  doall := ChangeForm.AllCheck.Checked;
end;

function Change_Blur(bm: TBitmap32; showall: Boolean;
  var amount: Integer; var docolor, doalpha, doall: Boolean): Boolean;
begin
  EnsureChangeForm;
  Result := ChangeForm.ShowEffect(13, bm, 'Blur the Image', ChangeForm.BlurGroup, showall);
  if ChangeForm.BlurSmall.Checked then
    amount := 1
  else if ChangeForm.BlurMedium.Checked then
    amount := 2
  else
    amount := 3;
  docolor := ChangeForm.BlurColors.Checked;
  doalpha := ChangeForm.BlurTransparency.Checked;
  doall := ChangeForm.AllCheck.Checked;
end;

function Change_Rotate(bm: TBitmap32; showall: Boolean;
  var angle: Integer; var doall: Boolean): Boolean;
begin
  EnsureChangeForm;
  Result := ChangeForm.ShowEffect(14, bm, 'Rotate the Image', ChangeForm.RotateGroup, showall);
  angle := ChangeForm.RotateBar.Position;
  if ChangeForm.ClockCheck.Checked then
    angle := 360 - angle;
  doall := ChangeForm.AllCheck.Checked;
end;

function Change_Scale(bm: TBitmap32; showall: Boolean;
  var xscale, yscale: Integer; var doall: Boolean): Boolean;
begin
  EnsureChangeForm;
  Result := ChangeForm.ShowEffect(15, bm, 'Scale the Image', ChangeForm.ScaleGroup, showall);
  if ChangeForm.HorizontalCheck.Checked then
    xscale := ChangeForm.ScaleBar.Position
  else
    xscale := 100;
  if ChangeForm.VerticalCheck.Checked then
    yscale := ChangeForm.ScaleBar.Position
  else
    yscale := 100;
  doall := ChangeForm.AllCheck.Checked;
end;

function Change_Skew(bm: TBitmap32; showall: Boolean;
  var skewx, skewy: Integer; var doall: Boolean): Boolean;
begin
  EnsureChangeForm;
  Result := ChangeForm.ShowEffect(21, bm, 'Skew the Image', ChangeForm.SkewGroup, showall);
  skewx := ChangeForm.SkewXBar.Position;
  skewy := ChangeForm.SkewYBar.Position;
  doall := ChangeForm.AllCheck.Checked;
end;

function Change_Outline(bm: TBitmap32; showall: Boolean;
  var col: TColor32; var inside, remove, smooth: Boolean;
  var thick: Integer; var doall: Boolean): Boolean;
begin
  EnsureChangeForm;
  Result := ChangeForm.ShowEffect(16, bm, 'Add an Outline to the Image', ChangeForm.OutlineGroup, showall);
  col := ColorToColor32(ChangeForm.OutlineColorBtn.Brush.Color, 255);
  inside := ChangeForm.InsideCheck.Checked;
  remove := ChangeForm.RemoveCheck.Checked;
  smooth := ChangeForm.SmoothCheck.Checked;
  thick := ChangeForm.OutlineBar.Position;
  doall := ChangeForm.AllCheck.Checked;
end;

function Change_Smooth(bm: TBitmap32; showall: Boolean;
  var doall: Boolean): Boolean;
begin
  EnsureChangeForm;
  Result := ChangeForm.ShowEffect(17, bm, 'Smooth the Edges', nil, showall);
  doall := ChangeForm.AllCheck.Checked;
end;

function Change_Solid(bm: TBitmap32; showall: Boolean;
  var doall: Boolean): Boolean;
begin
  EnsureChangeForm;
  Result := ChangeForm.ShowEffect(18, bm, 'Make the Image Opaque', nil, showall);
  doall := ChangeForm.AllCheck.Checked;
end;

function Change_Glow(bm: TBitmap32; showall: Boolean;
  var col: TColor32; var size: Integer; var inside, doall: Boolean): Boolean;
begin
  EnsureChangeForm;
  Result := ChangeForm.ShowEffect(19, bm, 'Add Glow to the Image', ChangeForm.GlowGroup, showall);
  col := ColorToColor32(ChangeForm.GlowColorBtn.Brush.Color, Byte(ChangeForm.GlowTransBar.Position));
  size := ChangeForm.GlowBar.Position;
  inside := ChangeForm.GlowInside.Checked;
  doall := ChangeForm.AllCheck.Checked;
end;

function Change_Buttonize(bm: TBitmap32; showall: Boolean;
  var col: TColor32; var size: Integer; var smooth, doall: Boolean): Boolean;
begin
  EnsureChangeForm;
  Result := ChangeForm.ShowEffect(22, bm, 'Turn the Image into a Button', ChangeForm.ButtonGroup, showall);
  col := ColorToColor32(ChangeForm.ButtonColorBtn.Brush.Color, Byte(ChangeForm.ButtonTransBar.Position));
  size := ChangeForm.ButtonBar.Position;
  smooth := ChangeForm.ButtonCheck.Checked;
  doall := ChangeForm.AllCheck.Checked;
end;

function Change_Shadow(bm: TBitmap32; showall: Boolean;
  var col: TColor32; var dx, dy: Integer; var smooth, doall: Boolean): Boolean;
begin
  EnsureChangeForm;
  Result := ChangeForm.ShowEffect(20, bm, 'Add a Shadow to the Image', ChangeForm.ShadowGroup, showall);
  col := ColorToColor32(ChangeForm.ShadowColorBtn.Brush.Color, Byte(ChangeForm.ShadowTransBar.Position));
  dx := ChangeForm.ShadowXBar.Position;
  dy := ChangeForm.ShadowYBar.Position;
  smooth := ChangeForm.ShadowCheck.Checked;
  doall := ChangeForm.AllCheck.Checked;
end;

function Change_Sharpen(bm: TBitmap32; showall: Boolean;
  var amount: Integer; var docolor, doalpha, doall: Boolean): Boolean;
begin
  EnsureChangeForm;
  Result := ChangeForm.ShowEffect(23, bm, 'Sharpen the Image', ChangeForm.SharpenGroup, showall);
  if ChangeForm.SharpenSmall.Checked then
    amount := 1
  else if ChangeForm.SharpenMedium.Checked then
    amount := 2
  else
    amount := 3;
  docolor := ChangeForm.SharpenColors.Checked;
  doalpha := ChangeForm.SharpenTransparency.Checked;
  doall := ChangeForm.AllCheck.Checked;
end;

function Change_Gradient(bm: TBitmap32; showall: Boolean;
  var col1, col2: TColor32; var kind: Integer;
  var replace, changealpha, doall: Boolean): Boolean;
begin
  EnsureChangeForm;
  ChangeForm.DrawGradientButtons;
  Result := ChangeForm.ShowEffect(24, bm, 'Gradient Fill', ChangeForm.GradientGroup, showall);
  col1 := ColorToColor32(ChangeForm.GradientColor1.Brush.Color, Byte(ChangeForm.GradientTransBar.Position));
  col2 := ColorToColor32(ChangeForm.GradientColor2.Brush.Color, Byte(ChangeForm.GradientTransBar.Position));
  kind := ChangeForm.FGradientKind;
  replace := ChangeForm.GradientReplace.Checked;
  changealpha := ChangeForm.GradientChange.Checked;
  doall := ChangeForm.AllCheck.Checked;
end;

{ TChangeForm }

procedure TChangeForm.FormCreate(Sender: TObject);
begin
  FOrigBmp := nil;
  FScale := 1.0;
  FEffect := 0;
  FGradientKind := 0;
  OrigImage.Picture.Bitmap.Width := 200;
  OrigImage.Picture.Bitmap.Height := 200;
  NewImage.Picture.Bitmap.Width := 200;
  NewImage.Picture.Bitmap.Height := 200;
end;

destructor TChangeForm.Destroy;
begin
  FreeAndNil(FOrigBmp);
  inherited Destroy;
end;

procedure TChangeForm.SetOriginal(bm: TBitmap32);
var
  w, h: Integer;
  bg, tb: TBitmap32;
  bmp: TBitmap;
begin
  FreeAndNil(FOrigBmp);
  if (bm <> nil) and (bm.Width > 0) and (bm.Height > 0) then
  begin
    w := Min(bm.Width, 200);
    h := Min(bm.Height, 200);
    FScale := Min(w / bm.Width, h / bm.Height);
    FOrigBmp := TBitmap32.Create(bm);
    FOrigBmp.Stretch(Max(1, Round(bm.Width * FScale)), Max(1, Round(bm.Height * FScale)), 3);

    bg := TBitmap32.Create(200, 200, c32Silver);
    tb := CreateTransparencyBitmap32(FOrigBmp.Width, FOrigBmp.Height);
    try
      tb.Draw(0, 0, FOrigBmp, bmBlend);
      bg.Draw((200 - tb.Width) div 2, (200 - tb.Height) div 2, tb, bmReplace);
      bmp := bg.CreateBitmap;
      try
        OrigImage.Picture.Assign(bmp);
      finally
        bmp.Free;
      end;
    finally
      tb.Free;
      bg.Free;
    end;
  end;
end;

procedure TChangeForm.ShowPreview;
var
  bm, bg, tb, grad: TBitmap32;
  bmp: TBitmap;
  sx, sy, amt: Integer;
  c: TColor32;
begin
  if FOrigBmp = nil then
    Exit;

  bm := TBitmap32.Create(FOrigBmp);
  try
    case FEffect of
      1:
        BM32_BlackAndWhite(bm);
      2:
        begin
          BM32_ChangeValue(bm, ValueBar.Position);
          BM32_ChangeSaturation(bm, SaturationBar.Position);
        end;
      3:
        BM32_Invert(bm);
      4:
        begin
          c := ColorToColor32(FadeColorBtn.Brush.Color, 255);
          BM32_Fade(bm, c, FadeAmountBar.Position);
        end;
      5:
        BM32_Opacity(bm, TransparencyBar2.Position, TransparencyRel.Checked);
      6:
        begin
          if MirrorCheck.Checked then
            BM32_Mirror(bm);
          if FlipCheck.Checked then
            BM32_Flip(bm);
        end;
      8:
        begin
          if ShiftCheck.Checked then
            BM32_ShiftHue(bm, Byte(HueBar.Position))
          else
            BM32_Colorize(bm, Byte(HueBar.Position));
        end;
      9:
        begin
          if ShiftPartialCheck.Checked then
            BM32_ShiftHuePartial(bm,
              OldHueBar.Position - ToleranceBar.Position,
              OldHueBar.Position + ToleranceBar.Position,
              Byte(NewHueBar.Position))
          else
            BM32_ColorizePartial(bm,
              OldHueBar.Position - ToleranceBar.Position,
              OldHueBar.Position + ToleranceBar.Position,
              Byte(NewHueBar.Position));
        end;
      10:
        BM32_Shift(bm,
          Ceil(ShiftXBar.Position * FScale),
          Ceil(ShiftYBar.Position * FScale),
          c32Transparent,
          ShiftWrapHCheck.Checked,
          ShiftWrapVCheck.Checked);
      11:
        begin
          c := ColorToColor32(EraseColorBtn.Brush.Color, Byte(EraseBar.Position));
          bm.Fill(c, bmReplace);
        end;
      12:
        begin
          c := ColorToColor32(BackColorBtn.Brush.Color, 255);
          BM32_EraseColor(bm, c, BackBar.Position);
        end;
      13:
        begin
          if BlurSmall.Checked then amt := 1
          else if BlurMedium.Checked then amt := 2
          else amt := 3;
          BM32_Blur(bm, amt, False, BlurColors.Checked, BlurTransparency.Checked);
        end;
      14:
        BM32_Rotate(bm, RotateBar.Position, ClockCheck.Checked, False, 3, c32Transparent);
      15:
        begin
          if HorizontalCheck.Checked then sx := ScaleBar.Position else sx := 100;
          if VerticalCheck.Checked then sy := ScaleBar.Position else sy := 100;
          if (sx < 100) or (sy < 100) then
            BM32_Scale(bm, sx / 100.0, sy / 100.0, 3, 5, False, c32Transparent)
          else
          begin
            bm.Resize(
              Max(1, Round(100.0 * FOrigBmp.Width / sx)),
              Max(1, Round(100.0 * FOrigBmp.Height / sy)),
              5, c32Transparent);
            bm.Stretch(FOrigBmp.Width, FOrigBmp.Height, 3);
          end;
        end;
      16:
        begin
          c := ColorToColor32(OutlineColorBtn.Brush.Color, 255);
          BM32_Outline(bm, c, 0, Ceil(OutlineBar.Position * FScale),
            InsideCheck.Checked, RemoveCheck.Checked, SmoothCheck.Checked);
          BM32_SmoothEdges(bm);
        end;
      17:
        BM32_SmoothEdges(bm);
      18:
        BM32_RemoveTransparency(bm);
      19:
        begin
          c := ColorToColor32(GlowColorBtn.Brush.Color, Byte(GlowTransBar.Position));
          BM32_Glow(bm, c, Ceil(GlowBar.Position * FScale), GlowInside.Checked);
        end;
      20:
        begin
          c := ColorToColor32(ShadowColorBtn.Brush.Color, Byte(ShadowTransBar.Position));
          BM32_Shadow(bm, c,
            Ceil(ShadowXBar.Position * FScale),
            Ceil(ShadowYBar.Position * FScale),
            ShadowCheck.Checked);
        end;
      21:
        BM32_Skew(bm, SkewXBar.Position / 100.0, SkewYBar.Position / 100.0, 3, c32Transparent);
      22:
        begin
          c := ColorToColor32(ButtonColorBtn.Brush.Color, Byte(ButtonTransBar.Position));
          BM32_Buttonize(bm, c, Ceil(ButtonBar.Position * FScale), ButtonCheck.Checked);
        end;
      23:
        begin
          if SharpenSmall.Checked then amt := 1
          else if SharpenMedium.Checked then amt := 2
          else amt := 3;
          BM32_Sharpen(bm, amt, SharpenColors.Checked, SharpenTransparency.Checked);
        end;
      24:
        begin
          grad := BM32_CreateGradient(bm.Width, bm.Height,
            GradientColor1.Brush.Color, GradientColor2.Brush.Color, FGradientKind);
          try
            if GradientTransBar.Position <> 255 then
              BM32_Opacity(grad, GradientTransBar.Position, False);
            BM32_Overlay(bm, grad, False, GradientReplace.Checked, GradientChange.Checked);
          finally
            grad.Free;
          end;
        end;
    end;

    bg := TBitmap32.Create(200, 200, c32Silver);
    tb := CreateTransparencyBitmap32(FOrigBmp.Width, FOrigBmp.Height);
    try
      tb.Draw(0, 0, bm, bmBlend);
      bg.Draw((200 - tb.Width) div 2, (200 - tb.Height) div 2, tb, bmReplace);
      bmp := bg.CreateBitmap;
      try
        NewImage.Picture.Assign(bmp);
        NewImage.Refresh;
      finally
        bmp.Free;
      end;
    finally
      tb.Free;
      bg.Free;
    end;
  finally
    bm.Free;
  end;
end;

procedure TChangeForm.SetVisibility(box: TGroupBox; showall: Boolean);
begin
  ValueGroup.Visible := False;
  FadeGroup.Visible := False;
  HueGroup.Visible := False;
  HuePartialGroup.Visible := False;
  TransparencyGroup.Visible := False;
  ShiftGroup.Visible := False;
  EraseGroup.Visible := False;
  MirrorGroup.Visible := False;
  BackGroup.Visible := False;
  BlurGroup.Visible := False;
  RotateGroup.Visible := False;
  ScaleGroup.Visible := False;
  OutlineGroup.Visible := False;
  GlowGroup.Visible := False;
  ShadowGroup.Visible := False;
  SkewGroup.Visible := False;
  ButtonGroup.Visible := False;
  SharpenGroup.Visible := False;
  GradientGroup.Visible := False;

  if box <> nil then
  begin
    box.Visible := True;
    box.Left := OrigBox.Left;
    box.Top := OrigBox.Top + OrigBox.Height + 8;
    AllCheck.Top := box.Top + box.Height + 8;
  end
  else
    AllCheck.Top := OrigBox.Top + OrigBox.Height + 8;

  AllCheck.Visible := showall;
  if showall then
    OkBtn.Top := AllCheck.Top + AllCheck.Height + 8
  else if box <> nil then
    OkBtn.Top := box.Top + box.Height + 8
  else
    OkBtn.Top := OrigBox.Top + OrigBox.Height + 8;

  CancelBtn.Top := OkBtn.Top;
  HandleNeeded;
  ClientWidth := NewBox.Left + NewBox.Width + 12;
  ClientHeight := CancelBtn.Top + CancelBtn.Height + 12;

  OrigImage.Cursor := crDefault;
  if FEffect in [4, 9, 11, 12, 16, 19, 22] then
    OrigImage.Cursor := crPick;
end;

procedure TChangeForm.DrawGradientButtons;
var
  i: Integer;
  comp: TComponent;
  grad: TBitmap32;
  bmp: TBitmap;
  c1, c2: TColor;
begin
  c1 := GradientColor1.Brush.Color;
  c2 := GradientColor2.Brush.Color;
  for i := 0 to 99 do
  begin
    comp := FindComponent('Kind' + IntToStr(i) + 'Btn');
    if comp is TSpeedButton then
    begin
      grad := BM32_CreateGradient(24, 24, c1, c2, i);
      try
        bmp := grad.CreateBitmap;
        try
          TSpeedButton(comp).Glyph.Assign(bmp);
        finally
          bmp.Free;
        end;
      finally
        grad.Free;
      end;
    end;
  end;
end;

function TChangeForm.ShowEffect(effect: Integer; bm: TBitmap32; const cap: string;
  box: TGroupBox; showall: Boolean): Boolean;
begin
  Caption := cap;
  FEffect := effect;
  SetVisibility(box, showall);
  SetOriginal(bm);
  ShowPreview;
  Result := (ShowModal = mrOk);
end;

procedure TChangeForm.OrigImageMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  px, py: Integer;
  col: TColor32;
  h, s, v, a: Byte;
begin
  if FOrigBmp = nil then
    Exit;
  px := X - (200 - FOrigBmp.Width) div 2;
  py := Y - (200 - FOrigBmp.Height) div 2;
  if (px >= 0) and (px < FOrigBmp.Width) and (py >= 0) and (py < FOrigBmp.Height) then
  begin
    col := FOrigBmp.GetPixel(px, py);
    if FEffect = 9 then
    begin
      Color32ToHSV(col, h, s, v, a);
      OldHueBar.Position := h;
    end;
    if FEffect = 11 then
    begin
      EraseColorBtn.Brush.Color := Color32ToColor(col);
      ShowPreview;
    end;
    if FEffect = 4 then
    begin
      FadeColorBtn.Brush.Color := Color32ToColor(col);
      ShowPreview;
    end;
    if FEffect = 12 then
    begin
      BackColorBtn.Brush.Color := Color32ToColor(col);
      ShowPreview;
    end;
    if FEffect = 16 then
    begin
      OutlineColorBtn.Brush.Color := Color32ToColor(col);
      ShowPreview;
    end;
    if FEffect = 19 then
    begin
      GlowColorBtn.Brush.Color := Color32ToColor(col);
      ShowPreview;
    end;
    if FEffect = 22 then
    begin
      ButtonColorBtn.Brush.Color := Color32ToColor(col);
      ShowPreview;
    end;
  end;
end;

procedure TChangeForm.OrigImageMouseMove(Sender: TObject; Shift: TShiftState;
  X, Y: Integer);
begin
  if (ssLeft in Shift) or (ssRight in Shift) then
    OrigImageMouseDown(Sender, mbLeft, Shift, X, Y);
end;

procedure TChangeForm.ValueBarChange(Sender: TObject);
begin
  ValueValue.Value := ValueBar.Position;
  ValueValue.Refresh;
  ShowPreview;
end;

procedure TChangeForm.ValueValueChange(Sender: TObject);
begin
  ValueBar.Position := ValueValue.Value;
end;

procedure TChangeForm.SaturationBarChange(Sender: TObject);
begin
  SaturationValue.Value := SaturationBar.Position;
  SaturationValue.Refresh;
  ShowPreview;
end;

procedure TChangeForm.SaturationValueChange(Sender: TObject);
begin
  SaturationBar.Position := SaturationValue.Value;
end;

procedure TChangeForm.FadeAmountBarChange(Sender: TObject);
begin
  FadeAmountValue.Value := FadeAmountBar.Position;
  FadeAmountValue.Refresh;
  ShowPreview;
end;

procedure TChangeForm.FadeAmountValueChange(Sender: TObject);
begin
  FadeAmountBar.Position := FadeAmountValue.Value;
end;

procedure TChangeForm.FadeColorBtnMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  ColorDialog1.Color := FadeColorBtn.Brush.Color;
  if ColorDialog1.Execute then
  begin
    FadeColorBtn.Brush.Color := ColorDialog1.Color;
    ShowPreview;
  end;
end;

procedure TChangeForm.TransparencyBar2Change(Sender: TObject);
begin
  TransparencyValue2.Value := TransparencyBar2.Position;
  TransparencyValue2.Refresh;
  ShowPreview;
end;

procedure TChangeForm.TransparencyValue2Change(Sender: TObject);
begin
  TransparencyBar2.Position := TransparencyValue2.Value;
end;

procedure TChangeForm.TransparencyRelClick(Sender: TObject);
begin
  ShowPreview;
end;

procedure TChangeForm.HueBarChange(Sender: TObject);
begin
  HueColor.Brush.Color := HSVToColor(Byte(HueBar.Position), 255, 255);
  HueColor.Refresh;
  ShowPreview;
  HueValueLabel.Caption := IntToStr(HueBar.Position);
end;

procedure TChangeForm.ShiftCheckClick(Sender: TObject);
begin
  ShowPreview;
end;

procedure TChangeForm.NewHueBarChange(Sender: TObject);
begin
  NewHueColor.Brush.Color := HSVToColor(Byte(NewHueBar.Position), 255, 255);
  NewHueColor.Refresh;
  ShowPreview;
  NewHueValueLabel.Caption := IntToStr(NewHueBar.Position);
end;

procedure TChangeForm.OldHueBarChange(Sender: TObject);
begin
  OldHueColor.Brush.Color := HSVToColor(Byte(OldHueBar.Position), 255, 255);
  OldHueColor.Refresh;
  ShowPreview;
  OldHueValueLabel.Caption := IntToStr(OldHueBar.Position);
end;

procedure TChangeForm.ToleranceBarChange(Sender: TObject);
begin
  ToleranceValue.Value := ToleranceBar.Position;
  ToleranceValue.Refresh;
  ShowPreview;
end;

procedure TChangeForm.ToleranceValueChange(Sender: TObject);
begin
  ToleranceBar.Position := ToleranceValue.Value;
end;

procedure TChangeForm.ShiftPartialCheckClick(Sender: TObject);
begin
  ShowPreview;
end;

procedure TChangeForm.EraseColorBtnMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  ColorDialog1.Color := EraseColorBtn.Brush.Color;
  if ColorDialog1.Execute then
  begin
    EraseColorBtn.Brush.Color := ColorDialog1.Color;
    ShowPreview;
  end;
end;

procedure TChangeForm.EraseBarChange(Sender: TObject);
begin
  EraseValue.Value := EraseBar.Position;
  EraseValue.Refresh;
  ShowPreview;
end;

procedure TChangeForm.EraseValueChange(Sender: TObject);
begin
  EraseBar.Position := EraseValue.Value;
end;

procedure TChangeForm.ShiftXBarChange(Sender: TObject);
begin
  ShiftXValue.Value := ShiftXBar.Position;
  ShiftXValue.Refresh;
  ShowPreview;
end;

procedure TChangeForm.ShiftXValueChange(Sender: TObject);
begin
  ShiftXBar.Position := ShiftXValue.Value;
end;

procedure TChangeForm.ShiftYBarChange(Sender: TObject);
begin
  ShiftYValue.Value := ShiftYBar.Position;
  ShiftYValue.Refresh;
  ShowPreview;
end;

procedure TChangeForm.ShiftYValueChange(Sender: TObject);
begin
  ShiftYBar.Position := ShiftYValue.Value;
end;

procedure TChangeForm.ShiftWrapHCheckClick(Sender: TObject);
begin
  ShowPreview;
end;

procedure TChangeForm.ShiftWrapVCheckClick(Sender: TObject);
begin
  ShowPreview;
end;

procedure TChangeForm.MirrorCheckClick(Sender: TObject);
begin
  ShowPreview;
end;

procedure TChangeForm.FlipCheckClick(Sender: TObject);
begin
  ShowPreview;
end;

procedure TChangeForm.BackColorBtnMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  ColorDialog1.Color := BackColorBtn.Brush.Color;
  if ColorDialog1.Execute then
  begin
    BackColorBtn.Brush.Color := ColorDialog1.Color;
    ShowPreview;
  end;
end;

procedure TChangeForm.BackBarChange(Sender: TObject);
begin
  BackValue.Value := BackBar.Position;
  BackValue.Refresh;
  ShowPreview;
end;

procedure TChangeForm.BackValueChange(Sender: TObject);
begin
  BackBar.Position := BackValue.Value;
end;

procedure TChangeForm.BlurCheckClick(Sender: TObject);
begin
  ShowPreview;
end;

procedure TChangeForm.BlurSmallClick(Sender: TObject);
begin
  ShowPreview;
end;

procedure TChangeForm.RotateBarChange(Sender: TObject);
begin
  RotateValue.Value := RotateBar.Position;
  RotateValue.Refresh;
  ShowPreview;
end;

procedure TChangeForm.RotateValueChange(Sender: TObject);
begin
  RotateBar.Position := RotateValue.Value;
end;

procedure TChangeForm.Rotate90BtnClick(Sender: TObject);
begin
  RotateBar.Position := 90;
end;

procedure TChangeForm.Rotate180BtnClick(Sender: TObject);
begin
  RotateBar.Position := 180;
end;

procedure TChangeForm.Rotate270BtnClick(Sender: TObject);
begin
  RotateBar.Position := 270;
end;

procedure TChangeForm.ClockCheckClick(Sender: TObject);
begin
  ShowPreview;
end;

procedure TChangeForm.ScaleBarChange(Sender: TObject);
begin
  ScaleValue.Value := ScaleBar.Position;
  ScaleValue.Refresh;
  ShowPreview;
end;

procedure TChangeForm.ScaleValueChange(Sender: TObject);
begin
  ScaleBar.Position := ScaleValue.Value;
end;

procedure TChangeForm.HalveBtnClick(Sender: TObject);
begin
  ScaleBar.Position := 50;
end;

procedure TChangeForm.DoubleBtnClick(Sender: TObject);
begin
  ScaleBar.Position := 200;
end;

procedure TChangeForm.HorizontalCheckClick(Sender: TObject);
begin
  ShowPreview;
end;

procedure TChangeForm.VerticalCheckClick(Sender: TObject);
begin
  ShowPreview;
end;

procedure TChangeForm.OutlineColorBtnMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  ColorDialog1.Color := OutlineColorBtn.Brush.Color;
  if ColorDialog1.Execute then
  begin
    OutlineColorBtn.Brush.Color := ColorDialog1.Color;
    ShowPreview;
  end;
end;

procedure TChangeForm.OutlineBarChange(Sender: TObject);
begin
  OutlineValue.Value := OutlineBar.Position;
  OutlineValue.Refresh;
  ShowPreview;
end;

procedure TChangeForm.OutlineValueChange(Sender: TObject);
begin
  OutlineBar.Position := OutlineValue.Value;
end;

procedure TChangeForm.InsideCheckClick(Sender: TObject);
begin
  ShowPreview;
end;

procedure TChangeForm.RemoveCheckClick(Sender: TObject);
begin
  ShowPreview;
end;

procedure TChangeForm.SmoothCheckClick(Sender: TObject);
begin
  ShowPreview;
end;

procedure TChangeForm.GlowColorBtnMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  ColorDialog1.Color := GlowColorBtn.Brush.Color;
  if ColorDialog1.Execute then
  begin
    GlowColorBtn.Brush.Color := ColorDialog1.Color;
    ShowPreview;
  end;
end;

procedure TChangeForm.GlowTransBarChange(Sender: TObject);
begin
  GlowTransValue.Value := GlowTransBar.Position;
  GlowTransValue.Refresh;
  ShowPreview;
end;

procedure TChangeForm.GlowTransValueChange(Sender: TObject);
begin
  GlowTransBar.Position := GlowTransValue.Value;
end;

procedure TChangeForm.GlowBarChange(Sender: TObject);
begin
  GlowValue.Value := GlowBar.Position;
  GlowValue.Refresh;
  ShowPreview;
end;

procedure TChangeForm.GlowValueChange(Sender: TObject);
begin
  GlowBar.Position := GlowValue.Value;
end;

procedure TChangeForm.GlowInsideClick(Sender: TObject);
begin
  ShowPreview;
end;

procedure TChangeForm.ShadowColorBtnMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  ColorDialog1.Color := ShadowColorBtn.Brush.Color;
  if ColorDialog1.Execute then
  begin
    ShadowColorBtn.Brush.Color := ColorDialog1.Color;
    ShowPreview;
  end;
end;

procedure TChangeForm.ShadowTransBarChange(Sender: TObject);
begin
  ShadowTransValue.Value := ShadowTransBar.Position;
  ShadowTransValue.Refresh;
  ShowPreview;
end;

procedure TChangeForm.ShadowTransValueChange(Sender: TObject);
begin
  ShadowTransBar.Position := ShadowTransValue.Value;
end;

procedure TChangeForm.ShadowXBarChange(Sender: TObject);
begin
  ShadowXValue.Value := ShadowXBar.Position;
  ShadowXValue.Refresh;
  ShowPreview;
end;

procedure TChangeForm.ShadowXValueChange(Sender: TObject);
begin
  ShadowXBar.Position := ShadowXValue.Value;
end;

procedure TChangeForm.ShadowYBarChange(Sender: TObject);
begin
  ShadowYValue.Value := ShadowYBar.Position;
  ShadowYValue.Refresh;
  ShowPreview;
end;

procedure TChangeForm.ShadowYValueChange(Sender: TObject);
begin
  ShadowYBar.Position := ShadowYValue.Value;
end;

procedure TChangeForm.ShadowCheckClick(Sender: TObject);
begin
  ShowPreview;
end;

procedure TChangeForm.SkewXBarChange(Sender: TObject);
begin
  SkewXValue.Value := SkewXBar.Position;
  SkewXValue.Refresh;
  ShowPreview;
end;

procedure TChangeForm.SkewXValueChange(Sender: TObject);
begin
  SkewXBar.Position := SkewXValue.Value;
end;

procedure TChangeForm.SkewYBarChange(Sender: TObject);
begin
  SkewYValue.Value := SkewYBar.Position;
  SkewYValue.Refresh;
  ShowPreview;
end;

procedure TChangeForm.SkewYValueChange(Sender: TObject);
begin
  SkewYBar.Position := SkewYValue.Value;
end;

procedure TChangeForm.ButtonCheckClick(Sender: TObject);
begin
  ShowPreview;
end;

procedure TChangeForm.ButtonColorBtnMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  ColorDialog1.Color := ButtonColorBtn.Brush.Color;
  if ColorDialog1.Execute then
  begin
    ButtonColorBtn.Brush.Color := ColorDialog1.Color;
    ShowPreview;
  end;
end;

procedure TChangeForm.ButtonTransBarChange(Sender: TObject);
begin
  ButtonTransValue.Value := ButtonTransBar.Position;
  ButtonTransValue.Refresh;
  ShowPreview;
end;

procedure TChangeForm.ButtonTransValueChange(Sender: TObject);
begin
  ButtonTransBar.Position := ButtonTransValue.Value;
end;

procedure TChangeForm.ButtonBarChange(Sender: TObject);
begin
  ButtonValue.Value := ButtonBar.Position;
  ButtonValue.Refresh;
  ShowPreview;
end;

procedure TChangeForm.ButtonValueChange(Sender: TObject);
begin
  ButtonBar.Position := ButtonValue.Value;
end;

procedure TChangeForm.SharpenSmallClick(Sender: TObject);
begin
  ShowPreview;
end;

procedure TChangeForm.SharpenTransparencyClick(Sender: TObject);
begin
  ShowPreview;
end;

procedure TChangeForm.GradientColor1MouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  ColorDialog1.Color := GradientColor1.Brush.Color;
  if ColorDialog1.Execute then
  begin
    GradientColor1.Brush.Color := ColorDialog1.Color;
    DrawGradientButtons;
    ShowPreview;
  end;
end;

procedure TChangeForm.GradientColor2MouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  ColorDialog1.Color := GradientColor2.Brush.Color;
  if ColorDialog1.Execute then
  begin
    GradientColor2.Brush.Color := ColorDialog1.Color;
    DrawGradientButtons;
    ShowPreview;
  end;
end;

procedure TChangeForm.GradientTransBarChange(Sender: TObject);
begin
  GradientTransValue.Value := GradientTransBar.Position;
  GradientTransValue.Refresh;
  ShowPreview;
end;

procedure TChangeForm.GradientTransValueChange(Sender: TObject);
begin
  GradientTransBar.Position := GradientTransValue.Value;
end;

procedure TChangeForm.GradientKindClick(Sender: TObject);
begin
  if Sender is TComponent then
    FGradientKind := TComponent(Sender).Tag;
  ShowPreview;
end;

procedure TChangeForm.GradientReplaceClick(Sender: TObject);
begin
  ShowPreview;
end;

procedure TChangeForm.GradientChangeClick(Sender: TObject);
begin
  ShowPreview;
end;

end.
