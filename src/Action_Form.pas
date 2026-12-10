unit Action_Form;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, Buttons,
  StdCtrls, Graphics_SimpleImage, Action_Class;

type
  TActionForm = class(TForm)
    CancelBtn: TButton;
    MotionBox: TPanel;
    Motion7: TSpeedButton;
    Motion8: TSpeedButton;
    Motion9: TSpeedButton;
    Motion4: TSpeedButton;
    Motion5: TSpeedButton;
    Motion6: TSpeedButton;
    Motion1: TSpeedButton;
    Motion2: TSpeedButton;
    Motion3: TSpeedButton;
    MotionText: TStaticText;
    OKBtn: TButton;
    ValueBox: TPanel;
    ValueText0: TStaticText;
    ValueVal0: TEdit;
    WhoBox: TGroupBox;
    WhoSelf: TRadioButton;
    WhoOther: TRadioButton;
    WhoObject: TRadioButton;
    FontDialog1: TFontDialog;
    ValueVal1: TEdit;
    ValueText1: TStaticText;
    ValueVal2: TEdit;
    ValueText2: TStaticText;
    ValueVal3: TEdit;
    ValueText3: TStaticText;
    RelativeBtn: TCheckBox;
    WhoName: TEdit;
    MenuBtn0: TSpeedButton;
    MenuBtn1: TSpeedButton;
    MenuBtn2: TSpeedButton;
    MenuBtn3: TSpeedButton;
    WhoMenuBtn: TSpeedButton;
    ColorDialog1: TColorDialog;
    SpeedEdit: TEdit;
    StaticText1: TStaticText;
    NotBtn: TCheckBox;
    Relative2Btn: TCheckBox;
    MenuBtn4: TSpeedButton;
    ValueVal4: TEdit;
    ValueText4: TStaticText;
    MenuBtn5: TSpeedButton;
    ValueVal5: TEdit;
    ValueText5: TStaticText;
    procedure FormShow(Sender: TObject);
    procedure WhoNameClick(Sender: TObject);
    procedure WhoOtherClick(Sender: TObject);
    procedure ValueVal0Click(Sender: TObject);
    procedure MenuBtn0Click(Sender: TObject);
    procedure FormCanResize(Sender: TObject; var NewWidth, NewHeight: Integer;
      var Resize: Boolean);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
  private
    ActionImg: TSimpleImage;
  public
    { Public declarations }
  end;

var
  ActionForm: TActionForm;

function Action_EditProperties(act: CAction): Boolean;

implementation

uses
  Library_Actions, Library_Main, Action_Main, Action_Code,
  Support_Menu, Support_File, Support_Various,
  Maker_Preferences, Maker_Form, Resource_Tree,
  Object_Main, Sprite_Main, Sound_Main, Room_Main,
  Background_Main, Script_Main, Path_Main, Font_Main, TimeLine_Main;

{$R *.lfm}

var
  val_val: array[0..5] of Integer;
  val_kind: array[0..5] of Integer;
  val_menuitems: array[0..5, 0..63] of string;
  val_menunumb: array[0..5] of Integer;

function MyStrToInt(str: string; def: Integer): Integer;
begin
  if str = '' then
    Result := def
  else
  begin
    try
      Result := StrToInt(str);
    except
      Result := def;
    end;
  end;
end;

procedure HideValue(ind: Integer);
begin
  TStaticText(ActionForm.FindComponent('ValueText' + IntToStr(ind))).Visible := False;
  TEdit(ActionForm.FindComponent('ValueVal' + IntToStr(ind))).Visible := False;
  TSpeedButton(ActionForm.FindComponent('MenuBtn' + IntToStr(ind))).Visible := False;
end;

procedure ShowValue(act: CAction; ind: Integer);
var
  def: CActionDefinition;
  txt: TStaticText;
  val: TEdit;
  btn: TSpeedButton;
  i: Integer;
  s: string;
  fnt: TFont;
begin
  def := Library_FindAction(act.libid, act.actid);
  val_kind[ind] := def.ArgumentKind[ind];
  if val_kind[ind] = ARG_STRING then
    val_kind[ind] := ARG_EXPR;
  if val_kind[ind] = ARG_BOTH then
    val_kind[ind] := ARG_EXPR;

  txt := TStaticText(ActionForm.FindComponent('ValueText' + IntToStr(ind)));
  val := TEdit(ActionForm.FindComponent('ValueVal' + IntToStr(ind)));
  btn := TSpeedButton(ActionForm.FindComponent('MenuBtn' + IntToStr(ind)));

  if val_kind[ind] = ARG_MENU then
  begin
    val_menunumb[ind] := 0;
    i := 1;
    while (i <= Length(def.ArgumentMenu[ind])) and (val_menunumb[ind] < 64) do
    begin
      s := '';
      while (i <= Length(def.ArgumentMenu[ind])) and (def.ArgumentMenu[ind][i] <> '|') do
      begin
        s := s + def.ArgumentMenu[ind][i];
        Inc(i);
      end;
      Inc(val_menunumb[ind]);
      val_menuitems[ind, val_menunumb[ind] - 1] := s;
      Inc(i);
    end;
  end;

  txt.Visible := True;
  txt.Caption := def.ArgumentName[ind];
  val.Visible := True;
  val.Color := clWhite;
  val.Font.Assign(ActionForm.ValueText0.Font);
  if (val_kind[ind] <> ARG_EXPR) and (val_kind[ind] <> ARG_FONTSTR) then
    val_val[ind] := MyStrToInt(act.value[ind], -1);
  val.ReadOnly := val_kind[ind] <> ARG_EXPR;
  val.TabStop := val_kind[ind] = ARG_EXPR;

  case val_kind[ind] of
    ARG_EXPR:
      val.Text := act.value[ind];
    ARG_BOOL:
      if val_val[ind] <= 0 then
        val.Text := 'false'
      else
        val.Text := 'true';
    ARG_MENU:
      if (val_val[ind] >= 0) and (val_val[ind] < 64) then
        val.Text := val_menuitems[ind, val_val[ind]]
      else
        val.Text := '';
    ARG_COLOR:
      begin
        val.Text := '';
        val.Color := val_val[ind];
      end;
    ARG_FONTSTR:
      begin
        val.Text := 'AaBbCcDd';
        fnt := StringToFont(act.value[ind]);
        val.Font.Assign(fnt);
        fnt.Free;
      end;
    ARG_OBJECT:
      if val_val[ind] < 0 then
        val.Text := 'No object'
      else
        val.Text := Object_Name(val_val[ind]);
    ARG_SPRITE:
      if val_val[ind] < 0 then
        val.Text := 'No sprite'
      else
        val.Text := Sprite_Name(val_val[ind]);
    ARG_SOUND:
      if val_val[ind] < 0 then
        val.Text := 'No sound'
      else
        val.Text := Sound_Name(val_val[ind]);
    ARG_ROOM:
      if val_val[ind] < 0 then
        val.Text := 'No room'
      else
        val.Text := Room_Name(val_val[ind]);
    ARG_BACKGROUND:
      if val_val[ind] < 0 then
        val.Text := 'No background'
      else
        val.Text := Background_Name(val_val[ind]);
    ARG_SCRIPT:
      if val_val[ind] < 0 then
        val.Text := 'No script'
      else
        val.Text := Script_Name(val_val[ind]);
    ARG_PATH:
      if val_val[ind] < 0 then
        val.Text := 'No path'
      else
        val.Text := Path_Name(val_val[ind]);
    ARG_FONT:
      if val_val[ind] < 0 then
        val.Text := 'No font'
      else
        val.Text := Font_Name(val_val[ind]);
    ARG_TIMELINE:
      if val_val[ind] < 0 then
        val.Text := 'No time line'
      else
        val.Text := TimeLine_Name(val_val[ind]);
  end;

  btn.Visible := val_kind[ind] <> ARG_EXPR;
end;

function GetValue(ind: Integer): string;
var
  val: TEdit;
begin
  val := TEdit(ActionForm.FindComponent('ValueVal' + IntToStr(ind)));
  if val_kind[ind] = ARG_EXPR then
    Result := val.Text
  else if val_kind[ind] = ARG_FONTSTR then
    Result := FontToString(val.Font)
  else
    Result := IntToStr(val_val[ind]);
end;

procedure ShowValMenu(ind: Integer);
var
  val: TEdit;
  res: Integer;
begin
  val := TEdit(ActionForm.FindComponent('ValueVal' + IntToStr(ind)));
  if val_kind[ind] = ARG_EXPR then
    Exit;
  res := -100;
  case val_kind[ind] of
    ARG_BOOL:
      res := Support_PopupMenu2(2, ['false', 'true']);
    ARG_MENU:
      res := Support_PopupMenu2(val_menunumb[ind], val_menuitems[ind]);
    ARG_COLOR:
      begin
        ActionForm.ColorDialog1.Color := val_val[ind];
        if ActionForm.ColorDialog1.Execute then
          res := ActionForm.ColorDialog1.Color;
      end;
    ARG_FONTSTR:
      begin
        ActionForm.FontDialog1.Font.Assign(val.Font);
        if ActionForm.FontDialog1.Execute then
          res := 1;
      end;
    ARG_OBJECT:
      res := ResourceTree_ShowPopupMenu(1, 'No object');
    ARG_SPRITE:
      res := ResourceTree_ShowPopupMenu(2, 'No sprite');
    ARG_SOUND:
      res := ResourceTree_ShowPopupMenu(3, 'No sound');
    ARG_ROOM:
      res := ResourceTree_ShowPopupMenu(4, 'No room');
    ARG_BACKGROUND:
      res := ResourceTree_ShowPopupMenu(6, 'No background');
    ARG_SCRIPT:
      res := ResourceTree_ShowPopupMenu(7, 'No script');
    ARG_PATH:
      res := ResourceTree_ShowPopupMenu(8, 'No path');
    ARG_FONT:
      res := ResourceTree_ShowPopupMenu(9, 'No font');
    ARG_TIMELINE:
      res := ResourceTree_ShowPopupMenu(12, 'No time line');
  end;

  if res >= -1 then
  begin
    val_val[ind] := res;
    case val_kind[ind] of
      ARG_BOOL:
        if val_val[ind] <= 0 then
          val.Text := 'false'
        else
          val.Text := 'true';
      ARG_MENU:
        if (val_val[ind] >= 0) and (val_val[ind] < 64) then
          val.Text := val_menuitems[ind, val_val[ind]]
        else
          val.Text := '';
      ARG_COLOR:
        begin
          val.Text := '';
          val.Color := val_val[ind];
        end;
      ARG_FONTSTR:
        begin
          val.Text := 'AaBbCcDd';
          val.Font.Assign(ActionForm.FontDialog1.Font);
        end;
      ARG_OBJECT:
        if val_val[ind] < 0 then
          val.Text := 'No object'
        else
          val.Text := Object_Name(val_val[ind]);
      ARG_SPRITE:
        if val_val[ind] < 0 then
          val.Text := 'No sprite'
        else
          val.Text := Sprite_Name(val_val[ind]);
      ARG_SOUND:
        if val_val[ind] < 0 then
          val.Text := 'No sound'
        else
          val.Text := Sound_Name(val_val[ind]);
      ARG_ROOM:
        if val_val[ind] < 0 then
          val.Text := 'No room'
        else
          val.Text := Room_Name(val_val[ind]);
      ARG_BACKGROUND:
        if val_val[ind] < 0 then
          val.Text := 'No background'
        else
          val.Text := Background_Name(val_val[ind]);
      ARG_SCRIPT:
        if val_val[ind] < 0 then
          val.Text := 'No script'
        else
          val.Text := Script_Name(val_val[ind]);
      ARG_PATH:
        if val_val[ind] < 0 then
          val.Text := 'No path'
        else
          val.Text := Path_Name(val_val[ind]);
      ARG_FONT:
        if val_val[ind] < 0 then
          val.Text := 'No font'
        else
          val.Text := Font_Name(val_val[ind]);
      ARG_TIMELINE:
        if val_val[ind] < 0 then
          val.Text := 'No time line'
        else
          val.Text := TimeLine_Name(val_val[ind]);
    end;
  end;
end;

procedure SetWho(who: Integer; allowwho: Boolean);
begin
  ActionForm.WhoName.Visible := False;
  ActionForm.WhoMenuBtn.Visible := False;
  ActionForm.WhoName.Text := '';
  ActionForm.WhoName.Text := Object_Name(who);
  ActionForm.WhoName.Tag := who;
  ActionForm.WhoBox.Visible := allowwho;
  if who = -1 then
    ActionForm.WhoSelf.Checked := True
  else if who = -2 then
    ActionForm.WhoOther.Checked := True
  else
  begin
    ActionForm.WhoObject.Checked := True;
    ActionForm.WhoName.Visible := True;
    ActionForm.WhoMenuBtn.Visible := True;
  end;
end;

function GetWho: Integer;
begin
  if ActionForm.WhoSelf.Checked then
    Result := -1
  else if ActionForm.WhoOther.Checked then
    Result := -2
  else
    Result := ActionForm.WhoName.Tag;
end;

procedure ShowWhoMenu;
var
  res: Integer;
begin
  res := ResourceTree_ShowPopupMenu(1, '');
  if res >= 0 then
  begin
    ActionForm.WhoName.Tag := res;
    ActionForm.WhoName.Text := Object_Name(res);
  end;
end;

function Action_ShowEditor(var act: CAction; iscode: Boolean): Boolean;
var
  s: string;
  who: Integer;
begin
  if (not pref_codeeditorinternal) and (pref_codeeditor <> '') and FileExists(pref_codeeditor) then
  begin
    MainForm.Hide;
    s := File_EditExternal(act.value[0], pref_codeeditor);
    MainForm.Show;
    Result := s <> act.value[0];
    if Result then
      act.value[0] := s;
  end
  else
  begin
    s := act.value[0];
    who := act.appliesto;
    Result := Action_ShowCodeForm(s, who, Action_Description(act), iscode, True);
    if Result then
    begin
      act.appliesto := who;
      act.value[0] := s;
    end;
  end;
end;

function Action_ShowMotion(var act: CAction): Boolean;
var
  def: CActionDefinition;
  i: Integer;
  str: string;
begin
  Result := False;
  def := Library_FindAction(act.libid, act.actid);
  if def = nil then
    Exit;
  ActionForm.ActionImg.ImageList := def.imagelist;
  ActionForm.ActionImg.ImageIndex := def.imageindex;
  ActionForm.ValueBox.Visible := False;
  ActionForm.MotionBox.Visible := True;
  SetWho(act.appliesto, True);
  ActionForm.Caption := Action_Description(act);
  for i := 1 to 9 do
    TSpeedButton(ActionForm.FindComponent('Motion' + IntToStr(i))).Down :=
      (Length(act.value[0]) >= i) and (act.value[0][i] <> '0');
  ActionForm.SpeedEdit.Text := act.value[1];
  ActionForm.Relative2Btn.Visible := def.relative;
  ActionForm.Relative2Btn.Checked := act.relative;
  if ActionForm.ShowModal = mrOk then
  begin
    str := '000000000';
    for i := 1 to 9 do
      if TSpeedButton(ActionForm.FindComponent('Motion' + IntToStr(i))).Down then
        str[i] := '1';
    act.value[0] := str;
    act.value[1] := ActionForm.SpeedEdit.Text;
    act.appliesto := GetWho;
    act.relative := ActionForm.Relative2Btn.Checked;
    Result := True;
  end;
end;

function Action_ShowNormal(var act: CAction): Boolean;
var
  def: CActionDefinition;
  i: Integer;
begin
  Result := False;
  def := Library_FindAction(act.libid, act.actid);
  if def = nil then
    Exit;
  ActionForm.ActionImg.ImageList := def.imagelist;
  ActionForm.ActionImg.ImageIndex := def.imageindex;
  ActionForm.ValueBox.Visible := True;
  ActionForm.MotionBox.Visible := False;
  SetWho(act.appliesto, def.applyto);
  ActionForm.Caption := def.description;
  for i := 0 to 5 do
    HideValue(i);
  for i := 0 to def.argnumb - 1 do
    ShowValue(act, i);
  ActionForm.RelativeBtn.Visible := def.relative;
  ActionForm.RelativeBtn.Checked := act.relative;
  ActionForm.NotBtn.Visible := def.isquestion;
  ActionForm.NotBtn.Checked := act.isnot;
  if ActionForm.ShowModal = mrOk then
  begin
    act.appliesto := GetWho;
    for i := 0 to def.argnumb - 1 do
      act.value[i] := GetValue(i);
    act.relative := ActionForm.RelativeBtn.Checked;
    act.isnot := ActionForm.NotBtn.Checked;
    Result := True;
  end;
end;

procedure TActionForm.FormShow(Sender: TObject);
begin
  if ValueBox.Visible and ValueVal0.Visible then
    ValueVal0.SetFocus;
end;

procedure TActionForm.WhoNameClick(Sender: TObject);
begin
  ShowWhoMenu;
end;

procedure TActionForm.WhoOtherClick(Sender: TObject);
begin
  WhoName.Visible := WhoObject.Checked;
  WhoMenuBtn.Visible := WhoObject.Checked;
end;

procedure TActionForm.ValueVal0Click(Sender: TObject);
begin
  ShowValMenu(TComponent(Sender).Tag);
end;

procedure TActionForm.MenuBtn0Click(Sender: TObject);
begin
  ShowValMenu(TComponent(Sender).Tag);
end;

function Action_EditProperties(act: CAction): Boolean;
var
  def: CActionDefinition;
begin
  Result := False;
  if act = nil then
    Exit;
  def := Library_FindAction(act.libid, act.actid);
  if def = nil then
  begin
    ShowMessage('Cannot edit unknown action.');
    Exit;
  end;
  case def.interfacekind of
    INT_NORMAL: Result := Action_ShowNormal(act);
    INT_NONE:   Result := True;
    INT_ARROWS: Result := Action_ShowMotion(act);
    INT_CODE:   Result := Action_ShowEditor(act, True);
    INT_TEXT:   Result := Action_ShowEditor(act, False);
  end;
end;

procedure TActionForm.FormCanResize(Sender: TObject; var NewWidth,
  NewHeight: Integer; var Resize: Boolean);
begin
  Resize := False;
end;

procedure TActionForm.FormCreate(Sender: TObject);
begin
  ActionImg := TSimpleImage.Create(Self);
  ActionImg.Parent := Self;
  ActionImg.Top := 24;
  ActionImg.Left := 10;
end;

procedure TActionForm.FormDestroy(Sender: TObject);
begin
  if ActionImg <> nil then
    ActionImg.Free;
end;

end.
