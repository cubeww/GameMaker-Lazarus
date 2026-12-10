unit Option_Form;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,
  ComCtrls, Spin, Grids, Buttons, ExtDlgs;

type
  TOptionForm = class(TForm)
    CancelBtn: TButton;
    OKBtn: TButton;
    PageControl1: TPageControl;
    GameIdEdit: TSpinEdit;
    ScaleValue: TSpinEdit;
    LoadAlphaValue: TSpinEdit;
    ConstantList: TStringGrid;
    Value_VersionMajor: TSpinEdit;
    Value_VersionMinor: TSpinEdit;
    Value_VersionRelease: TSpinEdit;
    Value_VersionBuild: TSpinEdit;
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
    LoadPictureDialog: TOpenPictureDialog;
    Label4: TLabel;
    Label5: TLabel;
    GameIcon: TImage;
    ChangeIconBtn: TButton;
    OpenIconDialog: TOpenPictureDialog;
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
    Label9: TLabel;
    ScaleProgressCheck: TCheckBox;
    PriorityGroup: TRadioGroup;
    KeysGroup: TGroupBox;
    QuitkeyCheck: TCheckBox;
    SaveKeyCheck: TCheckBox;
    HelpkeyCheck: TCheckBox;
    ScreenkeyCheck: TCheckBox;
    ConstantsSheet: TTabSheet;
    GroupBox7: TGroupBox;
    AddConstantBtn: TBitBtn;
    DeleteConstantBtn: TBitBtn;
    ClearConstantBtn: TBitBtn;
    SortConstantBtn: TBitBtn;
    SizeableCheck: TCheckBox;
    StayontopCheck: TCheckBox;
    GroupBox8: TGroupBox;
    ScaleFixedBtn: TRadioButton;
    ScaleAspectBtn: TRadioButton;
    ScaleFullBtn: TRadioButton;
    ColorDialog1: TColorDialog;
    WindowColorShape: TShape;
    Label6: TLabel;
    IncludeSheet: TTabSheet;
    GroupBox9: TGroupBox;
    Label7: TLabel;
    IncludeFileList: TListBox;
    IncludeAddBtn: TButton;
    IncludeDeleteBtn: TButton;
    IncludeClearBtn: TButton;
    SyncCheck: TCheckBox;
    DefaultFrontImage: TImage;
    DefaultBackImage: TImage;
    DefaultLoadImage: TImage;
    InterpolateCheck: TCheckBox;
    CloseEscCheck: TCheckBox;
    InsertConstantBtn: TBitBtn;
    UpConstantBtn: TBitBtn;
    DownConstantBtn: TBitBtn;
    IncludeChangeBtn: TButton;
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
    Label15: TLabel;
    Label16: TLabel;
    Label17: TLabel;
    procedure InterpolateCheckChange(Sender: TObject);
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
    procedure AddConstantBtnClick(Sender: TObject);
    procedure DeleteConstantBtnClick(Sender: TObject);
    procedure ClearConstantBtnClick(Sender: TObject);
    procedure SortConstantBtnClick(Sender: TObject);
    procedure WindowColorShapeMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure IncludeAddBtnClick(Sender: TObject);
    procedure IncludeDeleteBtnClick(Sender: TObject);
    procedure IncludeClearBtnClick(Sender: TObject);
    procedure InsertConstantBtnClick(Sender: TObject);
    procedure UpConstantBtnClick(Sender: TObject);
    procedure DownConstantBtnClick(Sender: TObject);
    procedure IncludeChangeBtnClick(Sender: TObject);
    procedure PageControl1Changing(Sender: TObject; var AllowChange: Boolean);
    procedure PageControl1Change(Sender: TObject);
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
  Support_Bitmap24,
  Maker_Preferences, Maker_Pro,
  DataNew_Class, DataNew_Main,
  Resource_Main, Option_Main;

{$R *.lfm}

var
  prevPage: TTabSheet = nil;
  loadimagefname: string;
  frontimagefname: string;
  backimagefname: string;

procedure Option_ShowForm;
var
  i, n: Integer;
  pic: TPicture;
begin
  with OptionForm do
  begin
    {$IFNDEF DARWIN}
    OpenIconDialog.Filter := 'Icon Files (*.ico;*.icns)|*.ico;*.icns|All Files|*.*';
    {$ENDIF}
    ResolutionSheet.TabVisible := pref_advanced;
    ErrorSheet.TabVisible := pref_advanced;
    ConstantsSheet.TabVisible := pref_advanced;
    IncludeSheet.TabVisible := pref_advanced;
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
    SyncCheck.Checked := option_sync;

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
    if option_icon_path <> '' then
    begin
      try
        GameIcon.Picture.LoadFromFile(option_icon_path);
      except
      end;
    end;

    DisplayErrorsCheck.Checked := option_displayerrors;
    WriteErrorsCheck.Checked := option_writeerrors;
    AbortErrorsCheck.Checked := option_aborterrors;
    VariableErrorsCheck.Checked := option_variableerrors;

    Edit_Author.Text := option_author;
    Edit_Version.Text := option_version;
    Edit_LastChanged.Text := DateTimeToStr(option_lastchanged);
    Memo_Information.Text := option_information;

    ConstantList.RowCount := 1;
    ConstantList.EditorBorderStyle := bsNone;
    ConstantList.UseXORFeatures := True;
    ConstantList.AllowOutboundEvents := False;
    ConstantList.FastEditing := False;
    ConstantList.EditorMode := True;
    for i := 0 to option_const_numb - 1 do
    begin
      ConstantList.InsertColRow(False, i + 1);
      ConstantList.Cells[0, i + 1] := option_const_name[i];
      ConstantList.Cells[1, i + 1] := option_const_val[i];
    end;

    IncludeFileList.Items.Clear;
    for i := 0 to DataFile_Number - 1 do
      IncludeFileList.Items.Add(DataFile_Name(i));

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
      option_sync := SyncCheck.Checked;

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
        pic := TPicture.Create;
        try
          pic.LoadFromFile(loadimagefname);
          if option_loadimage <> nil then
            option_loadimage.Free;
          option_loadimage := Bitmap24_Convert(pic.Graphic, False);
        except
          option_hasloadimage := False;
        end;
        pic.Free;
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
          if option_backimage <> nil then
            option_backimage.Free;
          option_backimage := nil;
          pic := TPicture.Create;
          try
            pic.LoadFromFile(backimagefname);
            if option_backimage <> nil then
              option_backimage.Free;
            option_backimage := Bitmap24_Convert(pic.Graphic, False);
          except
          end;
          pic.Free;
        end;
        if frontimagefname <> '' then
        begin
          if option_frontimage <> nil then
            option_frontimage.Free;
          option_frontimage := nil;
          pic := TPicture.Create;
          try
            pic.LoadFromFile(frontimagefname);
            if option_frontimage <> nil then
              option_frontimage.Free;
            option_frontimage := Bitmap24_Convert(pic.Graphic, False);
          except
          end;
          pic.Free;
        end;
      end;

      option_scaleprogress := ScaleProgressCheck.Checked;
      if GameIdEdit.Value <> Game_ID then
      begin
        Game_ID := GameIdEdit.Value;
        CreateGUID(Game_GUID);
      end;
      option_icon.Assign(GameIcon.Picture.Icon);

      option_displayerrors := DisplayErrorsCheck.Checked;
      option_writeerrors := WriteErrorsCheck.Checked;
      option_aborterrors := AbortErrorsCheck.Checked;
      option_variableerrors := VariableErrorsCheck.Checked;

      option_author := Edit_Author.Text;
      option_version := Edit_Version.Text;
      option_information := Memo_Information.Text;

      option_const_numb := ConstantList.RowCount;
      SetLength(option_const_name, option_const_numb);
      SetLength(option_const_val, option_const_numb);
      n := 0;
      for i := 0 to option_const_numb - 1 do
      begin
        if ConstantList.Cells[0, i] <> '' then
        begin
          Inc(n);
          option_const_name[n - 1] := ConstantList.Cells[0, i];
          option_const_val[n - 1] := ConstantList.Cells[1, i];
        end;
      end;
      option_const_numb := n;

      Option_Changed := True;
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

procedure TOptionForm.InterpolateCheckChange(Sender: TObject);
begin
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
    GameIcon.Picture.LoadFromFile(OpenIconDialog.FileName);
    if option_icon <> nil then
      option_icon.Free;
    option_icon := TIcon.Create;
    option_icon.Assign(GameIcon.Picture.Icon);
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

procedure TOptionForm.InsertConstantBtnClick(Sender: TObject);
begin
  ConstantList.InsertColRow(False, ConstantList.Row);
end;

procedure TOptionForm.AddConstantBtnClick(Sender: TObject);
begin
  ConstantList.RowCount := ConstantList.RowCount + 1;
  ActiveControl := ConstantList;
end;

procedure TOptionForm.DeleteConstantBtnClick(Sender: TObject);
begin
  ConstantList.DeleteColRow(False, ConstantList.Row);
end;

procedure TOptionForm.ClearConstantBtnClick(Sender: TObject);
begin
  ConstantList.RowCount := 1;
end;

procedure TOptionForm.UpConstantBtnClick(Sender: TObject);
begin
  if ConstantList.Row > 1 then
    ConstantList.ExchangeColRow(False, ConstantList.Row, ConstantList.Row - 1);
end;

procedure TOptionForm.DownConstantBtnClick(Sender: TObject);
begin
  if ConstantList.Row < ConstantList.RowCount - 1 then
    ConstantList.ExchangeColRow(False, ConstantList.Row, ConstantList.Row + 1);
end;

procedure TOptionForm.SortConstantBtnClick(Sender: TObject);
begin
  ConstantList.SortColRow(True, 0);
end;

procedure TOptionForm.IncludeAddBtnClick(Sender: TObject);
var
  ind: Integer;
begin
  ind := DataFile_Add;
  DataFile_EditProperties(ind);
  if (DataFile_Name(ind) = '') and (DataFile_Data(ind).size = 0) then
    DataFile_Delete(ind)
  else
  begin
    if DataFile_Name(ind) = '' then
      DataFile_Data(ind).fname := 'no_name';
    IncludeFileList.Items.Add(DataFile_Name(ind));
    IncludeFileList.ItemIndex := ind;
  end;
end;

procedure TOptionForm.IncludeChangeBtnClick(Sender: TObject);
begin
  if IncludeFileList.ItemIndex >= 0 then
  begin
    DataFile_EditProperties(IncludeFileList.ItemIndex);
    if DataFile_Name(IncludeFileList.ItemIndex) = '' then
      DataFile_Data(IncludeFileList.ItemIndex).fname := 'no_name';
    IncludeFileList.Items[IncludeFileList.ItemIndex] := DataFile_Name(IncludeFileList.ItemIndex);
  end;
end;

procedure TOptionForm.IncludeDeleteBtnClick(Sender: TObject);
begin
  if IncludeFileList.ItemIndex >= 0 then
  begin
    DataFile_Delete(IncludeFileList.ItemIndex);
    IncludeFileList.Items.Delete(IncludeFileList.ItemIndex);
  end;
end;

procedure TOptionForm.IncludeClearBtnClick(Sender: TObject);
begin
  DataFile_Init;
  IncludeFileList.Items.Clear;
end;

procedure TOptionForm.FormCanResize(Sender: TObject; var NewWidth,
  NewHeight: Integer; var Resize: Boolean);
begin
  Resize := False;
end;

procedure TOptionForm.PageControl1Changing(Sender: TObject;
  var AllowChange: Boolean);
begin
  AllowChange := True;
  prevPage := (Sender as TPageControl).ActivePage;
end;

procedure TOptionForm.PageControl1Change(Sender: TObject);
begin
  if not Pro_Check then
  begin
    if (Sender as TPageControl).ActivePage = IncludeSheet then
    begin
      ShowMessage('Files can only be included in the Pro Edition.');
      (Sender as TPageControl).ActivePage := prevPage;
    end;
  end;
end;

end.
