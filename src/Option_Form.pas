unit Option_Form;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,
  ComCtrls, Buttons, ExtDlgs, MOcomponents;

type
  TOptionForm = class(TForm)
    OKBtn: TBitBtn;
    CancelBtn: TBitBtn;
    PageControl1: TPageControl;
    TabSheet1: TTabSheet;
    group1: TGroupBox;
    FullscreenCheck: TCheckBox;
    ShowcursorCheck: TCheckBox;
    TabSheet2: TTabSheet;
    GroupBox1: TGroupBox;
    TabSheet4: TTabSheet;
    GroupBox2: TGroupBox;
    LoadImage: TButton;
    ShowLoadImageCheck: TCheckBox;
    Label4: TLabel;
    GameIdEdit: TValueEdit;
    Label5: TLabel;
    GameIcon: TImage;
    ChangeIconBtn: TButton;
    DefaultGameIcon: TImage;
    GroupBox4: TGroupBox;
    NoBarBtn: TRadioButton;
    DefaultBarBtn: TRadioButton;
    OwnBarBtn: TRadioButton;
    BackImage: TButton;
    FrontImage: TButton;
    NoBorderCheck: TCheckBox;
    ErrorSheet: TTabSheet;
    GroupBox6: TGroupBox;
    WriteErrorsCheck: TCheckBox;
    DisplayErrorsCheck: TCheckBox;
    AbortErrorsCheck: TCheckBox;
    VariableErrorsCheck: TCheckBox;
    FreezeCheck: TCheckBox;
    TabSheet3: TTabSheet;
    GroupBox3: TGroupBox;
    Label1: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Label8: TLabel;
    Edit_Author: TEdit;
    Edit_LastChanged: TEdit;
    Memo_Information: TMemo;
    ResolutionSheet: TTabSheet;
    GroupBox5: TGroupBox;
    ResolutionCheck: TCheckBox;
    ResolutionPanel: TPanel;
    ColorGroup: TRadioGroup;
    ResolutionGroup: TRadioGroup;
    FrequencyGroup: TRadioGroup;
    NoButtonsCheck: TCheckBox;
    LoadTransparentCheck: TCheckBox;
    LoadAlphaValue: TValueEdit;
    Label9: TLabel;
    ScaleProgressCheck: TCheckBox;
    PriorityGroup: TRadioGroup;
    KeysGroup: TGroupBox;
    QuitkeyCheck: TCheckBox;
    SaveKeyCheck: TCheckBox;
    HelpkeyCheck: TCheckBox;
    ScreenkeyCheck: TCheckBox;
    SizeableCheck: TCheckBox;
    StayontopCheck: TCheckBox;
    GroupBox8: TGroupBox;
    ScaleFixedBtn: TRadioButton;
    ScaleValue: TValueEdit;
    ScaleAspectBtn: TRadioButton;
    ScaleFullBtn: TRadioButton;
    ColorDialog1: TColorDialog;
    WindowColorShape: TShape;
    Label6: TLabel;
    SyncCheck: TCheckBox;
    DefaultFrontImage: TImage;
    DefaultBackImage: TImage;
    DefaultLoadImage: TImage;
    InterpolateCheck: TCheckBox;
    CloseEscCheck: TCheckBox;
    Edit_Version: TEdit;
    ScreenshotKeyCheck: TCheckBox;
    VersionGroup: TGroupBox;
    Label10: TLabel;
    Edit_VersionCompany: TEdit;
    Edit_VersionProduct: TEdit;
    Edit_VersionCopyright: TEdit;
    Edit_VersionDescription: TEdit;
    Label11: TLabel;
    Label12: TLabel;
    Label13: TLabel;
    Label14: TLabel;
    Value_VersionMajor: TValueEdit;
    Label15: TLabel;
    Value_VersionMinor: TValueEdit;
    Label16: TLabel;
    Value_VersionRelease: TValueEdit;
    Label17: TLabel;
    Value_VersionBuild: TValueEdit;
    NoScreenSaverCheck: TCheckBox;
    OpenIconDialog: TOpenPictureDialog;
    LoadPictureDialog: TOpenPictureDialog;
    ArgumentErrorCheckBox: TCheckBox;
    SoftwareVertex: TCheckBox;
    procedure ResolutionCheckClick(Sender: TObject);
    procedure LoadImageClick(Sender: TObject);
    procedure ChangeIconBtnClick(Sender: TObject);
    procedure BackImageClick(Sender: TObject);
    procedure FrontImageClick(Sender: TObject);
    procedure NoBarBtnClick(Sender: TObject);
    procedure DefaultBarBtnClick(Sender: TObject);
    procedure OwnBarBtnClick(Sender: TObject);
    procedure FormCanResize(Sender: TObject; var NewWidth, NewHeight: Integer;
      var Resize: Boolean);
    procedure WindowColorShapeMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  OptionForm: TOptionForm;

procedure Option_ShowForm;

implementation

uses
  Support_Icon,
  Maker_Preferences, Maker_Registration,
  Resource_Main, Option_Main;

{$R *.lfm}

var
  loadimagefname: string = '';
  frontimagefname: string = '';
  backimagefname: string = '';

function LoadPictureToBitmap24(const fn: string): TBitmap;
var
  pic: TPicture;
begin
  Result := nil;
  pic := TPicture.Create;
  try
    try
      pic.LoadFromFile(fn);
      Result := TBitmap.Create;
      Result.PixelFormat := pf24bit;
      Result.Width := pic.Width;
      Result.Height := pic.Height;
      Result.Canvas.Draw(0, 0, pic.Graphic);
    except
      FreeAndNil(Result);
    end;
  finally
    pic.Free;
  end;
end;

procedure Option_ShowForm;
begin
  with OptionForm do
  begin
    ResolutionSheet.TabVisible := pref_advanced;
    ErrorSheet.TabVisible := pref_advanced;
    PriorityGroup.Visible := pref_advanced;
    VersionGroup.Visible := pref_advanced;

    FullscreenCheck.Checked := option_fullscreen;
    InterpolateCheck.Checked := option_interpolate;
    if option_scale > 0 then
      ScaleValue.Value := option_scale
    else
      ScaleValue.Value := 100;
    ScaleFixedBtn.Checked := option_scale > 0;
    ScaleAspectBtn.Checked := option_scale < 0;
    ScaleFullBtn.Checked := option_scale = 0;
    WindowColorShape.Brush.Color := option_windowcolor;
    SizeableCheck.Checked := option_sizeable;
    StayontopCheck.Checked := option_stayontop;
    NoBorderCheck.Checked := option_noborder;
    NoButtonsCheck.Checked := option_nobuttons;
    ShowcursorCheck.Checked := option_showcursor;
    FreezeCheck.Checked := option_freeze;

    ResolutionCheck.Checked := option_changeresolution;
    ResolutionPanel.Visible := ResolutionCheck.Checked;
    ColorGroup.ItemIndex := option_colordepth;
    ResolutionGroup.ItemIndex := option_resolution;
    FrequencyGroup.ItemIndex := option_frequency;
    SyncCheck.Checked := (option_sync and 1) <> 0;
    SoftwareVertex.Checked := (Cardinal(option_sync) and Cardinal($80000000)) <> 0;
    NoScreenSaverCheck.Checked := option_noscreensaver;

    ScreenkeyCheck.Checked := option_screenkey;
    HelpkeyCheck.Checked := option_helpkey;
    QuitkeyCheck.Checked := option_quitkey;
    CloseEscCheck.Checked := option_closeesc;
    SaveKeyCheck.Checked := option_savekey;
    ScreenshotKeyCheck.Checked := option_screenshotkey;
    PriorityGroup.ItemIndex := option_priority;

    Value_VersionMajor.Value := option_version_major;
    Value_VersionMinor.Value := option_version_minor;
    Value_VersionRelease.Value := option_version_release;
    Value_VersionBuild.Value := option_version_build;
    Edit_VersionCompany.Text := option_version_company;
    Edit_VersionProduct.Text := option_version_product;
    Edit_VersionCopyright.Text := option_version_copyright;
    Edit_VersionDescription.Text := option_version_description;

    ShowLoadImageCheck.Checked := option_hasloadimage;
    loadimagefname := '';
    LoadTransparentCheck.Checked := option_loadtransparent;
    LoadAlphaValue.Value := option_loadalpha;
    NoBarBtn.Checked := option_showprogress = 0;
    DefaultBarBtn.Checked := option_showprogress = 1;
    OwnBarBtn.Checked := option_showprogress = 2;
    FrontImage.Visible := OwnBarBtn.Checked;
    BackImage.Visible := OwnBarBtn.Checked;
    frontimagefname := '';
    backimagefname := '';
    ScaleProgressCheck.Checked := option_scaleprogress;
    GameIdEdit.Value := Game_ID;
    if option_icon <> nil then
      GameIcon.Picture.Icon.Assign(option_icon);

    DisplayErrorsCheck.Checked := option_displayerrors;
    WriteErrorsCheck.Checked := option_writeerrors;
    AbortErrorsCheck.Checked := option_aborterrors;
    VariableErrorsCheck.Checked := option_variableerrors;
    ArgumentErrorCheckBox.Checked := option_argumenterrors;

    Edit_Author.Text := option_author;
    Edit_Version.Text := option_version;
    Edit_LastChanged.Text := DateTimeToStr(option_lastchanged);
    Memo_Information.Text := option_information;

    if ShowModal = mrOk then
    begin
      option_fullscreen := FullscreenCheck.Checked;
      option_interpolate := InterpolateCheck.Checked;
      if ScaleFixedBtn.Checked then
        option_scale := ScaleValue.Value;
      if ScaleAspectBtn.Checked then
        option_scale := -1;
      if ScaleFullBtn.Checked then
        option_scale := 0;
      option_windowcolor := WindowColorShape.Brush.Color;
      option_sizeable := SizeableCheck.Checked;
      option_stayontop := StayontopCheck.Checked;
      option_noborder := NoBorderCheck.Checked;
      option_nobuttons := NoButtonsCheck.Checked;
      option_showcursor := ShowcursorCheck.Checked;
      option_freeze := FreezeCheck.Checked;

      option_changeresolution := ResolutionCheck.Checked;
      option_colordepth := ColorGroup.ItemIndex;
      option_resolution := ResolutionGroup.ItemIndex;
      option_frequency := FrequencyGroup.ItemIndex;

      option_sync := option_sync and (not 1);
      if SyncCheck.Checked then
        option_sync := option_sync or 1;
      option_sync := Integer(Cardinal(option_sync) and (not Cardinal($80000000)));
      if SoftwareVertex.Checked then
        option_sync := Integer(Cardinal(option_sync) or Cardinal($80000000));
      option_noscreensaver := NoScreenSaverCheck.Checked;

      option_screenkey := ScreenkeyCheck.Checked;
      option_helpkey := HelpkeyCheck.Checked;
      option_quitkey := QuitkeyCheck.Checked;
      option_closeesc := CloseEscCheck.Checked;
      option_savekey := SaveKeyCheck.Checked;
      option_screenshotkey := ScreenshotKeyCheck.Checked;
      option_priority := PriorityGroup.ItemIndex;

      option_version_major := Value_VersionMajor.Value;
      option_version_minor := Value_VersionMinor.Value;
      option_version_release := Value_VersionRelease.Value;
      option_version_build := Value_VersionBuild.Value;
      option_version_company := Edit_VersionCompany.Text;
      option_version_product := Edit_VersionProduct.Text;
      option_version_copyright := Edit_VersionCopyright.Text;
      option_version_description := Edit_VersionDescription.Text;

      option_hasloadimage := ShowLoadImageCheck.Checked;
      if option_hasloadimage and (loadimagefname <> '') then
      begin
        FreeAndNil(option_loadimage);
        option_loadimage := LoadPictureToBitmap24(loadimagefname);
        if option_loadimage = nil then
          option_hasloadimage := False;
      end;

      option_loadtransparent := LoadTransparentCheck.Checked;
      option_loadalpha := LoadAlphaValue.Value;
      if NoBarBtn.Checked then
        option_showprogress := 0;
      if DefaultBarBtn.Checked then
        option_showprogress := 1;
      if OwnBarBtn.Checked then
        option_showprogress := 2;

      if option_showprogress = 2 then
      begin
        if backimagefname <> '' then
        begin
          FreeAndNil(option_backimage);
          option_backimage := LoadPictureToBitmap24(backimagefname);
        end;
        if frontimagefname <> '' then
        begin
          FreeAndNil(option_frontimage);
          option_frontimage := LoadPictureToBitmap24(frontimagefname);
        end;
      end;

      option_scaleprogress := ScaleProgressCheck.Checked;
      if GameIdEdit.Value <> Game_ID then
      begin
        Game_ID := GameIdEdit.Value;
        CreateGUID(Game_GUID);
      end;
      if option_icon = nil then
        option_icon := TIcon.Create;
      option_icon.Assign(GameIcon.Picture.Icon);

      option_displayerrors := DisplayErrorsCheck.Checked;
      option_writeerrors := WriteErrorsCheck.Checked;
      option_aborterrors := AbortErrorsCheck.Checked;
      option_variableerrors := VariableErrorsCheck.Checked;
      option_argumenterrors := ArgumentErrorCheckBox.Checked;

      option_author := Edit_Author.Text;
      option_version := Edit_Version.Text;
      option_information := Memo_Information.Text;

      Option_SetChanged;
    end;
  end;
end;

procedure TOptionForm.WindowColorShapeMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  ColorDialog1.Color := WindowColorShape.Brush.Color;
  if ColorDialog1.Execute then
    WindowColorShape.Brush.Color := ColorDialog1.Color;
end;

procedure TOptionForm.ResolutionCheckClick(Sender: TObject);
begin
  ResolutionPanel.Visible := ResolutionCheck.Checked;
end;

procedure TOptionForm.LoadImageClick(Sender: TObject);
begin
  if LoadPictureDialog.Execute then
  begin
    loadimagefname := LoadPictureDialog.FileName;
    if not FileExists(loadimagefname) then
      loadimagefname := '';
  end;
end;

procedure TOptionForm.BackImageClick(Sender: TObject);
begin
  if LoadPictureDialog.Execute then
  begin
    backimagefname := LoadPictureDialog.FileName;
    if not FileExists(backimagefname) then
      backimagefname := '';
  end;
end;

procedure TOptionForm.FrontImageClick(Sender: TObject);
begin
  if LoadPictureDialog.Execute then
  begin
    frontimagefname := LoadPictureDialog.FileName;
    if not FileExists(frontimagefname) then
      frontimagefname := '';
  end;
end;

procedure TOptionForm.ChangeIconBtnClick(Sender: TObject);
begin
  if OpenIconDialog.Execute then
  begin
    option_icon_path := OpenIconDialog.FileName;
    try
      GameIcon.Picture.LoadFromFile(OpenIconDialog.FileName);
    except
      if option_icon <> nil then
        Icon_LoadFromFile(option_icon, OpenIconDialog.FileName);
    end;
  end;
end;

procedure TOptionForm.NoBarBtnClick(Sender: TObject);
begin
  BackImage.Visible := False;
  FrontImage.Visible := False;
end;

procedure TOptionForm.DefaultBarBtnClick(Sender: TObject);
begin
  BackImage.Visible := False;
  FrontImage.Visible := False;
end;

procedure TOptionForm.OwnBarBtnClick(Sender: TObject);
begin
  BackImage.Visible := True;
  FrontImage.Visible := True;
end;

procedure TOptionForm.FormCanResize(Sender: TObject; var NewWidth,
  NewHeight: Integer; var Resize: Boolean);
begin
  Resize := False;
end;

end.
